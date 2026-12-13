import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../main.dart';

// Escaneo de la identificación con la cámara o desde la galería.
// La imagen solo se muestra en pantalla: no se sube ni se guarda.
class EscanerIdentificacion extends StatefulWidget {
  const EscanerIdentificacion({super.key, this.titulo = 'Identificación', this.alEscanear});

  final String titulo;
  final VoidCallback? alEscanear;

  @override
  State<EscanerIdentificacion> createState() => _EscanerIdentificacionState();
}

class _EscanerIdentificacionState extends State<EscanerIdentificacion> {
  final _picker = ImagePicker();
  Uint8List? _imagen;
  bool _cargando = false;

  Future<void> _escanear(ImageSource origen) async {
    setState(() => _cargando = true);
    try {
      final foto = await _picker.pickImage(
        source: origen,
        maxWidth: 1600, // suficiente para leer el documento sin gastar memoria
        imageQuality: 80,
        preferredCameraDevice: CameraDevice.rear,
      );
      if (foto == null) return;
      final bytes = await foto.readAsBytes();
      if (!mounted) return;
      setState(() => _imagen = bytes);
      widget.alEscanear?.call();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir la cámara o la galería')),
      );
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.badge_outlined, color: azulMarino),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.titulo,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_imagen != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(_imagen!, height: 200, fit: BoxFit.cover, gaplessPlayback: true),
              ),
              const SizedBox(height: 8),
              const Row(
                children: [
                  Icon(Icons.check_circle, color: turquesa, size: 18),
                  SizedBox(width: 6),
                  Expanded(child: Text('Identificación escaneada. Recepción la verificará a tu llegada.')),
                ],
              ),
              const SizedBox(height: 12),
            ] else
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  'Escanea el frente de tu INE o pasaporte en un lugar con buena luz.',
                  style: TextStyle(color: Colors.black54),
                ),
              ),
            if (_cargando)
              const Center(child: CircularProgressIndicator())
            else
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      icon: const Icon(Icons.photo_camera),
                      label: Text(_imagen == null ? 'Escanear' : 'Repetir'),
                      onPressed: () => _escanear(ImageSource.camera),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Galería'),
                      onPressed: () => _escanear(ImageSource.gallery),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
