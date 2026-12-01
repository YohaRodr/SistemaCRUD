// Pantalla de REPORTES: analiza los datos de las 5 tablas con consultas SQL
// (COUNT, SUM, GROUP BY y JOIN).

import 'package:flutter/material.dart';

import '../base_datos.dart';

class PantallaReportes extends StatefulWidget {
  const PantallaReportes({super.key});

  @override
  State<PantallaReportes> createState() => _PantallaReportesState();
}

class _PantallaReportesState extends State<PantallaReportes> {
  Map<String, dynamic> totales = {};
  List<Map<String, dynamic>> porDepartamento = [];
  List<Map<String, dynamic>> porEstado = [];
  List<Map<String, dynamic>> pagosPorEmpleado = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargar();
  }

  Future<void> cargar() async {
    // 1. Totales generales
    final t = await BaseDatos.consultar('''
      SELECT
        (SELECT COUNT(*) FROM empleados) AS empleados,
        (SELECT COUNT(*) FROM departamentos) AS departamentos,
        (SELECT IFNULL(SUM(c.salario), 0) FROM empleados e
           JOIN cargos c ON e.cargo_id = c.id) AS nomina_mensual,
        (SELECT IFNULL(SUM(monto), 0) FROM pagos) AS total_pagado
    ''');

    // 2. Cantidad de empleados por departamento
    final d = await BaseDatos.consultar('''
      SELECT d.nombre, COUNT(e.id) AS total
      FROM departamentos d
      LEFT JOIN empleados e ON e.departamento_id = d.id
      GROUP BY d.id
      ORDER BY total DESC
    ''');

    // 3. Asistencias agrupadas por estado
    final a = await BaseDatos.consultar('''
      SELECT estado, COUNT(*) AS total
      FROM asistencias
      GROUP BY estado
      ORDER BY total DESC
    ''');

    // 4. Total pagado a cada empleado
    final p = await BaseDatos.consultar('''
      SELECT e.nombre || ' ' || e.apellido AS empleado, SUM(p.monto) AS total
      FROM pagos p
      JOIN empleados e ON p.empleado_id = e.id
      GROUP BY e.id
      ORDER BY total DESC
    ''');

    if (!mounted) return;
    setState(() {
      totales = t.first;
      porDepartamento = d;
      porEstado = a;
      pagosPorEmpleado = p;
      cargando = false;
    });
  }

  // Convierte un numero a texto con 2 decimales
  String dinero(dynamic valor) => '\$${(valor as num).toStringAsFixed(2)}';

  // Tarjeta pequena con un numero grande
  Widget tarjetaDato(String titulo, String valor, IconData icono) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(icono, color: Colors.indigo),
              const SizedBox(height: 4),
              Text(valor, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text(titulo, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  // Titulo de cada seccion
  Widget titulo(String texto) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(texto, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (cargando) {
      return Scaffold(
        appBar: AppBar(title: const Text('Reportes')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final int totalEmpleados = totales['empleados'] as int;

    return Scaffold(
      appBar: AppBar(title: const Text('Reportes')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Row(
            children: [
              tarjetaDato('Empleados', '$totalEmpleados', Icons.people),
              tarjetaDato('Departamentos', '${totales['departamentos']}', Icons.apartment),
            ],
          ),
          Row(
            children: [
              tarjetaDato('Nomina mensual', dinero(totales['nomina_mensual']), Icons.account_balance),
              tarjetaDato('Total pagado', dinero(totales['total_pagado']), Icons.payments),
            ],
          ),

          // Empleados por departamento, con una barra de porcentaje
          titulo('Empleados por departamento'),
          for (final fila in porDepartamento)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${fila['nombre']}: ${fila['total']}'),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: totalEmpleados == 0 ? 0 : (fila['total'] as int) / totalEmpleados,
                    minHeight: 10,
                  ),
                ],
              ),
            ),

          titulo('Asistencias por estado'),
          if (porEstado.isEmpty) const Text('Sin asistencias registradas'),
          for (final fila in porEstado)
            ListTile(
              dense: true,
              leading: const Icon(Icons.event_note),
              title: Text('${fila['estado']}'),
              trailing: Text('${fila['total']}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),

          titulo('Total pagado por empleado'),
          if (pagosPorEmpleado.isEmpty) const Text('Sin pagos registrados'),
          for (final fila in pagosPorEmpleado)
            ListTile(
              dense: true,
              leading: const Icon(Icons.person),
              title: Text('${fila['empleado']}'),
              trailing: Text(dinero(fila['total']),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }
}
