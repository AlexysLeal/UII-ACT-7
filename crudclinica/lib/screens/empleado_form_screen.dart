import 'package:flutter/material.dart';
import '../models/empleado.dart';
import '../services/local_service.dart';

class EmpleadoFormScreen extends StatefulWidget {
  final Empleado? empleado;

  EmpleadoFormScreen({this.empleado});

  @override
  _EmpleadoFormScreenState createState() => _EmpleadoFormScreenState();
}

class _EmpleadoFormScreenState extends State<EmpleadoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final EmployeeService _employeeService = EmployeeService();

  late TextEditingController _nombreController;
  late TextEditingController _edadController;
  late TextEditingController _salarioController;

  bool _isLoading = false;

  bool get isEditing => widget.empleado != null;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: isEditing ? widget.empleado!.nombre : '');
    _edadController = TextEditingController(text: isEditing ? widget.empleado!.edad.toString() : '');
    _salarioController = TextEditingController(text: isEditing ? widget.empleado!.salario.toString() : '');
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _edadController.dispose();
    _salarioController.dispose();
    super.dispose();
  }

  void _guardarEmpleado() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      final empleado = Empleado(
        id: isEditing ? widget.empleado!.id : null,
        nombre: _nombreController.text.trim(),
        edad: int.parse(_edadController.text.trim()),
        salario: double.parse(_salarioController.text.trim()),
      );

      try {
        if (isEditing) {
          await _employeeService.updateEmpleado(empleado);
        } else {
          await _employeeService.addEmpleado(empleado);
        }
        Navigator.pop(context);
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: \$e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Editar Empleado' : 'Nuevo Empleado',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.indigo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Ingrese los datos del empleado:',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 20),
                TextFormField(
                  controller: _nombreController,
                  decoration: InputDecoration(
                    labelText: 'Nombre Completo',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Ingrese un nombre' : null,
                ),
                SizedBox(height: 16),
                TextFormField(
                  controller: _edadController,
                  decoration: InputDecoration(
                    labelText: 'Edad',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.cake),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Ingrese la edad';
                    if (int.tryParse(value.trim()) == null) return 'Ingrese un número entero válido';
                    return null;
                  },
                ),
                SizedBox(height: 16),
                TextFormField(
                  controller: _salarioController,
                  decoration: InputDecoration(
                    labelText: 'Salario',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Ingrese el salario';
                    if (double.tryParse(value.trim()) == null) return 'Ingrese un número válido';
                    return null;
                  },
                ),
                SizedBox(height: 30),
                _isLoading
                    ? Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: _guardarEmpleado,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          textStyle: TextStyle(fontSize: 18),
                        ),
                        child: Text(isEditing ? 'Actualizar Datos' : 'Guardar Empleado'),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
