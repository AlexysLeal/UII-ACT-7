class Empleado {
  String? id;
  String nombre;
  int edad;
  double salario;

  Empleado({
    this.id,
    required this.nombre,
    required this.edad,
    required this.salario,
  });

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'edad': edad,
      'salario': salario,
    };
  }

  factory Empleado.fromMap(Map<String, dynamic> map, String documentId) {
    return Empleado(
      id: documentId,
      nombre: map['nombre'] ?? '',
      edad: map['edad']?.toInt() ?? 0,
      salario: map['salario']?.toDouble() ?? 0.0,
    );
  }
}
