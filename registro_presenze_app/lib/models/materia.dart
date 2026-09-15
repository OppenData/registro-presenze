class Materia {
  final int id;
  final String nome;
  final String? descrizione;
  final bool attiva;

  const Materia({
    required this.id,
    required this.nome,
    required this.descrizione,
    required this.attiva,
  });

  factory Materia.fromJson(Map<String, dynamic> json) {
    return Materia(
      id: json['id'],
      nome: json['nome'],
      descrizione: json['descrizione'],
      attiva: json['attiva'],
    );
  }
}
