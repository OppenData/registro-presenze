class Corso {
  final int id;
  final String nome;
  final String? codice;
  final String? descrizione;
  final bool attivo;

  const Corso({
    required this.id,
    required this.nome,
    required this.codice,
    required this.descrizione,
    required this.attivo,
  });

  factory Corso.fromJson(Map<String, dynamic> json) {
    return Corso(
      id: json['id'],
      nome: json['nome'],
      codice: json['codice'],
      descrizione: json['descrizione'],
      attivo: json['attivo'],
    );
  }
}
