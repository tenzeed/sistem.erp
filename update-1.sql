-- Jalankan HANYA jika Anda sudah menjalankan schema.sql versi lama
create table payroll_adj(id bigint generated always as identity primary key, employee_id bigint references employees on delete cascade, bulan text not null, tunjangan numeric default 0, potongan_lain numeric default 0, unique(employee_id,bulan));
alter table payroll_adj enable row level security;
create policy "hr_semua" on payroll_adj for all to authenticated using (my_role() in ('admin','hr')) with check (my_role() in ('admin','hr'));
