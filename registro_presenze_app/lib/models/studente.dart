class Studente {
  final int id;
  final String nome;
  final String cognome;
  final String? email;
  final String? telefono;
  final String? matricola;
  final String? codiceFiscale;
  final DateTime? dataNascita;
  final int stato;

  const Studente({
    required this.id,
    required this.nome,
    required this.cognome,
    required this.email,
    required this.telefono,
    required this.matricola,
    required this.codiceFiscale,
    required this.dataNascita,
    required this.stato,
  });

  String get nomeCompleto => '$cognome $nome';

  factory Studente.fromJson(Map<String, dynamic> json) {
    return Studente(
      id: json['id'],
      nome: json['nome'],
      cognome: json['cognome'],
      email: json['email'],
      telefono: json['telefono'],
      matricola: json['matricola'],
      codiceFiscale: json['codiceFiscale'],
      dataNascita: json['dataNascita'] == null
          ? null
          : DateTime.parse(json['dataNascita']),
      stato: json['stato'],
    );
  }
}
