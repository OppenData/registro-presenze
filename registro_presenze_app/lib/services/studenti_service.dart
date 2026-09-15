import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';
import '../models/classe.dart';
import '../models/studente.dart';

class StudentiService {
  Future<List<Studente>> getStudenti() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/studenti'),
      headers: ApiConfig.authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception('Errore nel caricamento degli studenti');
    }

    final List<dynamic> jsonList = jsonDecode(response.body);

    return jsonList.map((json) => Studente.fromJson(json)).toList();
  }

  Future<List<Studente>> getStudentiByClasse(int classeId) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/studenti/classe/$classeId'),
      headers: ApiConfig.authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Errore nel caricamento degli studenti della classe '
        '(${response.statusCode}): ${response.body}',
      );
    }

    final List<dynamic> jsonList = jsonDecode(response.body);

    return jsonList.map((json) => Studente.fromJson(json)).toList();
  }

  Future<Classe?> getClasseAttivaStudente(int studenteId) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/studenti/$studenteId/classe-attiva'),
      headers: ApiConfig.authHeaders,
    );

    if (response.statusCode == 204) {
      return null;
    }

    if (response.statusCode != 200) {
      throw Exception(
        'Errore nel caricamento della classe dello studente '
        '(${response.statusCode}): ${response.body}',
      );
    }

    final Map<String, dynamic> json = jsonDecode(response.body);

    return Classe.fromJson(json);
  }

  Future<void> createStudente({
    required String nome,
    required String cognome,
    String? email,
    String? telefono,
    String? matricola,
    String? codiceFiscale,
    String? dataNascita,
  }) async {
    final body = {
      'nome': nome,
      'cognome': cognome,
      'email': email,
      'telefono': telefono,
      'matricola': matricola,
      'codiceFiscale': codiceFiscale,
      'dataNascita': dataNascita,
    };

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/studenti'),
      headers: ApiConfig.authHeaders,
      body: jsonEncode(body),
    );

    if (response.statusCode != 201) {
      throw Exception('Errore nella creazione dello studente');
    }
  }

  Future<void> createStudenteInClasse({
    required int classeId,
    required String nome,
    required String cognome,
    String? email,
    String? telefono,
    String? matricola,
    String? codiceFiscale,
    String? dataNascita,
  }) async {
    final body = {
      'nome': nome,
      'cognome': cognome,
      'email': email,
      'telefono': telefono,
      'matricola': matricola,
      'codiceFiscale': codiceFiscale,
      'dataNascita': dataNascita,
    };

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/studenti/classe/$classeId'),
      headers: ApiConfig.authHeaders,
      body: jsonEncode(body),
    );

    if (response.statusCode != 201) {
      throw Exception(
        'Errore nella creazione dello studente nella classe '
        '(${response.statusCode}): ${response.body}',
      );
    }
  }

  Future<void> cambiaStatoStudente({
    required int id,
    required int stato,
  }) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/studenti/$id/stato/$stato'),
      headers: ApiConfig.authHeaders,
    );

    if (response.statusCode != 204) {
      throw Exception('Errore nel cambio stato dello studente');
    }
  }

  Future<void> cambiaClasseStudente({
    required int id,
    required int classeId,
  }) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/studenti/$id/classe/$classeId'),
      headers: ApiConfig.authHeaders,
    );

    if (response.statusCode != 204) {
      throw Exception(
        'Errore nel cambio classe dello studente '
        '(${response.statusCode}): ${response.body}',
      );
    }
  }

  Future<void> updateStudente({
    required int id,
    required String nome,
    required String cognome,
    String? email,
    String? telefono,
    String? matricola,
    String? codiceFiscale,
    String? dataNascita,
  }) async {
    final body = {
      'nome': nome,
      'cognome': cognome,
      'email': email,
      'telefono': telefono,
      'matricola': matricola,
      'codiceFiscale': codiceFiscale,
      'dataNascita': dataNascita,
    };

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/studenti/$id'),
      headers: ApiConfig.authHeaders,
      body: jsonEncode(body),
    );

    if (response.statusCode != 204) {
      throw Exception('Errore nel salvataggio dello studente');
    }
  }
}
