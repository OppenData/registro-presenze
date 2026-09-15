import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';
import '../models/materia.dart';

class MaterieService {
  Future<List<Materia>> getMaterie() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/materie'),
      headers: ApiConfig.authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception('Errore nel caricamento delle materie');
    }

    final List<dynamic> jsonList = jsonDecode(response.body);

    return jsonList.map((json) => Materia.fromJson(json)).toList();
  }

  Future<void> createMateria({
    required String nome,
    String? descrizione,
  }) async {
    final body = {'nome': nome, 'descrizione': descrizione};

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/materie'),
      headers: ApiConfig.authHeaders,
      body: jsonEncode(body),
    );

    if (response.statusCode != 201) {
      throw Exception('Errore nella creazione della materia');
    }
  }

  Future<void> updateMateria({
    required int id,
    required String nome,
    String? descrizione,
    required bool attiva,
  }) async {
    final body = {'nome': nome, 'descrizione': descrizione, 'attiva': attiva};

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/materie/$id'),
      headers: ApiConfig.authHeaders,
      body: jsonEncode(body),
    );

    if (response.statusCode != 204) {
      throw Exception('Errore nel salvataggio della materia');
    }
  }
}
