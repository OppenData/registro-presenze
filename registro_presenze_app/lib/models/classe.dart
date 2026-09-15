class Classe {
  final int id;
  final String nome;
  final String annoFormativo;
  final String? descrizione;
  final bool attiva;
  final int corsoId;
  final String corsoNome;

  const Classe({
    required this.id,
    required this.nome,
    required this.annoFormativo,
    required this.descrizione,
    required this.attiva,
    required this.corsoId,
    required this.corsoNome,
  });

  factory Classe.fromJson(Map<String, dynamic> json) {
    return Classe(
      id: json['id'],
      nome: json['nome'],
      annoFormativo: json['annoFormativo'],
      descrizione: json['descrizione'],
      attiva: json['attiva'],
      corsoId: json['corsoId'],
      corsoNome: json['corsoNome'],
    );
  }
}
