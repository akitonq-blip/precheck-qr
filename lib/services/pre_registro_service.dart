import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/pre_registro.dart';

// CRUD de la colección "preregistros" en Firestore.
// Cada documento usa confirmación + desglose como ID (ej. 123456789-2).
class PreRegistroService {
  PreRegistroService({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('preregistros');

  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? '';

  // El personal es cualquier sesión que no sea anónima
  static bool get esPersonal {
    final u = FirebaseAuth.instance.currentUser;
    return u != null && !u.isAnonymous;
  }

  // Create
  Future<void> agregar(PreRegistro p) async {
    final ref = _col.doc(p.clave);
    if ((await ref.get()).exists) {
      throw Exception('Ya existe un pre-registro con esa confirmación y desglose');
    }
    await ref.set({
      ...p.toMap(),
      'creadoPor': _uid,
      'creadoEn': FieldValue.serverTimestamp(),
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
  }

  // Read (en tiempo real, solo personal)
  Stream<List<PreRegistro>> listar() {
    return _col.orderBy('llegada').snapshots().map(
          (snap) => snap.docs.map(PreRegistro.fromDoc).toList(),
        );
  }

  // Read: el huésped busca su reserva por confirmación, desglose y apellido
  Future<PreRegistro?> buscar(String confirmacion, int desglose, String apellido) async {
    if (FirebaseAuth.instance.currentUser == null) {
      await FirebaseAuth.instance.signInAnonymously();
    }
    final doc = await _col.doc(PreRegistro.claveDe(confirmacion, desglose)).get();
    if (!doc.exists) return null;
    final p = PreRegistro.fromDoc(doc);
    return p.apellido.toLowerCase() == apellido.trim().toLowerCase() ? p : null;
  }

  // Update
  Future<void> actualizar(PreRegistro p) {
    return _col.doc(p.id).update({
      ...p.toMap(),
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
  }

  // Update del huésped: solo cambia la lista de acompañantes
  Future<void> guardarAcompanantes(String id, List<Acompanante> lista) {
    final adultos = 1 + lista.where((a) => a.tipo == 'Adulto').length;
    return _col.doc(id).update({
      'acompanantes': lista.map((a) => a.toMap()).toList(),
      'adultos': adultos,
      'menores': lista.length + 1 - adultos,
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
  }

  // Delete
  Future<void> borrar(String id) {
    return _col.doc(id).delete();
  }
}
