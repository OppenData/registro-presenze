import 'package:flutter/material.dart';

import '../models/assegnazione_docente_classe.dart';
import '../services/assegnazioni_docenti_classi_service.dart';
import '../widgets/errore_caricamento.dart';
import 'assegnazione_detail_page.dart';

class MaterieClassePage extends StatefulWidget {
  const MaterieClassePage({
    super.key,
    required this.classeId,
    required this.classeNome,
  });

  final int classeId;
  final String classeNome;

  @override
  State<MaterieClassePage> createState() => _MaterieClassePageState();
}

class _MaterieClassePageState extends State<MaterieClassePage> {
  final AssegnazioniDocentiClassiService _assegnazioniService =
      AssegnazioniDocentiClassiService();

  late Future<List<AssegnazioneDocenteClasse>> _futureAssegnazioni;

  @override
  void initState() {
    super.initState();
    _futureAssegnazioni = _assegnazioniService.getAssegnazioniByClasse(
      widget.classeId,
    );
  }

  void _ricaricaAssegnazioni() {
    setState(() {
      _futureAssegnazioni = _assegnazioniService.getAssegnazioniByClasse(
        widget.classeId,
      );
    });
  }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Materie - ${widget.classeNome}'),
        actions: [
          IconButton(
            onPressed: _ricaricaAssegnazioni,
            icon: const Icon(Icons.refresh),
            tooltip: 'Ricarica',
          ),
        ],
      ),
      body: FutureBuilder<List<AssegnazioneDocenteClasse>>(
        future: _futureAssegnazioni,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return ErroreCaricamento(
              messaggio: snapshot.error.toString(),
              onRetry: _ricaricaAssegnazioni,
            );
          }

          final assegnazioni = snapshot.data ?? [];

          if (assegnazioni.isEmpty) {
            return const Center(
              child: Text('Nessuna materia assegnata a questa classe.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: assegnazioni.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final assegnazione = assegnazioni[index];

              return Card(
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListTile(
                  leading: const Icon(Icons.menu_book),
                  title: Text(
                    assegnazione.materiaNome,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Docente: ${assegnazione.docenteNomeCompleto}'),
                        Text(
                          'Periodo: ${_formatData(assegnazione.dataInizio)} - ${_formatData(assegnazione.dataFine)}',
                        ),
                        Text(
                          'Stato: ${_statoAssegnazione(assegnazione.attiva)}',
                        ),
                      ],
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final aggiornata = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
                        builder: (_) =>
                            AssegnazioneDetailPage(assegnazione: assegnazione),
                      ),
                    );

                    if (aggiornata == true) {
                      _ricaricaAssegnazioni();
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
