import 'package:flutter/material.dart';

import '../models/assegnazione_docente_classe.dart';
import '../services/assegnazioni_docenti_classi_service.dart';
import '../widgets/errore_caricamento.dart';
import 'assegnazione_detail_page.dart';
import 'assegnazione_form_page.dart';

class AssegnazioniPage extends StatefulWidget {
  const AssegnazioniPage({super.key});

  @override
  State<AssegnazioniPage> createState() => _AssegnazioniPageState();
}

class _AssegnazioniPageState extends State<AssegnazioniPage> {
  final AssegnazioniDocentiClassiService _assegnazioniService =
      AssegnazioniDocentiClassiService();

  late Future<List<AssegnazioneDocenteClasse>> _futureAssegnazioni;

  @override
  void initState() {
    super.initState();
    _futureAssegnazioni = _assegnazioniService.getAssegnazioni();
  }

  void _ricaricaAssegnazioni() {
    setState(() {
      _futureAssegnazioni = _assegnazioniService.getAssegnazioni();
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
        title: const Text('Assegnazioni'),
        actions: [
          IconButton(
            onPressed: () async {
              final creata = await Navigator.of(context).push<bool>(
                MaterialPageRoute(builder: (_) => const AssegnazioneFormPage()),
              );

              if (creata == true) {
                _ricaricaAssegnazioni();
              }
            },
            icon: const Icon(Icons.add),
            tooltip: 'Nuova assegnazione',
          ),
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
            return const Center(child: Text('Nessuna assegnazione trovata.'));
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
                  leading: const Icon(Icons.assignment_ind),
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
                  title: Text(
                    '${assegnazione.materiaNome} - ${assegnazione.classeNome}',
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
                ),
              );
            },
          );
        },
      ),
    );
  }
}
