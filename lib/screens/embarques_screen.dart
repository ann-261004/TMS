import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'tiendas.dart';

class EmbarquesScreen extends StatelessWidget {
  final String? codigoEscaneado;

  const EmbarquesScreen({super.key, this.codigoEscaneado});

  List<Map<String, dynamic>> get tiendas => [
        {
          "ruta": "01",
          "codigo": "T171",
          "nombre": "ZIBATA",
          "contenedores": 12,
          "pedidos": ["T123456", "T654321"],
          "barcode": "EMB-RT1712025-03-07",
          "lat": 20.6000,
          "lng": -100.3000,
        },
        {
          "ruta": "01",
          "codigo": "T159",
          "nombre": "REFUGIO 2",
          "contenedores": 8,
          "pedidos": ["T222222"],
          "barcode": "EMB-RT1592024-11-29",
          "lat": 20.6100,
          "lng": -100.3500,
        },
        {
          "ruta": "01",
          "codigo": "T078",
          "nombre": "REFUGIO",
          "contenedores": 20,
          "pedidos": ["T333333", "T444444"],
          "barcode": "EMB-RT0782025-01-06",
          "lat": 20.6200,
          "lng": -100.3600,
        },
        {
          "ruta": "01",
          "codigo": "T163",
          "nombre": "REFUGIO 3",
          "contenedores": 15,
          "pedidos": ["T555555"],
          "barcode": "EMB-RT1632024-11-29",
          "lat": 20.6300,
          "lng": -100.3700,
        },
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text(
          "Embarques",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: tiendas.length,
        itemBuilder: (context, i) {
          final t = tiendas[i];
          final List pedidos = (t["pedidos"] ?? []) as List;

          final bool seleccionado =
              codigoEscaneado != null && codigoEscaneado == t["barcode"];

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: seleccionado ? const Color(0xFFEAFBF0) : Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: seleccionado
                  ? Border.all(color: Colors.green, width: 2)
                  : null,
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
                if (seleccionado)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Este embarque corresponde al código escaneado",
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.storefront,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "${t["codigo"]} - ${t["nombre"]}",
                        style: const TextStyle(
                          fontSize: 17,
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
                        "Ruta ${t["ruta"]}",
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
                    const FaIcon(
                      FontAwesomeIcons.dumpster,
                      color: Colors.orange,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Número de contenedores: ${t["contenedores"]}",
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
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
                                color: Colors.black87,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TiendasScreen(
                            tiendas: tiendas,
                            indexInicial: i,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.local_shipping),
                    label: Text(
                      seleccionado
                          ? "Iniciar embarque seleccionado"
                          : "Iniciar embarque",
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          seleccionado ? Colors.orange : Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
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
}