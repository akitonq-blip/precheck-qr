import 'package:cloud_firestore/cloud_firestore.dart';

const List<String> estadosPreRegistro = ['Pendiente', 'Validado', 'Check-in'];
const List<String> tiposAcompanante = ['Adulto', 'Menor'];
const int maxAcompanantes = 7;

// Persona que viaja con el titular dentro de la misma reserva
class Acompanante {
  final String nombre;
  final String apellido;
  final String tipo;
  final String parentesco;

  const Acompanante({
    required this.nombre,
    required this.apellido,
    required this.tipo,
    this.parentesco = '',
  });

  String get nombreCompleto => '$nombre $apellido';

  factory Acompanante.fromMap(Map<String, dynamic> m) => Acompanante(
        nombre: m['nombre'] as String? ?? '',
        apellido: m['apellido'] as String? ?? '',
        tipo: m['tipo'] as String? ?? 'Adulto',
        parentesco: m['parentesco'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
        'nombre': nombre.trim(),
        'apellido': apellido.trim(),
        'tipo': tipo,
        'parentesco': parentesco,
      };
}

// Pre-registro de un huésped (colección "preregistros")
class PreRegistro {
  final String? id;
  final String confirmacion;
  final int desglose; // habitación dentro de la misma reservación
  final String apellido;
  final String nombre;
  final String email;
  final String telefono;
  final DateTime llegada;
  final DateTime salida;
  final String habitacion;
  final String estado;
  final List<Acompanante> acompanantes;

  const PreRegistro({
    this.id,
    required this.confirmacion,
    this.desglose = 1,
    required this.apellido,
    required this.nombre,
    required this.email,
    required this.telefono,
    required this.llegada,
    required this.salida,
    required this.habitacion,
    required this.estado,
    this.acompanantes = const [],
  });

  String get nombreCompleto => '$nombre $apellido';

  // Identificador único: confirmación + desglose, por ejemplo 123456789-2
  String get clave => claveDe(confirmacion, desglose);
  static String claveDe(String confirmacion, int desglose) =>
      '${confirmacion.trim().toUpperCase()}-$desglose';

  // El titular cuenta como adulto
  int get adultos => 1 + acompanantes.where((a) => a.tipo == 'Adulto').length;
  int get menores => acompanantes.where((a) => a.tipo == 'Menor').length;
  int get totalPersonas => 1 + acompanantes.length;

  factory PreRegistro.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    final lista = (d['acompanantes'] as List?) ?? const [];
    return PreRegistro(
      id: doc.id,
      confirmacion: d['confirmacion'] as String? ?? '',
      desglose: (d['desglose'] as num?)?.toInt() ?? 1,
      apellido: d['apellido'] as String? ?? '',
      nombre: d['nombre'] as String? ?? '',
      email: d['email'] as String? ?? '',
      telefono: d['telefono'] as String? ?? '',
      llegada: (d['llegada'] as Timestamp?)?.toDate() ?? DateTime.now(),
      salida: (d['salida'] as Timestamp?)?.toDate() ?? DateTime.now(),
      habitacion: d['habitacion'] as String? ?? '',
      estado: d['estado'] as String? ?? 'Pendiente',
      acompanantes: lista
          .whereType<Map>()
          .map((m) => Acompanante.fromMap(Map<String, dynamic>.from(m)))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'confirmacion': confirmacion.trim().toUpperCase(),
      'desglose': desglose,
      'apellido': apellido.trim(),
      'nombre': nombre.trim(),
      'email': email.trim().toLowerCase(),
      'telefono': telefono.trim(),
      'llegada': Timestamp.fromDate(llegada),
      'salida': Timestamp.fromDate(salida),
      'adultos': adultos,
      'menores': menores,
      'habitacion': habitacion.trim(),
      'estado': estado,
      'acompanantes': acompanantes.map((a) => a.toMap()).toList(),
    };
  }
}
