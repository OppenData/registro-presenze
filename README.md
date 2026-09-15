# Registro Presenze Digitale

**Italiano** · [English](#english)

Applicativo gestionale web per enti di formazione che sostituisce il registro cartaceo: corsi, classi, materie, lezioni e presenze in un unico archivio affidabile, con accessi differenziati per ruolo.

Case study di [OppenData](https://oppendata.net) — siti web, e-commerce, software su misura e consulenza IT.

![Registro di una lezione con presenze, uscite anticipate e ritardi](docs/registro-lezione.png)

## Funzionalità

- **Tre ruoli con permessi distinti**
  - **Amministratore:** gestione di utenti, corsi, classi, materie, docenti, studenti e assegnazioni.
  - **Docente:** lezioni delle proprie classi e compilazione del registro.
  - **Studente:** consultazione delle proprie presenze e assenze.
- **Registro di lezione** con stati di presenza: presente, assente, ritardo, uscita anticipata, giustificato.
- **Report delle assenze** per studente, per classe e per materia.
- **Iscrizioni alle classi** con storico e motivo di fine iscrizione.
- **Regole di business centralizzate nel backend**, ad esempio una sola presenza per studente e lezione.

## Architettura

Architettura a tre livelli con interfaccia, servizi e dati separati.

| Livello | Tecnologie |
|---|---|
| Frontend | Flutter Web (Dart), Material 3 |
| Backend | C# ASP.NET Core Web API (.NET 9), autenticazione JWT, autorizzazione per ruolo |
| Dati | PostgreSQL, Entity Framework Core con migrazioni |

```
backend/RegistroPresenze.Api/   API REST: Controllers, Models (Entity, DTO), Data, Migrations
registro_presenze_app/          App Flutter Web: screens, services, models, widgets
docker-compose.yml              PostgreSQL per lo sviluppo locale
```

## Avvio in locale

Requisiti: .NET SDK 9, Flutter 3.x, Docker (oppure un PostgreSQL già installato).

**1. Database**

```bash
docker compose up -d
```

**2. Backend**

```bash
cd backend/RegistroPresenze.Api
dotnet tool install --global dotnet-ef   # solo la prima volta
dotnet ef database update
dotnet run --launch-profile http
```

L'API risponde su `http://localhost:5001`. In ambiente di sviluppo viene creato un utente amministratore di prova:

- email: `admin@registro.it`
- password: `Admin123!`

**3. Frontend**

```bash
cd registro_presenze_app
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:5001/api
```

## Configurazione e sicurezza

`appsettings.json` contiene **solo valori di esempio**: la chiave JWT e le credenziali del database sono pubbliche e servono unicamente per lo sviluppo. Fuori dall'ambiente di sviluppo l'API si rifiuta di avviarsi con la chiave di esempio.

In produzione impostare i valori reali con variabili d'ambiente:

```bash
export Jwt__Key="una-chiave-casuale-lunga-almeno-32-caratteri"
export ConnectionStrings__DefaultConnection="Host=...;Database=...;Username=...;Password=..."
```

L'utente amministratore di prova viene creato solo in ambiente di sviluppo.

## Licenza

© 2026 OppenData. Tutti i diritti riservati. Il codice è pubblicato a scopo dimostrativo; per utilizzi commerciali contattare [info@oppendata.net](mailto:info@oppendata.net).

---

## English

Web-based management application for training organisations that replaces the paper attendance register: courses, classes, subjects, lessons and attendance in a single reliable database, with role-based access.

A case study by [OppenData](https://oppendata.net) — websites, e-commerce, custom software and IT consulting.

![Lesson register with attendance, early exits and late arrivals](docs/registro-lezione.png)

### Features

- **Three roles**
  - **Administrator:** manages users, courses, classes, subjects, teachers, students and assignments.
  - **Teacher:** lessons and attendance register for their own classes.
  - **Student:** views their own attendance.
- **Lesson register** with attendance states: present, absent, late, early exit, justified.
- **Absence reports** by student, class and subject.
- **Class enrolments** with history and end-of-enrolment reason.
- **Business rules enforced in the backend**, for example one attendance record per student per lesson.

### Stack

Flutter Web (Dart) · C# ASP.NET Core Web API (.NET 9) · JWT authentication with role-based authorisation · PostgreSQL · Entity Framework Core.

### Running locally

```bash
docker compose up -d

cd backend/RegistroPresenze.Api
dotnet ef database update
dotnet run --launch-profile http

cd ../../registro_presenze_app
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:5001/api
```

Development admin user: `admin@registro.it` / `Admin123!`.

### Configuration

`appsettings.json` contains **example values only**. In production set `Jwt__Key` and `ConnectionStrings__DefaultConnection` as environment variables; the API refuses to start outside development with the example key.

### License

© 2026 OppenData. All rights reserved. The source code is published for demonstration purposes; for commercial use contact [info@oppendata.net](mailto:info@oppendata.net).
