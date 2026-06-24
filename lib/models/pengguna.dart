import 'package:flutter/foundation.dart';

class Pengguna {
  String idPengguna;
  String nama;
  String email;
  String noTelp;
  double saldo;

  Pengguna({
    required this.idPengguna,
    required this.nama,
    required this.email,
    required this.noTelp,
    this.saldo = 0.0,
  });

  bool login(String inputEmail, String inputPassword) {
    // Simulasi sederhana validasi login
    if (inputEmail == email && inputPassword.isNotEmpty) {
      debugPrint("Login berhasil. Selamat datang, $nama!");
      return true;
    }
    debugPrint("Login gagal. Periksa kembali email Anda.");
    return false;
  }

  void topUpSaldo(double nominal) {
    if (nominal > 0) {
      saldo += nominal;
      debugPrint("Top up Rp$nominal berhasil. Saldo saat ini: Rp$saldo");
    }
  }
}

// KELOMPOK 3
// MIFTAHUL RAHMAH
// DAFFA` SYAWAL A. FATIH PIDU
// SOEKARNO HATTA