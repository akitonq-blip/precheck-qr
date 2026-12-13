import 'package:flutter/material.dart';

import '../models/pre_registro.dart';

final _regexNombre = RegExp(r"^[A-Za-zÁÉÍÓÚÜÑáéíóúüñ' .-]{1,60}$");
const parentescos = ['Pareja', 'Hijo(a)', 'Padre/Madre', 'Familiar', 'Amigo(a)', 'Otro'];

// Pide los datos de un acompañante; regresa null si se cancela
Future<Acompanante?> pedirAcompanante(BuildContext context) {
  return showDialog<Acompanante>(
    context: context,
    builder: (_) => const _DialogoAcompanante(),
  );
}

// La ventana maneja sus propios campos y los libera al cerrarse por completo
class _DialogoAcompanante extends StatefulWidget {
  const _DialogoAcompanante();

  @override
  State<_DialogoAcompanante> createState() => _DialogoAcompananteState();
}

class _DialogoAcompananteState extends State<_DialogoAcompanante> {
  final _llave = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _apellido = TextEditingController();
  String _tipo = 'Adulto';
  String? _parentesco; // se elige a mano
  bool _faltaParentesco = false;

  @override
  void dispose() {
    _nombre.dispose();
    _apellido.dispose();
    super.dispose();
  }

  // Un menor no puede ser pareja, y una pareja no puede ser menor
  List<String> get _tiposVisibles =>
      _parentesco == 'Pareja' ? tiposAcompanante.where((t) => t != 'Menor').toList() : tiposAcompanante;
  List<String> get _parentescosVisibles =>
      _tipo == 'Menor' ? parentescos.where((p) => p != 'Pareja').toList() : parentescos;

  void _agregar() {
    final valido = _llave.currentState!.validate();
    setState(() => _faltaParentesco = _parentesco == null);
    if (!valido || _parentesco == null) return;
    Navigator.pop(
      context,
      Acompanante(
        nombre: _nombre.text,
        apellido: _apellido.text,
        tipo: _tipo,
        parentesco: _parentesco!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Agregar acompañante'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _llave,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nombre,
                  decoration: const InputDecoration(labelText: 'Nombre(s)', prefixIcon: Icon(Icons.badge)),
                  validator: (v) => _regexNombre.hasMatch(v?.trim() ?? '') ? null : 'Nombre no válido',
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _apellido,
                  decoration: const InputDecoration(
                    labelText: 'Apellido(s)',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: (v) => _regexNombre.hasMatch(v?.trim() ?? '') ? null : 'Apellido no válido',
                ),
                const SizedBox(height: 14),
                const Text('Tipo'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final t in _tiposVisibles)
                      ChoiceChip(
                        label: Text(t),
                        selected: _tipo == t,
                        onSelected: (_) => setState(() => _tipo = t),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text('Parentesco con el titular'),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final p in _parentescosVisibles)
                      ChoiceChip(
                        label: Text(p),
                        selected: _parentesco == p,
                        onSelected: (_) => setState(() {
                          _parentesco = p;
                          _faltaParentesco = false;
                        }),
                      ),
                  ],
                ),
                if (_faltaParentesco)
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text('Elige el parentesco', style: TextStyle(color: Colors.redAccent, fontSize: 12)),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(100, 44)),
          onPressed: _agregar,
          child: const Text('Agregar'),
        ),
      ],
    );
  }
}
