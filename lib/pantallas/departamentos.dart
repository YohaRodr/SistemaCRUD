// CRUD de la tabla DEPARTAMENTOS.

import 'package:flutter/material.dart';

import '../base_datos.dart';
import '../utilidades.dart';

class PantallaDepartamentos extends StatefulWidget {
  const PantallaDepartamentos({super.key});

  @override
  State<PantallaDepartamentos> createState() => _PantallaDepartamentosState();
}

class _PantallaDepartamentosState extends State<PantallaDepartamentos> {
  List<Map<String, dynamic>> lista = [];

  @override
  void initState() {
    super.initState();
    cargar();
  }

  // READ: lee todos los departamentos
  Future<void> cargar() async {
    final datos = await BaseDatos.listar('departamentos');
    if (!mounted) return;
    setState(() => lista = datos);
  }

  // CREATE y UPDATE: si item es null crea uno nuevo, si no, lo edita
  Future<void> abrirFormulario([Map<String, dynamic>? item]) async {
    final nombreCtrl = TextEditingController(text: item?['nombre']?.toString() ?? '');
    final descripcionCtrl = TextEditingController(text: item?['descripcion']?.toString() ?? '');

    final guardar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item == null ? 'Nuevo departamento' : 'Editar departamento'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nombreCtrl,
              decoration: const InputDecoration(labelText: 'Nombre *'),
            ),
            TextField(
              controller: descripcionCtrl,
              decoration: const InputDecoration(labelText: 'Descripcion'),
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

    if (nombreCtrl.text.trim().isEmpty) {
      mostrarMensaje(context, 'El nombre es obligatorio');
      return;
    }

    final datos = {
      'nombre': nombreCtrl.text.trim(),
      'descripcion': textoOpcional(descripcionCtrl.text),
    };

    if (item == null) {
      await BaseDatos.insertar('departamentos', datos);
    } else {
      await BaseDatos.actualizar('departamentos', datos, item['id']);
    }
    cargar();
  }

  // DELETE
  Future<void> eliminar(Map<String, dynamic> item) async {
    final ok = await confirmarEliminar(context, '¿Eliminar el departamento "${item['nombre']}"?');
    if (!ok) return;
    try {
      await BaseDatos.eliminar('departamentos', item['id']);
      cargar();
    } catch (e) {
      // Falla si hay empleados en este departamento (llave foranea)
      if (!mounted) return;
      mostrarMensaje(context, 'No se puede eliminar: tiene empleados asignados');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Departamentos')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => abrirFormulario(),
        child: const Icon(Icons.add),
      ),
      body: lista.isEmpty
          ? const Center(child: Text('No hay departamentos registrados'))
          : ListView.builder(
              itemCount: lista.length,
              itemBuilder: (context, i) {
                final item = lista[i];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.apartment, color: Colors.indigo),
                    title: Text('${item['nombre']}'),
                    subtitle: Text(item['descripcion']?.toString() ?? 'Sin descripcion'),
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
