// CRUD de la tabla EMPLEADOS.
// Cada empleado pertenece a un departamento y tiene un cargo (llaves foraneas).

import 'package:flutter/material.dart';

import '../base_datos.dart';
import '../utilidades.dart';

class PantallaEmpleados extends StatefulWidget {
  const PantallaEmpleados({super.key});

  @override
  State<PantallaEmpleados> createState() => _PantallaEmpleadosState();
}

class _PantallaEmpleadosState extends State<PantallaEmpleados> {
  List<Map<String, dynamic>> lista = [];

  @override
  void initState() {
    super.initState();
    cargar();
  }

  // READ con JOIN para mostrar el nombre del departamento y del cargo
  Future<void> cargar() async {
    final datos = await BaseDatos.consultar('''
      SELECT e.*, d.nombre AS departamento, c.nombre AS cargo
      FROM empleados e
      JOIN departamentos d ON e.departamento_id = d.id
      JOIN cargos c ON e.cargo_id = c.id
      ORDER BY e.apellido
    ''');
    if (!mounted) return;
    setState(() => lista = datos);
  }

  // Abre el formulario (nuevo o editar) y al volver recarga la lista
  Future<void> abrirFormulario([Map<String, dynamic>? item]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FormularioEmpleado(item: item)),
    );
    cargar();
  }

  // DELETE (tambien borra sus asistencias y pagos por el ON DELETE CASCADE)
  Future<void> eliminar(Map<String, dynamic> item) async {
    final ok = await confirmarEliminar(
      context,
      '¿Eliminar a ${item['nombre']} ${item['apellido']}?\n'
      'Tambien se borraran sus asistencias y pagos.',
    );
    if (!ok) return;
    await BaseDatos.eliminar('empleados', item['id']);
    cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Empleados')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => abrirFormulario(),
        child: const Icon(Icons.person_add),
      ),
      body: lista.isEmpty
          ? const Center(child: Text('No hay empleados registrados'))
          : ListView.builder(
              itemCount: lista.length,
              itemBuilder: (context, i) {
                final item = lista[i];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text('${item['nombre']} ${item['apellido']}'),
                    subtitle: Text(
                      'C.I: ${item['cedula']}\n'
                      '${item['cargo']} - ${item['departamento']}',
                    ),
                    isThreeLine: true,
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

// ---------------- FORMULARIO DE EMPLEADO (CREATE / UPDATE) ----------------

class FormularioEmpleado extends StatefulWidget {
  final Map<String, dynamic>? item; // null = nuevo empleado

  const FormularioEmpleado({super.key, this.item});

  @override
  State<FormularioEmpleado> createState() => _FormularioEmpleadoState();
}

class _FormularioEmpleadoState extends State<FormularioEmpleado> {
  final nombreCtrl = TextEditingController();
  final apellidoCtrl = TextEditingController();
  final cedulaCtrl = TextEditingController();
  final telefonoCtrl = TextEditingController();
  String fechaIngreso = hoy();
  int? departamentoId;
  int? cargoId;

  // Listas para los menus desplegables
  List<Map<String, dynamic>> departamentos = [];
  List<Map<String, dynamic>> cargos = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    // Si viene un empleado, llenamos el formulario con sus datos
    final item = widget.item;
    if (item != null) {
      nombreCtrl.text = '${item['nombre']}';
      apellidoCtrl.text = '${item['apellido']}';
      cedulaCtrl.text = '${item['cedula']}';
      telefonoCtrl.text = item['telefono']?.toString() ?? '';
      fechaIngreso = '${item['fecha_ingreso']}';
      departamentoId = item['departamento_id'];
      cargoId = item['cargo_id'];
    }
    cargarListas();
  }

  Future<void> cargarListas() async {
    final d = await BaseDatos.listar('departamentos');
    final c = await BaseDatos.listar('cargos');
    if (!mounted) return;
    setState(() {
      departamentos = d;
      cargos = c;
      cargando = false;
    });
  }

  Future<void> guardar() async {
    // Validar campos obligatorios
    if (nombreCtrl.text.trim().isEmpty ||
        apellidoCtrl.text.trim().isEmpty ||
        cedulaCtrl.text.trim().isEmpty ||
        departamentoId == null ||
        cargoId == null) {
      mostrarMensaje(context, 'Complete todos los campos obligatorios (*)');
      return;
    }

    final datos = {
      'nombre': nombreCtrl.text.trim(),
      'apellido': apellidoCtrl.text.trim(),
      'cedula': cedulaCtrl.text.trim(),
      'telefono': textoOpcional(telefonoCtrl.text),
      'fecha_ingreso': fechaIngreso,
      'departamento_id': departamentoId,
      'cargo_id': cargoId,
    };

    try {
      if (widget.item == null) {
        await BaseDatos.insertar('empleados', datos);
      } else {
        await BaseDatos.actualizar('empleados', datos, widget.item!['id']);
      }
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      // La cedula es UNIQUE: no se puede repetir
      if (!mounted) return;
      mostrarMensaje(context, 'Ya existe un empleado con esa cedula');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item == null ? 'Nuevo empleado' : 'Editar empleado'),
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: nombreCtrl,
                  decoration: const InputDecoration(labelText: 'Nombre *'),
                ),
                TextField(
                  controller: apellidoCtrl,
                  decoration: const InputDecoration(labelText: 'Apellido *'),
                ),
                TextField(
                  controller: cedulaCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Cedula *'),
                ),
                TextField(
                  controller: telefonoCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Telefono'),
                ),
                const SizedBox(height: 16),

                // Fecha de ingreso con calendario
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_month),
                  title: const Text('Fecha de ingreso'),
                  subtitle: Text(fechaIngreso),
                  onTap: () async {
                    final f = await elegirFecha(context, fechaIngreso);
                    if (f != null) setState(() => fechaIngreso = f);
                  },
                ),

                // Menu desplegable de departamentos
                const Text('Departamento *'),
                DropdownButton<int>(
                  value: departamentoId,
                  isExpanded: true,
                  hint: const Text('Seleccione un departamento'),
                  items: departamentos
                      .map((d) => DropdownMenuItem<int>(
                            value: d['id'],
                            child: Text('${d['nombre']}'),
                          ))
                      .toList(),
                  onChanged: (valor) => setState(() => departamentoId = valor),
                ),
                const SizedBox(height: 16),

                // Menu desplegable de cargos
                const Text('Cargo *'),
                DropdownButton<int>(
                  value: cargoId,
                  isExpanded: true,
                  hint: const Text('Seleccione un cargo'),
                  items: cargos
                      .map((c) => DropdownMenuItem<int>(
                            value: c['id'],
                            child: Text('${c['nombre']} (\$${c['salario']})'),
                          ))
                      .toList(),
                  onChanged: (valor) => setState(() => cargoId = valor),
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
