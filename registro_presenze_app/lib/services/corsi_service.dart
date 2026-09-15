import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';
import '../models/corso.dart';

class CorsiService {
  Future<List<Corso>> getCorsi() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/corsi'),
      headers: ApiConfig.authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception('Errore nel caricamento dei corsi');
    }

    final List<dynamic> jsonList = jsonDecode(response.body);

    return jsonList.map((json) => Corso.fromJson(json)).toList();
  }

  Future<List<Corso>> getMieiCorsi() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/corsi/miei'),
      headers: ApiConfig.authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Errore nel caricamento dei corsi del docente '
        '(${response.statusCode}): ${response.body}',
      );
    }

    final List<dynamic> jsonList = jsonDecode(response.body);

    return jsonList.map((json) => Corso.fromJson(json)).toList();
  }

  Future<void> createCorso({
    required String nome,
    String? codice,
    String? descrizione,
  }) async {
    final body = {'nome': nome, 'codice': codice, 'descrizione': descrizione};

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/corsi'),
      headers: ApiConfig.authHeaders,
      body: jsonEncode(body),
    );

    if (response.statusCode != 201) {
      throw Exception('Errore nella creazione del corso');
    }
  }

  Future<void> updateCorso({
    required int id,
    required String nome,
    String? codice,
    String? descrizione,
    required bool attivo,
  }) async {
    final body = {
      'nome': nome,
      'codice': codice,
      'descrizione': descrizione,
      'attivo': attivo,
    };

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/corsi/$id'),
      headers: ApiConfig.authHeaders,
      body: jsonEncode(body),
    );

    if (response.statusCode != 204) {
      throw Exception('Errore nel salvataggio del corso');
    }
  }
}
