import 'package:flutter/material.dart';
import 'package:nueva_esperanza_riego/views/dashboard/dashboard_view.dart'
    hide Parcela;
import 'package:nueva_esperanza_riego/views/incidencias/incidencias.dart';
import 'package:nueva_esperanza_riego/views/parcelas/parcelas.dart'
    hide Parcela;
import 'package:nueva_esperanza_riego/views/profile/profile.dart';
import 'package:nueva_esperanza_riego/views/tratamiento/tratamiento.dart';

final List<Parcela> _listaParcelasDisponibles = [
  Parcela('Parcela Norte'),
  Parcela('Parcela Sur'),
  Parcela('Parcela Central'),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // Lista de widgets para las pestañas
  final List<Widget> _widgetOptions = <Widget>[
    const MonitoreoParcelasView(), // Opción 0: Inicio (Dashboard)
    const ParcelasView(), // Opción 1,
    IncidenciasView(parcelas: _listaParcelasDisponibles),
    const TratamientoView(),
    const ProfileView(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva Esperanza'),
        backgroundColor: Colors.lightGreen,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),

      // Contenido de la vista seleccionada (Dashboard o Placeholder)
      body: _widgetOptions.elementAt(_selectedIndex),

      // Barra de Navegación Inferior
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Parcelas'),
          BottomNavigationBarItem(
            // ¡NUEVO ÍCONO Y ETIQUETA!
            icon: Icon(Icons.report_problem),
            label: 'Incidencia',
          ),
          BottomNavigationBarItem(
            // ¡NUEVO ÍCONO Y ETIQUETA!
            icon: Icon(Icons.spa),
            label: 'Tratamiento',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor:
            Colors.lightGreen, // Color del ícono y texto seleccionado
        onTap: _onItemTapped,
        unselectedItemColor: Colors.grey.shade600,
        unselectedLabelStyle: TextStyle(color: Colors.grey.shade600),
        showUnselectedLabels: true,
      ),
    );
  }
}
