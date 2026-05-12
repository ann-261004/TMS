import 'package:flutter/material.dart';

class EmbarquesPantalla extends StatelessWidget {
  const EmbarquesPantalla({super.key});
  //Para obtener el color de estado del embarque
  Color obtenerEstado(String status) {
  switch (status) {
    case "En proceso":
      return Colors.blue;
    case "Entregado":
      return Colors.green;
    case "Tienda cerrada":
      return Colors.red;
    case "Pendiente":
      return Colors.orange;
    default:
      return Colors.grey;
  }
}
  @override
  Widget build(BuildContext context) {

    final pedidos = [
      {
        "id": "EMB-001012",
        "ruta": "5",
        "tienda": "Soriana 04",
        "ubicacion": "Av. Constituyentes",
        "status": "Entregado",
        "button": "Ver Ruta"
      },
      {
        "id": "EMB-000111",
        "ruta": "F9",
        "tienda": "Chedraui",
        "ubicacion": "Av. Constituyentes",
        "status": "Tienda cerrada",
        "button": "Ver Ruta"
      },
      {
        "id": "EMB-000345",
        "ruta": "Norte 3",
        "tienda": "Walmart 01",
        "ubicacion": "Av. Constituyentes",
        "status": "Pendiente",
        "button": "Ver Ruta"
      },
      {
        "id": "EMB-000346",
        "ruta": "Centro 1",
        "tienda": "Aurrera 02",
        "ubicacion": "Av. Reforma",
        "status": "En proceso",
        "button": "Continuar"
      }
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mis Embarques"),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: pedidos.length,
        itemBuilder: (context, index) {
          final shipment = pedidos[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Row(
                    children: [
                      const Icon(Icons.local_shipping, size: 28, color: Color.fromARGB(255, 4, 81, 7)),
                      const SizedBox(width: 8),
                      Text(
                        shipment["id"].toString(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      const Icon(Icons.route, color: Color.fromARGB(255, 91, 101, 109)),
                      const SizedBox(width: 8),
                      Text(
                        "Ruta: ${shipment["ruta"]}",
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  Row(
                    children: [
                      const Icon(Icons.store, color: Color.fromARGB(255, 11, 91, 250)),
                      const SizedBox(width: 8),
                      Text(
                        "${shipment["tienda"]} tiendas",
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  Row(
                    children: [
                      const Icon(Icons.place, color: Color.fromARGB(255, 209, 0, 0)),
                      const SizedBox(width: 8),
                      Text(
                        "Ubicacion: ${shipment["ubicacion"]}",
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: obtenerEstado(shipment["status"].toString()),
                      ),
                      const SizedBox(width: 8),
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                          ),
                          children: [
                            const TextSpan(text: "Estado: "),
                            TextSpan(
                              text: shipment["status"].toString(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: obtenerEstado(shipment["status"].toString()),
                              ),
                            ),
                          ],
                        ),
                      )
                                          ],
                  ),

                  const SizedBox(height: 14),

                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.map),
                      label: Text(
                        shipment["button"].toString(),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  )
                ],
              )
            ),
          );
        },
      ),
    );
  }
}