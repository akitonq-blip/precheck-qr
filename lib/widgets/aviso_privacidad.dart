import 'package:flutter/material.dart';

import '../main.dart';

const String textoPrivacidad =
    'Tu información es privada y confidencial. Solo la usa el personal del hotel '
    'para tu registro de llegada y no se comparte con terceros. Al terminar tu '
    'estancia puedes solicitar en recepción la eliminación de tus datos y documentos.';

// Tarjeta con el aviso de privacidad para el huésped
class AvisoPrivacidad extends StatelessWidget {
  const AvisoPrivacidad({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.verified_user, color: turquesa),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Privacidad', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  SizedBox(height: 6),
                  Text(textoPrivacidad, style: TextStyle(color: Colors.black87, height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
