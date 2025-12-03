import 'package:flutter/material.dart';

// Definiciones de tipos de tratamiento
enum TipoTratamiento { fertilizante, plaguicida }
enum EstadoNecesidad { alto, bajo, noNecesita }

// 🚩 NUEVO MODELO DE DATOS ESPECÍFICO PARA ESTA VISTA 🚩
class ParcelaTratamiento {
  final String nombre;
  final EstadoNecesidad fertilizanteNecesidad;
  final EstadoNecesidad plaguicidaNecesidad;
  // El historial se mantiene mutable para registrar nuevas aplicaciones
  List<Map<String, dynamic>> historialTratamiento; 

  ParcelaTratamiento(this.nombre, {
    this.fertilizanteNecesidad = EstadoNecesidad.bajo,
    this.plaguicidaNecesidad = EstadoNecesidad.noNecesita,
    List<Map<String, dynamic>>? historial,
  }) : historialTratamiento = historial ?? [];
}


class TratamientoView extends StatefulWidget {
  const TratamientoView({super.key});

  @override
  State<TratamientoView> createState() => _TratamientoViewState();
}

class _TratamientoViewState extends State<TratamientoView> {
  // --- Datos Simulados con el nuevo modelo ---
  final List<ParcelaTratamiento> _parcelas = [
    ParcelaTratamiento('Parcela Norte', 
        fertilizanteNecesidad: EstadoNecesidad.alto,
        plaguicidaNecesidad: EstadoNecesidad.bajo,
        historial: [{'tipo': 'fertilizante', 'fecha': '2024-11-01'}]),
    ParcelaTratamiento('Parcela Sur', 
        fertilizanteNecesidad: EstadoNecesidad.noNecesita,
        plaguicidaNecesidad: EstadoNecesidad.alto,
        historial: [{'tipo': 'plaguicida', 'fecha': '2024-10-20'}]),
    ParcelaTratamiento('Parcela Central', 
        fertilizanteNecesidad: EstadoNecesidad.bajo,
        plaguicidaNecesidad: EstadoNecesidad.noNecesita),
  ];

  // El tipo del estado ahora es ParcelaTratamiento
  late ParcelaTratamiento _parcelaSeleccionada;

  @override
  void initState() {
    super.initState();
    _parcelaSeleccionada = _parcelas.first;
  }

  // --- Helpers UI (sin cambios, solo usan los enums) ---
  Color _getColorForNecesidad(EstadoNecesidad estado) {
    switch (estado) {
      case EstadoNecesidad.alto: return Colors.red.shade700;
      case EstadoNecesidad.bajo: return Colors.orange.shade700;
      case EstadoNecesidad.noNecesita: return Colors.green.shade700;
    }
  }

  String _getTextForNecesidad(EstadoNecesidad estado) {
    switch (estado) {
      case EstadoNecesidad.alto: return '¡ALTA!';
      case EstadoNecesidad.bajo: return 'Baja';
      case EstadoNecesidad.noNecesita: return 'Óptimo';
    }
  }

