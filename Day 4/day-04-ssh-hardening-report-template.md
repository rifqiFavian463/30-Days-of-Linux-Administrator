# Day 04 — Linux SSH Server Hardening

## 1. Informasi Praktik

| Item | Detail |
|---|---|
| Task | Linux SSH Server Hardening and Secure Remote Access Management |
| Hostname | `UBUNTUTest` |
| Operating System | Ubuntu 26.04.1 LTS |
| SSH Service | OpenSSH Server |
| SSH Port | `22` (guest VM) |
| Client | Windows PowerShell |
| Connection | `127.0.0.1:2222` melalui VirtualBox NAT port forwarding |
| Linux User | `vboxuser` |
| SSH Key Algorithm | Ed25519 |

## 2. Tujuan

1. Mengidentifikasi kondisi awal SSH Server dan konfigurasi autentikasinya.
2. Mengimplementasikan autentikasi SSH menggunakan key pair Ed25519.
3. Mengamankan permission direktori `.ssh` dan file `authorized_keys`.
4. Menerapkan hardening pada SSH Server.
5. Membatasi akses SSH hanya untuk akun yang diizinkan.
6. Memverifikasi konfigurasi dan menguji metode autentikasi.
7. Memeriksa authentication logs untuk mengidentifikasi aktivitas login.

## 3. SSH Server Security Assessment

### 3.1 Pemeriksaan service

**Perintah:**

```bash
sudo systemctl status ssh
```

**Hasil pengamatan:** SSH Server berstatus `active (running)` dan service dalam kondisi berjalan.

**Status:** [x] Berhasil

### 3.2 Pemeriksaan versi OpenSSH

**Perintah:**

```bash
ssh -V
```

**Hasil pengamatan:**

```text
OpenSSH_10.2p1 Ubuntu-3ubuntu0.8, OpenSSL 3.5.2
```

**Status:** [x] Berhasil

### 3.3 Pemeriksaan konfigurasi awal

**Perintah:**

```bash
sudo grep -nE '^(Include|Port|PermitRootLogin|PasswordAuthentication|PubkeyAuthentication|KbdInteractiveAuthentication|AllowUsers)' /etc/ssh/sshd_config
```

**Catatan:** Pemeriksaan file utama belum tentu menampilkan seluruh konfigurasi yang berlaku karena konfigurasi tambahan dapat berada di `/etc/ssh/sshd_config.d/`.

**Status:** [x] Diperiksa

### 3.4 Pemeriksaan konfigurasi efektif sebelum hardening

**Perintah:**

```bash
sudo sshd -T | grep -E '^(port|permitrootlogin|passwordauthentication|pubkeyauthentication|kbdinteractiveauthentication|allowusers|maxauthtries|logingracetime)'
```

**Hasil awal yang tercatat:**

```text
port 22
logingracetime 120
maxauthtries 6
permitrootlogin prohibit-password
pubkeyauthentication yes
passwordauthentication yes
kbdinteractiveauthentication no
```

**Analisis:** Sebelum hardening, autentikasi password masih aktif. Login root melalui password ditolak oleh nilai `prohibit-password`, tetapi kebijakan yang diterapkan pada tahap hardening adalah melarang login root melalui SSH sepenuhnya.

### 3.5 Pemeriksaan listening port

**Perintah:**

```bash
sudo ss -tlnp | grep ':22'
```

**Hasil pengamatan:** SSH daemon mendengarkan pada TCP port `22` pada alamat IPv4 dan IPv6.

**Status:** [x] Berhasil

## 4. Implementasi SSH Key Authentication

### 4.1 Membuat SSH key pair pada Windows

Pembuatan key dilakukan dari **Windows PowerShell**, bukan dari terminal Ubuntu.

**Perintah:**

```powershell
ssh-keygen -t ed25519 -a 100 -C "ubuntu-day04-lab"
```

Keterangan:
- `-t ed25519`: menggunakan algoritma Ed25519.
- `-a 100`: jumlah KDF rounds untuk perlindungan private key dengan passphrase.
- `-C`: menambahkan komentar pada public key.

File yang dihasilkan:

```text
%USERPROFILE%\.ssh\
├── id_ed25519       # Private key
└── id_ed25519.pub   # Public key
```

> **Keamanan:** Private key `id_ed25519` tetap disimpan di komputer client. Jangan menyalin atau membagikannya ke server maupun orang lain.

**Status:** [x] Key pair dibuat

### 4.2 Menampilkan public key

Jalankan pada Windows PowerShell:

```powershell
Get-Content "$env:USERPROFILE\.ssh\id_ed25519.pub"
```

Salin seluruh baris public key yang ditampilkan.

### 4.3 Menyiapkan direktori SSH di Ubuntu

