import 'package:flutter/material.dart';
import '../controllers/parking_controller.dart';
import '../controllers/transaction_controller.dart';
import '../models/transaksi.dart';
import 'interactive_map_view.dart';
import 'transaction_history_view.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> with SingleTickerProviderStateMixin {
  final ParkingController _parkingController = ParkingController();
  late final TransactionController _transactionController;
  int _currentTab = 0; // State untuk tab navigasi (0: Monitoring, 1: Riwayat)
  
  // Controller animasi untuk efek pulse indikator live IoT
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    
    // Inisialisasi data slot awal
    _parkingController.fetchParkingSlots();
    
    // Inisialisasi koneksi real-time IoT
    _parkingController.initRealTimeConnection();

    // Inisialisasi TransactionController
    _transactionController = TransactionController(parkingController: _parkingController);

    // Animasi Pulse untuk indikator IoT Live
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _parkingController.dispose(); // Otomatis menutup koneksi IoT
    _transactionController.dispose();
    super.dispose();
  }

  Widget _buildBottomSheetRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF94A3B8),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFFE2E8F0),
          ),
        ),
      ],
    );
  }

  void _showCheckoutBottomSheet(BuildContext context, String slotId) {
    final tx = _transactionController.getActiveTransactionForSlot(slotId);
    final slot = _parkingController.slots.firstWhere((s) => s.id == slotId);
    
    if (tx == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menemukan data transaksi aktif.')),
      );
      return;
    }

    final double currentCost = _transactionController.hitungTagihanParkir(tx.waktuMasuk, null);
    final int elapsedMinutes = DateTime.now().difference(tx.waktuMasuk).inMinutes;
    
    String formatDuration(int minutes) {
      if (minutes < 60) return '$minutes menit';
      final h = minutes ~/ 60;
      final m = minutes % 60;
      return m == 0 ? '$h jam' : '$h jam $m menit';
    }

    String formatTime(DateTime dt) {
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFF475569),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Checkout Slot ${slot.code}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFF8FAFC),
                          ),
                        ),
                        Text(
                          '${slot.floor} • ${slot.type}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                    Icon(
                      slot.type == 'Motor' ? Icons.two_wheeler_rounded : Icons.directions_car_rounded,
                      size: 32,
                      color: const Color(0xFFEF4444),
                    ),
                  ],
                ),
                const Divider(height: 32, color: Color(0xFF334155)),
                _buildBottomSheetRow('ID Transaksi', tx.idTransaksi),
                const SizedBox(height: 8),
                _buildBottomSheetRow('Waktu Masuk', formatTime(tx.waktuMasuk)),
                const SizedBox(height: 8),
                _buildBottomSheetRow('Durasi Berjalan', formatDuration(elapsedMinutes)),
                const SizedBox(height: 8),
                _buildBottomSheetRow('Tarif Parkir', 'Rp 3.000 / jam'),
                const Divider(height: 32, color: Color(0xFF334155)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Estimasi Biaya',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                    Text(
                      'Rp ${currentCost.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF59E0B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    Navigator.pop(context);
                    final success = await _transactionController.checkoutParkir(slotId);
                    if (success && context.mounted) {
                      final receipt = _transactionController.getRiwayatTransaksi().firstWhere((e) => e.slotId == slotId);
                      _showReceiptDialog(context, receipt, slot.code);
                    }
                  },
                  child: const Text('CHECKOUT / BAYAR'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showReceiptDialog(BuildContext context, Transaksi tx, String slotCode) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Color(0xFF10B981),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 28),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Pembayaran Berhasil',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFF8FAFC),
                  ),
                ),
              ],
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'STRUK TRANSAKSI PARKIR S-PARK',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF64748B),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 16),
              _buildBottomSheetRow('ID Transaksi', tx.idTransaksi),
              const SizedBox(height: 8),
              _buildBottomSheetRow('Slot Parkir', 'Slot $slotCode'),
              const SizedBox(height: 8),
              _buildBottomSheetRow('Durasi', '${tx.durasi} menit'),
              const Divider(height: 24, color: Color(0xFF334155)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'TOTAL BIAYA',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                  Text(
                    'Rp ${tx.totalBiaya.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF10B981),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                minimumSize: const Size(double.infinity, 44),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('TUTUP'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentTab == 0 ? 'S-PARK MONITORING' : 'RIWAYAT TRANSAKSI'),
        actions: [
          if (_currentTab == 0) ...[
            // Indikator Live IoT (Pulse effect)
            ListenableBuilder(
              listenable: _parkingController,
              builder: (context, _) {
                final isLive = _parkingController.errorMessage == null && !_parkingController.isLoading;
                return Row(
                  children: [
                    FadeTransition(
                      opacity: isLive ? _pulseAnimation : const AlwaysStoppedAnimation(0.2),
                      child: Container(
                        height: 10,
                        width: 10,
                        decoration: BoxDecoration(
                          color: isLive ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                          shape: BoxShape.circle,
                          boxShadow: [
                            if (isLive)
                              BoxShadow(
                                color: const Color(0xFF10B981).withValues(alpha: 0.6),
                                blurRadius: 6,
                                spreadRadius: 2,
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isLive ? 'LIVE' : 'OFFLINE',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isLive ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                );
              },
            ),
          ],
        ],
      ),
      body: _currentTab == 0
          ? ListenableBuilder(
              listenable: _parkingController,
              builder: (context, _) {
                if (_parkingController.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF6366F1)),
                  );
                }

                if (_parkingController.errorMessage != null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, size: 64, color: Color(0xFFEF4444)),
                          const SizedBox(height: 16),
                          Text(
                            _parkingController.errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: () => _parkingController.fetchParkingSlots(),
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // --- BANNER PENYAMBUT & PETA BUTTON ---
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Halo, Operator',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFF8FAFC),
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Gedung Parkir Utama S-PARK',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ),
                              ],
                            ),
                            
                            // Tombol Peta Interaktif
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0EA5E9), // Sky Blue
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => InteractiveMapView(
                                      controller: _parkingController,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.map_outlined, size: 20),
                              label: const Text('LIHAT PETA', style: TextStyle(fontSize: 13)),
                            ),
                          ],
                        ),
                      ),

                      // --- ROW STATISTIK COUNTER ---
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                title: 'TOTAL SLOT',
                                value: '${_parkingController.totalCount}',
                                icon: Icons.grid_view_rounded,
                                color: const Color(0xFF6366F1), // Indigo
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard(
                                title: 'TERSEDIA',
                                value: '${_parkingController.availableCount}',
                                icon: Icons.check_circle_outline,
                                color: const Color(0xFF10B981), // Emerald
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard(
                                title: 'TERISI',
                                value: '${_parkingController.occupiedCount}',
                                icon: Icons.cancel_outlined,
                                color: const Color(0xFFEF4444), // Rose
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 16),

                      // --- GRID LIVE MONITORING ---
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: const [
                                      Text(
                                        'Status Slot Terkini',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        'Grid Visualizer (Klik Slot Terisi untuk Checkout)',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Divider(height: 20, color: Color(0xFF334155)),
                                  Expanded(
                                    child: GridView.builder(
                                      physics: const BouncingScrollPhysics(),
                                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 4,
                                        crossAxisSpacing: 10,
                                        mainAxisSpacing: 10,
                                        childAspectRatio: 0.95,
                                      ),
                                      itemCount: _parkingController.slots.length,
                                      itemBuilder: (context, index) {
                                        final slot = _parkingController.slots[index];
                                        final isOccupied = slot.isOccupied;
                                        final accentColor = isOccupied ? const Color(0xFFEF4444) : const Color(0xFF10B981);
                                        
                                        return GestureDetector(
                                          onTap: () {
                                            if (isOccupied) {
                                              _showCheckoutBottomSheet(context, slot.id);
                                            } else {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text('Slot ${slot.code} kosong. Menunggu kendaraan masuk...'),
                                                  duration: const Duration(seconds: 2),
                                                  behavior: SnackBarBehavior.floating,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(10),
                                                  ),
                                                  margin: const EdgeInsets.all(16),
                                                ),
                                              );
                                            }
                                          },
                                          child: AnimatedContainer(
                                            duration: const Duration(milliseconds: 300),
                                            decoration: BoxDecoration(
                                              color: isOccupied
                                                  ? const Color(0xFFEF4444).withValues(alpha: 0.06)
                                                  : const Color(0xFF10B981).withValues(alpha: 0.06),
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(
                                                color: accentColor.withValues(alpha: 0.4),
                                                width: 1.5,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: accentColor.withValues(alpha: 0.03),
                                                  blurRadius: 4,
                                                  spreadRadius: 1,
                                                ),
                                              ],
                                            ),
                                            child: Stack(
                                              children: [
                                                // Detail Slot
                                                Positioned.fill(
                                                  child: Padding(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10.0),
                                                    child: Column(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      children: [
                                                        // Nama/Kode Slot
                                                        Text(
                                                          slot.code,
                                                          style: TextStyle(
                                                            fontWeight: FontWeight.bold,
                                                            fontSize: 18,
                                                            color: accentColor,
                                                          ),
                                                        ),
                                                        
                                                        // Icon Kendaraan
                                                        Icon(
                                                          slot.type == 'Motor'
                                                              ? Icons.two_wheeler_rounded
                                                              : Icons.directions_car_rounded,
                                                          size: 24,
                                                          color: isOccupied
                                                              ? const Color(0xFFEF4444)
                                                              : const Color(0xFF94A3B8).withValues(alpha: 0.5),
                                                        ),
                                                        
                                                        // Lantai
                                                        Text(
                                                          slot.floor == 'Lantai 1' ? 'L1' : 'L2',
                                                          style: const TextStyle(
                                                            fontSize: 10,
                                                            fontWeight: FontWeight.bold,
                                                            color: Color(0xFF64748B),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),

                                                // Indikator Status Dot
                                                Positioned(
                                                  top: 6,
                                                  right: 6,
                                                  child: Container(
                                                    height: 8,
                                                    width: 8,
                                                    decoration: BoxDecoration(
                                                      color: accentColor,
                                                      shape: BoxShape.circle,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      // --- LIVE CONSOLE SENSOR LOGGER ---
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: const [
                                    Icon(Icons.terminal, size: 16, color: Color(0xFF0EA5E9)),
                                    SizedBox(width: 8),
                                    Text(
                                      'IoT Sensor Activity Logs',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF94A3B8),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  'Real-time Feed',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: const Color(0xFF10B981).withValues(alpha: 0.8),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Container(
                              height: 90,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF020617), // Slate 950 (Sangat Gelap)
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFF1E293B)),
                              ),
                              child: _parkingController.sensorLogs.isEmpty
                                  ? const Center(
                                      child: Text(
                                        'Mendengarkan data sensor...',
                                        style: TextStyle(
                                          color: Color(0xFF475569),
                                          fontSize: 11,
                                          fontFamily: 'Courier',
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                      physics: const ClampingScrollPhysics(),
                                      itemCount: _parkingController.sensorLogs.length,
                                      itemBuilder: (context, index) {
                                        final log = _parkingController.sensorLogs[index];
                                        final isSensorTrigger = log.contains('[IoT Sensor]');
                                        Color logColor = const Color(0xFF94A3B8);
                                        
                                        if (isSensorTrigger) {
                                          logColor = log.contains('TERISI')
                                              ? const Color(0xFFFCA5A5) // Soft Red
                                              : const Color(0xFF86EFAC); // Soft Green
                                        } else if (log.contains('sukses')) {
                                          logColor = const Color(0xFF38BDF8); // Soft Blue
                                        }
                                        
                                        return Padding(
                                          padding: const EdgeInsets.only(bottom: 4.0),
                                          child: Text(
                                            log,
                                            style: TextStyle(
                                              color: logColor,
                                              fontFamily: 'Courier',
                                              fontSize: 11,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            )
          : TransactionHistoryView(controller: _transactionController),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentTab,
        onTap: (index) {
          setState(() {
            _currentTab = index;
          });
        },
        backgroundColor: const Color(0xFF1E293B),
        selectedItemColor: const Color(0xFF6366F1),
        unselectedItemColor: const Color(0xFF64748B),
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_rounded),
            label: 'Monitoring',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_rounded),
            label: 'Riwayat',
          ),
        ],
      ),
    );
  }

  /// Helper untuk membangun Card Statistik
  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF64748B),
                  letterSpacing: 0.5,
                ),
              ),
              Icon(icon, size: 16, color: color),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
