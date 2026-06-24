import 'package:flutter/material.dart';
import '../controllers/transaction_controller.dart';
import '../models/transaksi.dart';
import '../models/parking_slot_model.dart';

class TransactionHistoryView extends StatelessWidget {
  final TransactionController controller;

  const TransactionHistoryView({
    super.key,
    required this.controller,
  });

  /// Helper untuk memformat objek [DateTime] ke format visual yang rapi tanpa lib intl
  String _formatDateTime(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final year = dt.year;
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$day/$month/$year - $hour:$minute';
  }

  /// Helper untuk memformat durasi parkir
  String _formatDuration(int minutes) {
    if (minutes < 60) {
      return '$minutes menit';
    }
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    if (remainingMinutes == 0) {
      return '$hours jam';
    }
    return '$hours jam $remainingMinutes menit';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final transactions = controller.getRiwayatTransaksi();

          if (transactions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF334155)),
                    ),
                    child: const Icon(
                      Icons.receipt_long_outlined,
                      size: 48,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Belum Ada Riwayat',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFF8FAFC),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Riwayat transaksi parkir Anda akan muncul di sini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: transactions.length,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              final tx = transactions[index];
              final isCompleted = tx.status == 'Selesai';
              
              // Coba temukan detail slot jika controller terintegrasi
              String slotCode = tx.slotId.toUpperCase();
              String vehicleType = 'Mobil';
              String floor = '';

              if (controller.parkingController != null) {
                try {
                  final slot = controller.parkingController!.slots.firstWhere(
                    (s) => s.id == tx.slotId,
                  );
                  slotCode = slot.code;
                  vehicleType = slot.type;
                  floor = slot.floor;
                } catch (_) {}
              }

              // Set warna aksen status
              final statusColor = isCompleted
                  ? const Color(0xFF10B981) // Emerald (Hijau)
                  : const Color(0xFFF59E0B); // Amber (Kuning/Orange)

              // Hitung durasi dan estimasi biaya berjalan jika transaksi aktif
              final displayDuration = isCompleted
                  ? tx.durasi
                  : DateTime.now().difference(tx.waktuMasuk).inMinutes;

              final displayCost = isCompleted
                  ? tx.totalBiaya
                  : controller.hitungTagihanParkir(tx.waktuMasuk, null);

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // --- HEADER KARTU ---
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                vehicleType == 'Motor'
                                    ? Icons.two_wheeler_rounded
                                    : Icons.directions_car_rounded,
                                size: 20,
                                color: const Color(0xFF0EA5E9),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Slot $slotCode',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Color(0xFFF8FAFC),
                                ),
                              ),
                              if (floor.isNotEmpty) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF334155),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    floor == 'Lantai 1' ? 'L1' : 'L2',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF94A3B8),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          
                          // Badge Status
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: statusColor.withValues(alpha: 0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              tx.status.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: statusColor,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const Divider(height: 24, color: Color(0xFF334155)),
                      
                      // --- INFORMASI DETIL ---
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'WAKTU MASUK',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _formatDateTime(tx.waktuMasuk),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFFE2E8F0),
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                'WAKTU KELUAR',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                tx.waktuKeluar != null
                                    ? _formatDateTime(tx.waktuKeluar!)
                                    : 'Sedang Berjalan...',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: tx.waktuKeluar != null
                                      ? const Color(0xFFE2E8F0)
                                      : const Color(0xFFF59E0B),
                                  fontStyle: tx.waktuKeluar != null
                                      ? FontStyle.normal
                                      : FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'DURASI PARKIR',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _formatDuration(displayDuration),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFE2E8F0),
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                isCompleted ? 'TOTAL BIAYA' : 'ESTIMASI BIAYA',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Rp ${displayCost.toStringAsFixed(0)}',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: isCompleted
                                      ? const Color(0xFF10B981)
                                      : const Color(0xFFF59E0B),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
