# Day 02 — Linux User, Group, and Access Management

## 1. Ringkasan Proyek

**Proyek:** Implementasi Role-Based Access Control (RBAC) pada Linux Server  
**Platform:** Ubuntu Server  
**Direktori utama:** `/opt/company`

Tujuan proyek ini adalah memisahkan akses pengguna berdasarkan tanggung jawab tim dengan menerapkan akun, grup, kepemilikan direktori, dan permission. Prinsip keamanan yang digunakan adalah **least privilege**: setiap akun hanya memperoleh hak akses yang diperlukan.

> **Catatan:** Dokumen ini merupakan dokumentasi skenario dan template laporan. Isi bagian *Hasil aktual* berdasarkan output terminal setelah perintah benar-benar dijalankan. Jangan menandai pengujian berhasil sebelum diverifikasi.

## 2. Skenario Kasus

Sebuah perusahaan menggunakan satu Linux server dengan tiga tim:

| Pengguna | Grup utama | Tanggung jawab | Direktori |
|---|---|---|---|
| `appadmin` | `appteam` | Mengelola berkas aplikasi | `/opt/company/app` |
| `dbauser` | `dbateam` | Mengelola berkas database | `/opt/company/database` |
| `sysadmin` | `infra` | Mengelola infrastruktur | `/opt/company/infrastructure` |

Akun `sysadmin` juga menjadi anggota grup `sudo` untuk tugas administrasi sistem.

Struktur direktori target:

```text
/opt/company/
├── app/
├── database/
└── infrastructure/
```

Matriks akses:

| Direktori | Owner | Group | Mode | Akses |
|---|---|---|---|---|
| `/opt/company/app` | `appadmin` | `appteam` | `2770` | Owner dan anggota `appteam` |
| `/opt/company/database` | `dbauser` | `dbateam` | `2770` | Owner dan anggota `dbateam` |
| `/opt/company/infrastructure` | `sysadmin` | `infra` | `2770` | Owner dan anggota `infra` |

Mode `2770` mengaktifkan setgid pada direktori. Konten baru akan mewarisi group direktori induknya. Setgid tidak otomatis menjamin group-write pada setiap berkas baru; permission saat pembuatan dan `umask` tetap berpengaruh.

## 3. Pemeriksaan Awal

Periksa apakah akun dan grup sudah tersedia:

```bash
getent passwd appadmin
getent passwd dbauser
getent passwd sysadmin

getent group appteam
getent group dbateam
getent group infra
```

Penjelasan:
- `getent` membaca informasi dari basis data sistem.
- `passwd` meminta entri akun pengguna.
- `group` meminta entri grup.
- Jika ditemukan, sistem menampilkan satu baris informasi. Jika tidak ditemukan, tidak ada baris untuk nama tersebut.

**Hasil aktual:**

```text
[TEMPEL OUTPUT PEMERIKSAAN AWAL DI SINI]
```

## 4. Membuat Grup

```bash
sudo groupadd appteam
sudo groupadd dbateam
sudo groupadd infra
```

`sudo` menjalankan perintah dengan hak administrator. `groupadd` membuat grup baru. Periksa terlebih dahulu hasil langkah sebelumnya agar tidak membuat grup yang sudah tersedia.

Verifikasi:

```bash
getent group appteam
getent group dbateam
getent group infra
```

**Hasil aktual:**

```text
[TEMPEL OUTPUT VERIFIKASI GRUP DI SINI]
```

## 5. Membuat Akun Pengguna

```bash
sudo adduser --ingroup appteam appadmin
sudo adduser --ingroup dbateam dbauser
sudo adduser --ingroup infra sysadmin
```

`adduser` membuat akun melalui utilitas administrasi Ubuntu. Opsi `--ingroup` menetapkan grup utama akun. Ubuntu akan meminta password dan informasi tambahan.

Tambahkan `sysadmin` ke grup `sudo`:

```bash
sudo usermod -aG sudo sysadmin
```

- `usermod` mengubah konfigurasi akun.
- `-a` berarti append, menambahkan keanggotaan tanpa menghapus grup tambahan yang sudah ada.
- `-G sudo` menetapkan grup tambahan `sudo`.
- `sysadmin` adalah akun yang diubah.

