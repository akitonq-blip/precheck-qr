import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../main.dart';
import '../models/pre_registro.dart';
import '../services/pre_registro_service.dart';
import '../utils/formato.dart';
import 'detalle_screen.dart';
import 'formulario_screen.dart';

// Panel del personal: lista, búsqueda y borrado
class ListaScreen extends StatefulWidget {
  const ListaScreen({super.key});

  @override
  State<ListaScreen> createState() => _ListaScreenState();
}

class _ListaScreenState extends State<ListaScreen> {
  final _service = PreRegistroService();
  late final Stream<List<PreRegistro>> _registros;
  String _filtro = '';

  @override
  void initState() {
    super.initState();
    // Se crea una sola vez para no reabrir la consulta al escribir en el buscador
    _registros = _service.listar();
  }

  Color _colorEstado(String estado) {
    switch (estado) {
      case 'Validado':
        return const Color(0xFF2F6FED);
      case 'Check-in':
        return const Color(0xFF13A89E);
      default:
        return const Color(0xFFE08A1E);
    }
  }

  Widget _pildora(String estado) {
    final c = _colorEstado(estado);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(estado, style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }

  String _iniciales(PreRegistro p) {
    final a = p.nombre.isNotEmpty ? p.nombre[0] : '';
    final b = p.apellido.isNotEmpty ? p.apellido[0] : '';
    return (a + b).toUpperCase();
  }

  Future<void> _confirmarBorrado(PreRegistro p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Borrar pre-registro'),
        content: Text('¿Seguro que quieres borrar el registro de ${p.nombreCompleto}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Borrar')),
        ],
      ),
    );
    if (ok != true) return;
    await _service.borrar(p.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pre-registro borrado')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pre-registros'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) Navigator.popUntil(context, (r) => r.isFirst);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.person_add),
        label: const Text('Nuevo'),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FormularioScreen()),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Buscar por apellido o confirmación',
              ),
              onChanged: (v) => setState(() => _filtro = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<PreRegistro>>(
              stream: _registros,
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(child: Text('Error al leer datos: ${snap.error}'));
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final lista = snap.data!
                    .where((p) =>
                        _filtro.isEmpty ||
                        p.apellido.toLowerCase().contains(_filtro) ||
                        p.clave.toLowerCase().contains(_filtro))
                    .toList();
                if (lista.isEmpty) {
                  return const Center(child: Text('No hay pre-registros todavía'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: lista.length,
                  itemBuilder: (context, i) {
                    final p = lista[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        contentPadding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
                        leading: CircleAvatar(
                          backgroundColor: azulMarino,
                          foregroundColor: Colors.white,
                          child: Text(_iniciales(p)),
                        ),
                        title: Text(p.nombreCompleto, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          'Conf. ${p.clave} · ${fecha(p.llegada)} al ${fecha(p.salida)} · ${p.totalPersonas} pers.',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _pildora(p.estado),
                            IconButton(
                              tooltip: 'Borrar',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => _confirmarBorrado(p),
                            ),
                          ],
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => DetalleScreen(registro: p)),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
