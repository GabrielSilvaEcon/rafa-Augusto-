-- Rafa Nail: sistema de indicação.
-- Cole este arquivo inteiro no Supabase (SQL Editor) e toque em Run. Pode rodar mais de uma vez sem problema.
--
-- Regra:
--  * Cada cliente tem um código de indicação (e um link) para passar para amigas.
--  * A pessoa indicada só conta quando a Rafa marca o PRIMEIRO atendimento dela como Concluído.
--  * A cada 3 indicadas concluídas (3, 6, 9...) a cliente ganha 50% de desconto em 1 atendimento.
--  * A cada 5 indicadas concluídas (5, 10, 15...) ela ganha 1 atendimento 100% grátis.
--  * Cada prêmio vale para 1 agendamento. Se esse agendamento for cancelado, o prêmio volta.

-- ========== Colunas novas ==========
alter table public.profiles add column if not exists ref_code text;
alter table public.profiles add column if not exists referred_by uuid references public.profiles(id) on delete set null;
create unique index if not exists profiles_ref_code_unique on public.profiles(ref_code);

alter table public.bookings add column if not exists discount numeric(10,2) not null default 0;
alter table public.bookings add column if not exists reward_id uuid;

-- Prêmios ganhos pelas clientes
create table if not exists public.rewards (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  kind text not null check (kind in ('half','free')),
  milestone int not null,
  status text not null default 'available' check (status in ('available','used')),
  booking_id uuid,
  created_at timestamptz not null default now(),
  unique (user_id, kind, milestone)
);
alter table public.rewards enable row level security;
drop policy if exists "premios: ver os proprios ou admin" on public.rewards;
create policy "premios: ver os proprios ou admin" on public.rewards for select using (user_id = auth.uid() or public.is_admin());
grant select on public.rewards to authenticated;

-- ========== Funções ==========
-- Gera um código curto e único, como K7M2QX
create or replace function public.make_ref_code() returns text
language plpgsql security definer set search_path = public as $$
declare c text; chars text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; i int;
begin
  loop
    c := '';
    for i in 1..6 loop c := c || substr(chars, 1 + floor(random() * length(chars))::int, 1); end loop;
    exit when not exists (select 1 from public.profiles where ref_code = c);
  end loop;
  return c;
end $$;

-- Perfil novo já nasce com código de indicação
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, name, phone, email, ref_code)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'name', new.raw_user_meta_data->>'full_name', ''),
    coalesce(new.raw_user_meta_data->>'phone', ''),
    new.email,
    public.make_ref_code()
  );
  return new;
end $$;

-- Cliente não muda o próprio papel, selos, código nem quem indicou.
-- Pelo SQL Editor (sem login) a alteração é permitida.
create or replace function public.guard_profiles() returns trigger
language plpgsql as $$
begin
  if auth.uid() is not null and coalesce(current_setting('app.bypass_guard', true), '') <> '1' and not public.is_admin() then
    new.role := old.role;
    new.stamps := old.stamps;
    new.id := old.id;
    new.ref_code := old.ref_code;
    new.referred_by := old.referred_by;
  end if;
  return new;
end $$;

-- Dá código às contas que já existem
update public.profiles set ref_code = public.make_ref_code() where ref_code is null;

-- Cliente não muda desconto nem prêmio de um agendamento já criado
create or replace function public.guard_bookings() returns trigger
language plpgsql as $$
begin
  if not public.is_admin() then
    new.user_id := old.user_id;
    new.code := old.code;
    new.services := old.services;
    new.total := old.total;
    new.sinal := old.sinal;
    new.pay := old.pay;
    new.paid := old.paid;
    new.discount := old.discount;
    new.reward_id := old.reward_id;
    new.client_name := old.client_name;
    new.client_phone := old.client_phone;
    if old.status <> 'Confirmado' or new.status <> 'Cancelado' then
      new.status := old.status;
    end if;
  end if;
  return new;
end $$;

-- Cliente informa o código de quem indicou (só vale para quem ainda não agendou)
create or replace function public.apply_referral(code text) returns text
language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid(); ref uuid; cur uuid;
begin
  if me is null then return 'login'; end if;
  select referred_by into cur from public.profiles where id = me;
  if cur is not null then return 'ja_indicada'; end if;
  if exists (select 1 from public.bookings where user_id = me and status in ('Confirmado','Concluído')) then return 'nao_nova'; end if;
  select id into ref from public.profiles where ref_code = upper(trim(code));
  if ref is null then return 'invalido'; end if;
  if ref = me then return 'propria'; end if;
  if exists (select 1 from public.profiles where id = ref and referred_by = me) then return 'invalido'; end if;
  perform set_config('app.bypass_guard', '1', true);
  update public.profiles set referred_by = ref where id = me;
  return 'ok';
