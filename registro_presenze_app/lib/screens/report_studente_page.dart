import 'package:flutter/material.dart';

import '../models/report_assenze_studente.dart';
import '../services/report_service.dart';
import '../widgets/errore_caricamento.dart';
import '../widgets/report_riga.dart';

class ReportStudentePage extends StatefulWidget {
  const ReportStudentePage({super.key, required this.studenteId});

  final int studenteId;

  @override
  State<ReportStudentePage> createState() => _ReportStudentePageState();
}

class _ReportStudentePageState extends State<ReportStudentePage> {
  final ReportService _reportService = ReportService();

  late Future<ReportAssenzeStudente> _futureReport;

  @override
  void initState() {
    super.initState();
    _futureReport = _reportService.getReportAssenzeStudente(widget.studenteId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Report studente')),
      body: FutureBuilder<ReportAssenzeStudente>(
        future: _futureReport,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return ErroreCaricamento(
              messaggio: snapshot.error.toString(),
              onRetry: () {
                setState(() {
                  _futureReport = _reportService.getReportAssenzeStudente(
                    widget.studenteId,
                  );
                });
              },
            );
          }

          final report = snapshot.data;

          if (report == null) {
            return const Center(child: Text('Report non disponibile.'));
          }

          return ListView(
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
                        report.studenteNomeCompleto,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Assenze: ${report.totaleAssenze}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Percentuale assenze: ${report.percentualeAssenze.toStringAsFixed(1)}%',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      ReportRiga(
                        label: 'Totale lezioni',
                        valore: report.totaleLezioni,
                      ),
                      ReportRiga(
                        label: 'Presenze',
                        valore: report.totalePresenze,
                      ),
                      ReportRiga(
                        label: 'Assenze',
                        valore: report.totaleAssenze,
                      ),
                      ReportRiga(
                        label: 'Ritardi',
                        valore: report.totaleRitardi,
                      ),
                      ReportRiga(
                        label: 'Uscite anticipate',
                        valore: report.totaleUsciteAnticipate,
                      ),
                      ReportRiga(
                        label: 'Giustificate',
                        valore: report.totaleGiustificate,
                      ),
                    ],
                  ),
                ),
              ),

              if (report.materie.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Dettaglio per materia',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                ...report.materie.map(
                  (materia) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            materia.materiaNome,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          ReportRiga(
                            label: 'Totale lezioni',
                            valore: materia.totaleLezioni,
                          ),
                          ReportRiga(
                            label: 'Presenze',
                            valore: materia.totalePresenze,
                          ),
                          ReportRiga(
                            label: 'Assenze',
                            valore: materia.totaleAssenze,
                          ),
                          ReportRiga(
                            label: 'Ritardi',
                            valore: materia.totaleRitardi,
                          ),
                          ReportRiga(
                            label: 'Uscite anticipate',
                            valore: materia.totaleUsciteAnticipate,
                          ),
                          ReportRiga(
                            label: 'Giustificate',
                            valore: materia.totaleGiustificate,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Percentuale assenze: ${materia.percentualeAssenze.toStringAsFixed(1)}%',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