Jangan menghilangkan `-a` saat menggunakan `-G` untuk menambah grup, karena daftar grup tambahan dapat tergantikan.

Verifikasi:

```bash
id appadmin
id dbauser
id sysadmin
```

Pastikan `sysadmin` tercantum sebagai anggota grup `sudo`.

**Hasil aktual:**

```text
[TEMPEL OUTPUT KETIGA PERINTAH id DI SINI]
```

## 6. Membuat Struktur Direktori

```bash
sudo mkdir -p /opt/company/app
sudo mkdir -p /opt/company/database
sudo mkdir -p /opt/company/infrastructure
```

`mkdir` membuat direktori. Opsi `-p` membuat direktori induk yang belum tersedia dan tidak menghasilkan error jika direktori tujuan sudah ada.

Verifikasi:

```bash
ls -ld /opt/company /opt/company/*
```

**Hasil aktual:**

```text
[TEMPEL OUTPUT STRUKTUR DIREKTORI DI SINI]
```

## 7. Mengatur Kepemilikan Direktori

```bash
sudo chown appadmin:appteam /opt/company/app
sudo chown dbauser:dbateam /opt/company/database
sudo chown sysadmin:infra /opt/company/infrastructure
```

`chown` mengubah kepemilikan. Format `user:group` menentukan owner dan group. Perintah ini mengubah direktori yang disebutkan, bukan seluruh isinya secara rekursif.

Verifikasi:

```bash
ls -ld /opt/company/*
```

**Hasil aktual:**

```text
[TEMPEL OUTPUT VERIFIKASI OWNER DAN GROUP DI SINI]
```

## 8. Mengatur Permission dan Setgid

```bash
sudo chmod 2770 /opt/company/app
sudo chmod 2770 /opt/company/database
sudo chmod 2770 /opt/company/infrastructure
```

Arti mode `2770`:

| Digit | Arti |
|---|---|
| `2` | Mengaktifkan setgid pada direktori |
| `7` | Owner mendapat read, write, execute |
| `7` | Group mendapat read, write, execute |
| `0` | Pengguna lain tidak mendapat akses |

Pada direktori, execute (`x`) diperlukan untuk menelusuri atau memasuki direktori. Huruf `s` pada posisi group-execute menunjukkan setgid aktif.

Verifikasi:

```bash
ls -ld /opt/company/*
```

Output permission yang diharapkan:

```text
drwxrws--- ... appadmin appteam ... /opt/company/app
drwxrws--- ... dbauser  dbateam ... /opt/company/database
drwxrws--- ... sysadmin infra ... /opt/company/infrastructure
```

**Hasil aktual:**

```text
[TEMPEL OUTPUT VERIFIKASI PERMISSION DI SINI]
```

## 9. Pengujian Hak Akses

Jalankan setiap pengujian. Operasi pada direktori milik tim sendiri seharusnya berhasil, sedangkan percobaan menulis ke direktori tim lain seharusnya ditolak.

### 9.1 Akun `appadmin`

```bash
sudo -u appadmin touch /opt/company/app/test-app.txt
sudo -u appadmin touch /opt/company/database/unauthorized-app.txt
```

Ekspektasi: perintah pertama berhasil; perintah kedua ditolak dengan `Permission denied`.

### 9.2 Akun `dbauser`

```bash
sudo -u dbauser touch /opt/company/database/test-db.txt
sudo -u dbauser touch /opt/company/app/unauthorized-db.txt
```

Ekspektasi: perintah pertama berhasil; perintah kedua ditolak dengan `Permission denied`.

### 9.3 Akun `sysadmin`

```bash
sudo -u sysadmin touch /opt/company/infrastructure/test-infra.txt
sudo -u sysadmin touch /opt/company/database/unauthorized-sysadmin.txt
```

Ekspektasi: perintah pertama berhasil; perintah kedua ditolak dengan `Permission denied`.

Keanggotaan `sysadmin` dalam grup `sudo` tidak otomatis membuat setiap proses `sysadmin` berjalan sebagai root. Pada pengujian `sudo -u sysadmin`, proses tetap berjalan sebagai akun biasa `sysadmin`.

