# VESTA — Product Requirements Document
**Personal Finance Tracker Mobile App**
Version 1.0 | Status: Design Phase

---

## 1. PRODUCT OVERVIEW

### 1.1 App Identity
- **Name:** VESTA
- **Type:** Personal Finance Tracker (offline/local)
- **Platform:** Mobile (iOS & Android via Flutter)
- **Tagline:** *Catat. Kontrol. Bebas.*

### 1.2 Core Concept
VESTA adalah aplikasi pencatatan keuangan pribadi. **Bukan e-wallet. Bukan aplikasi banking.** Tidak terhubung ke rekening bank atau uang nyata. Semua data disimpan lokal di perangkat.

Tujuan utama: membantu pengguna mengetahui ke mana uang mereka pergi, mengurangi pengeluaran tidak jelas, dan membiasakan diri mencatat keuangan harian.

### 1.3 Target User
- Mahasiswa / anak muda Indonesia (18–25 tahun)
- Sering merasa uang "habis entah ke mana"
- Ingin mulai disiplin keuangan tapi butuh alat yang simple dan tidak ribet

---

## 2. DESIGN SYSTEM

### 2.1 Color Palette
| Token | Hex | Usage |
|-------|-----|-------|
| `bg-base` | `#0D0F1A` | Background utama |
| `bg-card` | `#161A2E` | Background card/input |
| `bg-card-hover` | `#1E2340` | Card hover/pressed |
| `accent-blue` | `#3B6EF6` | Primary CTA, active nav, highlight |
| `accent-green` | `#22C55E` | Pemasukan, status positif |
| `accent-red` | `#EF4444` | Pengeluaran, status negatif |
| `text-primary` | `#FFFFFF` | Judul, angka utama |
| `text-secondary` | `#8B93A7` | Subtitle, label, timestamp |
| `border` | `#2A3050` | Border card tipis |

### 2.2 Typography
- Font: **Inter** (clean sans-serif)
- Balance/jumlah besar: 32–40px, Bold
- Heading screen: 24px, SemiBold
- Label: 14px, Regular
- Sub-label/timestamp: 12px, Regular, text-secondary

### 2.3 Component Specs
- **Border radius card:** 16–20px
- **Card style:** bg-card + border tipis + subtle inner shadow (glass effect)
- **Button primary:** full width, bg accent-blue, border-radius 12px, height 52px
- **Button outlined:** border accent-blue, transparent bg
- **Input field:** bg-card, border-radius 12px, border 1px solid border-color
- **Bottom navigation:** 4 icons — Home, History, Statistics, Profile
- **Icon style:** outlined, minimal (Lucide or similar)
- **No light backgrounds anywhere**

---

## 3. USER FLOW

### 3.1 Authentication Flow
```
[Splash Screen]
       |
       v
[Onboarding / Welcome] — first launch only
       |
       v
[Login Screen]
   |         |
[Masuk]   [Daftar]
   |         |
   |    [Register Screen]
   |         |
   |    [OTP Verify Email]
   |         |
   +---->[Dashboard (Home)]
   
[Login] --[Lupa Password?]--> [Forgot Password] --> [OTP Verify] --> [Create New Password] --> [Login]
```

### 3.2 Main App Flow
```
[Dashboard (Home)]
   |          |           |
[Tambah    [Keluarkan  [Request]
  Uang]      Uang]        |
   |          |      [Request Form]
[Add Income  [Add    [Request List]
  Form]    Expense
            Form]
   |          |
   +----+-----+
        |
   [Data tersimpan lokal]
        |
   [Saldo utama otomatis terupdate]
        |
   [Statistik & History otomatis terupdate]
```

### 3.3 Bottom Navigation Flow
```
[Home] <--> [History] <--> [Statistics] <--> [Profile]
```

---

## 4. SCREEN SPECIFICATIONS

### SCREEN 1: LOGIN
**Route:** `/login`

**Layout (top to bottom):**
- Back arrow (top left)
- Title: "Selamat Datang Kembali" (bold, large)
- Subtitle: "Masuk ke akun VESTA kamu"
- Input: Email (icon envelope, placeholder "Email")
- Input: Password (icon lock, placeholder "Password", toggle show/hide)
- Link right-aligned: "Lupa Password?"
- CTA Button: "Masuk" (primary blue, full width)
- Divider: "— atau —"
- Button: "Lanjutkan dengan Google" (outlined, Google icon)
- Button: "Lanjutkan dengan Apple" (outlined, Apple icon)
- Bottom link: "Belum punya akun? **Daftar**"

