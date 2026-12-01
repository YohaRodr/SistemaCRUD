// CRUD de la tabla ASISTENCIAS.
// Registra si un empleado vino (Presente), llego tarde (Tardanza) o falto (Ausente).

import 'package:flutter/material.dart';

import '../base_datos.dart';
import '../utilidades.dart';

class PantallaAsistencias extends StatefulWidget {
  const PantallaAsistencias({super.key});

  @override
  State<PantallaAsistencias> createState() => _PantallaAsistenciasState();
}

class _PantallaAsistenciasState extends State<PantallaAsistencias> {
  List<Map<String, dynamic>> lista = [];

  @override
  void initState() {
    super.initState();
    cargar();
  }

  // READ con JOIN para mostrar el nombre del empleado
  Future<void> cargar() async {
    final datos = await BaseDatos.consultar('''
      SELECT a.*, e.nombre || ' ' || e.apellido AS empleado
      FROM asistencias a
      JOIN empleados e ON a.empleado_id = e.id
      ORDER BY a.fecha DESC
    ''');
    if (!mounted) return;
    setState(() => lista = datos);
  }

  Future<void> abrirFormulario([Map<String, dynamic>? item]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FormularioAsistencia(item: item)),
    );
    cargar();
  }

  // DELETE
  Future<void> eliminar(Map<String, dynamic> item) async {
    final ok = await confirmarEliminar(context, '¿Eliminar esta asistencia?');
    if (!ok) return;
    await BaseDatos.eliminar('asistencias', item['id']);
    cargar();
  }

  // Color segun el estado
  Color colorEstado(String estado) {
    if (estado == 'Presente') return Colors.green;
    if (estado == 'Tardanza') return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Asistencias')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => abrirFormulario(),
        child: const Icon(Icons.add),
      ),
      body: lista.isEmpty
          ? const Center(child: Text('No hay asistencias registradas'))
          : ListView.builder(
              itemCount: lista.length,
              itemBuilder: (context, i) {
                final item = lista[i];
                final estado = '${item['estado']}';
                return Card(
                  child: ListTile(
                    leading: Icon(Icons.circle, color: colorEstado(estado)),
                    title: Text('${item['empleado']}'),
                    subtitle: Text('${item['fecha']} - $estado'),
                    onTap: () => abrirFormulario(item),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => eliminar(item),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ---------------- FORMULARIO DE ASISTENCIA (CREATE / UPDATE) ----------------

class FormularioAsistencia extends StatefulWidget {
  final Map<String, dynamic>? item;

  const FormularioAsistencia({super.key, this.item});

  @override
  State<FormularioAsistencia> createState() => _FormularioAsistenciaState();
}

class _FormularioAsistenciaState extends State<FormularioAsistencia> {
  static const List<String> estados = ['Presente', 'Tardanza', 'Ausente'];

  int? empleadoId;
  String fecha = hoy();
  String estado = 'Presente';
  List<Map<String, dynamic>> empleados = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item != null) {
      empleadoId = item['empleado_id'];
      fecha = '${item['fecha']}';
      estado = '${item['estado']}';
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
    if (empleadoId == null) {
      mostrarMensaje(context, 'Seleccione un empleado');
      return;
    }
    final datos = {
      'empleado_id': empleadoId,
      'fecha': fecha,
      'estado': estado,
    };
    if (widget.item == null) {
      await BaseDatos.insertar('asistencias', datos);
    } else {
      await BaseDatos.actualizar('asistencias', datos, widget.item!['id']);
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item == null ? 'Nueva asistencia' : 'Editar asistencia'),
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
                  title: const Text('Fecha'),
                  subtitle: Text(fecha),
                  onTap: () async {
                    final f = await elegirFecha(context, fecha);
                    if (f != null) setState(() => fecha = f);
                  },
                ),
                const Text('Estado *'),
                DropdownButton<String>(
                  value: estado,
                  isExpanded: true,
                  items: estados
                      .map((e) => DropdownMenuItem<String>(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (valor) => setState(() => estado = valor ?? 'Presente'),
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
