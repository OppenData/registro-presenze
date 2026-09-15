class RegistroLezioneStudente {
  final int studenteId;
  final String studenteNomeCompleto;
  final int? presenzaId;
  final int? stato;
  final String? nota;
  final bool presenzaRegistrata;

  const RegistroLezioneStudente({
    required this.studenteId,
    required this.studenteNomeCompleto,
    required this.presenzaId,
    required this.stato,
    required this.nota,
    required this.presenzaRegistrata,
  });

  factory RegistroLezioneStudente.fromJson(Map<String, dynamic> json) {
    return RegistroLezioneStudente(
      studenteId: json['studenteId'],
      studenteNomeCompleto: json['studenteNomeCompleto'],
      presenzaId: json['presenzaId'],
      stato: json['stato'],
      nota: json['nota'],
      presenzaRegistrata: json['presenzaRegistrata'],
    );
  }

  RegistroLezioneStudente copyWith({int? stato, String? nota}) {
    return RegistroLezioneStudente(
      studenteId: studenteId,
      studenteNomeCompleto: studenteNomeCompleto,
      presenzaId: presenzaId,
      stato: stato ?? this.stato,
      nota: nota ?? this.nota,
      presenzaRegistrata: presenzaRegistrata,
    );
  }
}
