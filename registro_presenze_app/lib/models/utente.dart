class Utente {
  final int id;
  final String email;
  final int ruolo;
  final bool attivo;
  final int? docenteId;
  final int? studenteId;
  final String? docenteNome;
  final String? studenteNome;

  const Utente({
    required this.id,
    required this.email,
    required this.ruolo,
    required this.attivo,
    required this.docenteId,
    required this.studenteId,
    required this.docenteNome,
    required this.studenteNome,
  });

  factory Utente.fromJson(Map<String, dynamic> json) {
    return Utente(
      id: json['id'],
      email: json['email'],
      ruolo: json['ruolo'],
      attivo: json['attivo'],
      docenteId: json['docenteId'],
      studenteId: json['studenteId'],
      docenteNome: json['docenteNomeCompleto'],
      studenteNome: json['studenteNomeCompleto'],
    );
  }
}
