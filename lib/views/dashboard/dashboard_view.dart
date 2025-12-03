import 'package:flutter/material.dart';

// Modelo simple de datos para una parcela
class Parcela {
  final String nombre;
  final double temperatura;
  final double humedad;
  final String ultimoRiego;
  final bool alertaTemp;
  final bool alertaHumedad;

  Parcela(this.nombre, this.temperatura, this.humedad, this.ultimoRiego,
      {this.alertaTemp = false, this.alertaHumedad = false});
}

class MonitoreoParcelasView extends StatefulWidget {
  const MonitoreoParcelasView({super.key});

  @override
  State<MonitoreoParcelasView> createState() => _MonitoreoParcelasViewState();
}

class _MonitoreoParcelasViewState extends State<MonitoreoParcelasView> {
  // Lista de parcelas disponibles
  final List<Parcela> _parcelas = [
    Parcela('Parcela A', 25.5, 60.2, 'Hace 2 días'),
    Parcela('Parcela B', 18.1, 45.8, 'Hoy', alertaTemp: true),
    Parcela('Parcela C', 30.7, 75.0, 'Hace 5 horas', alertaHumedad: true),
  ];

  // Parcela actualmente seleccionada
  late Parcela _parcelaSeleccionada;

  @override
  void initState() {
    super.initState();
    // Inicializa con la primera parcela de la lista
    _parcelaSeleccionada = _parcelas.first;
  }

  // --- Widget para mostrar los datos de la parcela seleccionada ---
  Widget _buildDatosParcela(Parcela parcela) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Título de la sección de datos
          const Text(
            '📊 Datos Actuales',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const Divider(),
          // Información de Temperatura
          ListTile(
            leading: const Icon(Icons.thermostat, color: Colors.red),
            title: const Text('Temperatura'),
            trailing: Text(
              '${parcela.temperatura}°C',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          // Información de Humedad
          ListTile(
            leading: const Icon(Icons.water_drop, color: Colors.blue),
            title: const Text('Humedad del suelo'),
            trailing: Text(
              '${parcela.humedad}%',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          // Información de Último Riego
          ListTile(
            leading: const Icon(Icons.access_time, color: Colors.green),
            title: const Text('Último Riego'),
            trailing: Text(
              parcela.ultimoRiego,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // --- Widget para mostrar las alertas ---
  Widget _buildAlertas(Parcela parcela) {
    List<Widget> alertas = [];

    // Alerta de Baja Temperatura
    if (parcela.alertaTemp) {
      alertas.add(
        Card(
          color: Colors.orange.shade100,
          margin: const EdgeInsets.only(bottom: 8.0),
          child: const ListTile(
            leading: Icon(Icons.warning, color: Colors.orange),
            title: Text('ALERTA: Baja Temperatura'),
            subtitle: Text('La temperatura está fuera del rango óptimo.'),
          ),
        ),
      );
    }

    // Alerta de Baja Humedad
    if (parcela.alertaHumedad) {
      alertas.add(
        Card(
          color: Colors.red.shade100,
          margin: const EdgeInsets.only(bottom: 8.0),
          child: const ListTile(
            leading: Icon(Icons.error, color: Colors.red),
            title: Text('ALERTA: Baja Humedad Crítica'),
            subtitle: Text('¡Se requiere riego inmediato!'),
          ),
        ),
      );
    }

    if (alertas.isEmpty) {
      alertas.add(
        const Card(
          color: Colors.greenAccent,
          child: ListTile(
            leading: Icon(Icons.check_circle, color: Colors.green),
            title: Text('Todo en orden'),
            subtitle: Text('No hay alertas activas para esta parcela.'),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '⚠️ Alertas y Estado',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const Divider(),
          ...alertas, // Spread operator para añadir la lista de widgets
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitoreo Agrícola', style: TextStyle(color: Colors.white),),
        backgroundColor: Colors.lightGreen,
        actions: <Widget>[
          // --- Dropdown para seleccionar la parcela ---
          Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<Parcela>(
                value: _parcelaSeleccionada,
                icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                iconEnabledColor: Colors.white,
                dropdownColor: Colors.lightGreen.shade50,
                style: const TextStyle(color: Colors.black, fontSize: 16),
                onChanged: (Parcela? nuevaParcela) {
                  // Actualiza el estado al seleccionar una nueva parcela
                  if (nuevaParcela != null) {
                    setState(() {
                      _parcelaSeleccionada = nuevaParcela;
                    });
                  }
                },
                items: _parcelas.map<DropdownMenuItem<Parcela>>((Parcela parcela) {
                  return DropdownMenuItem<Parcela>(
                    value: parcela,
                    child: Text(parcela.nombre),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView( // Permite hacer scroll si el contenido es largo
        child: Column(
          children: <Widget>[
            // 1. Sección de Datos
            _buildDatosParcela(_parcelaSeleccionada),
            const Divider(thickness: 5, indent: 16, endIndent: 16),
            // 2. Sección de Alertas
            _buildAlertas(_parcelaSeleccionada),
          ],
        ),
      ),
    );
  }
}