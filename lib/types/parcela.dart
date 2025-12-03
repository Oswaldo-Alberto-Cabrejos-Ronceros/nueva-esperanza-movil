import 'package:nueva_esperanza_riego/views/parcelas/parcelas.dart';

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