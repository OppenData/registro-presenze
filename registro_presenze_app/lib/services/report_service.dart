import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';
import '../models/report_assenze_classe.dart';
import '../models/report_assenze_studente.dart';

class ReportService {
  Future<ReportAssenzeStudente> getReportAssenzeStudente(int studenteId) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/report/studenti/$studenteId/assenze'),
      headers: ApiConfig.authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception('Errore nel caricamento del report assenze studente');
    }

    final Map<String, dynamic> json = jsonDecode(response.body);

    return ReportAssenzeStudente.fromJson(json);
  }

  Future<ReportAssenzeClasse> getReportAssenzeClasse(int classeId) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/report/classi/$classeId/assenze'),
      headers: ApiConfig.authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception('Errore nel caricamento del report assenze classe');
    }

    final Map<String, dynamic> json = jsonDecode(response.body);

    return ReportAssenzeClasse.fromJson(json);
  }
}