Jalankan pada Ubuntu sebagai user `vboxuser`:

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
```

Permission `700` berarti hanya pemilik direktori yang memiliki hak baca, tulis, dan eksekusi.

### 4.4 Menambahkan public key ke authorized_keys

Buka file:

```bash
nano ~/.ssh/authorized_keys
```

Tempelkan public key yang disalin dari Windows PowerShell, lalu simpan.

Atur permission:

```bash
chmod 600 ~/.ssh/authorized_keys
```

Permission `600` berarti hanya pemilik file yang dapat membaca dan mengubahnya.

### 4.5 Verifikasi permission

**Perintah:**

```bash
ls -ld ~/.ssh
ls -l ~/.ssh/authorized_keys
```

**Target hasil:**

```text
drwx------  .ssh
-rw-------  authorized_keys
```

**Status:** [x] Permission diverifikasi

### 4.6 Pengujian SSH key authentication

Jalankan dari Windows PowerShell:

```powershell
ssh -i "$env:USERPROFILE\.ssh\id_ed25519" -p 2222 vboxuser@127.0.0.1
```

**Hasil pengamatan:** Login SSH berhasil menggunakan key Ed25519.

**Status:** [x] Berhasil

> Password authentication hanya boleh dinonaktifkan setelah login menggunakan SSH key berhasil diuji.

## 5. SSH Server Configuration Hardening

### 5.1 Backup konfigurasi

**Perintah:**

```bash
sudo cp -a /etc/ssh/sshd_config /etc/ssh/sshd_config.backup-day04
```

Periksa file backup:

```bash
ls -l /etc/ssh/sshd_config.backup-day04
```

**Status:** [x] Backup dibuat

### 5.2 Membuat konfigurasi hardening

Buat file konfigurasi tambahan:

```bash
sudo nano /etc/ssh/sshd_config.d/00-local-hardening.conf
```

Isi konfigurasi:

```text
# Day 04 - SSH Server Hardening

