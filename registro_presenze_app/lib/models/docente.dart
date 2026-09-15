class Docente {
  final int id;
  final String nome;
  final String cognome;
  final String email;
  final bool attivo;

  const Docente({
    required this.id,
    required this.nome,
    required this.cognome,
    required this.email,
    required this.attivo,
  });

  String get nomeCompleto => '$cognome $nome';

  factory Docente.fromJson(Map<String, dynamic> json) {
    return Docente(
      id: json['id'],
      nome: json['nome'],
      cognome: json['cognome'],
      email: json['email'],
      attivo: json['attivo'],
    );
  }
}
