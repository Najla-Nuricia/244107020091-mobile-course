# Minggu 15 — Secure Mobile Development

**Nama:** Najla Nuricia Laudy · **Kelas:** TI-3F · **NIM:** 244107020091

## Tujuan dan ruang lingkup

Review keamanan dan hardening Android pada [`week5_offline_notes`](week5_offline_notes/), salinan project minggu 14. Aplikasi menyimpan catatan lokal, mengambil posting publik, dan menyediakan chat Gemini dengan kunci yang dimasukkan pengguna. Tidak ada login JWT atau backend aplikasi untuk menguji refresh token maupun otorisasi server.

## Ringkasan

- Menonaktifkan Android backup dan cleartext traffic secara eksplisit.
- Menghilangkan fallback penandatanganan release dengan debug key: tanpa konfigurasi key, artefak release tidak ditandatangani.
- Respons error API tidak lagi diteruskan ke pengguna, status HTTP tetap tersedia untuk diagnosis.
- Kunci Gemini disimpan menggunakan `flutter_secure_storage`.
- `flutter analyze --fatal-infos` lulus, `flutter test` lulus 28 test termasuk uji negatif redaksi error.
- Build APK release dengan obfuscation berhasil, `apksigner verify` menolak APK tanpa signature. Build memperingatkan adanya informasi DWARF yang tidak terobfuscate.
- Aplikasi uji debug ber-ID terpisah dipasang di Infinix X6882 Android 14. Nilai dummy tersimpan, tidak ditemukan sebagai plaintext pada dua file preferensi yang diperiksa, lalu data uji dihapus. Screenshot ada di [`screenshots/`](screenshots/).

Detail: [threat model](docs/threat-model.md), [security review](docs/security-review.md), [risk register](docs/risk-register.md).

## Menjalankan

```bash
cd 15-week-15-secure-mobile-development/week5_offline_notes
flutter pub get
flutter analyze --fatal-infos
flutter test
flutter build apk --release --obfuscate --split-debug-info=build/symbols
```

Untuk distribusi, siapkan `android/key.properties` dan keystore rilis di luar Git, tanpa itu APK tidak ditandatangani dan tidak bisa dipasang. Simpan simbol secara aman untuk simbolikasi. Jangan memasukkan kunci ke `--dart-define`, source, laporan, atau screenshot. Uji perangkat menggunakan varian debug terpisah, bukan APK release, batasannya dijelaskan di security review.

## Bukti screenshot

- [`01-beranda-debug.png`](screenshots/01-beranda-debug.png): tampilan aplikasi pada perangkat.
- [`02-key-disamarkan.png`](screenshots/02-key-disamarkan.png): tampilan input kunci menggunakan nilai uji.

Status bar dipotong dan kunci pada gambar hanya nilai uji. Hasil pemeriksaan storage ada di [security review](docs/security-review.md).

## Refleksi

1. **Risiko paling berdampak:** Catatan tersimpan di SQLite tanpa enkripsi. Jika perangkat dikompromikan, isi catatan yang sensitif bisa terbaca.
2. **Kontrol yang belum ada:** Enkripsi database dan backend perantara untuk kunci AI. Enkripsi diprioritaskan untuk melindungi catatan, lalu backend untuk membatasi paparan kunci.
3. **Hasil AI yang ditolak:** Pemindahan token dari SharedPreferences tidak diterapkan karena aplikasi tidak menyimpan token di sana. Kunci Gemini sudah menggunakan secure storage.
4. **Risiko yang diterima:** Pinning untuk layanan pihak ketiga belum diterapkan karena sertifikatnya tidak dikendalikan sendiri. Dependensi juga belum diperbarui sampai selesai diuji. Keduanya diterima sementara untuk prototipe dengan data uji.
