# Tic-Tac-Toe MinMax en Flutter

Migración a Flutter/Dart de la versión .NET MAUI (`../C#_MAUI_Mobile`). La persona juega con `X`; la IA responde con `O` usando Minimax.

- `lib/minimax_controller.dart`: traducción directa de `MinimaxController.cs`; elige las mismas jugadas.
- `lib/main.dart`: pantalla, turnos, avisos y menús equivalentes a `MainPage.xaml(.cs)`.
- `test/minimax_test.dart`: pruebas del algoritmo.
- `evidencias_emulador/verificar.py`: escenarios de aceptación en un emulador Android (ADB + UIAutomator).

## Ejecutar

```powershell
flutter pub get
flutter test
flutter run            # con un emulador o dispositivo Android conectado
```

Para regenerar las evidencias, con la app instalada y el emulador encendido: `python evidencias_emulador/verificar.py`.

Informe: [`../Informe-MinMax-Flutter`](../Informe-MinMax-Flutter/README.md).
