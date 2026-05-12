import 'dart:io';

import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/api_service.dart';

class TiendasScreen extends StatefulWidget {
  final Map? embarque;
  final List<Map<String, dynamic>>? tiendas;
  final int indexInicial;

  const TiendasScreen({
    super.key,
    this.embarque,
    this.tiendas,
    this.indexInicial = 0,
  });

  @override
  State<TiendasScreen> createState() => _TiendasScreenState();
}

class _TiendasScreenState extends State<TiendasScreen> {
  late List<Map<String, dynamic>> entregas;
  late int entregaActual;

  String estado = "Pendiente";

  bool tiendaCerrada = false;
  bool logisticaRespondida = false;
  bool huboLogistica = false;

  File? fotoTienda;
  final ImagePicker picker = ImagePicker();

  Map<String, dynamic> get entrega => entregas[entregaActual];

  @override
  void initState() {
    super.initState();

    if (widget.tiendas != null && widget.tiendas!.isNotEmpty) {
      entregas = widget.tiendas!;
      entregaActual = widget.indexInicial;
    } else if (widget.embarque != null) {
      entregas = [Map<String, dynamic>.from(widget.embarque!)];
      entregaActual = 0;
    } else {
      entregas = [];
      entregaActual = 0;
    }
  }

  void reiniciarEstadoEntrega() {
    estado = "Pendiente";
    tiendaCerrada = false;
    logisticaRespondida = false;
    huboLogistica = false;
    fotoTienda = null;
  }

  void mostrarNotificacionArriba({
    required String titulo,
    required String mensaje,
    Color color = Colors.green,
    IconData icono = Icons.check_circle,
  }) {
    final overlay = Overlay.of(context);

    final entry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + 12,
        left: 16,
        right: 16,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.20),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(icono, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        mensaje,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    overlay.insert(entry);

    Future.delayed(const Duration(seconds: 3), () {
      if (entry.mounted) entry.remove();
    });
  }

  Future<void> tomarFoto() async {
    final XFile? image = await picker.pickImage(source: ImageSource.camera);

    if (image != null) {
      setState(() {
        fotoTienda = File(image.path);
        tiendaCerrada = true;
        logisticaRespondida = true;
        huboLogistica = false;
        estado = "Finalizado";
      });

      await enviarNotificacionFinalizado();
    }
  }

