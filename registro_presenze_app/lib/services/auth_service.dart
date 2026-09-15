import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api_config.dart';

/// Servizio dedicato alla gestione dell'autenticazione e della sessione utente.
/// Si occupa della comunicazione con le API di login e della persistenza dei dati.
class AuthService {
  // Variabili statiche in-memory per l'accesso rapido ai dati della sessione corrente.
  static String? _token;
  static String? _ruolo;
  static String? _email;
  static int? _docenteId;
  static int? _studenteId;
  static String? _docenteNomeCompleto;
  static String? _studenteNomeCompleto;

  // Chiavi utilizzate per la memorizzazione dei dati nelle SharedPreferences (persistenza locale).
  static const String _tokenKey = 'auth_token';
  static const String _ruoloKey = 'auth_ruolo';
  static const String _emailKey = 'auth_email';
  static const String _docenteIdKey = 'auth_docente_id';
  static const String _studenteIdKey = 'auth_studente_id';
  static const String _docenteNomeCompletoKey = 'auth_docente_nome_completo';
  static const String _studenteNomeCompletoKey = 'auth_studente_nome_completo';

  // Getters pubblici per esporre i dati della sessione in sola lettura al resto dell'applicazione.
  static String? get docenteNomeCompleto => _docenteNomeCompleto;
  static String? get studenteNomeCompleto => _studenteNomeCompleto;
  static String? get token => _token;
  static String? get ruolo => _ruolo;
  static String? get email => _email;
  static int? get docenteId => _docenteId;
  static int? get studenteId => _studenteId;

  /// Verifica se l'utente è attualmente autenticato controllando la presenza del token JWT.
  static bool get isLoggedIn => _token != null;

  /// Carica la sessione salvata sul dispositivo (se presente) all'avvio dell'app.
  /// Recupera i dati dalle SharedPreferences e popola le variabili statiche in memoria.
  static Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();

    _token = prefs.getString(_tokenKey);
    _ruolo = prefs.getString(_ruoloKey);
    _email = prefs.getString(_emailKey);
    _docenteId = prefs.getInt(_docenteIdKey);
    _studenteId = prefs.getInt(_studenteIdKey);
    _docenteNomeCompleto = prefs.getString(_docenteNomeCompletoKey);
    _studenteNomeCompleto = prefs.getString(_studenteNomeCompletoKey);
  }

  /// Esegue la richiesta di login alle API backend.
  /// In caso di successo, gestisce l'estrazione del token JWT e la persistenza dei dati anagrafici.
  static Future<void> login(String email, String password) async {
    // Chiamata POST al backend per l'autenticazione.
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    // Se la risposta non è 200 OK, viene lanciata un'eccezione che dovrà essere gestita dalla UI.
    if (response.statusCode != 200) {
      throw Exception('Credenziali non valide');
    }

    // Decodifica del corpo della risposta JSON restituito dal backend.
    final json = jsonDecode(response.body);

    // Assegnazione dei dati ricevuti alle variabili in-memory.
    _token = json['token'];
    _ruolo = json['ruolo'];
    _email = json['email'];
    _docenteId = json['docenteId'];
    _studenteId = json['studenteId'];
    _docenteNomeCompleto = json['docenteNomeCompleto'];
    _studenteNomeCompleto = json['studenteNomeCompleto'];

    // Inizializzazione di SharedPreferences per salvare i dati in modo persistente.
    final prefs = await SharedPreferences.getInstance();

    // Salvataggio dei dati base obbligatori (Token JWT, Ruolo, Email).
    await prefs.setString(_tokenKey, _token!);
    await prefs.setString(_ruoloKey, _ruolo!);
    await prefs.setString(_emailKey, _email!);

    // Gestione condizionale dei dati anagrafici specifici (Docente o Studente).
    // Se un ID o un nome non è presente nella risposta (es. login Admin), la relativa chiave viene rimossa
    // dalle SharedPreferences per evitare incoerenze con sessioni precedenti.
    
    if (_docenteNomeCompleto == null) {
      await prefs.remove(_docenteNomeCompletoKey);
    } else {
      await prefs.setString(_docenteNomeCompletoKey, _docenteNomeCompleto!);
    }

    if (_studenteNomeCompleto == null) {
      await prefs.remove(_studenteNomeCompletoKey);
    } else {
      await prefs.setString(_studenteNomeCompletoKey, _studenteNomeCompleto!);
    }

    if (_docenteId == null) {
      await prefs.remove(_docenteIdKey);
    } else {
      await prefs.setInt(_docenteIdKey, _docenteId!);
    }

    if (_studenteId == null) {
      await prefs.remove(_studenteIdKey);
    } else {
      await prefs.setInt(_studenteIdKey, _studenteId!);
    }
  }

  /// Esegue il logout dell'utente, ripulendo sia lo stato in memoria che lo storage persistente.
  static Future<void> logout() async {
    // Reset delle variabili statiche in-memory.
    _token = null;
    _ruolo = null;
    _email = null;
    _docenteId = null;
    _studenteId = null;
    _docenteNomeCompleto = null;
    _studenteNomeCompleto = null;

    final prefs = await SharedPreferences.getInstance();

    // Rimozione di tutte le chiavi relative all'autenticazione dalle SharedPreferences.
    // Questo garantisce che al prossimo riavvio l'app non trovi una sessione valida.
    await prefs.remove(_tokenKey);
    await prefs.remove(_ruoloKey);
    await prefs.remove(_emailKey);
    await prefs.remove(_docenteIdKey);
    await prefs.remove(_studenteIdKey);
    await prefs.remove(_docenteNomeCompletoKey);
    await prefs.remove(_studenteNomeCompletoKey);
  }
}
