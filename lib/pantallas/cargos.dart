// CRUD de la tabla CARGOS.

import 'package:flutter/material.dart';

import '../base_datos.dart';
import '../utilidades.dart';

class PantallaCargos extends StatefulWidget {
  const PantallaCargos({super.key});

  @override
  State<PantallaCargos> createState() => _PantallaCargosState();
}

class _PantallaCargosState extends State<PantallaCargos> {
  List<Map<String, dynamic>> lista = [];

  @override
  void initState() {
    super.initState();
    cargar();
  }

  // READ
  Future<void> cargar() async {
    final datos = await BaseDatos.listar('cargos');
    if (!mounted) return;
    setState(() => lista = datos);
  }

  // CREATE y UPDATE
  Future<void> abrirFormulario([Map<String, dynamic>? item]) async {
    final nombreCtrl = TextEditingController(text: item?['nombre']?.toString() ?? '');
    final salarioCtrl = TextEditingController(text: item?['salario']?.toString() ?? '');

    final guardar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item == null ? 'Nuevo cargo' : 'Editar cargo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nombreCtrl,
              decoration: const InputDecoration(labelText: 'Nombre del cargo *'),
            ),
            TextField(
              controller: salarioCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Salario mensual (\$) *'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Guardar')),
        ],
      ),
    );

    if (guardar != true || !mounted) return;

    // Validar que el salario sea un numero
    final salario = double.tryParse(salarioCtrl.text.replaceAll(',', '.'));
    if (nombreCtrl.text.trim().isEmpty || salario == null) {
      mostrarMensaje(context, 'Escriba un nombre y un salario valido');
      return;
    }

    final datos = {
      'nombre': nombreCtrl.text.trim(),
      'salario': salario,
    };

    if (item == null) {
      await BaseDatos.insertar('cargos', datos);
    } else {
      await BaseDatos.actualizar('cargos', datos, item['id']);
    }
    cargar();
  }

  // DELETE
  Future<void> eliminar(Map<String, dynamic> item) async {
    final ok = await confirmarEliminar(context, '¿Eliminar el cargo "${item['nombre']}"?');
    if (!ok) return;
    try {
      await BaseDatos.eliminar('cargos', item['id']);
      cargar();
    } catch (e) {
      if (!mounted) return;
      mostrarMensaje(context, 'No se puede eliminar: hay empleados con este cargo');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cargos')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => abrirFormulario(),
        child: const Icon(Icons.add),
      ),
      body: lista.isEmpty
          ? const Center(child: Text('No hay cargos registrados'))
          : ListView.builder(
              itemCount: lista.length,
              itemBuilder: (context, i) {
                final item = lista[i];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.work, color: Colors.indigo),
                    title: Text('${item['nombre']}'),
                    subtitle: Text('Salario: \$${item['salario']}'),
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
