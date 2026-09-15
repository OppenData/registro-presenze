class Lezione {
  final int id;
  final int assegnazioneDocenteClasseId;
  final int classeId;
  final String docenteNomeCompleto;
  final String classeNome;
  final String materiaNome;
  final DateTime data;
  final String oraInizio;
  final String oraFine;
  final String? argomento;
  final String? aula;
  final bool attiva;

  const Lezione({
    required this.id,
    required this.assegnazioneDocenteClasseId,
    required this.docenteNomeCompleto,
    required this.classeNome,
    required this.materiaNome,
    required this.data,
    required this.oraInizio,
    required this.oraFine,
    required this.argomento,
    required this.aula,
    required this.attiva,
    required this.classeId,
  });

  factory Lezione.fromJson(Map<String, dynamic> json) {
    return Lezione(
      id: json['id'],
      assegnazioneDocenteClasseId: json['assegnazioneDocenteClasseId'],
      classeId: json['classeId'],
      docenteNomeCompleto: json['docenteNomeCompleto'],
      classeNome: json['classeNome'],
      materiaNome: json['materiaNome'],
      data: DateTime.parse(json['data']),
      oraInizio: json['oraInizio'],
      oraFine: json['oraFine'],
      argomento: json['argomento'],
      aula: json['aula'],
      attiva: json['attiva'],
    );
  }
}
