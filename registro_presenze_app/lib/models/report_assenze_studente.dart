import 'report_assenze_materia.dart';

class ReportAssenzeStudente {
  final int studenteId;
  final String studenteNomeCompleto;
  final int totaleLezioni;
  final int totalePresenze;
  final int totaleAssenze;
  final int totaleRitardi;
  final int totaleUsciteAnticipate;
  final int totaleGiustificate;
  final double percentualeAssenze;
  final List<ReportAssenzeMateria> materie;

  const ReportAssenzeStudente({
    required this.studenteId,
    required this.studenteNomeCompleto,
    required this.totaleLezioni,
    required this.totalePresenze,
    required this.totaleAssenze,
    required this.totaleRitardi,
    required this.totaleUsciteAnticipate,
    required this.totaleGiustificate,
    required this.percentualeAssenze,
    required this.materie,
  });

  factory ReportAssenzeStudente.fromJson(Map<String, dynamic> json) {
    return ReportAssenzeStudente(
      studenteId: json['studenteId'],
      studenteNomeCompleto: json['studenteNomeCompleto'],
      totaleLezioni: json['totaleLezioni'],
      totalePresenze: json['totalePresenze'],
      totaleAssenze: json['totaleAssenze'],
      totaleRitardi: json['totaleRitardi'],
      totaleUsciteAnticipate: json['totaleUsciteAnticipate'],
      totaleGiustificate: json['totaleGiustificate'],
      percentualeAssenze: (json['percentualeAssenze'] as num).toDouble(),
      materie: (json['materie'] as List<dynamic>? ?? [])
          .map((item) => ReportAssenzeMateria.fromJson(item))
          .toList(),
    );
  }
}
