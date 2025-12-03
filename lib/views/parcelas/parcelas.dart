import 'package:flutter/material.dart';

// --- Modelos de Datos ---

// Tipos de cultivos
enum TipoCultivo { uva, palta, maiz }

// Modelo de Parcela (Actualizado con más detalles)
class Parcela {
  final String nombre;
  final double sizeHectareas;
  final TipoCultivo cultivo;
  List<Map<String, dynamic>> historialProduccion; // Ejemplo: [{'fecha': '2025-01-15', 'cantidad': 500}]

  Parcela(this.nombre, this.sizeHectareas, this.cultivo, {List<Map<String, dynamic>>? historial})
      : historialProduccion = historial ?? [];
  
  // Método para obtener el total cosechado
  double get totalCosechado => historialProduccion.fold(0.0, (sum, item) => sum + item['cantidad']);
}

class ParcelasView extends StatefulWidget {
  const ParcelasView({super.key});

  @override
  State<ParcelasView> createState() => _ParcelasViewState();
}

class _ParcelasViewState extends State<ParcelasView> {
  // Lista de parcelas disponibles con datos iniciales
  final List<Parcela> _parcelas = [
    Parcela('Parcela Norte', 10.5, TipoCultivo.uva, historial: [{'fecha': '2024-11-01', 'cantidad': 1500.0}]),
    Parcela('Parcela Sur', 8.2, TipoCultivo.palta, historial: [{'fecha': '2024-10-20', 'cantidad': 900.0}]),
    Parcela('Parcela Central', 15.0, TipoCultivo.maiz, historial: [{'fecha': '2025-01-05', 'cantidad': 2500.0}, {'fecha': '2025-02-10', 'cantidad': 1200.0}]),
  ];

  // Parcela actualmente seleccionada
  late Parcela _parcelaSeleccionada;

  @override
  void initState() {
    super.initState();
    _parcelaSeleccionada = _parcelas.first;
  }
  
  // --- Función para mostrar el diálogo de agregar producción ---
  Future<void> _agregarProduccion(BuildContext context) async {
    TextEditingController cantidadController = TextEditingController();
    
    // Muestra un diálogo para ingresar la cantidad
    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('Añadir Cosecha a ${_parcelaSeleccionada.nombre}'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Cultivo: ${_parcelaSeleccionada.cultivo.name.toUpperCase()}'),
                const SizedBox(height: 10),
                TextField(
                  controller: cantidadController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Cantidad Cosechada (Kg/Unidades)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            ElevatedButton(
              onPressed: () {
                final double? cantidad = double.tryParse(cantidadController.text);
                if (cantidad != null && cantidad > 0) {
                  // Agrega la nueva producción al historial de la parcela
                  setState(() {
                    _parcelaSeleccionada.historialProduccion.add({
                      'fecha': DateTime.now().toIso8601String().substring(0, 10), // Fecha de hoy
                      'cantidad': cantidad,
                    });
                  });
                  Navigator.of(dialogContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('✅ Cosecha de ${cantidad}kg añadida a ${_parcelaSeleccionada.nombre}')),
                  );
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  // --- Widget de tarjeta visual para los datos ---
  Widget _buildInfoCard({required IconData icon, required String title, required String value, required Color color}) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 30, color: color),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  // --- Widget para obtener el ícono del cultivo ---
  IconData _getCultivoIcon(TipoCultivo cultivo) {
    switch (cultivo) {
      case TipoCultivo.uva:
        return Icons.grass; 
      case TipoCultivo.palta:
        return Icons.eco;
      case TipoCultivo.maiz:
        return Icons.local_florist;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Parcelas'),
        backgroundColor: Colors.lightGreen,
        foregroundColor: Colors.white,
        actions: <Widget>[
          // --- Dropdown para seleccionar la parcela en el Toolbar ---
          Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<Parcela>(
                value: _parcelaSeleccionada,
                icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                dropdownColor: Colors.lightGreen.shade50,
                style: const TextStyle(color: Colors.black, fontSize: 16),
                onChanged: (Parcela? nuevaParcela) {
                  if (nuevaParcela != null) {
                    setState(() {
                      _parcelaSeleccionada = nuevaParcela;
                    });
                  }
                },
                items: _parcelas.map<DropdownMenuItem<Parcela>>((Parcela parcela) {
                  return DropdownMenuItem<Parcela>(
                    value: parcela,
                    child: Text(parcela.nombre, style: const TextStyle(color: Colors.black)),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Resumen de ${_parcelaSeleccionada.nombre}',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.lightGreen),
              ),
              const Divider(height: 20),

              // --- Sección de Información: Tamaño y Cultivo (Visualmente Atractiva) ---
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                physics: const NeverScrollableScrollPhysics(), // Evita scroll anidado
                children: [
                  _buildInfoCard(
                    icon: Icons.square_foot,
                    title: 'Tamaño',
                    value: '${_parcelaSeleccionada.sizeHectareas} ha',
                    color: Colors.blueAccent,
                  ),
                  _buildInfoCard(
                    icon: _getCultivoIcon(_parcelaSeleccionada.cultivo),
                    title: 'Cultivo',
                    value: _parcelaSeleccionada.cultivo.name.toUpperCase(),
                    color: Colors.green,
                  ),
                  _buildInfoCard(
                    icon: Icons.agriculture,
                    title: 'Total Cosechado',
                    value: '${_parcelaSeleccionada.totalCosechado.toStringAsFixed(0)} kg',
                    color: Colors.orange,
                  ),
                ],
              ),
              
              const SizedBox(height: 30),
              
              // --- Sección de Historial de Producción ---
              const Text(
                'Historial de Producción',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              
              ..._parcelaSeleccionada.historialProduccion.reversed.map((produccion) {
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    leading: const Icon(Icons.inventory, color: Colors.lightGreen),
                    title: Text('${produccion['cantidad'].toStringAsFixed(0)} kg'),
                    subtitle: Text('Cosechado el ${produccion['fecha']}'),
                  ),
                );
              // ignore: unnecessary_to_list_in_spreads
              }).toList(),
              
              // Muestra un mensaje si no hay historial
              if (_parcelaSeleccionada.historialProduccion.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Text('Aún no hay registros de cosecha para esta parcela.'),
                  ),
                ),
            ],
          ),
        ),
      ),
      
      // --- Botón Flotante para Agregar Producción ---
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _agregarProduccion(context),
        label: const Text('Añadir Cosecha'),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.lightGreen,
        foregroundColor: Colors.white,
      ),
    );
  }
}