**Visual Reference:** Match Register_Login.jpg exactly.

---

### SCREEN 2: REGISTER
**Route:** `/register`

**Layout:**
- Back arrow
- Title: "Buat Akun Baru"
- Subtitle: "Mulai catat keuanganmu bersama VESTA"
- Input: Nama Lengkap
- Input: Email
- Input: Password (toggle show/hide)
- Input: Konfirmasi Password
- CTA Button: "Daftar"
- Divider: "— atau —"
- Button: "Lanjutkan dengan Google"
- Button: "Lanjutkan dengan Apple"
- Bottom link: "Sudah punya akun? **Masuk**"

---

### SCREEN 3: FORGOT PASSWORD
**Route:** `/forgot-password`

**Layout:**
- Back arrow
- Title: "Lupa Password?"
- Subtitle: "Masukkan emailmu, kami akan kirim kode verifikasi"
- Input: Email
- CTA Button: "Kirim Kode"

---

### SCREEN 4: OTP VERIFICATION
**Route:** `/verify-otp`

**Layout:**
- Back arrow
- Title: "Verifikasi Email"
- Subtitle: "Kode 4 digit telah dikirim ke [email]"
- 4 kotak OTP terpisah (centered, large)
- CTA Button: "Verifikasi"
- Link: "Kirim ulang kode" (disabled countdown 60s)

---

### SCREEN 5: DASHBOARD (Home)
**Route:** `/home`

**Layout (top to bottom):**
- **Top bar:**
  - Kiri: Avatar bulat + teks "Halo, [Nama]" + subtitle "Selamat datang kembali"
  - Kanan: Bell icon (notifikasi)
- **Balance Card:**
  - Label: "Total Saldo"
  - Angka besar: "Rp 500.000" (bold, putih)
  - Sub: perubahan mingguan, contoh "▲ Rp 50.000 minggu ini" (hijau)
- **Quick Action Row (3 tombol, horizontal):**
  1. **Tambah Uang** — ikon plus, warna hijau
  2. **Keluarkan Uang** — ikon minus, warna merah
  3. **Request** — ikon list/target, warna biru
- **Section "Transaksi Terakhir"** + link "Lihat Semua"
- **Transaction cards (3 item):**
  - Ikon kategori + nama + kategori tag + jumlah (merah/hijau) + waktu
- **Bottom navigation:** Home aktif (biru)

**Visual Reference:** Match Design_utama.jpg untuk warna, card style, layout density.

**PENTING:** Tidak ada fitur Scan QR, Transfer, e-wallet, atau apapun yang berhubungan banking nyata.

---

### SCREEN 6: ADD TRANSACTION — TAMBAH UANG / KELUARKAN UANG
**Route:** `/add-transaction`

**Triggered by:** Tombol "Tambah Uang" atau "Keluarkan Uang" di Dashboard

**Layout:**
- Back arrow + Title: "Tambah Uang" atau "Keluarkan Uang"
- Jumlah besar di tengah: "Rp 0" (tap untuk input numpad)
- Warna jumlah: hijau jika Tambah Uang, merah jika Keluarkan Uang
- **Form card:**
  - Input: Nama transaksi (contoh: "Makan siang", "Bayar print")
  - Dropdown: Kategori
    - 🍔 Makanan & Minuman
    - 🚗 Transportasi
    - 📚 Pendidikan
    - 🎮 Hiburan
    - 🏥 Kesehatan
    - 🏠 Kebutuhan Rumah
    - 💼 Lainnya
  - Input: Catatan (opsional)
  - Field: Tanggal (auto hari ini, bisa diubah)
- **CTA Button:** "Simpan" (primary blue, full width)

**Logic:** Setelah simpan → saldo utama di dashboard otomatis bertambah atau berkurang.

---

### SCREEN 7: REQUEST
**Route:** `/request`

**Triggered by:** Tombol "Request" di Dashboard

**Konsep:** Mencatat kebutuhan/tagihan yang harus dibayar. Contoh: Wisuda Rp 2.000.000, Bayar kos Rp 800.000.

