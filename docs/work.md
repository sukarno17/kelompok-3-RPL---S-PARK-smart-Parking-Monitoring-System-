# Catatan Kerja & Progres S-PARK

Dokumen ini mencatat progres, perubahan, dan keputusan teknis dalam implementasi fondasi MVC dan simulasi IoT untuk aplikasi S-PARK.

## Status Akhir
*   Seluruh struktur direktori MVC telah terbentuk dengan sempurna.
*   Aplikasi tidak memiliki kesalahan kompilasi, peringatan linter, atau elemen yang usang (warnings/deprecations).
*   Integrasi simulasi IoT berjalan lancar baik di Dashboard maupun Peta Interaktif.

---

## 1. Daftar File yang Terdampak

### Models
*   **[NEW]** [parking_slot_model.dart](file:///c:/laragon/www/mobile/spark_rpl/lib/models/parking_slot_model.dart)
    *   *Deskripsi*: Model data JSON-serializable untuk slot parkir IoT.
*   **[MODIFY]** [area_parkir.dart](file:///c:/laragon/www/mobile/spark_rpl/lib/models/area_parkir.dart)
    *   *Deskripsi*: Penggantian `print` dengan `debugPrint` untuk mematuhi linter `avoid_print` sambil menjaga integritas komentar tim pengembang.
*   **[MODIFY]** [pengguna.dart](file:///c:/laragon/www/mobile/spark_rpl/lib/models/pengguna.dart)
    *   *Deskripsi*: Penggantian `print` dengan `debugPrint` untuk mematuhi linter `avoid_print` sambil menjaga komentar tim pengembang.

### Controllers
*   **[NEW]** [auth_controller.dart](file:///c:/laragon/www/mobile/spark_rpl/lib/controllers/auth_controller.dart)
    *   *Deskripsi*: Mengatur logika login dan memuat komentar petunjuk integrasi HTTP POST API.
*   **[NEW]** [parking_controller.dart](file:///c:/laragon/www/mobile/spark_rpl/lib/controllers/parking_controller.dart)
    *   *Deskripsi*: Menyimpan data status slot, simulasi stream sensor IoT dengan `Stream.periodic` secara real-time, log konsol sensor, dan penanda kode WebSocket/MQTT.

### Views
*   **[NEW]** [login_view.dart](file:///c:/laragon/www/mobile/spark_rpl/lib/view/login_view.dart)
    *   *Deskripsi*: UI login modern bertema gelap dengan validasi formulir dan loading state.
*   **[NEW]** [dashboard_view.dart](file:///c:/laragon/www/mobile/spark_rpl/lib/view/dashboard_view.dart)
    *   *Deskripsi*: Grid status slot real-time dengan kode warna dinamis, panel statistik, indikator denyut (pulse) koneksi live, dan konsol visual log aktivitas sensor.
*   **[NEW]** [interactive_map_view.dart](file:///c:/laragon/www/mobile/spark_rpl/lib/view/interactive_map_view.dart)
    *   *Deskripsi*: Layout peta 2D dalam `InteractiveViewer` (bisa di-zoom/pan) dengan representasi lajur jalan raya, pintu masuk/keluar, dan panel interaktif pemicu simulasi sensor manual.

### Konfigurasi & Tes
*   **[MODIFY]** [main.dart](file:///c:/laragon/www/mobile/spark_rpl/lib/main.dart)
    *   *Deskripsi*: Penyetelan rute navigasi, perbaikan sintaksis boilerplate awal, dan inisialisasi tema gelap.
*   **[MODIFY]** [widget_test.dart](file:///c:/laragon/www/mobile/spark_rpl/test/widget_test.dart)
    *   *Deskripsi*: Penyesuaian uji coba otomatis (smoke test) agar memeriksa form login S-PARK alih-alih counter default.

---

## 2. Alasan Teknis & Desain (Rationale)

1.  **Arsitektur MVC Tanpa Dependensi Berat**:
    Penggunaan `ChangeNotifier` dan `ListenableBuilder` (bawaan SDK Flutter sejak 3.10) dipilih untuk memisahkan View dan Controller secara bersih. Pilihan ini menghindari kebutuhan menambahkan package state management pihak ketiga yang rumit, menjaga aplikasi tetap ringan, modular, dan mudah dikembangkan untuk jangka panjang.
2.  **Reaktivitas Real-Time Dual-Mode**:
    *   `ParkingController` dirancang secara asinkronus menggunakan stream. Untuk simulasi demonstrasi awal, stream menghasilkan perubahan acak setiap 5 detik.
    *   Pada `InteractiveMapView`, disediakan tombol *Simulasikan Trigger Sensor IoT* secara manual. Hal ini mempermudah demonstrasi dan pengetesan fungsionalitas peta karena status yang ditekan akan langsung ter-update di database kontroler lokal dan secara instan memperbarui tampilan dashboard secara paralel.
3.  **UI/UX Premium (Wow-Factor)**:
    *   **Tema Malam Kontras**: Kombinasi warna Slate Dark dengan warna neon (Mint Green untuk kosong, Crimson Rose untuk terisi) mempermudah keterbacaan data sensor parkir dalam sekali lihat.
    *   **Interactive Panning & Zooming**: Integrasi `InteractiveViewer` pada peta memberikan feel aplikasi peta berkelas (seperti Google Maps / CAD map) daripada sekadar gambar statis.
    *   **Marka Jalan Kustom**: Menggunakan `CustomPainter` untuk menggambar marka jalan putus-putus berwarna kuning guna menambahkan kedalaman representasi fisik gedung parkir secara estetik.
    *   **Developer Console Log**: Ditambahkan logger terminal bergaya monospace di bagian bawah dashboard untuk memberikan nuansa "dashboard IoT industri" yang canggih kepada operator.
4.  **Bebas Warning & Deprecations (Future-Proof)**:
    *   Mengganti method `withOpacity` menjadi `withValues(alpha: ...)` karena `withOpacity` telah didepresiasi di versi Flutter terbaru untuk menghindari kehilangan presisi warna.
    *   Mengubah instansiasi `CardTheme` menjadi `CardThemeData` agar sesuai dengan parameter tipe data pada `ThemeData` modern.
    *   Menghilangkan parameter `background` pada constructor `ColorScheme.dark` dan menggantikannya secara otomatis menggunakan parameter `surface` yang direkomendasikan Material 3.
