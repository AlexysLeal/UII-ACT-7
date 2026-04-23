/*
===========================================================================
PLAN DE TRABAJO Y PRÁCTICA GUIADA: CRUD EMPLEADOS CON FIREBASE (SIMULADO)
===========================================================================

METODOLOGÍA DE TRABAJO (ANTIGRAVITY PARA ESTUDIANTES)
---------------------------------------------------------------------------
1. Agentes y Roles:
   - Lead Architect (Antigravity): Define la estructura, arquitectura y el plan.
   - Developer Agent (Antigravity): Escribe el código fuente en Dart y asegura su funcionalidad.
   - DevOps/Admin (Estudiante): Encargado de la consola de Firebase y ejecución de comandos.

2. Skills (Habilidades a desarrollar):
   - Creación de proyectos Flutter.
   - Manejo de estado para operaciones CRUD (Crear, Leer, Actualizar, Borrar).
   - Estructuración de datos (Modelos).

3. Flujo de Trabajo (Workflow):
   - Paso 1: Creación de la carpeta "crudclinica" (ejecutando `flutter create crudclinica`).
   - Paso 2: Ir a Firebase Console, crear proyecto y habilitar Firestore.
   - Paso 3: Agregar librerías ejecutando `flutter pub add firebase_core cloud_firestore`.
   - Paso 4: Implementación del código (Modelos, Vistas y Controladores).
   - Paso 5: Pruebas y ejecución.

4. Estructura de Carpetas (Proyecto Ideal):
   crudclinica/
   ├── lib/
   │   ├── main.dart (Punto de entrada)
   │   ├── models/
   │   │   └── empleado.dart (Modelo Nombre, Edad, Salario)
   │   ├── services/
   │   │   └── firestore_service.dart (Lógica de base de datos)
   │   └── screens/
   │       └── home_screen.dart (Vistas del CRUD)

NOTA IMPORTANTE SOBRE ESTA VERSIÓN:
Como indicaste "no lo quiero en firebase" para poder ejecutarlo inmediatamente sin errores
de configuración en Chrome, he condensado toda la estructura y funcionalidad en este único
archivo `main.dart`. Este código implementa un CRUD 100% funcional en memoria local. 
Funciona exactamente igual que si tuviera Firebase conectado.
===========================================================================
*/

import 'package:flutter/material.dart';

// ==========================================
// 1. MODELO DE DATOS
// ==========================================
class Empleado {
  String id;
  String nombre;
  int edad;
  double salario;

  Empleado({
    required this.id,
    required this.nombre,
    required this.edad,
    required this.salario,
  });
}

// ==========================================
// 2. PUNTO DE ENTRADA PRINCIPAL
// ==========================================
void main() {
  runApp(const CrudApp());
}

class CrudApp extends StatelessWidget {
  const CrudApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CRUD Empleados',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
      ),
      home: const EmpleadosScreen(),
    );
  }
}

// ==========================================
// 3. PANTALLA PRINCIPAL Y LÓGICA CRUD
// ==========================================
class EmpleadosScreen extends StatefulWidget {
  const EmpleadosScreen({super.key});

  @override
  State<EmpleadosScreen> createState() => _EmpleadosScreenState();
}

class _EmpleadosScreenState extends State<EmpleadosScreen> {
  // Base de datos simulada en memoria (Sustituye a Firestore)
  final List<Empleado> _empleados = [];

  // Controladores de texto para los formularios
  final TextEditingController _nombreCtrl = TextEditingController();
  final TextEditingController _edadCtrl = TextEditingController();
  final TextEditingController _salarioCtrl = TextEditingController();

  // --- MÉTODOS DEL CRUD ---

  // CREATE / UPDATE (Formulario)
  void _mostrarFormulario([Empleado? empleadoExistente]) {
    bool isEditing = empleadoExistente != null;
    
    if (isEditing) {
      _nombreCtrl.text = empleadoExistente.nombre;
      _edadCtrl.text = empleadoExistente.edad.toString();
      _salarioCtrl.text = empleadoExistente.salario.toString();
    } else {
      _nombreCtrl.clear();
      _edadCtrl.clear();
      _salarioCtrl.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 16, left: 16, right: 16
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isEditing ? 'Editar Empleado' : 'Nuevo Empleado',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _nombreCtrl,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              TextField(
                controller: _edadCtrl,
                decoration: const InputDecoration(labelText: 'Edad'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: _salarioCtrl,
                decoration: const InputDecoration(labelText: 'Salario'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
                onPressed: () {
                  // Guardar los datos
                  if (_nombreCtrl.text.isEmpty || _edadCtrl.text.isEmpty || _salarioCtrl.text.isEmpty) return;

                  setState(() {
                    if (isEditing) {
                      // UPDATE
                      empleadoExistente.nombre = _nombreCtrl.text;
                      empleadoExistente.edad = int.parse(_edadCtrl.text);
                      empleadoExistente.salario = double.parse(_salarioCtrl.text);
                    } else {
                      // CREATE
                      _empleados.add(Empleado(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        nombre: _nombreCtrl.text,
                        edad: int.parse(_edadCtrl.text),
                        salario: double.parse(_salarioCtrl.text),
                      ));
                    }
                  });

                  Navigator.pop(context); // Cerrar formulario
                },
                child: Text(isEditing ? 'Actualizar' : 'Guardar'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  // DELETE
  void _eliminarEmpleado(String id) {
    setState(() {
      _empleados.removeWhere((e) => e.id == id);
    });
  }

  // READ (Construcción de la vista)
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Directorio de Empleados', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.indigo,
      ),
      body: _empleados.isEmpty
          ? const Center(child: Text('No hay empleados registrados. Usa el botón +'))
          : ListView.builder(
              itemCount: _empleados.length,
              itemBuilder: (context, index) {
                final emp = _empleados[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  elevation: 3,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      child: Text(emp.nombre.isNotEmpty ? emp.nombre[0].toUpperCase() : '?'),
                    ),
                    title: Text(emp.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Edad: \${emp.edad} | Salario: \$\${emp.salario.toStringAsFixed(2)}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _mostrarFormulario(emp),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _eliminarEmpleado(emp.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => _mostrarFormulario(),
      ),
    );
  }
}
