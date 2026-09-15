import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';
import '../models/lezione.dart';

class LezioniService {
  Future<List<Lezione>> getLezioni() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/lezioni'),
      headers: ApiConfig.authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception('Errore nel caricamento delle lezioni');
    }

    final List<dynamic> jsonList = jsonDecode(response.body);

    return jsonList.map((json) => Lezione.fromJson(json)).toList();
  }

  Future<List<Lezione>> getMieLezioni() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/lezioni/mie'),
      headers: ApiConfig.authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Errore nel caricamento delle lezioni del docente '
        '(${response.statusCode}): ${response.body}',
      );
    }

    final List<dynamic> jsonList = jsonDecode(response.body);

    return jsonList.map((json) => Lezione.fromJson(json)).toList();
  }

  Future<List<Lezione>> getMieLezioniByClasse(int classeId) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/lezioni/mie/classe/$classeId'),
      headers: ApiConfig.authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Errore nel caricamento delle lezioni del docente per la classe '
        '(${response.statusCode}): ${response.body}',
      );
    }

    final List<dynamic> jsonList = jsonDecode(response.body);

    return jsonList.map((json) => Lezione.fromJson(json)).toList();
  }

  Future<List<Lezione>> getMieLezioniStudente() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/lezioni/studente/mie'),
      headers: ApiConfig.authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Errore nel caricamento delle lezioni dello studente '
        '(${response.statusCode}): ${response.body}',
      );
    }

    final List<dynamic> jsonList = jsonDecode(response.body);

    return jsonList.map((json) => Lezione.fromJson(json)).toList();
  }

  Future<List<Lezione>> getLezioniByClasse(int classeId) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/lezioni/classe/$classeId'),
      headers: ApiConfig.authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Errore nel caricamento delle lezioni della classe '
        '(${response.statusCode}): ${response.body}',
      );
    }

    final List<dynamic> jsonList = jsonDecode(response.body);

    return jsonList.map((json) => Lezione.fromJson(json)).toList();
  }

  Future<void> createLezione({
    required int assegnazioneDocenteClasseId,
    required String data,
    required String oraInizio,
    required String oraFine,
    String? argomento,
    String? aula,
  }) async {
    final body = {
      'assegnazioneDocenteClasseId': assegnazioneDocenteClasseId,
      'data': data,
      'oraInizio': oraInizio,
      'oraFine': oraFine,
      'argomento': argomento,
      'aula': aula,
    };

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/lezioni'),
      headers: ApiConfig.authHeaders,
      body: jsonEncode(body),
    );

    if (response.statusCode != 201) {
      throw Exception(
        'Errore nella creazione della lezione '
        '(${response.statusCode}): ${response.body}',
      );
    }
  }

  Future<void> updateLezione({
    required int id,
    required int assegnazioneDocenteClasseId,
    required String data,
    required String oraInizio,
    required String oraFine,
    String? argomento,
    String? aula,
    required bool attiva,
  }) async {
    final body = {
      'assegnazioneDocenteClasseId': assegnazioneDocenteClasseId,
      'data': data,
      'oraInizio': oraInizio,
      'oraFine': oraFine,
      'argomento': argomento,
      'aula': aula,
      'attiva': attiva,
    };

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/lezioni/$id'),
      headers: ApiConfig.authHeaders,
      body: jsonEncode(body),
    );

    if (response.statusCode != 204) {
      throw Exception(
        'Errore nel salvataggio della lezione '
        '(${response.statusCode}): ${response.body}',
      );
    }
  }
}
