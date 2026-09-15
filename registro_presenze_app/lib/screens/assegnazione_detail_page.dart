import 'package:flutter/material.dart';

import '../models/assegnazione_docente_classe.dart';
import 'assegnazione_form_page.dart';

class AssegnazioneDetailPage extends StatelessWidget {
  const AssegnazioneDetailPage({super.key, required this.assegnazione});

  final AssegnazioneDocenteClasse assegnazione;

  String _statoAssegnazione(bool attiva) {
    return attiva ? 'Attiva' : 'Non attiva';
  }

  String _formatData(DateTime? data) {
    if (data == null) {
      return '-';
    }

    return '${data.day.toString().padLeft(2, '0')}/'
        '${data.month.toString().padLeft(2, '0')}/'
        '${data.year}';
  }

  Widget _riga(String etichetta, String valore) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              etichetta,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(valore)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dettaglio assegnazione'),
        actions: [
          IconButton(
            onPressed: () async {
              final salvata = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) =>
                      AssegnazioneFormPage(assegnazione: assegnazione),
                ),
              );

              if (salvata == true && context.mounted) {
                Navigator.of(context).pop(true);
              }
            },
            icon: const Icon(Icons.edit),
            tooltip: 'Modifica',
          ),
        ],
      ),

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
                  _riga('Docente', assegnazione.docenteNomeCompleto),
                  _riga('Classe', assegnazione.classeNome),
                  _riga('Materia', assegnazione.materiaNome),
                  _riga('Inizio', _formatData(assegnazione.dataInizio)),
                  _riga('Fine', _formatData(assegnazione.dataFine)),
                  _riga('Stato', _statoAssegnazione(assegnazione.attiva)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
