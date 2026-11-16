# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Proyecto

**NotifySpend**: app Flutter de control de gastos. El MVP registra los gastos **a mano** desde el tablero; la lectura automática de notificaciones se descartó. Las cuentas son de Firebase Authentication y los datos se guardan en Cloud Firestore (proyecto `auth-app-david`). El nombre del paquete sigue siendo `flutter_application_1`. Toda la interfaz, los identificadores de dominio (`nombre`, `presupuesto`, `Periodo`, `CategoriaGasto`…) y los comentarios están en español. Mantén ese idioma.

## Comandos

```bash
flutter pub get                       # instalar dependencias
flutter run -d chrome                 # web (configurado en Firebase)
flutter run                           # Android (configurado en Firebase; requiere SDK y emulador)
flutter analyze                       # lint (flutter_lints; excluye build/ y las carpetas de plataforma)
flutter test                          # todos los tests
flutter test test/widget_test.dart    # un archivo
flutter test --plain-name "<nombre>"  # un test por nombre
firebase deploy --only firestore:rules --project auth-app-david   # publicar firestore.rules
```

Firebase solo está configurado para Android y web (`lib/firebase_options.dart`, generado con `flutterfire configure`). macOS e iOS fallan al arrancar mientras no se vuelva a correr `flutterfire configure` con esas plataformas (y se instale CocoaPods).

Los tests no inicializan Firebase: prueban la lógica pura (`test/gasto_test.dart`) y la validación de formularios que corta antes de llamar a Firebase (`test/widget_test.dart`). Cualquier test que monte `MyApp`, `HomePage` u `OnboardingPage` necesitaría simular Firebase Auth, Firestore y `flutter_secure_storage`.

## Arquitectura

- `lib/main.dart` inicializa Firebase, espera el primer evento de `authStateChanges()` (en web la sesión se recupera de forma asíncrona) y crea un `MaterialApp.router` con el `router` global.
- `lib/Common/Routers.dart` define el `GoRouter`, las constantes de ruta `ROUTE_*` y un **`redirect` asíncrono que controla el flujo de primer uso**:
  0. Sin sesión de Firebase (`AuthService.haySesion`) → `/cuenta` (`LoginFormPage`) o `/registro` (`RegisterPage`).
  1. Sin perfil en Firestore (`PerfilService.hasProfile()`) → `/bienvenida` (onboarding: nombre y presupuesto).
  2. Sin PIN en el dispositivo (`PinStorage.hasPin()`) → `/pin` (crear PIN).
  3. Con todo → `/bienvenida`, `/cuenta` y `/registro` redirigen a `/login` (desbloqueo). La ruta inicial es `/login`.
  `/cambiar-pin` (`ROUTE_CAMBIAR_PIN`) abre `PinPage(cambiar: true)` desde Ajustes.
  Un `refreshListenable` escucha `AuthService.cambiosDeSesion`, así que iniciar o cerrar sesión redirige solo: las pantallas no navegan después de `ingresar`, `registrar` o `salir`. Al agregar una ruta, añade su constante y su `GoRoute` aquí.
- **Datos** (clases con métodos estáticos):
  - `AuthService`: cuenta de Firebase (`uid`, `correo`, `nombre` = `displayName`, `guardarNombre`), `registrar`, `ingresar`, `enviarRestablecimiento(email)` (el enlace "¿Olvidaste tu contraseña?" de `LoginFormPage`), `enviarCambioDeContrasena` (lo mismo al correo con sesión, desde Ajustes) y `salir`. Firebase Auth no avisa por stream al cambiar el nombre: las pantallas que lo muestran se redibujan al volver. `salir()` borra el PIN local y la caché de `PerfilService`; los datos de Firestore se conservan. `mensajeDeError` traduce los códigos de `FirebaseAuthException`.
  - `PerfilService`: documento `usuarios/{uid}` con el `presupuesto`. Guarda en memoria si ya hay perfil para no leer Firestore en cada redirect.
  - `GastoService`: colección `usuarios/{uid}/gastos` (stream ordenado por fecha, `crear`, `actualizar`, `borrar`). Las pantallas **no esperan** estas escrituras (`unawaited`): Firestore las aplica en su caché al instante y, sin internet, el `Future` no terminaría.
  - `Gasto.dart`: modelo `Gasto` (`monto`, `categoria`, `descripcion` opcional, `fecha`), el enum `CategoriaGasto` (4 fijas: comida, transporte, compras, ocio; en Firestore se guarda su `name`, no renombrarlas) y los cálculos puros por `Periodo` (`gastosDelPeriodo`, `totalDe`, `totalesPorCategoria`).
  - `PinStorage`: el PIN vive solo en el dispositivo (`flutter_secure_storage`), como SHA-256 con sal aleatoria (`pin_hash`, `pin_salt`). `PinStorage.pinLength` (4) es la longitud que usa la interfaz.
  - `firestore.rules`: cada usuario solo accede a `usuarios/{uid}` y valida los campos de cada gasto. Si cambias el modelo, actualiza las reglas y despliégalas.
- **Flujo de desbloqueo**: no hay biometría; `LoginPage` es la pantalla de bloqueo y su botón abre `/pin`. `PinPage` es una máquina de estados (`_PinMode`: loading → create → confirm, o bien verify) y termina con `context.go(ROUTE_HOME)`. Con `cambiar: true` hace verify → create → confirm y vuelve con `context.pop(true)`. Al desbloquear muestra "¿Olvidaste tu PIN?": como el PIN no se puede recuperar, llama a `AuthService.salir()` y el usuario crea otro tras iniciar sesión.
- `HomePage` es el tablero: escucha los streams de gastos y presupuesto, tiene las pestañas Inicio / Movimientos / Perfil (esta última hace `push` a `/perfil`) y abre `GastoSheet` (`mostrarGastoSheet`) para crear un gasto o, al tocar un movimiento, editarlo o borrarlo.
- `PerfilPage`: iniciales, nombre y correo; edita el nombre y el presupuesto mensual en hojas inferiores y muestra un resumen (gastos registrados, total, categoría principal del mes). Su engrane abre `SettingPage`: cambiar PIN, cambiar contraseña por correo, cerrar sesión y versión (constante `_version`, que se actualiza a mano con `pubspec.yaml`).
- **Sistema visual**: los colores y el fondo degradado están en `Common/AppColors.dart` (`kPrimary`, `kBackground`, `kScreenBackground`…). Los widgets compartidos (`AppLogo`, `CircleIcon`, `PrimaryButton`, `SecondaryButton`, `appInputDecoration`, `AppCard`, `AppIconButton`, `AppTopBar`, `AppOptionTile`, `mostrarAppSheet` y `AppSheetLayout`) están en `Common/AppWidgets.dart`, y los formatos de dinero, fecha y montos (`formatMoney`, `formatFecha`, `ThousandsFormatter`, `parseMonto`) en `Common/Formatos.dart`. Úsalos en lugar de crear estilos nuevos. Cada página define sus subwidgets como clases privadas `_Xxx` en el mismo archivo.
- Las importaciones usan rutas de paquete (`package:flutter_application_1/Common/...`), y los archivos siguen la convención PascalCase de este repo (`Pages/HomePage.dart`).
