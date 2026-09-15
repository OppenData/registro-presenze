# Registro Presenze — App Flutter Web

Frontend del Registro Presenze Digitale. Istruzioni complete nel [README principale](../README.md).

```bash
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:5001/api
```

Struttura di `lib/`:

- `screens/` — pagine dell'applicazione per ruolo (amministratore, docente, studente)
- `services/` — chiamate alle API REST
- `models/` — modelli dei dati
- `widgets/` — componenti riutilizzabili
- `core/api_config.dart` — indirizzo dell'API, configurabile con `API_BASE_URL`
