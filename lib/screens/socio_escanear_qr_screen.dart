import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class EscanearQR{
  final bool aceptado;
  final String titulo;
  final String detalle;
  final String? horaRegistro; 

  const EscanearQR({
    required this.aceptado,
    required this.titulo,
    required this.detalle,
    this.horaRegistro,
  });
}

class SocioEscanearQRScreen extends StatefulWidget{
  final String nombreSocio;
  final String codigoSocio;
  final Future<EscanearQR> Function(String payloadQR) onEnviarQr;

  const SocioEscanearQRScreen({
    super.key,
    required this.nombreSocio,
    required this.codigoSocio,
    required this.onEnviarQr,
  });

  @override
  State<SocioEscanearQRScreen> createState() => _SocioEscanearQrScreenState();
}

class _SocioEscanearQrScreenState extends State<SocioEscanearQRScreen> {
  final MobileScannerController _controller = MobileScannerController(
    facing: CameraFacing.back,
    torchEnabled: false,
  );

  bool _procesando = false;
  bool _linternaActiva = false;
  String? _ultimoPayloadProcesado;
  EscanearQR? _ultimoResultado;

  @override
  void dispose(){
    _controller.dispose();
    super.dispose();
  }


  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_procesando) return;

    final rawValue = capture.barcodes.isEmpty
        ? null
        : capture.barcodes.first.rawValue?.trim();
    if (rawValue == null || rawValue.isEmpty) return;

    if (_ultimoResultado?.aceptado == true &&
        rawValue == _ultimoPayloadProcesado) {
      return;
    }

    setState(() {
      _procesando = true;
      _ultimoPayloadProcesado = rawValue;
    });

    try {
      final resultado = await widget.onEnviarQr(rawValue);
      if (!mounted) return;
      setState(() {
        _ultimoResultado = resultado;
        _procesando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _ultimoResultado = EscanearQR(
          aceptado: false,
          titulo: 'No se pudo registrar',
          detalle: e.toString(),
        );
        _procesando = false;
      });
    }
  }

  Future<void> _toggleLinterna() async {
    await _controller.toggleTorch();
    if (!mounted) return;
    setState(() => _linternaActiva = !_linternaActiva);
  }

  void _escanearDeNuevo() {
    setState(() {
      _ultimoPayloadProcesado = null;
      _ultimoResultado = null;
      _procesando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final resultado = _ultimoResultado;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Registro por QR'),
        actions: [
          IconButton(
            tooltip: 'Linterna',
            onPressed: _toggleLinterna,
            icon: Icon(
              _linternaActiva ? Icons.flash_on : Icons.flash_off,
            ),
          ),
          IconButton(
            tooltip: 'Cambiar cámara',
            onPressed: () => _controller.switchCamera(),
            icon: const Icon(Icons.cameraswitch),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.65),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.78),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 245,
                      height: 245,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: _procesando
                              ? Colors.amber
                              : resultado?.aceptado == true
                                  ? Colors.greenAccent
                                  : Colors.white,
                          width: 3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _procesando
                            ? 'Validando QR con recepción...'
                            : 'Escanea el QR del día en recepción',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Card(
              color: Colors.black.withValues(alpha: 0.65),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.badge, color: Colors.tealAccent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.nombreSocio,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Código: ${widget.codigoSocio}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: _procesando
                ? Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: const [
                          SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          ),
                          SizedBox(width: 14),
                          Expanded(
                            child: Text('Registrando asistencia'),
                          ),
                        ],
                      ),
                    ),
                  )
                : resultado != null
                    ? Card(
                        color: resultado.aceptado
                            ? Colors.teal.shade800
                            : Colors.red.shade900,
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    resultado.aceptado
                                        ? Icons.check_circle
                                        : Icons.error_outline,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      resultado.titulo,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  if (resultado.horaRegistro != null)
                                    Text(
                                      resultado.horaRegistro!,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                resultado.detalle,
                                style: const TextStyle(color: Colors.white),
                              ),
                              const SizedBox(height: 12),
                              Align(
                                alignment: Alignment.centerRight,
                                child: FilledButton.tonal(
                                  onPressed: _escanearDeNuevo,
                                  child: const Text('Escanear otro QR'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}