# EWS TNWK Mobile Application

## Overview

EWS TNWK Mobile Application is a Flutter-based mobile application developed as part of the Early Warning System (EWS) for Taman Nasional Way Kambas. The application is designed to help citizens report human-elephant conflicts while allowing officers to monitor reports and IoT devices in real time.

The system is integrated with a Node.js backend, MongoDB database, RabbitMQ message broker, and ESP8266-based IoT devices.

---

## Features

### Citizen

- User registration and login
- Submit elephant conflict reports
- View report history
- Digital panic button with confirmation dialog
- Automatic nearest speaker selection based on GPS location
- Real-time report status

### Officer

- View all citizen reports
- Update report status
- Monitor IoT devices
- View device locations

### Administrator

- Manage reports
- Monitor IoT devices
- Manage users
- View system statistics

---

## System Workflow

1. User logs into the application.
2. User submits a conflict report or presses the Panic Button.
3. The application sends the user's GPS location to the backend.
4. The backend calculates the nearest speaker using the Haversine formula.
5. The backend stores the report in MongoDB.
6. A command is published to RabbitMQ.
7. ESP8266 receives the command.
8. The speaker plays the deterrent sound.
9. The speaker automatically stops after the configured duration.

---

## Technology Stack

### Mobile

- Flutter
- Dart

### Backend

- Node.js
- Express.js

### Database

- MongoDB
- Mongoose

### IoT

- ESP8266
- RabbitMQ

### Maps and Location

- Google Maps Flutter
- Geolocator

---

## Project Structure

### Mobile

```
lib/
├── core/
├── models/
├── pages/
├── services/
├── widgets/
├── utils/
└── main.dart
```

### Backend

```
backend/
├── middleware/
├── models/
├── routes/
├── rabbitmq/
├── utils/
└── server.js
```

---

## Installation

### Clone Repository

```bash
git clone https://github.com/yourusername/ews-tnwk-mobile.git
```

### Install Dependencies

```bash
flutter pub get
```

### Configure Backend URL

Edit:

```
lib/services/api_config.dart
```

Example:

```dart
class ApiConfig {
  static const String baseUrl =
      "https://api-tnwk-device.psti-ubl.id/api";
}
```

### Run Application

```bash
flutter run
```

### Build Release APK

```bash
flutter build apk --release
```

The generated APK can be found at:

```
build/app/outputs/flutter-apk/app-release.apk
```

---

## REST API

Base URL

```
https://api-tnwk-device.psti-ubl.id/api
```

### Authentication

| Method | Endpoint |
|---------|----------|
| POST | /auth/register |
| POST | /auth/login |

### Reports

| Method | Endpoint |
|---------|----------|
| GET | /reports |
| POST | /reports |
| PATCH | /reports/:id/status |

### Panic Button

| Method | Endpoint |
|---------|----------|
| POST | /panic/app-trigger |

### Devices

| Method | Endpoint |
|---------|----------|
| GET | /devices |

---

## IoT Integration

The mobile application communicates with the backend through REST APIs.

The backend performs the following tasks:

- Receives reports from the mobile application.
- Determines the nearest speaker using GPS coordinates.
- Stores report data in MongoDB.
- Sends commands through RabbitMQ.
- ESP8266 receives the command and activates the speaker.

---

## User Roles

| Role | Permissions |
|------|-------------|
| Citizen | Submit reports, view report history, use Panic Button |
| Officer | View reports, update report status, monitor devices |
| Administrator | Full system management |

---

## Screenshots

### Citizen (Warga)

<table>
  <tr>
    <td align="center"><b>Login</b></td>
    <td align="center"><b>Register</b></td>
  </tr>
  <tr>
    <td><img src="assets/LOGIN-APP.png" width="250"/></td>
    <td><img src="assets/REGISTER-APP.png" width="250"/></td>
  </tr>
  <tr>
    <td align="center"><b>Dashboard</b></td>
    <td align="center"><b>Report Page</b></td>
  </tr>
  <tr>
    <td><img src="assets/DASHBOARD-WARGA.png" width="250"/></td>
    <td><img src="assets/REPORT-APP.png" width="250"/></td>
  </tr>
  <tr>
    <td align="center"><b>Report History</b></td>
    <td align="center"><b>Profile</b></td>
  </tr>
  <tr>
    <td><img src="assets/HISTORY-APP.png" width="250"/></td>
    <td><img src="assets/PROFILE-APP.png" width="250"/></td>
  </tr>
</table>

### Officer (Petugas)

<table>
  <tr>
    <td align="center"><b>Dashboard</b></td>
  </tr>
  <tr>
    <td><img src="assets/DASHBOARD-PETUGAS.png" width="250"/></td>
  </tr>
</table>

### Administrator

<table>
  <tr>
    <td align="center"><b>Dashboard</b></td>
  </tr>
  <tr>
    <td><img src="assets/DASHBOARD-ADMIN.png" width="250"/></td>
  </tr>
</table>

---

## Author

Theofanu Rinaldo

Bachelor of Informatics Engineering

Universitas Bandar Lampung

---

## License

This project was developed for academic research purposes as part of an undergraduate thesis.