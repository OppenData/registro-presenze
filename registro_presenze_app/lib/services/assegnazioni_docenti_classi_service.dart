import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';
import '../models/assegnazione_docente_classe.dart';

class AssegnazioniDocentiClassiService {
  Future<List<AssegnazioneDocenteClasse>> getAssegnazioni() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/assegnazionidocenticlassi'),
      headers: ApiConfig.authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception('Errore nel caricamento delle assegnazioni');
    }

    final List<dynamic> jsonList = jsonDecode(response.body);

    return jsonList
        .map((json) => AssegnazioneDocenteClasse.fromJson(json))
        .toList();
  }

  Future<List<AssegnazioneDocenteClasse>> getAssegnazioniByClasse(
    int classeId,
  ) async {
    final response = await http.get(
      Uri.parse(
        '${ApiConfig.baseUrl}/assegnazionidocenticlassi/classe/$classeId',
      ),
      headers: ApiConfig.authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Errore nel caricamento delle assegnazioni della classe '
        '(${response.statusCode}): ${response.body}',
      );
    }

    final List<dynamic> jsonList = jsonDecode(response.body);

    return jsonList
        .map((json) => AssegnazioneDocenteClasse.fromJson(json))
        .toList();
  }

  Future<void> createAssegnazione({
    required int docenteId,
    required int classeId,
    required int materiaId,
    String? dataInizio,
    String? dataFine,
  }) async {
    final body = {
      'docenteId': docenteId,
      'classeId': classeId,
      'materiaId': materiaId,
      'dataInizio': dataInizio,
      'dataFine': dataFine,
    };

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/assegnazionidocenticlassi'),
      headers: ApiConfig.authHeaders,
      body: jsonEncode(body),
    );

    if (response.statusCode != 201) {
      throw Exception(
        'Errore nella creazione dell assegnazione '
        '(${response.statusCode}): ${response.body}',
      );
    }
  }

  Future<void> updateAssegnazione({
    required int id,
    required int materiaId,
    String? dataInizio,
    String? dataFine,
    required bool attiva,
  }) async {
    final body = {
      'materiaId': materiaId,
      'dataInizio': dataInizio,
      'dataFine': dataFine,
      'attiva': attiva,
    };

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/assegnazionidocenticlassi/$id'),
      headers: ApiConfig.authHeaders,
      body: jsonEncode(body),
    );

    if (response.statusCode != 204) {
      throw Exception(
        'Errore nel salvataggio dell assegnazione '
        '(${response.statusCode}): ${response.body}',
      );
    }
  }
}
