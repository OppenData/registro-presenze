class AssegnazioneDocenteClasse {
  final int id;

  final int docenteId;
  final String docenteNomeCompleto;

  final int classeId;
  final String classeNome;

  final int materiaId;
  final String materiaNome;

  final DateTime? dataInizio;
  final DateTime? dataFine;

  final bool attiva;

  const AssegnazioneDocenteClasse({
    required this.id,
    required this.docenteId,
    required this.docenteNomeCompleto,
    required this.classeId,
    required this.classeNome,
    required this.materiaId,
    required this.materiaNome,
    required this.dataInizio,
    required this.dataFine,
    required this.attiva,
  });

  factory AssegnazioneDocenteClasse.fromJson(Map<String, dynamic> json) {
    return AssegnazioneDocenteClasse(
      id: json['id'],
      docenteId: json['docenteId'],
      docenteNomeCompleto: json['docenteNomeCompleto'],
      classeId: json['classeId'],
      classeNome: json['classeNome'],
      materiaId: json['materiaId'],
      materiaNome: json['materiaNome'],
      dataInizio: json['dataInizio'] == null
          ? null
          : DateTime.parse(json['dataInizio']),
      dataFine: json['dataFine'] == null
          ? null
          : DateTime.parse(json['dataFine']),
      attiva: json['attiva'],
    );
  }
}
