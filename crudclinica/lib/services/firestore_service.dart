import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/empleado.dart';

class FirestoreService {
  final CollectionReference _empleadosCollection =
      FirebaseFirestore.instance.collection('empleados');

  // Create
  Future<void> addEmpleado(Empleado empleado) async {
    await _empleadosCollection.add(empleado.toMap());
  }

  // Read
  Stream<List<Empleado>> getEmpleados() {
    return _empleadosCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Empleado.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  // Update
  Future<void> updateEmpleado(Empleado empleado) async {
    await _empleadosCollection.doc(empleado.id).update(empleado.toMap());
  }

  // Delete
  Future<void> deleteEmpleado(String id) async {
    await _empleadosCollection.doc(id).delete();
  }
}
