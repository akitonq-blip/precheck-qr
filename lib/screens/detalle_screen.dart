import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/pre_registro.dart';
import '../utils/formato.dart';
import '../widgets/aviso_privacidad.dart';
import '../widgets/personas_reserva.dart';
import 'formulario_screen.dart';

// Detalle con el QR que se presenta en recepción
class DetalleScreen extends StatelessWidget {
  const DetalleScreen({super.key, required this.registro, this.modoHuesped = false});

  final PreRegistro registro;
  final bool modoHuesped;

  Widget _dato(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(etiqueta, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: Text(valor.isEmpty ? '—' : valor)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = registro;
    // El QR no lleva datos personales
    final contenidoQr = 'PRECHECK|${p.clave}';
    return Scaffold(
      appBar: AppBar(
        title: Text(modoHuesped ? 'Mi reserva' : 'Detalle del pre-registro'),
        actions: [
          if (!modoHuesped)
            IconButton(
              tooltip: 'Editar',
              icon: const Icon(Icons.edit),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => FormularioScreen(registro: p)),
                );
                if (context.mounted) Navigator.pop(context);
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  QrImageView(data: contenidoQr, size: 210, backgroundColor: Colors.white),
                  const SizedBox(height: 8),
                  Text(p.clave,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 2)),
                  const SizedBox(height: 4),
                  const Text('Presenta este código en recepción',
                      style: TextStyle(color: Colors.black54)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (modoHuesped) ...[
            PersonasReserva(registro: p),
            const SizedBox(height: 12),
            const AvisoPrivacidad(),
            const SizedBox(height: 12),
          ],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _dato('Titular', p.nombreCompleto),
                  _dato('Confirmación', '${p.confirmacion}  ·  desglose ${p.desglose}'),
                  _dato('Correo', p.email),
                  _dato('Teléfono', p.telefono),
                  _dato('Llegada', fecha(p.llegada)),
                  _dato('Salida', fecha(p.salida)),
                  if (!modoHuesped)
                    _dato('Personas', '${p.totalPersonas} (${p.adultos} adultos, ${p.menores} menores)'),
                  _dato('Habitación', p.habitacion),
                  _dato('Estado', p.estado),
                ],
              ),
            ),
          ),
          if (!modoHuesped && p.acompanantes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Acompañantes',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    for (var i = 0; i < p.acompanantes.length; i++)
                      _dato(
                        '${i + 1}. ${p.acompanantes[i].tipo}',
                        [p.acompanantes[i].nombreCompleto, p.acompanantes[i].parentesco]
                            .where((t) => t.isNotEmpty)
                            .join(' · '),
                      ),
                    const SizedBox(height: 4),
                    const Text(
                      'Recepción verifica la identificación de cada persona a su llegada.',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
