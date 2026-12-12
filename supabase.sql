-- =========================================================
-- Nano Detailing · Seguimiento de autos
-- Pegá todo esto en Supabase > SQL Editor > New query > Run
-- ANTES de correrlo: cambiá el email de Lucas (línea marcada con <<<)
-- =========================================================

-- 1. Tabla de autos en el taller
create table if not exists public.autos (
  id           uuid primary key default gen_random_uuid(),
  patente      text not null,              -- se guarda en mayúsculas, sin espacios ni guiones
  codigo       text not null,              -- código de 6 números que se le da al cliente
  cliente      text not null,
  telefono     text,
  auto         text not null,              -- marca y modelo
  servicio     text not null,
  etapa        int  not null default 0 check (etapa between 0 and 4),
  nota         text,
  activo       boolean not null default true,  -- false = ya se retiró
  creado       timestamptz not null default now(),
  actualizado  timestamptz not null default now()
);
create index if not exists autos_patente_idx on public.autos (patente) where activo;

-- 2. Quién puede administrar (Lucas y quien sumes)
create table if not exists public.admins (email text primary key);
insert into public.admins (email) values ('EMAIL_DE_LUCAS@ejemplo.com')  -- <<< cambiar
  on conflict do nothing;
alter table public.admins enable row level security;  -- nadie la lee desde la web

create or replace function public.es_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admins where email = auth.jwt() ->> 'email');
$$;

-- 3. Seguridad: la tabla autos solo la ven y editan los admins
alter table public.autos enable row level security;
drop policy if exists "admins gestionan autos" on public.autos;
create policy "admins gestionan autos" on public.autos
  for all to authenticated
  using (public.es_admin()) with check (public.es_admin());

-- 4. Actualizar la fecha automáticamente
create or replace function public.tocar_actualizado() returns trigger
language plpgsql as $$ begin new.actualizado := now(); return new; end $$;
drop trigger if exists autos_actualizado on public.autos;
create trigger autos_actualizado before update on public.autos
  for each row execute function public.tocar_actualizado();

-- 5. Consulta pública: el cliente solo ve SU auto, con patente + código correctos.
--    No puede listar otros autos ni ver teléfonos.
create or replace function public.consultar_auto(p_patente text, p_codigo text)
returns table (patente text, cliente text, auto text, servicio text, etapa int, nota text, actualizado timestamptz)
language sql stable security definer set search_path = public as $$
  select a.patente, split_part(a.cliente, ' ', 1), a.auto, a.servicio, a.etapa, a.nota, a.actualizado
  from public.autos a
  where a.activo
    and a.patente = upper(regexp_replace(p_patente, '[\s-]', '', 'g'))
    and a.codigo  = trim(p_codigo)
  order by a.creado desc
  limit 1;
$$;
revoke all on function public.consultar_auto(text, text) from public;
grant execute on function public.consultar_auto(text, text) to anon, authenticated;
revoke all on function public.es_admin() from public;
grant execute on function public.es_admin() to authenticated;
