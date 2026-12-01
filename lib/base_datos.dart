// Clase que maneja la base de datos SQLite.
// Aqui se crean las 5 tablas y estan las funciones del CRUD.

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class BaseDatos {
  static Database? _db;

  // Abre la base de datos (si no existe, la crea)
  static Future<Database> obtener() async {
    if (_db != null) return _db!;

    final ruta = join(await getDatabasesPath(), 'empresa.db');

    _db = await openDatabase(
      ruta,
      version: 1,
      // Activa las llaves foraneas (SQLite las trae apagadas)
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      // Solo se ejecuta la primera vez que se abre la app
      onCreate: (db, version) async {
        await crearTablas(db);
        await insertarDatosDePrueba(db);
      },
    );
    return _db!;
  }

  // ---------------- CREACION DE LAS 5 TABLAS ----------------
  static Future<void> crearTablas(Database db) async {
    await db.execute('''
      CREATE TABLE departamentos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        descripcion TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE cargos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        salario REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE empleados (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        apellido TEXT NOT NULL,
        cedula TEXT NOT NULL UNIQUE,
        telefono TEXT,
        fecha_ingreso TEXT NOT NULL,
        departamento_id INTEGER NOT NULL,
        cargo_id INTEGER NOT NULL,
        FOREIGN KEY (departamento_id) REFERENCES departamentos(id),
        FOREIGN KEY (cargo_id) REFERENCES cargos(id)
      )
    ''');

    // ON DELETE CASCADE: si se borra un empleado, se borran sus asistencias
    await db.execute('''
      CREATE TABLE asistencias (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empleado_id INTEGER NOT NULL,
        fecha TEXT NOT NULL,
        estado TEXT NOT NULL,
        FOREIGN KEY (empleado_id) REFERENCES empleados(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE pagos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        empleado_id INTEGER NOT NULL,
        fecha TEXT NOT NULL,
        monto REAL NOT NULL,
        concepto TEXT NOT NULL,
        FOREIGN KEY (empleado_id) REFERENCES empleados(id) ON DELETE CASCADE
      )
    ''');
  }

  // Datos de ejemplo para que la app no arranque vacia
  static Future<void> insertarDatosDePrueba(Database db) async {
    await db.insert('departamentos', {'nombre': 'Recursos Humanos', 'descripcion': 'Gestion del personal'});
    await db.insert('departamentos', {'nombre': 'Tecnologia', 'descripcion': 'Sistemas y soporte'});
    await db.insert('departamentos', {'nombre': 'Ventas', 'descripcion': 'Atencion a clientes'});
    await db.insert('departamentos', {'nombre': 'Administracion', 'descripcion': 'Finanzas y contabilidad'});

    await db.insert('cargos', {'nombre': 'Gerente', 'salario': 1500});
    await db.insert('cargos', {'nombre': 'Analista', 'salario': 900});
    await db.insert('cargos', {'nombre': 'Vendedor', 'salario': 700});
    await db.insert('cargos', {'nombre': 'Asistente', 'salario': 600});

    await db.insert('empleados', {'nombre': 'Maria', 'apellido': 'Gonzalez', 'cedula': '20111222', 'telefono': '0414-1112233', 'fecha_ingreso': '2022-03-01', 'departamento_id': 1, 'cargo_id': 1});
    await db.insert('empleados', {'nombre': 'Carlos', 'apellido': 'Perez', 'cedula': '21333444', 'telefono': '0412-2223344', 'fecha_ingreso': '2023-01-15', 'departamento_id': 2, 'cargo_id': 2});
    await db.insert('empleados', {'nombre': 'Ana', 'apellido': 'Martinez', 'cedula': '22555666', 'telefono': '0424-3334455', 'fecha_ingreso': '2023-06-10', 'departamento_id': 2, 'cargo_id': 2});
    await db.insert('empleados', {'nombre': 'Luis', 'apellido': 'Ramirez', 'cedula': '23777888', 'telefono': '0416-4445566', 'fecha_ingreso': '2024-02-20', 'departamento_id': 3, 'cargo_id': 3});
    await db.insert('empleados', {'nombre': 'Sofia', 'apellido': 'Herrera', 'cedula': '24999000', 'telefono': '0414-5556677', 'fecha_ingreso': '2024-08-05', 'departamento_id': 4, 'cargo_id': 4});

    await db.insert('asistencias', {'empleado_id': 1, 'fecha': '2026-11-02', 'estado': 'Presente'});
    await db.insert('asistencias', {'empleado_id': 2, 'fecha': '2026-11-02', 'estado': 'Tardanza'});
    await db.insert('asistencias', {'empleado_id': 3, 'fecha': '2026-11-02', 'estado': 'Presente'});
    await db.insert('asistencias', {'empleado_id': 4, 'fecha': '2026-11-02', 'estado': 'Ausente'});
    await db.insert('asistencias', {'empleado_id': 5, 'fecha': '2026-11-02', 'estado': 'Presente'});

    await db.insert('pagos', {'empleado_id': 1, 'fecha': '2026-10-31', 'monto': 1500, 'concepto': 'Quincena'});
    await db.insert('pagos', {'empleado_id': 2, 'fecha': '2026-10-31', 'monto': 900, 'concepto': 'Quincena'});
    await db.insert('pagos', {'empleado_id': 3, 'fecha': '2026-10-31', 'monto': 900, 'concepto': 'Quincena'});
    await db.insert('pagos', {'empleado_id': 4, 'fecha': '2026-10-31', 'monto': 850, 'concepto': 'Quincena + comision'});
  }

  // ---------------- FUNCIONES DEL CRUD (sirven para cualquier tabla) ----------------

  // C = Create (crear)
  static Future<int> insertar(String tabla, Map<String, dynamic> datos) async {
    final db = await obtener();
    return db.insert(tabla, datos);
  }

  // R = Read (leer)
  static Future<List<Map<String, dynamic>>> listar(String tabla) async {
    final db = await obtener();
    return db.query(tabla, orderBy: 'id DESC');
  }

  // U = Update (actualizar)
  static Future<int> actualizar(String tabla, Map<String, dynamic> datos, int id) async {
    final db = await obtener();
    return db.update(tabla, datos, where: 'id = ?', whereArgs: [id]);
  }

  // D = Delete (eliminar)
  static Future<int> eliminar(String tabla, int id) async {
    final db = await obtener();
    return db.delete(tabla, where: 'id = ?', whereArgs: [id]);
  }

  // Para consultas con JOIN o reportes
  static Future<List<Map<String, dynamic>>> consultar(String sql) async {
    final db = await obtener();
    return db.rawQuery(sql);
  }
}