Periksa berkas hasil pengujian:

```bash
sudo ls -l /opt/company/app
sudo ls -l /opt/company/database
sudo ls -l /opt/company/infrastructure
```

Catat hasil aktual:

| Pengujian | Hasil aktual | Status |
|---|---|---|
| `appadmin` menulis ke `/opt/company/app` | [Isi hasil] | [PASS/FAIL] |
| `appadmin` menulis ke `/opt/company/database` | [Isi hasil] | [PASS/FAIL] |
| `dbauser` menulis ke `/opt/company/database` | [Isi hasil] | [PASS/FAIL] |
| `dbauser` menulis ke `/opt/company/app` | [Isi hasil] | [PASS/FAIL] |
| `sysadmin` menulis ke `/opt/company/infrastructure` | [Isi hasil] | [PASS/FAIL] |
| `sysadmin` menulis ke `/opt/company/database` | [Isi hasil] | [PASS/FAIL] |

## 10. Analisis Keamanan

1. **Segregasi tanggung jawab:** tim aplikasi, database, dan infrastruktur memiliki direktori kerja masing-masing.
2. **Least privilege:** pengguna tidak memperoleh akses tulis ke direktori tim lain.
3. **Group ownership:** pengelolaan akses tim dilakukan melalui grup, bukan dengan mengatur setiap anggota satu per satu.
4. **Setgid:** membantu mempertahankan group ownership pada konten baru di dalam direktori bersama.
5. **Hak administratif terpisah:** hanya akun yang ditugaskan, yaitu `sysadmin`, yang dimasukkan ke grup `sudo` pada skenario ini.

### Relevansi untuk Database Administrator

Dalam lingkungan database, pemisahan akun dan permission membantu melindungi berkas database, konfigurasi, log, dan backup. Untuk instalasi Oracle Database sungguhan, struktur user dan group harus mengikuti dokumentasi Oracle sesuai versi dan metode instalasi. Jangan menerapkan nama grup atau permission lab ini langsung ke server Oracle produksi tanpa validasi.

## 11. Kesimpulan

Proyek ini menerapkan kontrol akses Linux berbasis pengguna dan grup untuk tiga fungsi organisasi: aplikasi, database, dan infrastruktur. Kepemilikan direktori serta permission ditetapkan berdasarkan peran, kemudian diverifikasi melalui pengujian dengan identitas pengguna yang berbeda.

**Kesimpulan berdasarkan hasil aktual:**

[TULISKAN apakah seluruh pengujian sesuai ekspektasi. Sebutkan pengujian yang gagal dan tindakan perbaikannya.]

## 12. Checklist Penyelesaian

- [ ] Memeriksa akun dan grup sebelum membuatnya.
- [ ] Membuat grup `appteam`, `dbateam`, dan `infra`.
- [ ] Membuat akun `appadmin`, `dbauser`, dan `sysadmin`.
- [ ] Menambahkan `sysadmin` ke grup `sudo`.
- [ ] Membuat struktur direktori `/opt/company`.
- [ ] Mengatur owner dan group setiap direktori.
- [ ] Menerapkan permission `2770`.
- [ ] Memverifikasi setgid melalui `ls -ld`.
- [ ] Menguji akses yang diizinkan.
- [ ] Menguji akses yang seharusnya ditolak.
- [ ] Mengisi hasil aktual dan kesimpulan.

## 13. Referensi Perintah

| Perintah | Fungsi |
|---|---|
| `getent` | Membaca informasi akun atau grup dari basis data sistem |
| `groupadd` | Membuat grup |
| `adduser` | Membuat akun pengguna |
| `usermod` | Mengubah konfigurasi akun |
| `id` | Menampilkan UID, GID, dan keanggotaan grup |
| `mkdir -p` | Membuat direktori beserta direktori induk |
| `chown` | Mengubah owner dan group |
| `chmod` | Mengubah permission |
| `ls -ld` | Menampilkan informasi direktori itu sendiri |
| `sudo -u` | Menjalankan perintah sebagai pengguna tertentu |
| `touch` | Membuat berkas kosong jika belum ada |
