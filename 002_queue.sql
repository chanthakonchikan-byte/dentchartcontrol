-- รันหลัง schema.sql : คิวส่งตรวจของแต่ละรอบ
create table queue(
  session_id uuid not null references sessions,
  patient_id uuid not null references patients,
  created_at timestamptz not null default now(),
  primary key(session_id,patient_id)
);
alter table queue enable row level security;
create policy q_read on queue for select to authenticated using (my_role() is not null);
create policy q_add on queue for insert to authenticated with check (my_role() in ('admin','dentist','dental_nurse'));
