class ReportAssenzeMateria {
  final int materiaId;
  final String materiaNome;
  final int totaleLezioni;
  final int totalePresenze;
  final int totaleAssenze;
  final int totaleRitardi;
  final int totaleUsciteAnticipate;
  final int totaleGiustificate;
  final double percentualeAssenze;

  const ReportAssenzeMateria({
    required this.materiaId,
    required this.materiaNome,
    required this.totaleLezioni,
    required this.totalePresenze,
    required this.totaleAssenze,
    required this.totaleRitardi,
    required this.totaleUsciteAnticipate,
    required this.totaleGiustificate,
    required this.percentualeAssenze,
  });

  factory ReportAssenzeMateria.fromJson(Map<String, dynamic> json) {
    return ReportAssenzeMateria(
      materiaId: json['materiaId'],
      materiaNome: json['materiaNome'],
      totaleLezioni: json['totaleLezioni'],
      totalePresenze: json['totalePresenze'],
      totaleAssenze: json['totaleAssenze'],
      totaleRitardi: json['totaleRitardi'],
      totaleUsciteAnticipate: json['totaleUsciteAnticipate'],
      totaleGiustificate: json['totaleGiustificate'],
      percentualeAssenze: (json['percentualeAssenze'] as num).toDouble(),
    );
  }
}
