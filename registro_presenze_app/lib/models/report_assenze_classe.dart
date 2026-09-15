import 'report_assenze_studente.dart';

class ReportAssenzeClasse {
  final int classeId;
  final String classeNome;
  final int totaleStudenti;
  final int totaleLezioni;
  final int totalePresenze;
  final int totaleAssenze;
  final int totaleRitardi;
  final int totaleUsciteAnticipate;
  final int totaleGiustificate;
  final double percentualeAssenze;
  final List<ReportAssenzeStudente> studenti;

  const ReportAssenzeClasse({
    required this.classeId,
    required this.classeNome,
    required this.totaleStudenti,
    required this.totaleLezioni,
    required this.totalePresenze,
    required this.totaleAssenze,
    required this.totaleRitardi,
    required this.totaleUsciteAnticipate,
    required this.totaleGiustificate,
    required this.percentualeAssenze,
    required this.studenti,
  });

  factory ReportAssenzeClasse.fromJson(Map<String, dynamic> json) {
    final studentiJson = json['studenti'] as List<dynamic>;

    return ReportAssenzeClasse(
      classeId: json['classeId'],
      classeNome: json['classeNome'],
      totaleStudenti: json['totaleStudenti'],
      totaleLezioni: json['totaleLezioni'],
      totalePresenze: json['totalePresenze'],
      totaleAssenze: json['totaleAssenze'],
      totaleRitardi: json['totaleRitardi'],
      totaleUsciteAnticipate: json['totaleUsciteAnticipate'],
      totaleGiustificate: json['totaleGiustificate'],
      percentualeAssenze: (json['percentualeAssenze'] as num).toDouble(),
      studenti: studentiJson
          .map(
            (studenteJson) => ReportAssenzeStudente.fromJson(
              studenteJson as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }
}
