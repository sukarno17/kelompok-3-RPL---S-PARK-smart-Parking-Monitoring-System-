import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/transaksi.dart';
import '../models/parking_slot_model.dart';
import 'parking_controller.dart';

class TransactionController extends ChangeNotifier {
  final ParkingController? parkingController;
  final List<Transaksi> _transactions = [];

  TransactionController({this.parkingController}) {
    _initializeMockData();
    // Jalankan sinkronisasi awal saat controller dibuat
    _sinkronisasiTransaksiAktif();
  }

  /// Fungsi privat khusus untuk mensinkronisasikan slot terisi dengan transaksi aktif
  void _sinkronisasiTransaksiAktif() {
    if (parkingController == null) return;

    bool adaPerubahan = false;

    for (final slot in parkingController!.slots) {
      if (slot.isOccupied) {
        // Cek apakah transaksi aktif untuk slot ini sudah ada
        final hasActiveTx = _transactions.any(
          (tx) => tx.slotId == slot.id && tx.status == 'Aktif',
        );

        if (!hasActiveTx) {
          // Buat transaksi aktif secara dinamis
          final newTx = Transaksi(
            idTransaksi: 'TX-${slot.code}-${1000 + Random().nextInt(9000)}',
            slotId: slot.id,
            waktuMasuk: slot.lastUpdated,
            status: 'Aktif',
          );
          _transactions.add(newTx);
          adaPerubahan = true;
        }
      }
    }

    // Jika ada data baru masuk, urutkan ulang dan beri tahu UI
    if (adaPerubahan) {
      _transactions.sort((a, b) => b.waktuMasuk.compareTo(a.waktuMasuk));
    }
  }

  /// Memperoleh daftar seluruh transaksi (aktif & selesai)
  List<Transaksi> getRiwayatTransaksi() {
    // Sinkronisasikan dulu sebelum diambil oleh UI
    _sinkronisasiTransaksiAktif();
    
    // Kembalikan salinan list agar aman dari manipulasi luar tanpa unmodifiable yang kaku
    return List.from(_transactions);
  }

  /// Mengambil transaksi aktif untuk slot tertentu
  Transaksi? getActiveTransactionForSlot(String slotId) {
    // Jalankan sinkronisasi internal tanpa memicu pemanggilan getRiwayatTransaksi() penuh
    _sinkronisasiTransaksiAktif();
    
    try {
      return _transactions.firstWhere(
        (tx) => tx.slotId == slotId && tx.status == 'Aktif',
      );
    } catch (_) {
      return null;
    }
  }

  /// Menghitung tagihan parkir berjalan atau selesai (Tarif: Rp 3.000 / jam)
  double hitungTagihanParkir(DateTime masuk, DateTime? keluar, {double tarifPerJam = 3000.0}) {
    final waktuSelesai = keluar ?? DateTime.now();
    final selisih = waktuSelesai.difference(masuk);
    final jamDesimal = selisih.inMinutes / 60.0;
    
    // Minimal dihitung 1 jam, selebihnya dibulatkan ke atas (ceil)
    final jamTerhitung = jamDesimal <= 1.0 ? 1 : jamDesimal.ceil();
    return jamTerhitung * tarifPerJam;
  }

  /// Simulasi checkout mobil keluar dari slot parkir
  Future<bool> checkoutParkir(String slotId) async {
    final tx = getActiveTransactionForSlot(slotId);
    if (tx == null) {
      debugPrint("Checkout Gagal: Tidak ada transaksi aktif untuk slotId $slotId.");
      return false;
    }

    // 1. Menghentikan waktu & hitung total tagihan
    tx.waktuKeluar = DateTime.now();
    tx.hitungTotal(3000.0);
    tx.status = 'Selesai';

    // 2. Cetak struk ke konsol
    _printReceipt(tx);

    // 3. Mengubah status slot di ParkingController menjadi kosong
    if (parkingController != null) {
      final slotIndex = parkingController!.slots.indexWhere((s) => s.id == slotId);
      if (slotIndex != -1) {
        final currentSlot = parkingController!.slots[slotIndex];
        final updatedSlot = currentSlot.copyWith(
          isOccupied: false,
          lastUpdated: DateTime.now(),
        );
        parkingController!.updateSlotFromIot(updatedSlot);
      }
    }

    // Urutkan ulang karena status baru saja berubah dari Aktif ke Selesai
    _transactions.sort((a, b) => b.waktuMasuk.compareTo(a.waktuMasuk));
    
    notifyListeners();
    return true;
  }

  void _printReceipt(Transaksi tx) {
    debugPrint("================ RECEIPT S-PARK ================");
    debugPrint("ID Transaksi : ${tx.idTransaksi}");
    debugPrint("ID Slot      : ${tx.slotId}");
    debugPrint("Waktu Masuk  : ${tx.waktuMasuk}");
    debugPrint("Waktu Keluar : ${tx.waktuKeluar}");
    debugPrint("Durasi       : ${tx.durasi} menit");
    debugPrint("Total Biaya  : Rp ${tx.totalBiaya.toStringAsFixed(0)}");
    debugPrint("Status       : ${tx.status}");
    debugPrint("================================================");
  }

  /// Inisialisasi data mock riwayat transaksi awal
  void _initializeMockData() {
    final sekarang = DateTime.now();
    _transactions.addAll([
      Transaksi(
        idTransaksi: 'TX-A2-4829',
        slotId: 'slot_2',
        waktuMasuk: sekarang.subtract(const Duration(hours: 3, minutes: 15)),
        waktuKeluar: sekarang.subtract(const Duration(hours: 1, minutes: 45)),
        durasi: 90,
        totalBiaya: 6000.0,
        status: 'Selesai',
      ),
      Transaksi(
        idTransaksi: 'TX-B1-9031',
        slotId: 'slot_9',
        waktuMasuk: sekarang.subtract(const Duration(hours: 5)),
        waktuKeluar: sekarang.subtract(const Duration(hours: 2)),
        durasi: 180,
        totalBiaya: 9000.0,
        status: 'Selesai',
      ),
      Transaksi(
        idTransaksi: 'TX-A4-1240',
        slotId: 'slot_4',
        waktuMasuk: sekarang.subtract(const Duration(hours: 1, minutes: 10)),
        waktuKeluar: sekarang.subtract(const Duration(minutes: 40)),
        durasi: 30,
        totalBiaya: 3000.0,
        status: 'Selesai',
      ),
    ]);
  }
}