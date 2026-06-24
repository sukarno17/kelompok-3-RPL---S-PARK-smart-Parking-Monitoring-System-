import 'package:flutter/material.dart';

class AuthController extends ChangeNotifier {
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _errorMessage;
  String? _username;

  // Getters untuk dikonsumsi oleh View
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get errorMessage => _errorMessage;
  String? get username => _username;

  /// Metode untuk autentikasi pengguna
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); // Memberi tahu View untuk menampilkan loading spinner

    try {
      // =======================================================================
      // --- TEMPAT PEMANGGILAN HTTP REQUEST KE HARDWARE IoT / BACKEND API ---
      // =======================================================================
      // Anda dapat menghubungkan controller ini ke backend API server Anda di sini.
      //
      // Langkah-langkah integrasi nyata:
      // 1. Tambahkan dependensi `http` atau `dio` di pubspec.yaml.
      // 2. Import package tersebut di file ini.
      // 3. Panggil API dengan kode berikut:
      //
      // try {
      //   final response = await http.post(
      //     Uri.parse('https://api.s-park.com/v1/auth/login'),
      //     headers: {'Content-Type': 'application/json'},
      //     body: json.encode({
      //       'email': email,
      //       'password': password,
      //     }),
      //   );
      //
      //   if (response.statusCode == 200) {
      //     final responseData = json.decode(response.body);
      //     _username = responseData['user']['nama'];
      //     _isLoggedIn = true;
      //     _isLoading = false;
      //     notifyListeners();
      //     return true;
      //   } else {
      //     final responseData = json.decode(response.body);
      //     _errorMessage = responseData['message'] ?? 'Login gagal.';
      //     _isLoading = false;
      //     notifyListeners();
      //     return false;
      //   }
      // } catch (e) {
      //   _errorMessage = 'Koneksi ke server IoT terputus: $e';
      //   _isLoading = false;
      //   notifyListeners();
      //   return false;
      // }
      // =======================================================================

      // --- SIMULASI LOGIKA AUTENTIKASI ---
      // Simulasi delay request jaringan IoT (2 detik)
      await Future.delayed(const Duration(seconds: 2));

      // Kredensial demo
      if (email == 'admin@spark.com' && password == 'password123') {
        _isLoggedIn = true;
        _username = 'Super Admin S-PARK';
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Email atau password salah!';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan sistem: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Metode untuk logout pengguna
  void logout() {
    _isLoggedIn = false;
    _username = null;
    _errorMessage = null;
    notifyListeners(); // Beri tahu View untuk kembali ke halaman login
  }
}
