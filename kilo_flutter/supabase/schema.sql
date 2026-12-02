-- =====================================================================
--  KILO · Esquema de la base de datos remota (Supabase / PostgreSQL)
--
--  Cómo usarlo: en el panel de Supabase abre "SQL Editor", pega todo
--  este archivo y pulsa "Run". Se puede ejecutar más de una vez.
--
--  Entidades:
--    piezas         (maestra)       catálogo de piezas con su intervalo de cambio
--    vehiculos      (maestra)       vehículos de cada usuario
--    mantenimientos (transaccional) cambio de UNA pieza en UN vehículo
--
--  Seguridad: Row Level Security (RLS). Cada usuario solo ve y modifica
--  sus vehículos y sus mantenimientos. El catálogo de piezas es de solo
--  lectura para los usuarios autenticados (lo administra el equipo).
-- =====================================================================

-- ---------------------------------------------------------------- piezas
create table if not exists public.piezas (
  id              bigint generated always as identity primary key,
  nombre          text not null unique,
  intervalo_km    integer not null check (intervalo_km > 0),
  intervalo_meses integer check (intervalo_meses is null or intervalo_meses > 0)
);

insert into public.piezas (nombre, intervalo_km, intervalo_meses) values
  ('Aceite del motor', 10000, 6),
  ('Filtro de aceite', 10000, 6),
  ('Llantas',          40000, 36),
  ('Frenos',           30000, 24),
  ('Batería',          60000, 36)
on conflict (nombre) do nothing;

-- ---------------------------------------------------------------- vehiculos
create table if not exists public.vehiculos (
  id         bigint generated always as identity primary key,
  user_id    uuid not null default auth.uid() references auth.users (id) on delete cascade,
  nombre     text not null check (length(trim(nombre)) > 0),
  placa      text not null check (length(trim(placa)) > 0),
  carroceria text not null default 'Sedán',
  km         integer not null check (km >= 0),
  created_at timestamptz not null default now(),
  unique (user_id, placa)
);

create index if not exists vehiculos_user_id_idx on public.vehiculos (user_id);

-- ---------------------------------------------------------------- mantenimientos
create table if not exists public.mantenimientos (
  id          bigint generated always as identity primary key,
  user_id     uuid not null default auth.uid() references auth.users (id) on delete cascade,
  vehiculo_id bigint not null references public.vehiculos (id) on delete cascade,
  pieza_id    bigint not null references public.piezas (id),
  fecha       date not null check (fecha <= current_date),
  km          integer not null check (km >= 0),
  nota        text not null default '',
  created_at  timestamptz not null default now()
);

create index if not exists mantenimientos_vehiculo_id_idx on public.mantenimientos (vehiculo_id);
create index if not exists mantenimientos_pieza_id_idx on public.mantenimientos (pieza_id);

-- ---------------------------------------------------------------- RLS
alter table public.piezas enable row level security;
alter table public.vehiculos enable row level security;
alter table public.mantenimientos enable row level security;

drop policy if exists "piezas: lectura autenticados" on public.piezas;
create policy "piezas: lectura autenticados" on public.piezas
  for select to authenticated using (true);

drop policy if exists "vehiculos: dueño" on public.vehiculos;
create policy "vehiculos: dueño" on public.vehiculos
  for all to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

drop policy if exists "mantenimientos: dueño" on public.mantenimientos;
create policy "mantenimientos: dueño" on public.mantenimientos
  for all to authenticated
  using (user_id = auth.uid())
  with check (
    user_id = auth.uid()
    and exists (
      select 1 from public.vehiculos v
      where v.id = vehiculo_id and v.user_id = auth.uid()
    )
  );
