import 'package:flutter/material.dart';
import 'package:nueva_esperanza_riego/views/login/login.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nueva Esperanza App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Definimos un color primario para toda la aplicación
        primarySwatch: Colors.lightGreen,
        colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.lightGreen),
        useMaterial3: true,
      ),
      // Configuramos LoginScreen como la pantalla de inicio
      home: const LoginScreen(), 
    );
  }
}