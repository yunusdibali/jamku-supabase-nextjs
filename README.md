# JamKu Supabase

Upgrade JamKu menjadi aplikasi online multi-user dengan Supabase Auth + PostgreSQL + RLS.

## Fitur
- Login/daftar akun online dengan Supabase Auth
- Data tersimpan di Supabase PostgreSQL
- Row Level Security: tiap user hanya bisa mengakses data sendiri
- Target berbasis jam/menit
- Input action harian
- Rencana selesai dan rencana tercepat
- Milestone rewards
- Story IG summary
- Action Analytics: total jam per action/detail, contoh:
  - Study — Coding
  - Study — English
  - Study — Sejarah
  - Olahraga — Gym

## Cara Install

### 1. Buat Supabase Project
Buka Supabase, buat project baru, lalu buka SQL Editor.

### 2. Jalankan SQL
Copy isi file:

```bash
supabase/schema.sql
```

Paste ke SQL Editor Supabase, lalu klik Run.

### 3. Isi env
Copy file `.env.example` menjadi `.env.local`.

Isi:
```env
NEXT_PUBLIC_SUPABASE_URL=https://PROJECT_ID.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

### 4. Jalankan di laptop
```bash
npm install
npm run dev
```

Buka:
```bash
http://localhost:3000
```

## Catatan
Jika Supabase meminta konfirmasi email, cek email untuk klik link konfirmasi. Untuk development, kamu bisa mematikan email confirmation sementara di Supabase Auth Settings.
