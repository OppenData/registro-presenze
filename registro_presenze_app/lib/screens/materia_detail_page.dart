import 'package:flutter/material.dart';

import '../models/materia.dart';
import 'materia_form_page.dart';


class MateriaDetailPage extends StatelessWidget {
  const MateriaDetailPage({super.key, required this.materia});

  final Materia materia;

  String _statoMateria(bool attiva) {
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
    title: const Text('Dettaglio materia'),
    actions: [
      IconButton(
        onPressed: () async {
          final salvato = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (_) => MateriaFormPage(materia: materia),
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
                  leading: const Icon(Icons.menu_book),
                  title: Text(
                    materia.nome,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('Stato: ${_statoMateria(materia.attiva)}'),
                ),
                const Divider(height: 1),
                _RigaDettaglio(label: 'Nome', value: materia.nome),
                _RigaDettaglio(
                  label: 'Descrizione',
                  value: _valore(materia.descrizione),
                ),
                _RigaDettaglio(
                  label: 'Stato',
                  value: _statoMateria(materia.attiva),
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
