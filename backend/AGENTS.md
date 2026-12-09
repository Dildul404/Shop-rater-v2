# shop_rater_v2 — Panduan untuk AI Agent

Proyek: website rating & review toko (frontend Nuxt, backend Go, database MySQL 8.4).
Sebelum menulis kode atau query yang menyentuh database, BACA dokumen berikut:

1. `docs/DATABASE_SCHEMA.md` — struktur tabel, kolom, relasi, aturan bisnis
2. `docs/ERD.md` — diagram relasi (Mermaid)
3. `docs/MIGRATIONS.md` — cara membuat dan menjalankan migrasi
4. `docs/PROJECT_OVERVIEW.md` — peran (Owner, Admin, User) dan daftar fitur

Aturan wajib (ringkas, detail di `.agents/rules/database.md`):
- Perubahan database HANYA lewat file migrasi baru di `migrations/`. Jangan edit migrasi lama.
- Jangan DROP, TRUNCATE, atau DELETE data dummy yang sudah ada.
- Jangan menjalankan `migrate down` tanpa jumlah langkah (`down 1`).
