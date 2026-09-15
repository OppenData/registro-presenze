import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/lezione.dart';

class LezioneDetailPage extends StatelessWidget {
  const LezioneDetailPage({super.key, required this.lezione});

  final Lezione lezione;

  String _formatOra(String value) {
    if (value.length >= 5) {
      return value.substring(0, 5);
    }

    return value;
  }

  @override
  Widget build(BuildContext context) {
    final data = DateFormat('dd/MM/yyyy').format(lezione.data);
    final orario =
        '${_formatOra(lezione.oraInizio)} - ${_formatOra(lezione.oraFine)}';

    return Scaffold(
      appBar: AppBar(title: const Text('Dettaglio lezione')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lezione.materiaNome,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  Text('Classe: ${lezione.classeNome}'),
                  Text('Docente: ${lezione.docenteNomeCompleto}'),
                  Text('Data: $data'),
                  Text('Orario: $orario'),
                  if (lezione.aula != null && lezione.aula!.isNotEmpty)
                    Text('Aula: ${lezione.aula}'),
                  if (lezione.argomento != null &&
                      lezione.argomento!.isNotEmpty)
                    Text('Argomento: ${lezione.argomento}'),
                  Text('Stato: ${lezione.attiva ? 'Attiva' : 'Chiusa'}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