  Future<void> preguntarAbrirMapa() async {
    final bool? abrir = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text("Abrir ubicación"),
          content: const Text(
            "¿Quieres abrir la ubicación de esta entrega?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("No"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              child: const Text("Sí"),
            ),
          ],
        );
      },
    );

    if (abrir == true) {
      abrirOpcionesMapa();
    }
  }

  void abrirOpcionesMapa() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Abrir ubicación con",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  ListTile(
                    leading: const Icon(Icons.map, color: Colors.green),
                    title: const Text("Google Maps"),
                    subtitle: const Text("Abrir en Google Maps"),
                    onTap: () {
                      Navigator.pop(context);
                      abrirGoogleMaps();
                    },
                  ),

                  ListTile(
                    leading: const Icon(Icons.navigation, color: Colors.blue),
                    title: const Text("Waze"),
                    subtitle: const Text("Abrir en Waze"),
                    onTap: () {
                      Navigator.pop(context);
                      abrirWaze();
                    },
                  ),

                  ListTile(
                    leading: const Icon(Icons.location_on, color: Colors.black),
                    title: const Text("Mapas"),
                    subtitle: const Text("Abrir con app de mapas disponible"),
                    onTap: () {
                      Navigator.pop(context);
                      abrirSelectorAndroid();
                    },
                  ),

                  ListTile(
                    leading: const Icon(Icons.directions_car, color: Colors.orange),
                    title: const Text("Uber / Uber Driver"),
                    subtitle: const Text("Abrir si está disponible"),
                    onTap: () {
                      Navigator.pop(context);
                      abrirSelectorAndroid();
                    },
                  ),

                  ListTile(
                    leading: const Icon(Icons.local_taxi, color: Colors.purple),
                    title: const Text("InDrive"),
                    subtitle: const Text("Abrir si está disponible"),
                    onTap: () {
                      Navigator.pop(context);
                      abrirSelectorAndroid();
                    },
                  ),

                  ListTile(
                    leading: const Icon(Icons.explore, color: Colors.teal),
                    title: const Text("HERE WeGo"),
                    subtitle: const Text("Abrir si está disponible"),
                    onTap: () {
                      Navigator.pop(context);
                      abrirSelectorAndroid();
                    },
                  ),

                  ListTile(
                    leading: const Icon(Icons.apps, color: Colors.deepOrange),
                    title: const Text("Elegir otra app"),
                    subtitle: const Text("Mostrar apps compatibles instaladas"),
                    onTap: () {
                      Navigator.pop(context);
                      abrirSelectorAndroid();
                    },
                  ),

                  const Divider(),

                  ListTile(
                    leading: const Icon(Icons.close, color: Colors.red),
                    title: const Text("Cancelar"),
                    onTap: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> abrirGoogleMaps() async {
    final lat = entrega["lat"];
    final lng = entrega["lng"];

    if (lat == null || lng == null) {
      mostrarNotificacionArriba(
        titulo: "Sin ubicación",
        mensaje: "Esta entrega no tiene coordenadas",
        color: Colors.red,
        icono: Icons.location_off,
      );
      return;
    }

    final url = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$lat,$lng",
    );

    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  Future<void> abrirWaze() async {
    final lat = entrega["lat"];
    final lng = entrega["lng"];

    if (lat == null || lng == null) {
      mostrarNotificacionArriba(
        titulo: "Sin ubicación",
        mensaje: "Esta entrega no tiene coordenadas",
        color: Colors.red,
        icono: Icons.location_off,
      );
      return;
    }

    final url = Uri.parse(
      "https://waze.com/ul?ll=$lat,$lng&navigate=yes",
    );

    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  Future<void> abrirSelectorAndroid() async {
    final nombre = entrega["nombre"]?.toString() ?? "Entrega";
    final lat = entrega["lat"];
    final lng = entrega["lng"];

    if (lat == null || lng == null) {
      mostrarNotificacionArriba(
        titulo: "Sin ubicación",
        mensaje: "Esta entrega no tiene coordenadas",
        color: Colors.red,
        icono: Icons.location_off,
      );
      return;
    }

    final intent = AndroidIntent(
      action: "android.intent.action.VIEW",
      data: "geo:$lat,$lng?q=$lat,$lng($nombre)",
    );

    await intent.launchChooser("Abrir ubicación con");
  }

  Future<void> enviarNotificacionInicio() async {
    final List pedidos = (entrega["pedidos"] ?? []) as List;
    final folios = pedidos.join(",");

    final resultado = await ApiService.enviarNotificacion(
      tienda: entrega["codigo"].toString(),
      mensaje: "Tu entrega está en camino",
      folios: folios,
      entregado: 0,
    );

    if (!mounted) return;

    if (resultado["ok"]) {
      mostrarNotificacionArriba(
        titulo: "Tránsito iniciado",
        mensaje: "La entrega ya está en camino",
        color: Colors.green,
        icono: Icons.local_shipping,
      );
    } else {
      mostrarNotificacionArriba(
        titulo: "Error",
        mensaje: "No se pudo enviar la notificación",
        color: Colors.red,
        icono: Icons.error,
      );
    }
  }

  Future<void> enviarNotificacionFinalizado() async {
    final List pedidos = (entrega["pedidos"] ?? []) as List;
    final folios = pedidos.join(",");

    final resultado = await ApiService.enviarNotificacion(
      tienda: entrega["codigo"].toString(),
      mensaje: "Tu entrega fue finalizada",
      folios: folios,
      entregado: 1,
    );

    if (!mounted) return;

    if (resultado["ok"]) {
      mostrarNotificacionArriba(
        titulo: "Entrega finalizada",
        mensaje: "La entrega fue completada correctamente",
        color: Colors.blue,
        icono: Icons.task_alt,
      );
    } else {
      mostrarNotificacionArriba(
        titulo: "Error",
        mensaje: "No se pudo enviar la notificación final",
        color: Colors.red,
        icono: Icons.error,
      );
    }
  }

  Future<void> preguntarLogisticaInversa() async {
    final bool? respuesta = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text("Logística inversa"),
          content: const Text("¿Recolectaste logística inversa?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("No"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
              child: const Text("Sí"),
            ),
          ],
        );
      },
    );

    if (respuesta == null) return;

    setState(() {
      logisticaRespondida = true;
      huboLogistica = respuesta;
    });
  }

  Future<void> finalizarEntrega() async {
    setState(() {
      estado = "Finalizado";
    });

    await enviarNotificacionFinalizado();
  }

  void siguienteEntrega() {
    if (entregaActual < entregas.length - 1) {
      setState(() {
        entregaActual++;
        reiniciarEstadoEntrega();
      });
    } else {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: const Text("Ruta terminada"),
            content: const Text("Ya no hay más entregas pendientes."),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: const Text("Finalizar"),
              ),
            ],
          );
        },
      );
    }
  }

  Color colorEstado() {
    switch (estado) {
      case "En tránsito":
        return Colors.blue;
      case "Llegué":
        return Colors.orange;
      case "Descargando":
        return Colors.deepPurple;
      case "Descargado":
        return Colors.teal;
      case "Finalizado":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData iconoEstado() {
    switch (estado) {
      case "En tránsito":
        return Icons.local_shipping;
      case "Llegué":
        return Icons.location_on;
      case "Descargando":
        return Icons.inventory_2;
      case "Descargado":
        return Icons.check_circle;
      case "Finalizado":
        return Icons.task_alt;
      default:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (entregas.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text("No hay entregas disponibles"),
        ),
      );
    }

    final List pedidos = (entrega["pedidos"] ?? []) as List;
    final int numeroEntrega = entregaActual + 1;
    final bool esUltimaEntrega = entregaActual == entregas.length - 1;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: Text("Entrega $numeroEntrega"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Entrega $numeroEntrega",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 14),

              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.local_shipping,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${entrega["codigo"]} - ${entrega["nombre"]}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      'Ruta ${entrega["ruta"]}',
                      style: const TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              Row(
                children: [
                  const Icon(
                    Icons.inventory_2_rounded,
                    color: Colors.orange,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Número de contenedores: ${entrega["contenedores"] ?? 0}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FD),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.receipt_long,
                          color: Colors.green,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          "Pedidos",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: pedidos.map((pedido) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: Colors.green.withOpacity(0.25),
                            ),
                          ),
                          child: Text(
                            pedido.toString(),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: colorEstado().withOpacity(0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(iconoEstado(), color: colorEstado()),
                    const SizedBox(width: 8),
                    Text(
                      "Estado: $estado",
                      style: TextStyle(
                        color: colorEstado(),
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              if (estado == "Pendiente")
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await enviarNotificacionInicio();

                      if (!mounted) return;

                      setState(() {
                        estado = "En tránsito";
                      });

                      await preguntarAbrirMapa();
                    },
                    icon: const Icon(Icons.local_shipping),
                    label: const Text("Iniciar tránsito"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),

              if (estado == "En tránsito") ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        estado = "Llegué";
                      });
                    },
                    icon: const Icon(Icons.location_on),
                    label: const Text("Finalizar tránsito"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],

              if (estado == "Llegué") ...[
                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: tomarFoto,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text("Tienda cerrada"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        estado = "Descargando";
                      });
                    },
                    icon: const Icon(Icons.inventory_2),
                    label: const Text("Iniciar descarga"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],

              if (estado == "Descargando") ...[
                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        estado = "Descargado";
                      });
                    },
                    icon: const Icon(Icons.check_circle),
                    label: const Text("Finalizar descarga"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],

              if (estado == "Descargado") ...[
                const SizedBox(height: 12),

                if (!logisticaRespondida)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: preguntarLogisticaInversa,
                      icon: const Icon(Icons.assignment_return),
                      label: const Text("Responder logística inversa"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),

                if (logisticaRespondida) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: huboLogistica
                          ? Colors.orange.withOpacity(0.12)
                          : Colors.grey.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          huboLogistica ? Icons.check_circle : Icons.cancel,
                          color: huboLogistica ? Colors.orange : Colors.grey,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            huboLogistica
                                ? "Sí recolectaste logística inversa"
                                : "No recolectaste logística inversa",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: huboLogistica
                                  ? Colors.orange
                                  : Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: finalizarEntrega,
                      icon: const Icon(Icons.task_alt),
                      label: const Text("Finalizar entrega"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ],

              if (estado == "Finalizado") ...[
                const SizedBox(height: 12),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: huboLogistica
                        ? Colors.orange.withOpacity(0.12)
                        : Colors.grey.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        huboLogistica ? Icons.check_circle : Icons.cancel,
                        color: huboLogistica ? Colors.orange : Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          tiendaCerrada
                              ? "Tienda cerrada: no hubo logística inversa"
                              : huboLogistica
                                  ? "Sí recolectaste logística inversa"
                                  : "No recolectaste logística inversa",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color:
                                huboLogistica ? Colors.orange : Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: siguienteEntrega,
                    icon: Icon(
                      esUltimaEntrega
                          ? Icons.flag_circle
                          : Icons.arrow_forward,
                    ),
                    label: Text(
                      esUltimaEntrega ? "Terminar ruta" : "Siguiente entrega",
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          esUltimaEntrega ? Colors.black87 : Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],

              if (fotoTienda != null) ...[
                const SizedBox(height: 18),
                const Text(
                  "Foto de evidencia",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(
                    fotoTienda!,
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}