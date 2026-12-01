// CRUD de la tabla PAGOS (nomina).
// Registra los pagos hechos a cada empleado.

import 'package:flutter/material.dart';

import '../base_datos.dart';
import '../utilidades.dart';

class PantallaPagos extends StatefulWidget {
  const PantallaPagos({super.key});

  @override
  State<PantallaPagos> createState() => _PantallaPagosState();
}

class _PantallaPagosState extends State<PantallaPagos> {
  List<Map<String, dynamic>> lista = [];

  @override
  void initState() {
    super.initState();
    cargar();
  }

  // READ con JOIN para mostrar el nombre del empleado
  Future<void> cargar() async {
    final datos = await BaseDatos.consultar('''
      SELECT p.*, e.nombre || ' ' || e.apellido AS empleado
      FROM pagos p
      JOIN empleados e ON p.empleado_id = e.id
      ORDER BY p.fecha DESC
    ''');
    if (!mounted) return;
    setState(() => lista = datos);
  }

  Future<void> abrirFormulario([Map<String, dynamic>? item]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FormularioPago(item: item)),
    );
    cargar();
  }

  // DELETE
  Future<void> eliminar(Map<String, dynamic> item) async {
    final ok = await confirmarEliminar(context, '¿Eliminar este pago?');
    if (!ok) return;
    await BaseDatos.eliminar('pagos', item['id']);
    cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pagos')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => abrirFormulario(),
        child: const Icon(Icons.add),
      ),
      body: lista.isEmpty
          ? const Center(child: Text('No hay pagos registrados'))
          : ListView.builder(
              itemCount: lista.length,
              itemBuilder: (context, i) {
                final item = lista[i];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.payments, color: Colors.green),
                    title: Text('${item['empleado']}'),
                    subtitle: Text('${item['fecha']} - ${item['concepto']}'),
                    onTap: () => abrirFormulario(item),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('\$${item['monto']}',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => eliminar(item),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ---------------- FORMULARIO DE PAGO (CREATE / UPDATE) ----------------

class FormularioPago extends StatefulWidget {
  final Map<String, dynamic>? item;

  const FormularioPago({super.key, this.item});

  @override
  State<FormularioPago> createState() => _FormularioPagoState();
}

class _FormularioPagoState extends State<FormularioPago> {
  final montoCtrl = TextEditingController();
  final conceptoCtrl = TextEditingController();
  int? empleadoId;
  String fecha = hoy();
  List<Map<String, dynamic>> empleados = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item != null) {
      empleadoId = item['empleado_id'];
      fecha = '${item['fecha']}';
      montoCtrl.text = '${item['monto']}';
      conceptoCtrl.text = '${item['concepto']}';
    }
    cargarEmpleados();
  }

  Future<void> cargarEmpleados() async {
    final datos = await BaseDatos.consultar(
        'SELECT id, nombre, apellido FROM empleados ORDER BY apellido');
    if (!mounted) return;
    setState(() {
      empleados = datos;
      cargando = false;
    });
  }

  Future<void> guardar() async {
    final monto = double.tryParse(montoCtrl.text.replaceAll(',', '.'));
    if (empleadoId == null || monto == null || conceptoCtrl.text.trim().isEmpty) {
      mostrarMensaje(context, 'Complete todos los campos con datos validos');
      return;
    }
    final datos = {
      'empleado_id': empleadoId,
      'fecha': fecha,
      'monto': monto,
      'concepto': conceptoCtrl.text.trim(),
    };
    if (widget.item == null) {
      await BaseDatos.insertar('pagos', datos);
    } else {
      await BaseDatos.actualizar('pagos', datos, widget.item!['id']);
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item == null ? 'Nuevo pago' : 'Editar pago'),
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Empleado *'),
                DropdownButton<int>(
                  value: empleadoId,
                  isExpanded: true,
                  hint: const Text('Seleccione un empleado'),
                  items: empleados
                      .map((e) => DropdownMenuItem<int>(
                            value: e['id'],
                            child: Text('${e['nombre']} ${e['apellido']}'),
                          ))
                      .toList(),
                  onChanged: (valor) => setState(() => empleadoId = valor),
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_month),
                  title: const Text('Fecha del pago'),
                  subtitle: Text(fecha),
                  onTap: () async {
                    final f = await elegirFecha(context, fecha);
                    if (f != null) setState(() => fecha = f);
                  },
                ),
                TextField(
                  controller: montoCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Monto (\$) *'),
                ),
                TextField(
                  controller: conceptoCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Concepto * (ej: Quincena, Bono)'),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: guardar,
                  icon: const Icon(Icons.save),
                  label: const Text('Guardar'),
                ),
              ],
            ),
    );
  }
}