  // --- Función para registrar aplicación de tratamiento ---
  Future<void> _registrarAplicacion(BuildContext context, TipoTratamiento tipo) async {
    final String tipoTexto = tipo == TipoTratamiento.fertilizante ? 'Fertilizante' : 'Plaguicida';
    
    final bool? confirmar = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('Registrar Aplicación de $tipoTexto'),
          content: Text('¿Confirmas que se aplicó $tipoTexto en ${_parcelaSeleccionada.nombre} en este momento?'),
          actions: <Widget>[
            TextButton(child: const Text('Cancelar'), onPressed: () => Navigator.of(dialogContext).pop(false)),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.lightGreen),
              child: const Text('Confirmar', style: TextStyle(color: Colors.white),),
            ),
          ],
        );
      },
    );

    if (confirmar == true) {
      setState(() {
        // Registra el evento en el historial
        _parcelaSeleccionada.historialTratamiento.add({
          'tipo': tipo.name,
          'fecha': DateTime.now().toIso8601String().substring(0, 10),
        });
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Aplicación de $tipoTexto registrada.'),
          backgroundColor: Colors.lightGreen,
        ),
      );
    }
  }

  // --- Tarjeta de Resumen de Necesidad (sin cambios estructurales) ---
  Widget _buildNecesidadCard({required String title, required EstadoNecesidad estado, required IconData icon, required TipoTratamiento tipo}) {
    final color = _getColorForNecesidad(estado);
    final texto = _getTextForNecesidad(estado);
    
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 30, color: color),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: color),
                  ),
                  child: Text(
                    'Prioridad: $texto',
                    style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            
            // Mensaje de recomendación
            Text(
              estado == EstadoNecesidad.alto ? 'Se recomienda una aplicación inmediata.' : 
              estado == EstadoNecesidad.bajo ? 'Monitorear niveles y preparar la aplicación.' : 
              'Niveles óptimos. ¡Mantener monitoreo!',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 15),

            // Botón de Registro
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _registrarAplicacion(context, tipo),
                icon: const Icon(Icons.check_circle_outline),
                label: Text('Registrar Aplicación de $title'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightGreen,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Salud y Tratamiento'),
        backgroundColor: Colors.lightGreen,
        foregroundColor: Colors.white,
        actions: <Widget>[
          // --- Dropdown para seleccionar la parcela (Tipo actualizado) ---
          Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<ParcelaTratamiento>(
                value: _parcelaSeleccionada,
                icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                dropdownColor: Colors.lightGreen.shade50,
                style: const TextStyle(color: Colors.black, fontSize: 16),
                onChanged: (ParcelaTratamiento? nuevaParcela) {
                  if (nuevaParcela != null) {
                    setState(() {
                      _parcelaSeleccionada = nuevaParcela;
                    });
                  }
                },
                items: _parcelas.map<DropdownMenuItem<ParcelaTratamiento>>((ParcelaTratamiento parcela) {
                  return DropdownMenuItem<ParcelaTratamiento>(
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
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Necesidad de Tratamiento: ${_parcelaSeleccionada.nombre}',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.lightGreen.shade700),
            ),
            const Divider(height: 20),

            // Tarjeta de Fertilizante
            _buildNecesidadCard(
              title: 'Fertilizante',
              estado: _parcelaSeleccionada.fertilizanteNecesidad,
              icon: Icons.grass,
              tipo: TipoTratamiento.fertilizante,
            ),
            
            // Tarjeta de Plaguicida
            _buildNecesidadCard(
              title: 'Plaguicida',
              estado: _parcelaSeleccionada.plaguicidaNecesidad,
              icon: Icons.pest_control,
              tipo: TipoTratamiento.plaguicida,
            ),
            
            const SizedBox(height: 20),
            
            // Historial de Aplicaciones
            const Text(
              'Historial de Aplicaciones',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            // Se usa el operador spread (...) para expandir la lista de ListTile en la lista de Widget
            ..._parcelaSeleccionada.historialTratamiento.reversed.map((tratamiento) {
              final esFertilizante = tratamiento['tipo'] == TipoTratamiento.fertilizante.name;
              return ListTile(
                leading: Icon(
                  esFertilizante ? Icons.compost : Icons.bug_report,
                  color: esFertilizante ? Colors.green : Colors.brown,
                ),
                title: Text('${esFertilizante ? 'Fertilizante' : 'Plaguicida'} aplicado'),
                subtitle: Text('Fecha: ${tratamiento['fecha']}'),
              );
            }).toList(),
            
            if (_parcelaSeleccionada.historialTratamiento.isEmpty)
              const Center(child: Padding(
                padding: EdgeInsets.all(10.0),
                child: Text('No hay tratamientos registrados para esta parcela.'),
              )),
          ],
        ),
      ),
    );
  }
}