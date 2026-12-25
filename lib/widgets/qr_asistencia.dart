import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class QrAsistencia extends StatelessWidget {
  final String payloadQr; // Ej: "GYM|2026-12-21|a8f9c2..."
  final String fechaEtiqueta;
  final bool cargando;
  final VoidCallback onRotarQr;

  const QrAsistencia({
    super.key,
    required this.payloadQr,
    required this.fechaEtiqueta,
    required this.cargando,
    required this.onRotarQr,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'QR de Asistencia • $fechaEtiqueta',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                IconButton(
                  tooltip: 'Regenerar QR',
                  onPressed: cargando ? null : onRotarQr,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: cargando
                  ? const SizedBox(
                      width: 210,
                      height: 210,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : QrImageView(
                      data: payloadQr,
                      version: QrVersions.auto,
                      size: 210,
                      backgroundColor: Colors.white,
                    ),
            ),
            const SizedBox(height: 10),
            Text(
              'El socio debe escanear este código desde su app.',
              style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}