import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'embarques_screen.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final MobileScannerController controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
    torchEnabled: false,
  );

  final List<String> codigosValidos = [
    "EMB-RT1712025-03-07",
    "EMB-RT1592024-11-29",
    "EMB-RT0782025-01-06",
    "EMB-RT1632024-11-29",
  ];

  final List<String> codigosEscaneados = [];

  String mensaje = "";
  bool mensajeExito = false;
  bool escanerActivo = true;
  bool procesandoCodigo = false;

  bool get completo => codigosEscaneados.length == codigosValidos.length;

  List<String> get pendientes =>
      codigosValidos.where((c) => !codigosEscaneados.contains(c)).toList();

  String get siguienteCodigo =>
      pendientes.isNotEmpty ? pendientes.first : "Todos los códigos listos";

  Future<void> sonidoEscaneoCorrecto() async {
    await SystemSound.play(SystemSoundType.alert);
    await HapticFeedback.heavyImpact();
  }

  Future<void> sonidoError() async {
    await SystemSound.play(SystemSoundType.click);
    await HapticFeedback.lightImpact();
  }

  Future<void> validarCodigo(String codigo) async {
    if (procesandoCodigo) return;

    procesandoCodigo = true;

    if (!codigosValidos.contains(codigo)) {
      await sonidoError();

      if (!mounted) return;

      setState(() {
        mensaje = "Error de escaneo: código inválido";
        mensajeExito = false;
      });

      await Future.delayed(const Duration(milliseconds: 900));
      procesandoCodigo = false;
      return;
    }

    if (codigosEscaneados.contains(codigo)) {
      await sonidoError();

      if (!mounted) return;

      setState(() {
        mensaje = "Ese código ya fue escaneado";
        mensajeExito = false;
      });

      await Future.delayed(const Duration(milliseconds: 900));
      procesandoCodigo = false;
      return;
    }

    await sonidoEscaneoCorrecto();

    if (!mounted) return;

    setState(() {
      codigosEscaneados.add(codigo);
      mensaje = "Código escaneado correctamente";
      mensajeExito = true;
    });

    await Future.delayed(const Duration(milliseconds: 900));
    procesandoCodigo = false;
  }

  void toggleScanner() {
    setState(() {
      escanerActivo = !escanerActivo;
    });

    if (escanerActivo) {
      controller.start();
    } else {
      controller.stop();
    }
  }

  void mostrarListaCodigos() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Icon(
                  Icons.drag_handle,
                  color: Colors.white54,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Lista de códigos",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: codigosValidos.length,
                  itemBuilder: (context, index) {
                    final codigo = codigosValidos[index];
                    final escaneado = codigosEscaneados.contains(codigo);

                    return ListTile(
                      leading: Icon(
                        escaneado
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: escaneado ? Colors.greenAccent : Colors.orange,
                        size: 20,
                      ),
                      title: Text(
                        codigo,
                        style: TextStyle(
                          color:
                              escaneado ? Colors.greenAccent : Colors.white,
                          fontSize: 14,
                          fontWeight:
                              escaneado ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildScanner() {
    return SizedBox(
      height: 180,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (escanerActivo)
              MobileScanner(
                controller: controller,
                onDetect: (capture) {
                  for (final barcode in capture.barcodes) {
                    final raw = barcode.rawValue;
                    if (raw != null) {
                      validarCodigo(raw.trim());
                      break;
                    }
                  }
                },
              )
            else
              Container(
                color: Colors.black54,
                alignment: Alignment.center,
                child: const Text(
                  "Escáner apagado",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            Container(
              margin: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.greenAccent,
                  width: 3,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSiguienteCodigo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        completo
            ? "Todos los códigos ya fueron escaneados"
            : "Escanea el código: $siguienteCodigo",
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget buildResumen() {
    final faltan = codigosValidos.length - codigosEscaneados.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.checklist, color: Colors.greenAccent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "Escaneados: ${codigosEscaneados.length}/${codigosValidos.length}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.pending_actions, color: Colors.orange),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "Pendientes: $faltan",
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: mostrarListaCodigos,
              icon: const Icon(Icons.visibility),
              label: const Text("Ver la lista"),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMensaje() {
    if (mensaje.isEmpty) return const SizedBox();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: mensajeExito
            ? Colors.green.withOpacity(0.18)
            : Colors.red.withOpacity(0.18),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: mensajeExito ? Colors.green : Colors.red,
        ),
      ),
      child: Row(
        children: [
          Icon(
            mensajeExito ? Icons.check_circle : Icons.error,
            color: mensajeExito ? Colors.greenAccent : Colors.redAccent,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              mensaje,
              style: TextStyle(
                color: mensajeExito ? Colors.greenAccent : Colors.redAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Escáner TMS"),
        backgroundColor: Colors.black,
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: toggleScanner,
            icon: Icon(escanerActivo ? Icons.pause_circle : Icons.play_circle),
          ),
          IconButton(
            onPressed: () => controller.toggleTorch(),
            icon: const Icon(Icons.flash_on),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      const FaIcon(
                        FontAwesomeIcons.barcode,
                        size: 48,
                        color: Colors.green,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "Escanea todos los códigos",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      buildSiguienteCodigo(),
                      const SizedBox(height: 16),
                      buildScanner(),
                      const SizedBox(height: 16),
                      buildResumen(),
                      const SizedBox(height: 12),
                      buildMensaje(),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: completo
                              ? () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const EmbarquesScreen(),
                                    ),
                                  );
                                }
                              : null,
                          icon: const Icon(Icons.arrow_forward),
                          label: const Text("Continuar"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey.shade800,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}