import 'package:flutter/material.dart';
import 'package:nueva_esperanza_riego/views/login/login.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  // Datos simulados del usuario
  final String _nombre = 'Juan';
  final String _apellido = 'Pérez';
  final String _tipoUsuario = 'Trabajador de Campo';

  // Función simulada para cerrar sesión
  void _cerrarSesion(BuildContext context) {
    // 1. Mostrar un mensaje de confirmación/éxito
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🚪 Sesión cerrada correctamente.'),
        backgroundColor: Colors.blueGrey,
      ),
    );
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (Route<dynamic> route) =>
          false, // La condición `false` elimina todas las rutas anteriores
    );
  }

  // Widget reutilizable para mostrar un ítem de información
  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.lightGreen, size: 28),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        backgroundColor: Colors.lightGreen,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // --- Icono de Usuario Grande ---
            const Center(
              child: CircleAvatar(
                radius: 60,
                backgroundColor: Colors.lightGreen,
                child: Icon(Icons.person, size: 60, color: Colors.white),
              ),
            ),
            const SizedBox(height: 30),

            // --- Información del Perfil ---
            const Text(
              'Datos Personales',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.lightGreen,
              ),
            ),
            const Divider(height: 20, thickness: 1),

            _buildInfoItem(Icons.badge, 'Nombre', _nombre),
            _buildInfoItem(Icons.text_fields, 'Apellido', _apellido),

            const SizedBox(height: 10),

            // Tipo de Usuario destacado
            _buildInfoItem(Icons.work, 'Tipo de Usuario', _tipoUsuario),

            const Spacer(), // Empuja el botón hacia abajo
            // --- Botón de Cerrar Sesión ---
            ElevatedButton.icon(
              onPressed: () => _cerrarSesion(context),
              icon: const Icon(Icons.logout),
              label: const Text(
                'Cerrar Sesión',
                style: TextStyle(fontSize: 16),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