end $$;
grant execute on function public.apply_referral(text) to authenticated;

-- Resumo da indicação da cliente logada
create or replace function public.referral_stats() returns json
language plpgsql security definer set search_path = public stable as $$
declare me uuid := auth.uid();
begin
  return json_build_object(
    'code', (select ref_code from public.profiles where id = me),
    'referred_by_set', coalesce((select referred_by is not null from public.profiles where id = me), false),
    'concluded', (select count(*) from public.profiles p where p.referred_by = me
                   and exists (select 1 from public.bookings b where b.user_id = p.id and b.status = 'Concluído')),
    'waiting', (select count(*) from public.profiles p where p.referred_by = me
                   and not exists (select 1 from public.bookings b where b.user_id = p.id and b.status = 'Concluído')),
    'rewards', coalesce((select json_agg(json_build_object('id', r.id, 'kind', r.kind, 'milestone', r.milestone, 'status', r.status) order by r.created_at)
                          from public.rewards r where r.user_id = me), '[]'::json)
  );
end $$;
grant execute on function public.referral_stats() to authenticated;

-- Concluir atendimento: dá 1 selo e, se a cliente foi indicada, conta a indicação
create or replace function public.complete_booking(b uuid) returns void
language plpgsql security definer set search_path = public as $$
declare uid uuid; st text; ref uuid; n int;
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  select user_id, status into uid, st from public.bookings where id = b;
  if st = 'Confirmado' then
    update public.bookings set status = 'Concluído' where id = b;
    update public.profiles set stamps = stamps + 1 where id = uid;
    select referred_by into ref from public.profiles where id = uid;
    -- a indicação conta no primeiro atendimento concluído da pessoa indicada
    if ref is not null and (select count(*) from public.bookings where user_id = uid and status = 'Concluído') = 1 then
      select count(*) into n from public.profiles p
        where p.referred_by = ref
          and exists (select 1 from public.bookings x where x.user_id = p.id and x.status = 'Concluído');
      if n > 0 and n % 3 = 0 then
        insert into public.rewards (user_id, kind, milestone) values (ref, 'half', n) on conflict do nothing;
      end if;
      if n > 0 and n % 5 = 0 then
        insert into public.rewards (user_id, kind, milestone) values (ref, 'free', n) on conflict do nothing;
      end if;
    end if;
  end if;
end $$;
grant execute on function public.complete_booking(uuid) to authenticated;

-- Ao criar o agendamento: confere o prêmio, marca como usado e impede desconto inventado
create or replace function public.bookings_before_insert() returns trigger
language plpgsql security definer set search_path = public as $$
declare r public.rewards; pct numeric;
begin
  if new.reward_id is null then
    new.discount := 0;
    return new;
  end if;
  select * into r from public.rewards where id = new.reward_id for update;
  if not found or r.user_id <> new.user_id or r.status <> 'available' then
    raise exception 'premio indisponivel';
  end if;
  pct := case r.kind when 'half' then 0.5 else 1 end;
  if new.discount < 0 or new.discount > round((new.total + new.discount) * pct, 2) + 0.01 then
    raise exception 'desconto invalido';
  end if;
  if r.kind = 'free' and new.total <> 0 then
    raise exception 'desconto invalido';
  end if;
  update public.rewards set status = 'used', booking_id = new.id where id = r.id;
  return new;
end $$;
drop trigger if exists bookings_before_insert on public.bookings;
create trigger bookings_before_insert before insert on public.bookings
  for each row execute function public.bookings_before_insert();

-- Agendamento cancelado ou apagado devolve o prêmio
create or replace function public.bookings_return_reward() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'DELETE' then
    if old.reward_id is not null then
      update public.rewards set status = 'available', booking_id = null where id = old.reward_id and booking_id = old.id;
    end if;
    return old;
  end if;
  if new.status = 'Cancelado' and old.status <> 'Cancelado' and old.reward_id is not null then
    update public.rewards set status = 'available', booking_id = null where id = old.reward_id and booking_id = old.id;
  end if;
  return new;
end $$;
drop trigger if exists bookings_return_reward_upd on public.bookings;
create trigger bookings_return_reward_upd after update on public.bookings
  for each row execute function public.bookings_return_reward();
drop trigger if exists bookings_return_reward_del on public.bookings;
create trigger bookings_return_reward_del after delete on public.bookings
  for each row execute function public.bookings_return_reward();
