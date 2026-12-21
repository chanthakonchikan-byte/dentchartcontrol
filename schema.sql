-- รันครั้งเดียวใน Supabase > SQL Editor
create table profiles(
  id uuid primary key references auth.users on delete cascade,
  full_name text not null, license_no text, position text, org text,
  role text not null default 'viewer' check (role in ('admin','dentist','dental_nurse','viewer')),
  dent_type int not null default 1 check (dent_type in (1,2,3))
);
create table sessions(
  id uuid primary key default gen_random_uuid(),
  name text not null, visit_date date not null, place text not null,
  org text, owner text, staff text, note text
);
create table patients(
  id uuid primary key default gen_random_uuid(),
  hn text unique, full_name text not null, birth_date date not null,
  sex text not null, phone text, school text, guardian text,
  consent boolean not null default false,
  unique(full_name, birth_date)
);
-- ผลตรวจแก้/ลบไม่ได้: การแก้ไข = เพิ่มฉบับใหม่ที่อ้างฉบับเดิม (ใช้เป็นประวัติแก้ไข)
create table exams(
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references patients,
  session_id uuid not null references sessions,
  revises_id uuid references exams,
  exam_date date not null default (now() at time zone 'Asia/Bangkok')::date,
  teeth jsonb not null, soft jsonb, summary jsonb, plans text[], note text,
  examiner_id uuid not null default auth.uid() references profiles,
  dent_type int not null,
  created_at timestamptz not null default now()
);

create function my_role() returns text language sql stable security definer set search_path=public
as $$ select role from profiles where id = auth.uid() $$;

-- DentType มาจากโปรไฟล์เสมอ ผู้ใช้เลือกเองไม่ได้
create function set_examiner() returns trigger language plpgsql security definer set search_path=public
as $$ begin
  new.examiner_id := auth.uid();
  select dent_type into new.dent_type from profiles where id = auth.uid();
  return new;
end $$;
create trigger exams_examiner before insert on exams for each row execute function set_examiner();

alter table profiles enable row level security;
alter table sessions enable row level security;
alter table patients enable row level security;
alter table exams enable row level security;

create policy p_read on profiles for select to authenticated using (id=auth.uid() or my_role() is not null);
create policy s_read on sessions for select to authenticated using (my_role() is not null);
create policy s_add on sessions for insert to authenticated with check (my_role() in ('admin','dentist','dental_nurse'));
create policy pt_read on patients for select to authenticated using (my_role() is not null);
create policy pt_add on patients for insert to authenticated with check (my_role() in ('admin','dentist','dental_nurse'));
create policy e_read on exams for select to authenticated using (my_role() is not null);
create policy e_add on exams for insert to authenticated with check (my_role() in ('admin','dentist','dental_nurse'));

-- หลังสร้างผู้ใช้ใน Authentication แล้ว เพิ่มโปรไฟล์ (เปลี่ยนอีเมล/ชื่อ)
-- insert into profiles(id,full_name,role,dent_type)
-- select id,'ชื่อ นามสกุล','admin',1 from auth.users where email='you@example.com';
