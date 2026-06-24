import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/parking_slot_model.dart';

class ParkingController extends ChangeNotifier {
  List<ParkingSlotModel> _slots = [];
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription? _iotSubscription;

  // Log kejadian IoT untuk ditampilkan di konsol DashboardView
  final List<String> _sensorLogs = [];

  // Getters
  List<ParkingSlotModel> get slots => _slots;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<String> get sensorLogs => _sensorLogs;

  int get totalCount => _slots.length;
  int get occupiedCount => _slots.where((slot) => slot.isOccupied).length;
  int get availableCount => _slots.where((slot) => !slot.isOccupied).length;

  /// Fetch data status slot parkir awal dari API Gateway IoT (HTTP REST)
  Future<void> fetchParkingSlots() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // =======================================================================
      // --- TEMPAT PEMANGGILAN HTTP GET REQUEST KE BACKEND/HARDWARE IoT ---
      // =======================================================================
      // Bagian ini digunakan untuk memuat data awal slot parkir saat aplikasi dibuka.
      //
      // Contoh implementasi nyata:
      // try {
      //   final response = await http.get(Uri.parse('https://api.s-park.com/v1/slots'));
      //   if (response.statusCode == 200) {
      //     final List<dynamic> jsonList = json.decode(response.body);
      //     _slots = jsonList.map((j) => ParkingSlotModel.fromJson(j)).toList();
      //     _isLoading = false;
      //     _addLog("Berhasil memuat ${_slots.length} slot dari HTTP API.");
      //     notifyListeners();
      //     return;
      //   } else {
      //     throw Exception("Gagal memuat status slot parkir.");
      //   }
      // } catch (e) {
      //   _errorMessage = e.toString();
      //   _isLoading = false;
      //   notifyListeners();
      //   return;
      // }
      // =======================================================================

      // --- SIMULASI MEMBUAT DATA INITIAL ---
      await Future.delayed(const Duration(milliseconds: 800));

      // Membuat 16 slot parkir dummy (Lantai 1 dan Lantai 2)
      _slots = List.generate(16, (index) {
        final isA = index < 8;
        final code = '${isA ? "A" : "B"}${(index % 8) + 1}';
        final floor = isA ? 'Lantai 1' : 'Lantai 2';
        final type = index % 4 == 0 ? 'Motor' : 'Mobil';
        // Mock beberapa slot awalnya sudah terisi secara acak
        final isOccupied = index % 3 == 0; 
        
        return ParkingSlotModel(
          id: 'slot_${index + 1}',
          code: code,
          isOccupied: isOccupied,
          floor: floor,
          type: type,
          lastUpdated: DateTime.now().subtract(Duration(minutes: index * 2)),
        );
      });

      _sensorLogs.clear();
      _addLog("Koneksi HTTP sukses. ${_slots.length} slot parkir dimuat.");
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Gagal memuat data slot parkir: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Inisialisasi koneksi real-time IoT (WebSocket / MQTT) untuk memantau sensor secara langsung
  void initRealTimeConnection() {
    // Memastikan koneksi lama ditutup sebelum membuka koneksi baru
    disconnectRealTime();

    _addLog("Menghubungkan ke IoT Stream (WebSocket/MQTT)...");

    // =======================================================================
    // --- TEMPAT INISIALISASI WEB SOCKET ATAU MQTT CLIENT ---
    // =======================================================================
    // Di sinilah saluran real-time dibuka agar hardware sensor IoT dapat mengirim 
    // event secara asinkronus ke aplikasi mobile.
    //
    // Contoh implementasi WebSocket:
    // import 'package:web_socket_channel/web_socket_channel.dart';
    // 
    // final wsUrl = Uri.parse('wss://api.s-park.com/v1/ws/slots');
    // final channel = WebSocketChannel.connect(wsUrl);
    //
    // _iotSubscription = channel.stream.listen((message) {
    //   try {
    //     final Map<String, dynamic> data = json.decode(message);
    //     final updatedSlot = ParkingSlotModel.fromJson(data);
    //     updateSlotFromIot(updatedSlot);
    //   } catch (e) {
    //     _addLog("Error parsing data WebSocket IoT: $e");
    //   }
    // }, onError: (error) {
    //   _addLog("Koneksi IoT Stream Error: $error");
    // }, onDone: () {
    //   _addLog("Koneksi IoT Stream terputus.");
    // });
    // =======================================================================

    // --- SIMULASI STREAM REAL-TIME DARI SENSOR IoT ---
    // Menggunakan Stream.periodic untuk mensimulasikan data sensor yang masuk setiap 4-6 detik
    _iotSubscription = Stream.periodic(const Duration(seconds: 5)).listen((_) {
      if (_slots.isEmpty) return;

      // Pilih slot acak untuk diubah statusnya (mobil masuk atau keluar)
      final randomIndex = Random().nextInt(_slots.length);
      final oldSlot = _slots[randomIndex];
      final newStatus = !oldSlot.isOccupied;

      final updatedSlot = oldSlot.copyWith(
        isOccupied: newStatus,
        lastUpdated: DateTime.now(),
      );

      _slots[randomIndex] = updatedSlot;

      final eventType = newStatus ? "TERISI (Mobil masuk)" : "KOSONG (Mobil keluar)";
      _addLog("[IoT Sensor]: Slot ${updatedSlot.code} di ${updatedSlot.floor} status $eventType.");
      
      notifyListeners(); // Memperbarui UI di DashboardView secara reaktif
    });

    _addLog("Terhubung ke broker IoT Stream. Mendengarkan perubahan sensor...");
    notifyListeners();
  }

  /// Memperbarui satu status slot secara spesifik berdasarkan pesan masuk dari sensor IoT
  void updateSlotFromIot(ParkingSlotModel updatedSlot) {
    final index = _slots.indexWhere((slot) => slot.id == updatedSlot.id);
    if (index != -1) {
      _slots[index] = updatedSlot;
      final statusStr = updatedSlot.isOccupied ? "TERISI" : "KOSONG";
      _addLog("[IoT LIVE]: Slot ${updatedSlot.code} diperbarui ke $statusStr.");
      notifyListeners();
    }
  }

  /// Menambahkan log sensor dan membatasi ukuran list log maksimal 30 baris
  void _addLog(String logMessage) {
    final timeStr = DateTime.now().toIso8601String().substring(11, 19);
    _sensorLogs.insert(0, "[$timeStr] $logMessage");
    if (_sensorLogs.length > 30) {
      _sensorLogs.removeLast();
    }
  }

  /// Menutup koneksi real-time stream untuk mencegah kebocoran memori (memory leaks)
  void disconnectRealTime() {
    if (_iotSubscription != null) {
      _iotSubscription!.cancel();
      _iotSubscription = null;
      _addLog("Koneksi real-time IoT diputuskan.");
      notifyListeners();
    }
  }

  @override
  void dispose() {
    disconnectRealTime();
    super.dispose();
  }
}
