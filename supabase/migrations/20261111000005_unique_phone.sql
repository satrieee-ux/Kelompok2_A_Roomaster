-- Pastikan nomor telepon unik antar pengguna (dipakai saat edit profil / pendaftaran).
-- Abaikan nilai kosong/null.

create unique index if not exists profiles_no_telepon_unik
  on public.profiles (no_telepon)
  where no_telepon is not null and btrim(no_telepon) <> '';

-- RPC untuk cek duplikasi nomor telepon dari sisi klien (aman terhadap RLS).
create or replace function cek_nomor_telepon(p_phone text)
returns boolean
language sql
security definer
set search_path = public
as $$
  select exists(
    select 1
    from profiles
    where no_telepon = btrim(p_phone)
      and id <> auth.uid()
  );
$$;

grant execute on function cek_nomor_telepon(text) to authenticated;
