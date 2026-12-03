# Security review

## Inventaris dan metode

Review statis manifest, Gradle, penyimpanan, chat, HTTP dan monitoring, pembandingan dengan salinan minggu 14. Endpoint: `jsonplaceholder.typicode.com` untuk posting publik, Gemini untuk chat, serta layanan Firebase untuk monitoring. Tidak memindai layanan pihak ketiga.

## Temuan dan verifikasi

| ID / OWASP | Bukti sebelum → sesudah | Dampak, mitigasi, status |
| --- | --- | --- |
| SEC-001 / M6 | `lib/ai/ai_service.dart`: body error Gemini dimasukkan ke exception → hanya kode status HTTP | Body tidak tepercaya dapat mengandung data sensitif dan ditampilkan oleh chat. **Diperbaiki**, `test/ai_security_test.dart` mensimulasikan 403 dengan body dan kunci uji, memastikan keduanya tidak muncul. Test tidak membuktikan seluruh jenis exception aman. |
| SEC-002 / M8, M9 | Manifest sebelumnya tidak menentukan `allowBackup` → `android:allowBackup="false"` | Mengurangi paparan backup Android, catatan SQLite tetap tidak terenkripsi. **Diperbaiki pada konfigurasi** dan diperiksa pada merged manifest, perilaku backup perangkat masih perlu diuji. |
| SEC-003 / M5, M8 | Manifest sebelumnya tidak menentukan `usesCleartextTraffic` → `false` | Melarang cleartext pada stack Android yang menghormati kebijakan, bukan jaminan semua library atau Flutter socket menerapkannya. **Diperbaiki pada konfigurasi**, uji dinamis HTTP/TLS masih diperlukan. |
| SEC-004 / M7, M8 | `android/app/build.gradle.kts`: fallback `debug` → `null` tanpa `key.properties` | Release tidak lagi diam-diam ditandatangani debug key, perlu key resmi untuk distribusi. **Diperbaiki**, `apksigner verify` menolak APK hasil build tanpa signature. |
| SEC-005 / M9 | `lib/data/local/db.dart`: catatan berada di SQLite biasa | Risiko akses fisik/root. **Terbuka**, perlu rancangan enkripsi dan migrasi data. |
| SEC-006 / M1, M6 | `lib/ai/ai_service.dart`: kunci pengguna dibaca dari secure storage lalu dikirim langsung ke Gemini, pertanyaan dikirim ke pihak ketiga | Secure storage tidak membuat kunci aman saat digunakan atau mencegah ekstraksi dari perangkat kompromi. **Terbuka**, backend perantara dan pemberitahuan privasi diperlukan sebelum produksi. |
| SEC-007 / M6 | `lib/monitoring.dart` meneruskan error dan stack ke Crashlytics | Potensi informasi pribadi dalam exception. **Terbuka**, perlu audit payload, kebijakan retensi dan persetujuan. |
| SEC-008 / M6, M8 | `aapt dump permissions` pada APK release menunjukkan `AD_ID` dan permission ad services dari manifest hasil merge | Perlu evaluasi kebutuhan, kebijakan privasi, dan kemungkinan menghapus permission/menonaktifkan pengumpulan yang tidak diperlukan. **Terbuka**, belum dibuktikan bahwa identifier dikumpulkan. |

## Hasil pengujian

- `flutter pub get`: berhasil, `flutter analyze --fatal-infos`: tidak ada issue, `flutter test`: 28 lulus.
- `flutter build apk --release --obfuscate --split-debug-info=build/symbols`: berhasil (56,9 MB). `apksigner verify --verbose` menghasilkan `DOES NOT VERIFY`, `Missing META-INF/MANIFEST.MF`: artefak tanpa signature tidak siap distribusi. Build memperingatkan sebagian ELF mengandung informasi DWARF yang tidak terobfuscate, perlu ditinjau sebelum distribusi.
- `flutter pub outdated` pada salinan minggu 14: 24 dependensi terkunci pada versi lebih lama yang dapat diperbarui, 2 dibatasi constraint. Ini bukan bukti adanya CVE. Review advisories dan upgrade terpisah.
- `aapt dump xmltree` pada APK release menunjukkan `allowBackup=false` dan `usesCleartextTraffic=false`, atribut `debuggable` tidak ditemukan. Manifest merge memuat permission jaringan, wake lock, ad ID/ad services dan install referrer, selain permission internal. Launcher activity dan komponen layanan exported harus ditinjau sesuai fungsinya, daftar tersebut tidak otomatis membuktikan penggunaan data.
- Perangkat Infinix X6882 Android 14: instalasi lama tidak debuggable sehingga `run-as` ditolak. Sebagai gantinya dibuat **salinan sementara** build debug dengan suffix ID `.securitytest`, konfigurasi Google Services debug disesuaikan dan inisialisasi monitoring dinonaktifkan agar data uji tidak mengotori telemetry. APK uji dipasang dan dibuka, ini bukan APK release dan bukan bukti fungsi monitoring.
- Nilai dummy dimasukkan melalui dialog kunci. `saveApiKey` membaca ulang nilai tersebut dan entri `ai_api_key` ditemukan pada `FlutterSecureStorage.xml`. Nilai dummy tidak ditemukan sebagai plaintext di file tersebut maupun `FlutterSharedPreferences.xml`. Pemeriksaan terbatas pada dua file di satu perangkat. Data aplikasi uji dihapus dengan `pm clear` setelah pengujian.
- Screenshot beranda dan input dummy tersamarkan: [`../screenshots/`](../screenshots/). Belum ada uji dinamis backup, penolakan HTTP/TLS, atau build release terpasang.
- Pinning tidak diterapkan pada Gemini/Firebase/JSONPlaceholder karena merupakan domain pihak ketiga di luar kendali dan tidak ada rencana rotasi pin. TLS platform tetap diperlukan.

## AI review dan refleksi

Prompt yang digunakan: “Review potongan konfigurasi Android, penanganan error API, dan penyimpanan kunci aplikasi Flutter terhadap OWASP Mobile Top 10, berikan bukti, dampak, mitigasi, dan ketidakpastian.” Konteks dibatasi pada source relevan tanpa nilai kunci atau data pengguna.

Setelah memeriksa kode, fallback debug signing dan body error memang ditemukan. Rekomendasi memindahkan token dari SharedPreferences tidak diterapkan karena aplikasi ini tidak menyimpan token di sana, kunci AI sudah memakai secure storage. Risiko terbesar yang masih perlu ditangani adalah catatan sensitif di SQLite dan kunci yang berada di klien.

## Mini project: aplikasi catatan kampus

Tiga aset kritis: catatan, kunci AI pengguna, dan pertanyaan chat. Kontrol wajib sebelum produksi: perlindungan data lokal termasuk migrasi terenkripsi, dan backend perantara dengan autentikasi, rate limit serta pembatasan kunci. Dua risiko yang diterima sementara hanya untuk prototipe lokal: tanpa pinning pada domain pihak ketiga, dan dependensi belum diperbarui sampai uji kompatibilitas selesai. Sprint: inventaris data dan consent, desain migrasi serta backend, unit/integration test negatif, uji perangkat, dan audit dependensi. Trade-off: enkripsi menambah kompleksitas pemulihan, backend menambah biaya, dan penundaan upgrade menjaga stabilitas sementara namun menyisakan risiko.
