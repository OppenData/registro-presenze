import 'package:flutter/material.dart';

import '../models/studente.dart';
import 'studente_form_page.dart';
import '../services/studenti_service.dart';

class StudenteDetailPage extends StatelessWidget {
  const StudenteDetailPage({super.key, required this.studente});

  final Studente studente;

  String _nomeStato(int stato) {
    switch (stato) {
      case 0:
        return 'Attivo';
      case 1:
        return 'Diplomato';
      case 2:
        return 'Ritirato';
      case 3:
        return 'Trasferito';
      case 4:
        return 'Sospeso';
      default:
        return 'Sconosciuto';
    }
  }

  String _valore(String? value) {
    if (value == null || value.isEmpty) {
      return '-';
    }

    return value;
  }

  String _dataNascita() {
    final data = studente.dataNascita;

    if (data == null) {
      return '-';
    }

    return '${data.day.toString().padLeft(2, '0')}/'
        '${data.month.toString().padLeft(2, '0')}/'
        '${data.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dettaglio studente'),
        actions: [
          IconButton(
            onPressed: () async {
              final salvato = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => StudenteFormPage(studente: studente),
                ),
              );

              if (salvato == true && context.mounted) {
                Navigator.of(context).pop(true);
              }
            },

            icon: const Icon(Icons.edit),
            tooltip: 'Modifica',
          ),
          PopupMenuButton<int>(
            tooltip: 'Cambio stato',
            onSelected: (stato) async {
              await StudentiService().cambiaStatoStudente(
                id: studente.id,
                stato: stato,
              );

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Stato studente aggiornato.')),
                );

                Navigator.of(context).pop(true);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 0, child: Text('Segna come attivo')),
              PopupMenuItem(value: 1, child: Text('Segna come diplomato')),
              PopupMenuItem(value: 2, child: Text('Segna come ritirato')),
              PopupMenuItem(value: 3, child: Text('Segna come trasferito')),
              PopupMenuItem(value: 4, child: Text('Segna come sospeso')),
            ],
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
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(
                    studente.nomeCompleto,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('Stato: ${_nomeStato(studente.stato)}'),
                ),
                const Divider(height: 1),
                _RigaDettaglio(label: 'Nome', value: studente.nome),
                _RigaDettaglio(label: 'Cognome', value: studente.cognome),
                _RigaDettaglio(label: 'Email', value: _valore(studente.email)),
                _RigaDettaglio(
                  label: 'Telefono',
                  value: _valore(studente.telefono),
                ),
                _RigaDettaglio(
                  label: 'Matricola',
                  value: _valore(studente.matricola),
                ),
                _RigaDettaglio(
                  label: 'Codice fiscale',
                  value: _valore(studente.codiceFiscale),
                ),
                _RigaDettaglio(label: 'Data nascita', value: _dataNascita()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RigaDettaglio extends StatelessWidget {
  const _RigaDettaglio({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(title: Text(label), subtitle: Text(value), dense: true);
  }
}