Port 22
PubkeyAuthentication yes
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
PermitEmptyPasswords no
AllowUsers vboxuser
MaxAuthTries 3
LoginGraceTime 30
X11Forwarding no
```

### 5.3 Ringkasan parameter hardening

| Parameter | Nilai | Fungsi |
|---|---|---|
| `Port` | `22` | Menetapkan port SSH |
| `PubkeyAuthentication` | `yes` | Mengizinkan autentikasi menggunakan SSH key |
| `PasswordAuthentication` | `no` | Menonaktifkan autentikasi password |
| `KbdInteractiveAuthentication` | `no` | Menonaktifkan keyboard-interactive authentication |
| `PermitRootLogin` | `no` | Melarang login root melalui SSH |
| `PermitEmptyPasswords` | `no` | Melarang password kosong |
| `AllowUsers` | `vboxuser` | Membatasi akun yang boleh mengakses SSH |
| `MaxAuthTries` | `3` | Membatasi percobaan autentikasi per koneksi |
| `LoginGraceTime` | `30` | Memberi batas waktu autentikasi 30 detik |
| `X11Forwarding` | `no` | Menonaktifkan X11 forwarding |

**Catatan konfigurasi:** Prefix `00-` membuat file drop-in dibaca lebih awal dibanding file drop-in dengan awalan angka lebih besar. Namun, jangan mengasumsikan file ini otomatis menjadi konfigurasi efektif. Selalu periksa hasil `sshd -T`.

### 5.4 Validasi sintaks konfigurasi

**Perintah:**

```bash
sudo sshd -t
```

**Hasil pengamatan:** Tidak ada output error, sehingga konfigurasi lolos pemeriksaan sintaks.

**Status:** [x] Valid

### 5.5 Verifikasi konfigurasi efektif

**Perintah:**

```bash
sudo sshd -T | grep -E '^(port|permitrootlogin|passwordauthentication|pubkeyauthentication|kbdinteractiveauthentication|allowusers|maxauthtries|logingracetime|x11forwarding)'
```

**Hasil efektif yang tercatat:**

```text
port 22
logingracetime 30
maxauthtries 3
permitrootlogin no
pubkeyauthentication yes
passwordauthentication no
kbdinteractiveauthentication no
x11forwarding no
allowusers vboxuser
```

**Analisis:** Nilai konfigurasi efektif sesuai dengan kebijakan hardening yang ditetapkan.

**Status:** [x] Sesuai target

### 5.6 Reload SSH service

**Perintah:**

```bash
sudo systemctl reload ssh
sudo systemctl status ssh
```

**Hasil pengamatan:** SSH service tetap berstatus `active (running)` setelah reload.

**Catatan operasional:** Pertahankan sesi SSH yang sedang aktif. Jangan menutupnya sebelum koneksi baru berhasil diuji.

**Status:** [x] Berhasil

## 6. Pengujian Keamanan Akses SSH

Pengujian dilakukan dari Windows PowerShell melalui host `127.0.0.1` port `2222`.

### 6.1 Pengujian SSH key

**Perintah:**

```powershell
ssh -i "$env:USERPROFILE\.ssh\id_ed25519" -p 2222 vboxuser@127.0.0.1
```

**Hasil:** Login berhasil menggunakan SSH key.

**Status:** [x] Berhasil

### 6.2 Pengujian password authentication

**Perintah:**

```powershell
ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password -p 2222 vboxuser@127.0.0.1
```

**Hasil:** Server menolak autentikasi password dan menampilkan `Permission denied (publickey)`.

**Status:** [x] Ditolak sesuai kebijakan

### 6.3 Pengujian root login

**Perintah:**

```powershell
ssh -p 2222 root@127.0.0.1
```

**Hasil:** Login root ditolak dengan `Permission denied (publickey)`.

**Status:** [x] Ditolak sesuai kebijakan

### 6.4 Pengujian pembatasan user

Kebijakan yang diterapkan:

```text
AllowUsers vboxuser
```

Artinya hanya akun `vboxuser` yang diizinkan mengakses SSH. Pengujian dengan akun Linux lain hanya dilakukan apabila akun tersebut memang tersedia pada VM.

**Status:** [x] Kebijakan terpasang  
**Bukti uji akun lain:** [Belum dicatat / tidak dilakukan]

## 7. SSH Authentication Log Analysis

### 7.1 Memeriksa log SSH

**Perintah:**

```bash
sudo journalctl -u ssh --since "1 hour ago"
```

Perintah tersebut menampilkan log service SSH dalam rentang satu jam terakhir.

**Hasil pengamatan:** Log menampilkan aktivitas pembukaan sesi, autentikasi public key yang berhasil, serta koneksi atau percobaan akses yang ditolak.

### 7.2 Memantau log secara real-time

**Perintah:**

```bash
sudo journalctl -u ssh -f
```

Opsi `-f` mengikuti log baru secara real-time. Tekan `Ctrl + C` untuk menghentikan pemantauan.

### 7.3 Memfilter aktivitas autentikasi

**Perintah:**

```bash
sudo journalctl -u ssh | grep -Ei 'accepted|failed|invalid user|authentication failure'
```

| Indikator log | Makna |
|---|---|
| `Accepted publickey` | Login menggunakan SSH key berhasil |
| `Failed password` | Percobaan autentikasi password gagal |
| `Invalid user` | Percobaan menggunakan username yang tidak dikenal |
| `Authentication failure` | Proses autentikasi gagal |

**Analisis log:** Catatan log yang diperiksa menunjukkan aktivitas `Accepted publickey` untuk user `vboxuser`. Terdapat pula aktivitas koneksi yang ditolak, termasuk percobaan menggunakan akun yang tidak diizinkan oleh `AllowUsers`.

## 8. Final Security Validation

| No. | Pemeriksaan | Perintah / Metode | Target | Status |
|---:|---|---|---|---|
| 1 | SSH service aktif | `systemctl status ssh` | `active (running)` | [x] |
| 2 | Konfigurasi valid | `sudo sshd -t` | Tidak ada error | [x] |
| 3 | SSH key aktif | `sudo sshd -T` | `pubkeyauthentication yes` | [x] |
| 4 | Password login | `sudo sshd -T` | `passwordauthentication no` | [x] |
| 5 | Root login | `sudo sshd -T` | `permitrootlogin no` | [x] |
| 6 | User restriction | `sudo sshd -T` | `allowusers vboxuser` | [x] |
| 7 | SSH key login | Pengujian PowerShell | Berhasil | [x] |
| 8 | Password login | Pengujian PowerShell | Ditolak | [x] |
| 9 | Authentication logs | `journalctl -u ssh` | Log tersedia | [x] |

## 9. Kesimpulan

Penerapan SSH Server Hardening pada Ubuntu Server berhasil dilakukan berdasarkan pemeriksaan dan pengujian yang dicatat dalam praktik ini.

Perubahan utama yang diterapkan meliputi:
- Menggunakan SSH key Ed25519 untuk autentikasi.
- Menonaktifkan password authentication dan keyboard-interactive authentication.
- Menonaktifkan login root melalui SSH.
- Membatasi akses SSH menggunakan `AllowUsers`.
- Membatasi percobaan autentikasi menjadi tiga kali dan waktu autentikasi menjadi 30 detik.
- Memvalidasi konfigurasi sebelum reload service.
- Memeriksa authentication logs untuk meninjau aktivitas akses.

Dengan konfigurasi tersebut, akses SSH untuk akun `vboxuser` menggunakan SSH key dan percobaan login dengan password maupun akun root ditolak sesuai hasil pengujian.

## 10. Evidence / Lampiran

Simpan atau tempelkan screenshot berikut sebagai bukti praktik:

- [ ] Status SSH service sebelum hardening.
- [ ] Versi OpenSSH.
- [ ] Konfigurasi efektif sebelum hardening.
- [ ] SSH key pair dibuat dari Windows PowerShell (jangan tampilkan private key).
- [ ] Public key terpasang pada `authorized_keys` (sensor bagian key bila dibagikan secara publik).
- [ ] Permission `.ssh` dan `authorized_keys`.
- [ ] Login SSH menggunakan key berhasil.
- [ ] Konfigurasi hardening dan hasil `sshd -T`.
- [ ] Hasil pengujian password dan root login ditolak.
- [ ] Authentication logs.

---

**Project:** Linux Administration Portfolio — Day 04  
**Topic:** SSH Server Hardening and Secure Remote Access Management  
**Environment:** Ubuntu Server on Oracle VirtualBox
