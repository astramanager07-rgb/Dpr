create extension if not exists pgcrypto;

create table if not exists users_profile (
  id uuid primary key references auth.users on delete cascade,
  staff_name text not null default '',
  designation text default '',
  department text default '',
  role text check (role in ('staff','admin')) default 'staff',
  is_active boolean default true,
  inserted_at timestamp with time zone default now()
);

create table if not exists work_entry (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references users_profile(id) on delete set null,
  work_date date not null,
  work_name text not null,
  start_time time not null,
  end_time time not null,
  status text check (status in ('Complete','Pending','In-Progress','On-Hold')) not null,
  remarks text,
  related_department text,
  work_for_party text,
  assigned_by text,
  duration_minutes int generated always as (
    greatest( (extract(hour from end_time - start_time)::int * 60) + extract(minute from end_time - start_time)::int , 0)
  ) stored,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

create index if not exists idx_work_entry_date on work_entry(work_date);
create index if not exists idx_work_entry_user_date on work_entry(user_id, work_date);

alter table users_profile enable row level security;
alter table work_entry enable row level security;

create policy "self profile read" on users_profile
for select using (auth.uid() = id or exists (select 1 from users_profile up where up.id = auth.uid() and up.role='admin'));

create policy "self profile upsert" on users_profile
for insert with check (auth.uid() = id);

create policy "self profile update" on users_profile
for update using (auth.uid() = id);

create policy "staff insert own entries" on work_entry
for insert with check (user_id = auth.uid());

create policy "read own or admin" on work_entry
for select using (user_id = auth.uid() or exists (select 1 from users_profile up where up.id = auth.uid() and up.role='admin'));

create policy "admin modify all" on work_entry
for update using (exists (select 1 from users_profile up where up.id = auth.uid() and up.role='admin'));

create policy "admin delete" on work_entry
for delete using (exists (select 1 from users_profile up where up.id = auth.uid() and up.role='admin'));

create or replace function get_daily_entries(p_date date)
returns table (
  id uuid,
  staff_name text,
  designation text,
  department text,
  work_date date,
  work_name text,
  start_time time,
  end_time time,
  status text,
  work_for_party text,
  related_department text,
  assigned_by text,
  remarks text,
  duration_minutes int
)
language sql security definer
as $$
  select we.id,
         up.staff_name,
         up.designation,
         up.department,
         we.work_date,
         we.work_name,
         we.start_time,
         we.end_time,
         we.status,
         we.work_for_party,
         we.related_department,
         we.assigned_by,
         we.remarks,
         we.duration_minutes
  from work_entry we
  left join users_profile up on up.id = we.user_id
  where we.work_date = p_date
  order by up.staff_name asc nulls last, we.start_time asc;
$$;

grant execute on function get_daily_entries(date) to anon, authenticated;
