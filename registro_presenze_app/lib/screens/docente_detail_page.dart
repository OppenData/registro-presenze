import 'package:flutter/material.dart';
import 'docente_form_page.dart';
import '../models/docente.dart';

class DocenteDetailPage extends StatelessWidget {
  const DocenteDetailPage({super.key, required this.docente});

  final Docente docente;

  String _statoDocente(bool attivo) {
    return attivo ? 'Attivo' : 'Non attivo';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dettaglio docente'),
        actions: [
          IconButton(
            onPressed: () async {
              final salvato = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => DocenteFormPage(docente: docente),
                ),
              );

              if (salvato == true && context.mounted) {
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
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.school),
                  title: Text(
                    docente.nomeCompleto,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('Stato: ${_statoDocente(docente.attivo)}'),
                ),
                const Divider(height: 1),
                _RigaDettaglio(label: 'Nome', value: docente.nome),
                _RigaDettaglio(label: 'Cognome', value: docente.cognome),
                _RigaDettaglio(label: 'Email', value: docente.email),
                _RigaDettaglio(
                  label: 'Stato',
                  value: _statoDocente(docente.attivo),
                ),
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
