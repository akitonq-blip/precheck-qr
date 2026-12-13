import 'package:flutter/material.dart';

import '../main.dart';
import '../models/pre_registro.dart';
import '../services/pre_registro_service.dart';
import 'dialogo_acompanante.dart';
import 'escaner_identificacion.dart';

// Vista del huésped: titular y acompañantes, cada uno con su identificación
class PersonasReserva extends StatefulWidget {
  const PersonasReserva({super.key, required this.registro});

  final PreRegistro registro;

  @override
  State<PersonasReserva> createState() => _PersonasReservaState();
}

class _PersonasReservaState extends State<PersonasReserva> {
  final _service = PreRegistroService();
  late List<Acompanante> _acompanantes;
  final Set<int> _escaneadas = {}; // 0 = titular, 1.. = acompañantes
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _acompanantes = List.of(widget.registro.acompanantes);
  }

  Future<void> _guardar(List<Acompanante> nueva) async {
    setState(() => _guardando = true);
    try {
      await _service.guardarAcompanantes(widget.registro.id!, nueva);
      if (!mounted) return;
      setState(() => _acompanantes = nueva);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar el acompañante')),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _agregar() async {
    final nuevo = await pedirAcompanante(context);
    if (nuevo == null) return;
    await _guardar([..._acompanantes, nuevo]);
  }

  Future<void> _quitar(int i) async {
    final nueva = List.of(_acompanantes)..removeAt(i);
    // Las identificaciones escaneadas se reinician porque cambian las posiciones
    _escaneadas.removeWhere((k) => k > 0);
    await _guardar(nueva);
  }

  @override
  Widget build(BuildContext context) {
    final total = 1 + _acompanantes.length;
    final listas = _escaneadas.length;
    final completo = listas >= total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Resumen y avance de identificaciones
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.group, color: azulMarino),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Personas en la reserva: $total',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (_guardando)
                      const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    else
                      TextButton.icon(
                        icon: const Icon(Icons.person_add_alt_1),
                        label: const Text('Acompañante'),
                        onPressed: _acompanantes.length < maxAcompanantes ? _agregar : null,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: listas / total,
                    minHeight: 8,
                    color: completo ? turquesa : azulMarino,
                    backgroundColor: const Color(0xFFE6EBF2),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  completo
                      ? 'Todas las identificaciones están listas.'
                      : 'Identificaciones escaneadas: $listas de $total',
                  style: TextStyle(color: completo ? turquesa : Colors.black54),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        EscanerIdentificacion(
          key: const ValueKey('titular'),
          titulo: 'Titular: ${widget.registro.nombreCompleto}',
          alEscanear: () => setState(() => _escaneadas.add(0)),
        ),
        for (var i = 0; i < _acompanantes.length; i++) ...[
          const SizedBox(height: 12),
          Stack(
            children: [
              EscanerIdentificacion(
                key: ValueKey('acomp_${_acompanantes[i].nombreCompleto}_$i'),
                titulo: 'Acompañante ${i + 1}: ${_acompanantes[i].nombreCompleto} '
                    '(${_acompanantes[i].tipo}${_acompanantes[i].parentesco.isEmpty ? '' : ' · ${_acompanantes[i].parentesco}'})',
                alEscanear: () => setState(() => _escaneadas.add(i + 1)),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: IconButton(
                  tooltip: 'Quitar acompañante',
                  icon: const Icon(Icons.close),
                  onPressed: _guardando ? null : () => _quitar(i),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
