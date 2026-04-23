import 'dart:async';
import '../models/empleado.dart';

class EmployeeService {
  // Singleton para mantener la lista en memoria en toda la app
  static final EmployeeService _instance = EmployeeService._internal();
  factory EmployeeService() => _instance;
  EmployeeService._internal();

  final List<Empleado> _empleados = [];
  
  // Usamos un StreamController para imitar el comportamiento reactivo de Firebase
  final StreamController<List<Empleado>> _controller = StreamController<List<Empleado>>.broadcast();

  Stream<List<Empleado>> getEmpleados() {
    // Emitimos la lista actual al suscribirse
    Future.microtask(() => _controller.add(List.from(_empleados)));
    return _controller.stream;
  }

  Future<void> addEmpleado(Empleado empleado) async {
    // Generamos un ID falso único
    empleado.id = DateTime.now().millisecondsSinceEpoch.toString();
    _empleados.add(empleado);
    _controller.add(List.from(_empleados));
  }

  Future<void> updateEmpleado(Empleado empleado) async {
    int index = _empleados.indexWhere((e) => e.id == empleado.id);
    if (index != -1) {
      _empleados[index] = empleado;
      _controller.add(List.from(_empleados));
    }
  }

  Future<void> deleteEmpleado(String id) async {
    _empleados.removeWhere((e) => e.id == id);
    _controller.add(List.from(_empleados));
  }
}
