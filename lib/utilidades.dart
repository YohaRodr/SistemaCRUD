// Funciones pequenas que se usan en varias pantallas.

import 'package:flutter/material.dart';

// Convierte una fecha a texto con formato AAAA-MM-DD
String formatearFecha(DateTime f) {
  final mes = f.month.toString().padLeft(2, '0');
  final dia = f.day.toString().padLeft(2, '0');
  return '${f.year}-$mes-$dia';
}

// Fecha de hoy como texto
String hoy() => formatearFecha(DateTime.now());

// Abre el calendario y devuelve la fecha elegida (o null si cancela)
Future<String?> elegirFecha(BuildContext context, String actual) async {
  final fecha = await showDatePicker(
    context: context,
    initialDate: DateTime.tryParse(actual) ?? DateTime.now(),
    firstDate: DateTime(2000),
    lastDate: DateTime(2100),
  );
  if (fecha == null) return null;
  return formatearFecha(fecha);
}

// Muestra un mensaje abajo en la pantalla
void mostrarMensaje(BuildContext context, String texto) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
}

// Pregunta "¿Seguro?" antes de eliminar. Devuelve true si acepta.
Future<bool> confirmarEliminar(BuildContext context, String texto) async {
  final respuesta = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Confirmar'),
      content: Text(texto),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
        ),
      ],
    ),
  );
  return respuesta ?? false;
}

// Texto vacio -> null (para guardar campos opcionales)
String? textoOpcional(String texto) {
  final t = texto.trim();
  return t.isEmpty ? null : t;
}
