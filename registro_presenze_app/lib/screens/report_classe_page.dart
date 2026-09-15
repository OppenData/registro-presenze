import 'package:flutter/material.dart';

import '../models/report_assenze_classe.dart';
import '../services/report_service.dart';
import '../widgets/errore_caricamento.dart';
import '../widgets/report_riga.dart';
import 'report_studente_page.dart';

class ReportClassePage extends StatefulWidget {
  const ReportClassePage({super.key, required this.classeId});

  final int classeId;

  @override
  State<ReportClassePage> createState() => _ReportClassePageState();
}

class _ReportClassePageState extends State<ReportClassePage> {
  final ReportService _reportService = ReportService();

  late Future<ReportAssenzeClasse> _futureReport;

  @override
  void initState() {
    super.initState();
    _futureReport = _reportService.getReportAssenzeClasse(widget.classeId);
  }

  void _ricaricaReport() {
    setState(() {
      _futureReport = _reportService.getReportAssenzeClasse(widget.classeId);
    });
  }

  Color _colorePercentualeAssenze(double percentuale) {
    if (percentuale <= 10) {
      return Colors.green;
    }

    if (percentuale <= 25) {
      return Colors.orange;
    }

    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report classe'),
        actions: [
          IconButton(
            onPressed: _ricaricaReport,
            icon: const Icon(Icons.refresh),
            tooltip: 'Ricarica',
          ),
        ],
      ),
      body: FutureBuilder<ReportAssenzeClasse>(
        future: _futureReport,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return ErroreCaricamento(
              messaggio: snapshot.error.toString(),
              onRetry: _ricaricaReport,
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
                        report.classeNome,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Studenti: ${report.totaleStudenti}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Assenze classe: ${report.totaleAssenze}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Percentuale assenze: ${report.percentualeAssenze.toStringAsFixed(1)}%',
                        style: TextStyle(
                          color: _colorePercentualeAssenze(
                            report.percentualeAssenze,
                          ),
                          fontWeight: FontWeight.w600,
                        ),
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
              const SizedBox(height: 16),
              Text('Studenti', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              ...report.studenti.map(
                (studente) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListTile(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ReportStudentePage(
                            studenteId: studente.studenteId,
                          ),
                        ),
                      );
                    },
                    title: Text(
                      studente.studenteNomeCompleto,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Assenze: ${studente.totaleAssenze} | '
                            'Ritardi: ${studente.totaleRitardi} | '
                            'Giustificate: ${studente.totaleGiustificate}',
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Percentuale assenze: ${studente.percentualeAssenze.toStringAsFixed(1)}%',
                            style: TextStyle(
                              color: _colorePercentualeAssenze(
                                studente.percentualeAssenze,
                              ),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
