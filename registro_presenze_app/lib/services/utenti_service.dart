import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';
import '../models/utente.dart';

class UtentiService {
  Future<List<Utente>> getUtenti() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/utenti'),
      headers: ApiConfig.authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Errore nel caricamento degli utenti '
        '(${response.statusCode}): ${response.body}',
      );
    }

    final List<dynamic> jsonList = jsonDecode(response.body);

    return jsonList
        .map((json) => Utente.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<void> createUtente({
    required String email,
    required String password,
    required int ruolo,
    int? docenteId,
    int? studenteId,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/utenti'),
      headers: ApiConfig.authHeaders,
      body: jsonEncode({
        'email': email,
        'password': password,
        'ruolo': ruolo,
        'docenteId': docenteId,
        'studenteId': studenteId,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception(
        'Errore nella creazione dell utente '
        '(${response.statusCode}): ${response.body}',
      );
    }
  }

  Future<void> updateUtente({
    required int id,
    required String email,
    String? password,
    required int ruolo,
    required bool attivo,
    int? docenteId,
    int? studenteId,
  }) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/utenti/$id'),
      headers: ApiConfig.authHeaders,
      body: jsonEncode({
        'email': email,
        'password': password,
        'ruolo': ruolo,
        'attivo': attivo,
        'docenteId': docenteId,
        'studenteId': studenteId,
      }),
    );

    if (response.statusCode != 204) {
      throw Exception(
        'Errore nel salvataggio dell utente '
        '(${response.statusCode}): ${response.body}',
      );
    }
  }
}
