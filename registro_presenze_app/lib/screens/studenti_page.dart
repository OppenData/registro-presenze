import 'package:flutter/material.dart';

import '../models/studente.dart';
import '../services/studenti_service.dart';
import '../widgets/errore_caricamento.dart';
import 'studente_detail_page.dart';
import 'studente_form_page.dart';

class StudentiPage extends StatefulWidget {
  const StudentiPage({super.key, this.classeId, this.classeNome});

  final int? classeId;
  final String? classeNome;

  @override
  State<StudentiPage> createState() => _StudentiPageState();
}

class _StudentiPageState extends State<StudentiPage> {
  final StudentiService _studentiService = StudentiService();

  late Future<List<Studente>> _futureStudenti;
  bool get _haFiltroClasse => widget.classeId != null;

  @override
  void initState() {
    super.initState();
    _futureStudenti = _caricaStudenti();
  }

  Future<List<Studente>> _caricaStudenti() {
    final classeId = widget.classeId;

    if (classeId != null) {
      return _studentiService.getStudentiByClasse(classeId);
    }

    return _studentiService.getStudenti();
  }

  void _ricaricaStudenti() {
    setState(() {
      _futureStudenti = _caricaStudenti();
    });
  }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _haFiltroClasse ? 'Studenti - ${widget.classeNome}' : 'Studenti',
        ),
        actions: [
          IconButton(
            onPressed: () async {
              final creato = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => StudenteFormPage(classeId: widget.classeId),
                ),
              );

              if (creato == true) {
                _ricaricaStudenti();
              }
            },
            icon: const Icon(Icons.add),
            tooltip: 'Nuovo studente',
          ),
          IconButton(
            onPressed: _ricaricaStudenti,
            icon: const Icon(Icons.refresh),
            tooltip: 'Ricarica',
          ),
        ],
      ),
      body: FutureBuilder<List<Studente>>(
        future: _futureStudenti,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return ErroreCaricamento(
              messaggio: snapshot.error.toString(),
              onRetry: _ricaricaStudenti,
            );
          }

          final studenti = snapshot.data ?? [];

          if (studenti.isEmpty) {
            return const Center(child: Text('Nessuno studente trovato.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: studenti.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final studente = studenti[index];

              return Card(
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(
                    studente.nomeCompleto,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  onTap: () async {
                    final aggiornato = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
                        builder: (_) => StudenteDetailPage(studente: studente),
                      ),
                    );

                    if (aggiornato == true) {
                      _ricaricaStudenti();
                    }
                  },

                  trailing: const Icon(Icons.chevron_right),

                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (studente.matricola != null &&
                            studente.matricola!.isNotEmpty)
                          Text('Matricola: ${studente.matricola}'),
                        if (studente.email != null &&
                            studente.email!.isNotEmpty)
                          Text('Email: ${studente.email}'),
                        if (studente.codiceFiscale != null &&
                            studente.codiceFiscale!.isNotEmpty)
                          Text('CF: ${studente.codiceFiscale}'),
                        Text('Stato: ${_nomeStato(studente.stato)}'),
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
