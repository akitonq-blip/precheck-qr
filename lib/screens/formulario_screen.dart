import 'package:flutter/material.dart';

import '../main.dart';
import '../models/pre_registro.dart';
import '../services/pre_registro_service.dart';
import '../utils/formato.dart';
import '../widgets/dialogo_acompanante.dart';

// Agregar o editar un pre-registro
class FormularioScreen extends StatefulWidget {
  const FormularioScreen({super.key, this.registro});

  final PreRegistro? registro;

  @override
  State<FormularioScreen> createState() => _FormularioScreenState();
}

class _FormularioScreenState extends State<FormularioScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = PreRegistroService();

  late final TextEditingController _confirmacion;
  late final TextEditingController _desglose;
  late final TextEditingController _apellido;
  late final TextEditingController _nombre;
  late final TextEditingController _email;
  late final TextEditingController _telefono;
  late final TextEditingController _habitacion;
  late DateTime _llegada;
  late DateTime _salida;
  late List<Acompanante> _acompanantes;
  late String _estado;
  bool _guardando = false;

  bool get _editando => widget.registro != null;

  static final _regexEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _regexConfirmacion = RegExp(r'^[A-Za-z0-9]{4,20}$');
  static final _regexNombre = RegExp(r"^[A-Za-zÁÉÍÓÚÜÑáéíóúüñ' .-]{1,60}$");
  static final _regexTelefono = RegExp(r'^[0-9 +()-]{7,20}$');

  @override
  void initState() {
    super.initState();
    final r = widget.registro;
    final hoy = DateTime.now();
    _confirmacion = TextEditingController(text: r?.confirmacion ?? '');
    _desglose = TextEditingController(text: '${r?.desglose ?? 1}');
    _apellido = TextEditingController(text: r?.apellido ?? '');
    _nombre = TextEditingController(text: r?.nombre ?? '');
    _email = TextEditingController(text: r?.email ?? '');
    _telefono = TextEditingController(text: r?.telefono ?? '');
    _habitacion = TextEditingController(text: r?.habitacion ?? '');
    _llegada = r?.llegada ?? DateTime(hoy.year, hoy.month, hoy.day + 1);
    _salida = r?.salida ?? DateTime(hoy.year, hoy.month, hoy.day + 3);
    _acompanantes = List.of(r?.acompanantes ?? const <Acompanante>[]);
    _estado = r?.estado ?? 'Pendiente';
  }

  @override
  void dispose() {
    for (final c in [_confirmacion, _desglose, _apellido, _nombre, _email, _telefono, _habitacion]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _elegirFecha({required bool esLlegada}) async {
    final inicial = esLlegada ? _llegada : _salida;
    final elegida = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (elegida == null) return;
    setState(() {
      if (esLlegada) {
        _llegada = elegida;
        if (!_salida.isAfter(_llegada)) {
          _salida = _llegada.add(const Duration(days: 1));
        }
      } else {
        _salida = elegida;
      }
    });
  }

  Future<void> _agregarAcompanante() async {
    final nuevo = await pedirAcompanante(context);
    if (nuevo != null && mounted) setState(() => _acompanantes.add(nuevo));
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_salida.isAfter(_llegada)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La salida debe ser después de la llegada')),
      );
      return;
    }
    setState(() => _guardando = true);
    final p = PreRegistro(
      id: widget.registro?.id,
      confirmacion: _confirmacion.text,
      desglose: int.parse(_desglose.text.trim()),
      apellido: _apellido.text,
      nombre: _nombre.text,
      email: _email.text,
      telefono: _telefono.text,
      llegada: _llegada,
      salida: _salida,
      acompanantes: _acompanantes,
      habitacion: _habitacion.text,
      estado: _estado,
    );
    try {
      if (_editando) {
        await _service.actualizar(p);
      } else {
        await _service.agregar(p);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_editando ? 'Pre-registro actualizado' : 'Pre-registro agregado')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar: $e')),
      );
    }
  }

  InputDecoration _deco(String etiqueta, IconData icono) => InputDecoration(
        labelText: etiqueta,
        prefixIcon: Icon(icono),
      );

  @override
  Widget build(BuildContext context) {
    const espacio = SizedBox(height: 12);
    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar pre-registro' : 'Nuevo pre-registro')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _confirmacion,
                    enabled: !_editando,
                    decoration: _deco('Número de confirmación', Icons.confirmation_number),
                    textCapitalization: TextCapitalization.characters,
                    validator: (v) => _regexConfirmacion.hasMatch(v?.trim() ?? '')
                        ? null
                        : 'De 4 a 20 letras o números, sin espacios',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _desglose,
                    enabled: !_editando,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Desglose'),
                    validator: (v) {
                      final n = int.tryParse((v ?? '').trim());
                      return n == null || n < 1 || n > 99 ? '1 a 99' : null;
                    },
                  ),
                ),
              ],
            ),
            espacio,
            TextFormField(
              controller: _nombre,
              decoration: _deco('Nombre(s)', Icons.badge),
              validator: (v) => _regexNombre.hasMatch(v?.trim() ?? '') ? null : 'Nombre no válido',
            ),
            espacio,
            TextFormField(
              controller: _apellido,
              decoration: _deco('Apellido(s)', Icons.badge_outlined),
              validator: (v) => _regexNombre.hasMatch(v?.trim() ?? '') ? null : 'Apellido no válido',
            ),
            espacio,
            TextFormField(
              controller: _email,
              decoration: _deco('Correo electrónico', Icons.email),
              keyboardType: TextInputType.emailAddress,
              validator: (v) => _regexEmail.hasMatch(v?.trim() ?? '') ? null : 'Correo no válido',
            ),
            espacio,
            TextFormField(
              controller: _telefono,
              decoration: _deco('Teléfono (opcional)', Icons.phone),
              keyboardType: TextInputType.phone,
              validator: (v) {
                final t = v?.trim() ?? '';
                return t.isEmpty || _regexTelefono.hasMatch(t) ? null : 'Teléfono no válido';
              },
            ),
            espacio,
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.flight_land),
                    label: Text('Llegada\n${fecha(_llegada)}', textAlign: TextAlign.center),
                    onPressed: () => _elegirFecha(esLlegada: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.flight_takeoff),
                    label: Text('Salida\n${fecha(_salida)}', textAlign: TextAlign.center),
                    onPressed: () => _elegirFecha(esLlegada: false),
                  ),
                ),
              ],
            ),
            espacio,
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.group, color: azulMarino),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Acompañantes (${_acompanantes.length})',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ),
                        TextButton.icon(
                          icon: const Icon(Icons.person_add_alt_1),
                          label: const Text('Agregar'),
                          onPressed: _acompanantes.length < maxAcompanantes ? _agregarAcompanante : null,
                        ),
                      ],
                    ),
                    if (_acompanantes.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text('Solo viaja el titular', style: TextStyle(color: Colors.black54)),
                      ),
                    for (var i = 0; i < _acompanantes.length; i++)
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          _acompanantes[i].tipo == 'Menor' ? Icons.child_care : Icons.person,
                          color: turquesa,
                        ),
                        title: Text(_acompanantes[i].nombreCompleto),
                        subtitle: Text(
                          [_acompanantes[i].tipo, _acompanantes[i].parentesco]
                              .where((t) => t.isNotEmpty)
                              .join(' · '),
                        ),
                        trailing: IconButton(
                          tooltip: 'Quitar',
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _acompanantes.removeAt(i)),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            espacio,
            TextFormField(
              controller: _habitacion,
              decoration: _deco('Habitación (la asigna recepción)', Icons.hotel),
              validator: (v) {
                final t = v?.trim() ?? '';
                return t.length <= 10 ? null : 'Máximo 10 caracteres';
              },
            ),
            espacio,
            const Text('Estado'),
            Wrap(
              spacing: 8,
              children: [
                for (final e in estadosPreRegistro)
                  ChoiceChip(
                    label: Text(e),
                    selected: _estado == e,
                    onSelected: (_) => setState(() => _estado = e),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              icon: _guardando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.save),
              label: Text(_editando ? 'Guardar cambios' : 'Agregar pre-registro'),
              onPressed: _guardando ? null : _guardar,
            ),
          ],
        ),
      ),
    );
  }
}
