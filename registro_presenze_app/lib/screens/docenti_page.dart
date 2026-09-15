import 'package:flutter/material.dart';

import '../models/docente.dart';
import '../services/docenti_service.dart';
import '../widgets/errore_caricamento.dart';
import 'docente_detail_page.dart';
import 'docente_form_page.dart';

class DocentiPage extends StatefulWidget {
  const DocentiPage({super.key});

  @override
  State<DocentiPage> createState() => _DocentiPageState();
}

class _DocentiPageState extends State<DocentiPage> {
  final DocentiService _docentiService = DocentiService();

  late Future<List<Docente>> _futureDocenti;

  @override
  void initState() {
    super.initState();
    _futureDocenti = _docentiService.getDocenti();
  }

  void _ricaricaDocenti() {
    setState(() {
      _futureDocenti = _docentiService.getDocenti();
    });
  }

  String _statoDocente(bool attivo) {
    return attivo ? 'Attivo' : 'Non attivo';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Docenti'),
        actions: [
          IconButton(
            onPressed: () async {
              final creato = await Navigator.of(context).push<bool>(
                MaterialPageRoute(builder: (_) => const DocenteFormPage()),
              );

              if (creato == true) {
                _ricaricaDocenti();
              }
            },
            icon: const Icon(Icons.add),
            tooltip: 'Nuovo docente',
          ),

          IconButton(
            onPressed: _ricaricaDocenti,
            icon: const Icon(Icons.refresh),
            tooltip: 'Ricarica',
          ),
        ],
      ),
      body: FutureBuilder<List<Docente>>(
        future: _futureDocenti,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return ErroreCaricamento(
              messaggio: snapshot.error.toString(),
              onRetry: _ricaricaDocenti,
            );
          }

          final docenti = snapshot.data ?? [];

          if (docenti.isEmpty) {
            return const Center(child: Text('Nessun docente trovato.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docenti.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final docente = docenti[index];

              return Card(
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListTile(
                  leading: const Icon(Icons.school),
                  title: Text(
                    docente.nomeCompleto,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  onTap: () async {
                    final aggiornato = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
                        builder: (_) => DocenteDetailPage(docente: docente),
                      ),
                    );

                    if (aggiornato == true) {
                      _ricaricaDocenti();
                    }
                  },

                  trailing: const Icon(Icons.chevron_right),

                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Email: ${docente.email}'),
                        Text('Stato: ${_statoDocente(docente.attivo)}'),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
