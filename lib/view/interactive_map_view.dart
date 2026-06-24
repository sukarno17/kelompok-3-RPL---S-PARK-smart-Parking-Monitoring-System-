import 'package:flutter/material.dart';
import '../controllers/parking_controller.dart';
import '../models/parking_slot_model.dart';

class InteractiveMapView extends StatefulWidget {
  final ParkingController controller;

  const InteractiveMapView({super.key, required this.controller});

  @override
  State<InteractiveMapView> createState() => _InteractiveMapViewState();
}

class _InteractiveMapViewState extends State<InteractiveMapView> {
  ParkingSlotModel? _selectedSlot;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PETA LIVE S-PARK'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          // Sinkronisasi data slot terpilih jika ada pembaruan dari IoT
          if (_selectedSlot != null) {
            final latestSlot = widget.controller.slots.firstWhere(
              (s) => s.id == _selectedSlot!.id,
              orElse: () => _selectedSlot!,
            );
            _selectedSlot = latestSlot;
          }

          return SafeArea(
            child: Column(
              children: [
                // --- KETERANGAN / LEGENDA PETA ---
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Card(
                    color: const Color(0xFF1E293B),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildLegendItem('Tersedia', const Color(0xFF10B981)),
                          _buildLegendItem('Terisi', const Color(0xFFEF4444)),
                          _buildLegendItem('Lajur Jalan', const Color(0xFF475569)),
                        ],
                      ),
                    ),
                  ),
                ),

                // --- CANVAS PETA INTERAKTIF (ZOOMABLE & PANNABLE) ---
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12.0),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF1E293B), width: 2),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: InteractiveViewer(
                        boundaryMargin: const EdgeInsets.all(80),
                        minScale: 0.5,
                        maxScale: 2.5,
                        child: Center(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.vertical,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Container(
                                width: 420,
                                height: 500,
                                padding: const EdgeInsets.all(24.0),
                                child: Stack(
                                  children: [
                                    // 1. Lajur Jalan Utama (Asphalt Road) di Tengah
                                    Positioned(
                                      left: 170,
                                      top: 40,
                                      bottom: 40,
                                      width: 80,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF334155), // Asphalt gray
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: CustomPaint(
                                          painter: RoadMarkingPainter(),
                                        ),
                                      ),
                                    ),

                                    // Indikator Pintu Masuk (Entrance) - Bawah Jalan
                                    Positioned(
                                      left: 170,
                                      bottom: 5,
                                      width: 80,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 2),
                                        color: const Color(0xFF10B981).withValues(alpha: 0.8),
                                        child: const Text(
                                          'MASUK (ENTRANCE)',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 7,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Indikator Pintu Keluar (Exit) - Atas Jalan
                                    Positioned(
                                      left: 170,
                                      top: 5,
                                      width: 80,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 2),
                                        color: const Color(0xFFEF4444).withValues(alpha: 0.8),
                                        child: const Text(
                                          'KELUAR (EXIT)',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 7,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),

                                    // 2. Barisan Slot Parkir Sisi Kiri (A1 - A8) - Lantai 1
                                    Positioned(
                                      left: 30,
                                      top: 40,
                                      bottom: 40,
                                      width: 120,
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: widget.controller.slots
                                            .where((s) => s.code.startsWith('A'))
                                            .map((slot) => _buildParkingSlotWidget(slot))
                                            .toList(),
                                      ),
                                    ),

                                    // 3. Barisan Slot Parkir Sisi Kanan (B1 - B8) - Lantai 2
                                    Positioned(
                                      right: 30,
                                      top: 40,
                                      bottom: 40,
                                      width: 120,
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: widget.controller.slots
                                            .where((s) => s.code.startsWith('B'))
                                            .map((slot) => _buildParkingSlotWidget(slot))
                                            .toList(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // --- PANEL DETAIL SLOT YANG TERPILIH ---
                AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16.0),
                    decoration: const BoxDecoration(
                      color: Color(0xFF1E293B),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                      border: Border(
                        top: BorderSide(color: Color(0xFF334155), width: 1.5),
                      ),
                    ),
                    child: _selectedSlot == null
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24.0),
                            child: Text(
                              'Pilih slot parkir pada peta untuk detail',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF64748B),
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Header Info Slot
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: _selectedSlot!.isOccupied
                                              ? const Color(0xFFEF4444).withValues(alpha: 0.15)
                                              : const Color(0xFF10B981).withValues(alpha: 0.15),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: _selectedSlot!.isOccupied
                                                ? const Color(0xFFEF4444)
                                                : const Color(0xFF10B981),
                                          ),
                                        ),
                                        child: Text(
                                          'Slot ${_selectedSlot!.code}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: _selectedSlot!.isOccupied
                                                ? const Color(0xFFEF4444)
                                                : const Color(0xFF10B981),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        _selectedSlot!.floor,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  
                                  // Tombol Tutup Detail
                                  IconButton(
                                    icon: const Icon(Icons.close_rounded, color: Color(0xFF94A3B8)),
                                    onPressed: () {
                                      setState(() {
                                        _selectedSlot = null;
                                      });
                                    },
                                  )
                                ],
                              ),
                              const SizedBox(height: 16),

                              // Detail Teknis
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildDetailRow(
                                    Icons.directions_car_filled_outlined,
                                    'Jenis Kendaraan',
                                    _selectedSlot!.type,
                                  ),
                                  _buildDetailRow(
                                    Icons.update_rounded,
                                    'Update Terakhir',
                                    _formatTime(_selectedSlot!.lastUpdated),
                                  ),
                                ],
                              ),
                              
                              const SizedBox(height: 20),
                              
                              // --- INTERACTIVE SIMULATOR BUTTON ---
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: const Color(0xFF6366F1),
                                        side: const BorderSide(color: Color(0xFF6366F1)),
                                        padding: const EdgeInsets.symmetric(vertical: 14),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                      onPressed: () {
                                        // Simulasi sensor IoT dipicu manual oleh user
                                        final newStatus = !_selectedSlot!.isOccupied;
                                        final updated = _selectedSlot!.copyWith(
                                          isOccupied: newStatus,
                                          lastUpdated: DateTime.now(),
                                        );
                                        widget.controller.updateSlotFromIot(updated);
                                        
                                        // Perbarui state lokal detail
                                        setState(() {
                                          _selectedSlot = updated;
                                        });
                                      },
                                      icon: const Icon(Icons.sensors_rounded, size: 18),
                                      label: const Text(
                                        'Simulasikan Triger Sensor IoT',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Membuat visualisasi satu kotak slot parkir pada peta
  Widget _buildParkingSlotWidget(ParkingSlotModel slot) {
    final isSelected = _selectedSlot?.id == slot.id;
    final isOccupied = slot.isOccupied;
    final color = isOccupied ? const Color(0xFFEF4444) : const Color(0xFF10B981);

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedSlot = slot;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 100,
        height: 42,
        decoration: BoxDecoration(
          color: isOccupied
              ? const Color(0xFFEF4444).withValues(alpha: 0.1)
              : const Color(0xFF10B981).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? Colors.white : color.withValues(alpha: 0.7),
            width: isSelected ? 2.5 : 1.5,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.3),
                blurRadius: 8,
                spreadRadius: 1,
              ),
          ],
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              slot.type == 'Motor' ? Icons.two_wheeler : Icons.directions_car,
              size: 14,
              color: color,
            ),
            const SizedBox(width: 6),
            Text(
              slot.code,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: isSelected ? Colors.white : color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: color, width: 1.5),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF94A3B8),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF6366F1)),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    final second = time.second.toString().padLeft(2, '0');
    return '$hour:$minute:$second WIB';
  }
}

/// Custom Painter untuk menggambar garis marka jalan di tengah peta parkir
class RoadMarkingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFACC15) // Kuning Jalan
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    const dashWidth = 12;
    const dashSpace = 8;
    double startY = 10;

    // Gambar garis putus-putus kuning marka tengah jalan
    while (startY < size.height - 10) {
      canvas.drawLine(
        Offset(size.width / 2, startY),
        Offset(size.width / 2, startY + dashWidth),
        paint,
      );
      startY += dashWidth + dashSpace;
    }

    // Gambar panah arah jalan (Bawah ke Atas)
    final arrowPaint = Paint()
      ..color = const Color(0xFF64748B).withValues(alpha: 0.5)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width / 2 - 6, size.height / 2 + 10)
      ..lineTo(size.width / 2, size.height / 2)
      ..lineTo(size.width / 2 + 6, size.height / 2 + 10)
      ..moveTo(size.width / 2, size.height / 2)
      ..lineTo(size.width / 2, size.height / 2 + 25);

    canvas.drawPath(path, arrowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