**Layout:**
- Header: back arrow + "Request Pembayaran"
- **Form Card (tambah request baru):**
  - Input: Nama Kebutuhan (contoh: "Wisuda", "Bayar kos")
  - Input: Total Biaya (format Rp)
  - Button: "Tambah Request" (blue, full width)
- **Section: "Daftar Request Aktif"**
- **Request cards (per item):**
  - Ikon kategori
  - Nama kebutuhan
  - Total biaya (contoh: "Rp 2.000.000")
  - Progress bar (biru, misal 0% jika belum dibayar)
  - Status tag: "Belum Lunas" (merah) | "Lunas" (hijau)
  - Tombol kecil: "Tandai Lunas"

---

### SCREEN 8: HISTORY
**Route:** `/history`

**Layout:**
- Header: "Riwayat Transaksi" + ikon filter (kanan)
- **Filter Tipe (pill tabs):** Semua | Pengeluaran | Pemasukan — aktif = biru filled
- **Filter Periode (pill tabs):** Harian | Mingguan | Bulanan
- **Summary card:**
  - Total Pemasukan: Rp X (hijau)
  - Total Pengeluaran: Rp X (merah)
- **Transaction list (grouped by date):**
  - Date label header: "Hari ini — 14 Mei 2026"
  - Per item: ikon + nama + kategori tag + jumlah (merah/hijau) + waktu
- **Empty state:** ilustrasi + "Belum ada transaksi"
- Bottom nav: History aktif

---

### SCREEN 9: STATISTICS
**Route:** `/statistics`

