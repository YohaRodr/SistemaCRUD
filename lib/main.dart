// App de Gestion de Empleados.
// Pantalla principal con el menu para entrar a cada modulo.

import 'package:flutter/material.dart';

import 'pantallas/departamentos.dart';
import 'pantallas/cargos.dart';
import 'pantallas/empleados.dart';
import 'pantallas/asistencias.dart';
import 'pantallas/pagos.dart';
import 'pantallas/reportes.dart';

void main() {
  runApp(const MiApp());
}

class MiApp extends StatelessWidget {
  const MiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gestion de Empleados',
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const PantallaInicio(),
    );
  }
}

class PantallaInicio extends StatelessWidget {
  const PantallaInicio({super.key});

  // Nombres de los integrantes del equipo
  static const List<String> integrantes = [
    'Yohangel Rodriguez',
    'Bryan Moo',
  ];

  // Crea un boton del menu
  Widget botonMenu(BuildContext context, String titulo, IconData icono, Widget pantalla) {
    return Card(
      elevation: 3,
      child: InkWell(
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => pantalla));
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, size: 48, color: Colors.indigo),
            const SizedBox(height: 8),
            Text(titulo, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion de Empleados'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              padding: const EdgeInsets.all(12),
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              children: [
                botonMenu(context, 'Departamentos', Icons.apartment, const PantallaDepartamentos()),
                botonMenu(context, 'Cargos', Icons.work, const PantallaCargos()),
                botonMenu(context, 'Empleados', Icons.people, const PantallaEmpleados()),
                botonMenu(context, 'Asistencias', Icons.event_available, const PantallaAsistencias()),
                botonMenu(context, 'Pagos', Icons.payments, const PantallaPagos()),
                botonMenu(context, 'Reportes', Icons.bar_chart, const PantallaReportes()),
              ],
            ),
          ),
          // Tarjeta con los nombres de los integrantes
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.indigo.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.indigo, width: 2),
            ),
            child: Column(
              children: [
                const Text(
                  'DESARROLLADO POR',
                  style: TextStyle(
                    color: Colors.indigo,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 6),
                for (String nombre in integrantes)
                  Text(nombre, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
