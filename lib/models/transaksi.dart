class Transaksi {
  String idTransaksi;
  String slotId;
  DateTime waktuMasuk;
  DateTime? waktuKeluar;
  int durasi; // Durasi dalam menit
  double totalBiaya;
  String status; // "Aktif" atau "Selesai"

  Transaksi({
    required this.idTransaksi,
    required this.slotId,
    required this.waktuMasuk,
    this.waktuKeluar,
    this.durasi = 0,
    this.totalBiaya = 0.0,
    this.status = "Aktif",
  });

  /// Menghitung total biaya berdasarkan tarif per jam (default: Rp 3.000/jam).
  /// Logika minimal bayar 1 jam, meskipun parkir cuma beberapa menit.
  double hitungTotal(double tarifPerJam) {
    final waktuSelesai = waktuKeluar ?? DateTime.now();
    waktuKeluar = waktuSelesai;
    
    final selisih = waktuSelesai.difference(waktuMasuk);
    durasi = selisih.inMinutes;

    // Logika minimal bayar 1 jam, pembulatan ke atas untuk jam parsial
    final jamDesimal = selisih.inMinutes / 60.0;
    final jamTerhitung = jamDesimal <= 1.0 ? 1 : jamDesimal.ceil();
    
    totalBiaya = jamTerhitung * tarifPerJam;
    return totalBiaya;
  }

  /// Membuat objek [Transaksi] dari data JSON
  factory Transaksi.fromJson(Map<String, dynamic> json) {
    return Transaksi(
      idTransaksi: json['idTransaksi'] as String? ?? '',
      slotId: json['slotId'] as String? ?? '',
      waktuMasuk: json['waktuMasuk'] != null
          ? DateTime.parse(json['waktuMasuk'] as String)
          : DateTime.now(),
      waktuKeluar: json['waktuKeluar'] != null
          ? DateTime.parse(json['waktuKeluar'] as String)
          : null,
      durasi: json['durasi'] as int? ?? 0,
      totalBiaya: (json['totalBiaya'] as num? ?? 0.0).toDouble(),
      status: json['status'] as String? ?? 'Aktif',
    );
  }

  /// Mengonversi objek [Transaksi] ke format JSON
  Map<String, dynamic> toJson() {
    return {
      'idTransaksi': idTransaksi,
      'slotId': slotId,
      'waktuMasuk': waktuMasuk.toIso8601String(),
      'waktuKeluar': waktuKeluar?.toIso8601String(),
      'durasi': durasi,
      'totalBiaya': totalBiaya,
      'status': status,
    };
  }
}

// KELOMPOK 3
// MIFTAHUL RAHMAH
// DAFFA` SYAWAL A. FATIH PIDU
// SOEKARNO HATTA