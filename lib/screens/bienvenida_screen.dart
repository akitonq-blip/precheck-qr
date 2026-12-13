import 'package:flutter/material.dart';

import '../main.dart';
import '../services/pre_registro_service.dart';
import 'detalle_screen.dart';
import 'lista_screen.dart';
import 'login_screen.dart';

// Primera pantalla: el huésped entra con su confirmación y apellido.
class BienvenidaScreen extends StatefulWidget {
  const BienvenidaScreen({super.key});

  @override
  State<BienvenidaScreen> createState() => _BienvenidaScreenState();
}

class _BienvenidaScreenState extends State<BienvenidaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _confirmacion = TextEditingController();
  final _desglose = TextEditingController(text: '1');
  final _apellido = TextEditingController();
  final _service = PreRegistroService();
  bool _buscando = false;

  @override
  void dispose() {
    _confirmacion.dispose();
    _desglose.dispose();
    _apellido.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _buscando = true);
    final registro = await _service.buscar(
      _confirmacion.text,
      int.parse(_desglose.text.trim()),
      _apellido.text,
    );
    if (!mounted) return;
    setState(() => _buscando = false);
    if (registro == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No encontramos una reserva con esos datos')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetalleScreen(registro: registro, modoHuesped: true)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [azulMarino, Color(0xFF0E5E6F)],
          ),
        ),
        child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(Icons.qr_code_2, size: 90, color: turquesa),
                const SizedBox(height: 8),
                const Text(
                  'PreCheck QR',
                  style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Haz tu registro antes de llegar',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 28),
                Card(
                  elevation: 8,
                  shadowColor: Colors.black26,
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 3,
                                child: TextFormField(
                                  controller: _confirmacion,
                                  textCapitalization: TextCapitalization.characters,
                                  decoration: const InputDecoration(
                                    labelText: 'Número de confirmación',
                                    prefixIcon: Icon(Icons.confirmation_number),
                                  ),
                                  validator: (v) => (v ?? '').trim().length < 4
                                      ? 'Escribe tu número de confirmación'
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextFormField(
                                  controller: _desglose,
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
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _apellido,
                            decoration: const InputDecoration(
                              labelText: 'Apellido',
                              prefixIcon: Icon(Icons.person),
                            ),
                            validator: (v) => (v ?? '').trim().isEmpty ? 'Escribe tu apellido' : null,
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              style: FilledButton.styleFrom(backgroundColor: turquesa),
                              onPressed: _buscando ? null : _entrar,
                              child: _buscando
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Text('Continuar'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  icon: const Icon(Icons.badge),
                  label: const Text('Acceso para personal del hotel'),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          PreRegistroService.esPersonal ? const ListaScreen() : const LoginScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}
