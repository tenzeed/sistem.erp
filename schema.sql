-- Jalankan seluruh isi file ini di Supabase > SQL Editor > Run
create table profiles(id uuid primary key references auth.users on delete cascade, nama text, role text not null default 'staff');
create table employees(id bigint generated always as identity primary key, nik text, nama text not null, jabatan text, dept text, status text default 'Tetap', gaji numeric default 0, masuk date, created_at timestamptz default now());
create table attendance(id bigint generated always as identity primary key, employee_id bigint references employees on delete cascade, tgl date not null, jam_masuk text, jam_pulang text);
create table leave_requests(id bigint generated always as identity primary key, employee_id bigint references employees on delete cascade, jenis text, dari date, sampai date, alasan text, status text default 'Menunggu');
create table applicants(id bigint generated always as identity primary key, nama text not null, posisi text, kontak text, tahap text default 'Melamar');
create table overtime(id bigint generated always as identity primary key, employee_id bigint references employees on delete cascade, tgl date, jam numeric, ket text, status text default 'Menunggu');
create table loans(id bigint generated always as identity primary key, employee_id bigint references employees on delete cascade, jumlah numeric, cicilan int, mulai text, ket text, status text default 'Menunggu');
create table payroll_adj(id bigint generated always as identity primary key, employee_id bigint references employees on delete cascade, bulan text not null, tunjangan numeric default 0, potongan_lain numeric default 0, unique(employee_id,bulan));
create table accounts(id bigint generated always as identity primary key, kode text unique not null, nama text not null, tipe text not null, kas boolean default false);
create table journals(id bigint generated always as identity primary key, tgl date not null, ket text, ref text);
create table journal_lines(id bigint generated always as identity primary key, journal_id bigint references journals on delete cascade, akun text, debit numeric default 0, kredit numeric default 0);

create function public.my_role() returns text language sql stable security definer set search_path=public as $$ select role from profiles where id=auth.uid() $$;

-- Pengguna pertama yang mendaftar otomatis menjadi admin
create function public.new_user() returns trigger language plpgsql security definer set search_path=public as $$
begin insert into profiles(id,nama,role) values(new.id, split_part(new.email,'@',1), case when (select count(*) from profiles)=0 then 'admin' else 'staff' end); return new; end $$;
create trigger on_signup after insert on auth.users for each row execute function public.new_user();

alter table profiles enable row level security;
create policy "lihat_profil" on profiles for select to authenticated using (id=auth.uid() or my_role()='admin');
create policy "admin_ubah_profil" on profiles for update to authenticated using (my_role()='admin') with check (my_role()='admin');

do $$ declare t text; begin
 foreach t in array array['employees','attendance','leave_requests','applicants','overtime','loans','payroll_adj'] loop
  execute format('alter table %I enable row level security',t);
  execute format('create policy "hr_semua" on %I for all to authenticated using (my_role() in (''admin'',''hr'')) with check (my_role() in (''admin'',''hr''))',t);
 end loop;
 foreach t in array array['accounts','journals','journal_lines'] loop
  execute format('alter table %I enable row level security',t);
  execute format('create policy "keuangan_semua" on %I for all to authenticated using (my_role() in (''admin'',''finance'')) with check (my_role() in (''admin'',''finance''))',t);
 end loop;
end $$;

insert into accounts(kode,nama,tipe,kas) values
('1101','Kas Kecil','Aset',true),('1102','Bank BCA','Aset',true),('1103','Piutang Dagang','Aset',false),('1104','Piutang Karyawan','Aset',false),('1105','Persediaan Barang Dagang','Aset',false),
('2101','Hutang Dagang','Kewajiban',false),('2102','Hutang BPJS','Kewajiban',false),('2103','Hutang Lain-lain','Kewajiban',false),('3101','Modal Pemilik','Ekuitas',false),
('4101','Penjualan Barang','Pendapatan',false),('5101','Harga Pokok Penjualan','HPP',false),('6101','Beban Gaji','Beban',false),('6102','Beban Sewa','Beban',false),('6103','Beban Listrik & Air','Beban',false);
