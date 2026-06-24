# Analisis Arsitektur S-PARK (Sistem Smart Parking)

Dokumen ini menjelaskan fondasi arsitektur dan pilihan teknologi yang digunakan dalam pengembangan aplikasi mobile S-PARK.

## 1. Pola Desain MVC (Model-View-Controller)
S-PARK menggunakan pola MVC secara ketat untuk memisahkan tanggung jawab kode secara modular:

```
    ┌────────────────────────┐
    │       VIEW (UI)        │ ◄────────────────────────┐
    │  - LoginView           │                          │
    │  - DashboardView       │                          │
    │  - InteractiveMapView  │                          │
    └───────────┬────────────┘                          │
                │ (User Actions)                        │ (State Updates /
                ▼                                       │  ListenableBuilder)
    ┌────────────────────────┐                          │
    │      CONTROLLER        │                          │
    │  - AuthController      │                          │
    │  - ParkingController   │ ─────────────────────────┘
    └───────────┬────────────┘
                │ (Updates data / Listen updates)
                ▼
    ┌────────────────────────┐
    │     MODEL (Data)       │
    │  - ParkingSlotModel    │
    │  - Pengguna, Transaksi │
    └────────────────────────┘
```

*   **Model (`lib/models/`)**: Representasi data murni dan serialization (`fromJson`/`toJson`). Bebas dari logika bisnis maupun dependensi UI Flutter.
*   **Controller (`lib/controllers/`)**: Mengelola state aplikasi dan interaksi data (seperti panggilan API/WebSocket). Menggunakan kelas yang mewarisi `ChangeNotifier` agar View dapat berlangganan perubahan state tanpa tight-coupling.
*   **View (`lib/view/`)**: Antarmuka pengguna (UI) deklaratif yang dibangun menggunakan widget Flutter. View mendengarkan perubahan pada Controller menggunakan `ListenableBuilder` atau `AnimatedBuilder` untuk menggambar ulang UI ketika data berubah.

---

## 2. Integrasi IoT (Internet of Things)
Sistem S-PARK dirancang untuk menerima pembaruan real-time dari sensor ultrasonik/inframerah yang dipasang di setiap slot parkir. Strategi integrasinya terbagi menjadi dua lapis:

### A. Pemuatan Awal (HTTP REST API)
*   Controller memanggil endpoint `GET /api/slots` untuk memuat status seluruh slot saat aplikasi pertama kali dibuka.
*   Digunakan protokol HTTP standar untuk efisiensi data statis.

### B. Pembaruan Live (WebSocket / MQTT)
*   Setelah data awal dimuat, aplikasi membuka koneksi WebSocket (`wss://`) atau MQTT ke broker untuk mendengarkan perubahan status slot secara langsung.
*   Setiap kali sensor IoT mendeteksi perubahan status (misal mobil masuk/keluar), broker mengirimkan payload JSON kecil:
    ```json
    {
      "id": "slot_05",
      "code": "A6",
      "isOccupied": true,
      "floor": "Lantai 1",
      "type": "Mobil",
      "lastUpdated": "2026-06-23T13:42:00Z"
    }
    ```
*   `ParkingController` menangkap payload ini, melakukan pemetaan ke `ParkingSlotModel`, memperbarui list internal, dan memanggil `notifyListeners()` untuk memperbarui visualisasi View secara instan.

---

## 3. Sistem Desain UI/UX (Aesthetics)
Aplikasi S-PARK menerapkan tema malam premium (Dark Mode) untuk memberikan kesan modern, bersih, dan berteknologi tinggi.

*   **Warna Latar Belakang Utama**: Slate Dark (`Color(0xFF0F172A)`)
*   **Warna Kontainer/Card**: Slate Navy (`Color(0xFF1E293B)`) dengan border tipis Slate Grey (`Color(0xFF334155)`)
*   **Warna Status Tersedia (Kosong)**: Emerald Mint (`Color(0xFF10B981)`) dengan efek glow neon
*   **Warna Status Terisi**: Crimson Rose (`Color(0xFFEF4444)`)
*   **Typography**: Menggunakan font sans-serif modern dengan pembagian hierarki teks yang jelas.
