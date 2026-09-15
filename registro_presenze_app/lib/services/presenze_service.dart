import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';
import '../models/registro_lezione_studente.dart';

class PresenzeService {
  Future<List<RegistroLezioneStudente>> getRegistroLezione(
    int lezioneId,
  ) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/presenze/lezione/$lezioneId/registro'),
      headers: ApiConfig.authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception(
        _messaggioErrore(
          response,
          'Errore nel caricamento del registro lezione',
        ),
      );
    }

    final List<dynamic> jsonList = jsonDecode(response.body);

    return jsonList
        .map((json) => RegistroLezioneStudente.fromJson(json))
        .toList();
  }

  Future<void> salvaRegistroLezione(
    int lezioneId,
    List<RegistroLezioneStudente> registro,
  ) async {
    final body = registro
        .map(
          (studente) => {
            'studenteId': studente.studenteId,
            'stato': studente.stato ?? 0,
            'nota': studente.nota,
          },
        )
        .toList();

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/presenze/lezione/$lezioneId/registro'),
      headers: ApiConfig.authHeaders,
      body: jsonEncode(body),
    );

    if (response.statusCode != 204) {
      throw Exception(
        _messaggioErrore(
          response,
          'Errore nel salvataggio del registro lezione',
        ),
      );
    }
  }

  String _messaggioErrore(http.Response response, String fallback) {
    final messaggio = response.body.trim();

    if (messaggio.isEmpty) {
      return fallback;
    }

    return messaggio;
  }
}
