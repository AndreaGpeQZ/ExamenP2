# loginfire2

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Firebase en automatico (Windows PowerShell)

Este proyecto incluye un script para automatizar la configuracion inicial de Firebase.

1. Ejecuta el script desde la raiz del proyecto:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\setup_firebase.ps1 -FirebaseProjectId TU_FIREBASE_PROJECT_ID -AddAuthPackage
```

2. Si ya iniciaste sesion en Firebase CLI y no quieres login interactivo:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\setup_firebase.ps1 -FirebaseProjectId TU_FIREBASE_PROJECT_ID -SkipFirebaseLogin
```

El script:
- instala `firebase-tools` si hace falta
- instala `flutterfire_cli` si hace falta
- agrega `firebase_core` (y `firebase_auth` si usas `-AddAuthPackage`)
- ejecuta `flutterfire configure` sin asistente manual