**Layout:**
- Header: "Statistik"
- **Period tabs (pill):** Harian | Mingguan | Bulanan — aktif = biru
- Total pengeluaran periode terpilih (angka besar, bold)
- **LINE CHART:**
  - ⚠️ WAJIB line chart — bukan bar chart, bukan pie chart
  - X-axis: tanggal/hari
  - Y-axis: nominal Rp
  - Warna garis: electric blue (#3B6EF6)
  - Gradient fill di bawah garis (biru ke transparan)
  - Titik data (dot) di setiap point, tappable untuk tooltip nominal
- **Section: "Pengeluaran per Kategori"**
  - Per kategori: ikon + nama + total + persentase perubahan (hijau ▲ atau merah ▼)
- Bottom nav: Statistics aktif

---

### SCREEN 10: PROFILE
**Route:** `/profile`

**Layout:**
- **Top section:**
  - Avatar bulat besar (tappable untuk ganti foto)
  - Nama: "Rakib"
  - Sub: "Mahasiswa" atau email
  - Button: "Edit Profil" (outlined blue)
- **Settings menu (grouped cards):**

  **Grup "Akun":**
  - 👤 Ubah Nama → chevron
  - 🔒 Ubah Password → chevron
  - 📷 Foto Profil → chevron

  **Grup "Preferensi":**
  - 🔔 Notifikasi → toggle on/off
  - 🌐 Bahasa → "Indonesia" + chevron

  **Grup "Lainnya":**
  - ℹ️ Tentang Aplikasi → chevron
  - 🚪 Keluar → teks merah, tanpa chevron

- Bottom nav: Profile aktif

---

## 5. SEQUENCE DIAGRAMS

### 5.1 Tambah / Keluarkan Uang
```
User          UI             LocalDB
 |             |                |
 |--tap btn--> |                |
 |             |--show form---> |
 |--isi form-> |                |
 |--tap Simpan>|                |
 |             |--save record-->|
 |             |<--success------|
 |             |--update saldo->|
 |             |--update chart->|
 |<--back to dashboard----------|
```

### 5.2 Request Flow
```
User          UI             LocalDB
 |             |                |
 |--tap Request>               |
 |             |--show form---> |
 |--isi nama + biaya----------->|
 |--tap Tambah Request--------->|
 |             |--save request->|
 |             |<--success------|
 |             |--show in list->|
 |<--muncul di daftar-----------|

Saat tandai lunas:
 |--tap "Tandai Lunas"--------->|
 |             |--update status>|
 |             |--update tag--->|
 |<--status berubah "Lunas"-----|
```

### 5.3 Login Flow
```
User        UI          Auth        LocalDB
 |           |            |             |
 |--input--> |            |             |
 |--tap Masuk>            |             |
 |           |--validate->|             |
 |           |            |--check DB-->|
 |           |            |<--found-----|
 |           |<--token----|             |
 |           |--save session----------->|
 |<--navigate to Dashboard--------------|
```

---

## 6. DATA MODEL

### Transaction
```
{
  id: string (UUID),
  type: "income" | "expense",
  amount: number,
  name: string,
  category: string,
  note: string (optional),
  date: DateTime,
  createdAt: DateTime
}
```

### Request
```
{
  id: string (UUID),
  name: string,
  totalAmount: number,
  paidAmount: number,
  status: "unpaid" | "paid",
  createdAt: DateTime
}
```

### User
```
{
  id: string (UUID),
  name: string,
  email: string,
  profilePhoto: string (local path, optional),
  createdAt: DateTime
}
```

---

## 7. SCREENS INVENTORY (Summary)

| No | Screen | Route | Triggered By |
|----|--------|-------|--------------|
| 1 | Login | `/login` | App launch (belum login) |
| 2 | Register | `/register` | Tap "Daftar" di Login |
| 3 | Forgot Password | `/forgot-password` | Tap "Lupa Password?" |
| 4 | OTP Verification | `/verify-otp` | Setelah Register / Forgot |
| 5 | Dashboard (Home) | `/home` | Setelah login |
| 6 | Add Transaction | `/add-transaction` | Tap "Tambah Uang" atau "Keluarkan Uang" |
| 7 | Request | `/request` | Tap "Request" di Dashboard |
| 8 | History | `/history` | Bottom nav — History |
| 9 | Statistics | `/statistics` | Bottom nav — Statistics |
| 10 | Profile | `/profile` | Bottom nav — Profile |

---

## 8. STITCH AI DESIGN BRIEF

> Paste bagian ini sebagai prompt di Stitch AI bersama kedua gambar referensi.

```
I'm designing a mobile app called VESTA — a personal finance tracker (NOT a real e-wallet, no bank connection, local data only).

REFERENCE IMAGES:
- Image 1 (Register & Login): Match this EXACTLY for all authentication screens.
- Image 2 (Design Utama): Match this EXACTLY for color palette, card style, dashboard layout, bottom navigation, and overall visual identity.

DESIGN SYSTEM:
- Background: #0D0F1A (deep dark navy)
- Cards: #161A2E, border-radius 16–20px, subtle glass/glow effect
- Accent: #3B6EF6 (electric blue) — CTA, active nav, highlights only
- Income: #22C55E (green) | Expense: #EF4444 (red)
- Font: Inter, clean sans-serif
- Bottom nav: 4 icons — Home, History, Statistics, Profile
- No light backgrounds. Dark theme only throughout.

SCREENS TO GENERATE:
1. Login — "Selamat Datang Kembali", email+password, "Masuk" CTA, Google/Apple login, link ke Register
2. Register — "Buat Akun Baru", nama+email+password+konfirmasi, "Daftar" CTA, Google/Apple login
3. Forgot Password — email input, "Kirim Kode" CTA
4. OTP Verification — 4-digit boxes, "Verifikasi" CTA, "Kirim ulang kode" link
5. Dashboard — avatar+greeting, "Total Saldo" large number, 3 quick actions (Tambah Uang / Keluarkan Uang / Request), recent transactions list, bottom nav
6. Add Transaction — large Rp amount input, form (nama, kategori dropdown, catatan, tanggal), "Simpan" CTA
7. Request — form (nama kebutuhan + total biaya), list of active requests with progress bar + status tag
8. History — filter tabs (Semua/Pengeluaran/Pemasukan + Harian/Mingguan/Bulanan), summary card, grouped transaction list
9. Statistics — period tabs, LINE CHART (blue gradient, dots, tooltip), category breakdown below
10. Profile — avatar, name, settings menu grouped (Akun / Preferensi / Lainnya), "Keluar" in red

CRITICAL RULES:
- Quick actions on Dashboard = ONLY: Tambah Uang, Keluarkan Uang, Request (no Scan QR, no Transfer)
- Statistics = LINE CHART only (NOT bar chart, NOT pie chart)
- All screens consistent dark design system
- No real banking features anywhere
```

---

*VESTA PRD v1.0 — Generated for Stitch AI + Antigravity development workflow*
