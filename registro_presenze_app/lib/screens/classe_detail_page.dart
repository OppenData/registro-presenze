import 'package:flutter/material.dart';
import 'classe_form_page.dart';
import '../models/classe.dart';

class ClasseDetailPage extends StatelessWidget {
  const ClasseDetailPage({super.key, required this.classe});

  final Classe classe;

  String _statoClasse(bool attiva) {
    return attiva ? 'Attiva' : 'Non attiva';
  }

  String _valore(String? value) {
    if (value == null || value.isEmpty) {
      return '-';
    }

    return value;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
    title: const Text('Dettaglio classe'),
    actions: [
      IconButton(
        onPressed: () async {
          final salvato = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (_) => ClasseFormPage(classe: classe),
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
                  leading: const Icon(Icons.groups),
                  title: Text(
                    classe.nome,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('Stato: ${_statoClasse(classe.attiva)}'),
                ),
                const Divider(height: 1),
                _RigaDettaglio(label: 'Nome', value: classe.nome),
                _RigaDettaglio(label: 'Corso', value: classe.corsoNome),
                _RigaDettaglio(
                  label: 'Anno formativo',
                  value: classe.annoFormativo,
                ),
                _RigaDettaglio(
                  label: 'Descrizione',
                  value: _valore(classe.descrizione),
                ),
                _RigaDettaglio(
                  label: 'Stato',
                  value: _statoClasse(classe.attiva),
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
