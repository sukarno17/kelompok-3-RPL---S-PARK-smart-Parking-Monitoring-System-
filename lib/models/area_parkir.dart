import 'package:flutter/foundation.dart';

class ParkirSlot {
  String idSlot;
  bool isOccupied;
  String lokasi;

  ParkirSlot({
    required this.idSlot,
    this.isOccupied = false,
    required this.lokasi,
  });

  void updateStatus(bool status) {
    isOccupied = status;
    String statusTeks = isOccupied ? 'Terisi' : 'Kosong';
    debugPrint("Update [Sensor IoT]: Slot $idSlot di $lokasi sekarang $statusTeks.");
  }
}

class AreaParkir {
  String idArea;
  String namaArea;
  List<ParkirSlot> listSlots;

  AreaParkir({
    required this.idArea,
    required this.namaArea,
    required this.listSlots,
  });

  int getAvailableSlotCount() {
    // Menghitung jumlah slot yang atribut isOccupied-nya bernilai false
    return listSlots.where((slot) => !slot.isOccupied).length;
  }
  
  void tampilkanStatusArea() {
    int tersedia = getAvailableSlotCount();
    debugPrint("Area $namaArea - Kapasitas Tersedia: $tersedia dari ${listSlots.length} slot.");
  }
}

// KELOMPOK 3
// MIFTAHUL RAHMAH
// DAFFA` SYAWAL A. FATIH PIDU
// SOEKARNO HATTA