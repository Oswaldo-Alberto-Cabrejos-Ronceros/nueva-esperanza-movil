import 'package:flutter/material.dart';

// Definimos los tipos de incidencia para el Dropdown
enum TipoIncidencia { riegoErroneo, fallaSensor, errorRed, damageFisico, otro }

// Asumo que tienes una clase Parcela accesible, si no, puedes usar String
class Parcela {
  final String nombre;
  Parcela(this.nombre);
}

class IncidenciasView extends StatefulWidget {
  // Lista simulada de parcelas para el selector
  final List<Parcela> parcelas;

  const IncidenciasView({super.key, required this.parcelas});

  @override
  State<IncidenciasView> createState() => _IncidenciasViewState();
}

class _IncidenciasViewState extends State<IncidenciasView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  
  // Estado para los selectores
  late Parcela _parcelaSeleccionada;
  TipoIncidencia _tipoSeleccionado = TipoIncidencia.riegoErroneo;

  // Controlador para el campo de descripción
  final TextEditingController _descripcionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _parcelaSeleccionada = widget.parcelas.first;
  }
  
  // Función que simula el envío de la incidencia
  void _enviarIncidencia() {
    if (_formKey.currentState!.validate()) {
      // ** Lógica para enviar la incidencia a un servidor / base de datos **
      
      // ignore: unused_local_variable
      final incidencia = {
        'parcela': _parcelaSeleccionada.nombre,
        'tipo': _tipoSeleccionado.name,
        'descripcion': _descripcionController.text,
        'fecha': DateTime.now().toIso8601String(),
      };

      // Limpia el formulario y notifica al usuario
      _descripcionController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Incidencia en ${_parcelaSeleccionada.nombre} reportada exitosamente. Tipo: ${_tipoSeleccionado.name}.'),
          backgroundColor: Colors.indigo,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  // Helper para mostrar texto amigable para la incidencia
  String _getTipoIncidenciaText(TipoIncidencia tipo) {
    switch (tipo) {
      case TipoIncidencia.riegoErroneo: return 'Riego Erróneo/Fuga';
      case TipoIncidencia.fallaSensor: return 'Falla de Sensor (Temp/Humedad)';
      case TipoIncidencia.errorRed: return 'Error de Conexión/Red';
      case TipoIncidencia.damageFisico: return 'Daño Físico (Tubería, cable)';
      case TipoIncidencia.otro: return 'Otro';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportar Incidencia'),
        backgroundColor: Colors.lightGreen,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text(
                'Identificación del Problema',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red),
              ),
              const Divider(height: 20),

              // --- 1. Selector de Parcela ---
              const Text('Selecciona la Parcela Afectada:', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              DropdownButtonFormField<Parcela>(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
                value: _parcelaSeleccionada,
                items: widget.parcelas.map((Parcela parcela) {
                  return DropdownMenuItem<Parcela>(
                    value: parcela,
                    child: Text(parcela.nombre),
                  );
                }).toList(),
                onChanged: (Parcela? nuevaParcela) {
                  if (nuevaParcela != null) {
                    setState(() {
                      _parcelaSeleccionada = nuevaParcela;
                    });
                  }
                },
              ),
              const SizedBox(height: 20),

              // --- 2. Selector de Tipo de Incidencia ---
              const Text('Tipo de Incidencia:', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              DropdownButtonFormField<TipoIncidencia>(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.warning),
                ),
                value: _tipoSeleccionado,
                items: TipoIncidencia.values.map((TipoIncidencia tipo) {
                  return DropdownMenuItem<TipoIncidencia>(
                    value: tipo,
                    child: Text(_getTipoIncidenciaText(tipo)),
                  );
                }).toList(),
                onChanged: (TipoIncidencia? nuevoTipo) {
                  if (nuevoTipo != null) {
                    setState(() {
                      _tipoSeleccionado = nuevoTipo;
                    });
                  }
                },
              ),
              const SizedBox(height: 20),

              // --- 3. Descripción Detallada ---
              const Text('Descripción (Detalles de la falla):', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descripcionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Ej: El sensor de humedad de la fila 3 está marcando 0%.',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, describe la incidencia.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 30),

              // --- 4. Botón de Envío ---
              ElevatedButton.icon(
                onPressed: _enviarIncidencia,
                icon: const Icon(Icons.send),
                label: const Text('Enviar Reporte de Incidencia'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}