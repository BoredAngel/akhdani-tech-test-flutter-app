# Akhdani WorkHub

Akhdani WorkHub is a simple reimbursement form app made with Flutter.  
This project was created for a technical test and includes a small backend API for login and reimbursement data.

## Features

- Login page
- Meal reimbursement form
- Save reimbursement data
- Pending sync page when data cannot be sent yet
- Local backend API using Express and SQLite

## Tech Stack

- Flutter
- Dart
- Node.js
- Express.js
- SQLite

## How to Run

### Backend

Go to the backend folder and install the packages.

```bash
cd backend
npm install
npm run dev
```

The backend will run on:

```bash
http://localhost:3000
```

### Flutter App

Install Flutter packages and run the app.

```bash
flutter pub get
flutter run
```

For Android emulator, the app uses this API URL by default:

```bash
http://10.0.2.2:3000
```

## Default Account

```txt
username: admin
password: admin123
```
