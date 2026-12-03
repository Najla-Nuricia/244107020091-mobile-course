# Risk register

| Risiko sisa | Tingkat | Keputusan dan alasan | Tindak lanjut |
| --- | --- | --- | --- |
| Catatan SQLite tidak terenkripsi | Tinggi | Tidak diterima untuk produksi, hanya data uji non-sensitif pada prototipe | Desain enkripsi, manajemen kunci, migrasi, dan uji pemulihan. |
| Kunci AI tersedia di klien dan pertanyaan dikirim ke Gemini | Tinggi | Tidak diterima untuk produksi, secure storage hanya melindungi saat tersimpan | Backend perantara, batas kuota/scope, penjelasan privasi. |
| Error Crashlytics berpotensi mengandung data pribadi | Tinggi | Belum diterima untuk produksi | Audit dan sanitasi payload, consent dan retensi. |
| Permission advertising muncul pada manifest merge | Sedang | Belum diterima untuk produksi tanpa penjelasan kebutuhan dan kebijakan privasi | Audit dependency merger, hilangkan permission yang tidak diperlukan dan verifikasi perilaku SDK. |
| Tidak ada pinning untuk layanan pihak ketiga | Sedang | Diterima sementara untuk prototipe: sertifikat dan rotasi tidak dikendalikan, TLS biasa tetap aktif | Evaluasi pinning hanya untuk endpoint milik sendiri dengan backup pin dan rotasi. |
| Dependensi terkunci pada versi lama | Sedang | Diterima sementara untuk prototipe demi regresi terkontrol, bukan penilaian bebas CVE | Audit advisories, upgrade dan jalankan CI. |
| Backup, cleartext dan build release belum diuji di perangkat | Sedang | Perlu diuji sebelum produksi | Uji build release yang ditandatangani dan periksa perilaku backup serta jaringan. |
| Screenshot/clipboard serta layar terkini dapat mengekspos isi | Sedang | Diterima sementara untuk prototipe tanpa data pribadi | Tentukan layar sensitif dan uji FLAG_SECURE serta kebijakan clipboard. |

Risiko yang diterima di atas berlaku untuk penggunaan prototipe dengan data uji, bukan untuk rilis produksi.
