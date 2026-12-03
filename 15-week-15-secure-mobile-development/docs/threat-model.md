# Threat model

Lingkup: Android, SQLite lokal, preferensi, chat Gemini, API posting publik, dan Firebase Analytics/Crashlytics. Penyerang: pemegang perangkat, aplikasi/perangkat yang dikompromikan, penyadap jaringan, dan pihak rantai pasok. Risiko awal dinilai secara kualitatif, bukan hasil penetrasi.

| Aset | Ancaman | Kontrol sebelum perubahan | Risiko awal |
| --- | --- | --- | --- |
| Kunci Gemini milik pengguna | Ekstraksi dari perangkat/backup atau penyalahgunaan kuota | `flutter_secure_storage`, input disamarkan, HTTPS | Tinggi |
| Isi catatan SQLite | Perangkat hilang/root atau backup terbaca | Sandbox Android, tidak ada enkripsi database yang ditemukan | Tinggi |
| Pertanyaan chat | Data pribadi dikirim ke pihak ketiga atau tampak di layar | HTTPS, prompt menyarankan tidak meminta data pribadi | Tinggi |
| Respons/error API | Body error terekspos di UI dan mungkin berisi informasi sensitif | Tidak ada redaksi body sebelumnya | Sedang |
| Integritas rilis | Release tanpa key produksi otomatis memakai debug key | `key.properties` dan keystore di-ignore | Tinggi |
| Koneksi API dan Firebase | Penyadapan/downgrade pada traffic cleartext | Endpoint yang ditemukan memakai HTTPS, TLS platform | Sedang |
| Telemetri | Exception atau stack trace mengandung informasi pribadi | Event beta memakai parameter tetap pada pemanggilan yang ditinjau | Sedang |
| Dependensi | Paket usang atau kompromi supply chain | `pubspec.lock` | Sedang |

Data preferensi: dark mode dan waktu terakhir dibuka, cache posting publik di SQLite. Catatan bisa bersifat sensitif walaupun aplikasi tidak memintanya. Sinkronisasi catatan di `lib/data/sync.dart` adalah simulasi lokal, bukan bukti pengiriman ke backend.
