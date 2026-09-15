import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';
import '../models/docente.dart';

class DocentiService {
  Future<List<Docente>> getDocenti() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/docenti'),
      headers: ApiConfig.authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception('Errore nel caricamento dei docenti');
    }

    final List<dynamic> jsonList = jsonDecode(response.body);

    return jsonList.map((json) => Docente.fromJson(json)).toList();
  }

  Future<void> createDocente({
    required String nome,
    required String cognome,
    required String email,
  }) async {
    final body = {'nome': nome, 'cognome': cognome, 'email': email};

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/docenti'),
      headers: ApiConfig.authHeaders,
      body: jsonEncode(body),
    );

    if (response.statusCode != 201) {
      throw Exception('Errore nella creazione del docente');
    }
  }

  Future<void> updateDocente({
    required int id,
    required String nome,
    required String cognome,
    required String email,
    required bool attivo,
  }) async {
    final body = {
      'nome': nome,
      'cognome': cognome,
      'email': email,
      'attivo': attivo,
    };

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/docenti/$id'),
      headers: ApiConfig.authHeaders,
      body: jsonEncode(body),
    );

    if (response.statusCode != 204) {
      throw Exception('Errore nel salvataggio del docente');
    }
  }
}
