import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';
import '../models/classe.dart';

class ClassiService {
  Future<List<Classe>> getClassi() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/classi'),
      headers: ApiConfig.authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception('Errore nel caricamento delle classi');
    }

    final List<dynamic> jsonList = jsonDecode(response.body);

    return jsonList.map((json) => Classe.fromJson(json)).toList();
  }

  Future<List<Classe>> getMieClassi() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/classi/mie'),
      headers: ApiConfig.authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Errore nel caricamento delle classi del docente '
        '(${response.statusCode}): ${response.body}',
      );
    }

    final List<dynamic> jsonList = jsonDecode(response.body);

    return jsonList.map((json) => Classe.fromJson(json)).toList();
  }

  Future<void> createClasse({
    required String nome,
    required String annoFormativo,
    String? descrizione,
    required int corsoId,
  }) async {
    final body = {
      'nome': nome,
      'annoFormativo': annoFormativo,
      'descrizione': descrizione,
      'corsoId': corsoId,
    };

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/classi'),
      headers: ApiConfig.authHeaders,
      body: jsonEncode(body),
    );

    if (response.statusCode != 201) {
      throw Exception('Errore nella creazione della classe');
    }
  }

  Future<void> updateClasse({
    required int id,
    required String nome,
    required String annoFormativo,
    String? descrizione,
    required bool attiva,
    required int corsoId,
  }) async {
    final body = {
      'nome': nome,
      'annoFormativo': annoFormativo,
      'descrizione': descrizione,
      'attiva': attiva,
      'corsoId': corsoId,
    };

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/classi/$id'),
      headers: ApiConfig.authHeaders,
      body: jsonEncode(body),
    );

    if (response.statusCode != 204) {
      throw Exception('Errore nel salvataggio della classe');
    }
  }
}
