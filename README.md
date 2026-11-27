# TourInvest

Plataforma Flutter para explorar e invertir en empresas turísticas de Colombia. La aplicación usa Firebase Authentication para las cuentas y Cloud Firestore para los datos. La web se compila y publica en GitHub Pages con GitHub Actions.

## Estado del proyecto

- El frontend activo es Flutter (`lib/`).
- El backend activo es Firebase Authentication y Cloud Firestore.
- La migración desde MySQL ya se realizó. El código de migración no forma parte de esta versión del repositorio.
- No se requieren servidores Python, Java ni MySQL para ejecutar la aplicación.
- API Colombia se consulta para mostrar información pública de departamentos, municipios y atractivos turísticos.

## Requisitos

- Flutter SDK compatible con la versión Dart declarada en `pubspec.yaml`.
- Chrome para ejecutar Flutter Web localmente.
- Android Studio y un dispositivo/emulador Android si se compila para Android.

## Ejecutar localmente

```bash
flutter pub get
flutter run -d chrome
```

Para ejecutar en Android, configura localmente `android/app/google-services.json` y luego usa `flutter run`. Ese archivo está ignorado por Git.

## Firebase

El proyecto configurado es `tourinvest-8fde8`. La configuración cliente multiplataforma está en [`lib/firebase_options.dart`](lib/firebase_options.dart); los identificadores/API keys cliente no son credenciales Admin SDK. **Nunca** agregues al repo claves privadas de cuenta de servicio, contraseñas ni archivos `.env`.

En Firebase Console deben estar habilitados:

- Authentication con Email/Password y Google.
- Cloud Firestore en modo Native.
- El dominio de GitHub Pages en Authentication → Settings → Authorized domains para que funcione el inicio de sesión Google en producción.

La definición local de reglas Firestore está en `firestore.rules`, excluida de Git por decisión del proyecto. Consérvala localmente para desplegarla con Firebase CLI:

```bash
firebase deploy --project tourinvest-8fde8 --only firestore:rules
```

La cuenta administradora ya está configurada. Las cuentas ordinarias se registran como inversionistas; los permisos privilegiados deben asignarse desde un entorno confiable con Firebase Admin SDK, nunca desde el cliente Flutter. Las reglas desplegadas se evalúan en Firestore y no se incluyen en el artefacto `build/web` de GitHub Pages.

## Datos en Firestore

Las colecciones y subcolecciones se crean con la primera escritura; no hay tablas que crear manualmente.

| Datos | Ruta |
|---|---|
| Perfil y estado de usuario | `usuarios/{uid}` |
| Vista reducida de roles | `roles/{uid}` |
| Catálogo de empresas | `empresas/{empresaId}` |
| Portafolio | `usuarios/{uid}/portafolio/{id}` |
| Alertas | `usuarios/{uid}/alertas/{id}` |
| Reportes | `usuarios/{uid}/reportes/{id}` |
| Indicadores de liquidez | `usuarios/{uid}/indicadores_liquidez/{id}` |
| Auditoría administrativa | `auditorias/{eventId}` |

## Publicar en GitHub Pages

El workflow [`.github/workflows/flutter-pages.yml`](.github/workflows/flutter-pages.yml) compila Flutter Web y despliega únicamente `build/web` al integrar cambios en `main`. Calcula automáticamente el `base-href` para un repositorio de proyecto o un sitio `<usuario>.github.io`.

El propietario o una persona con permisos de mantenimiento debe configurar **Settings → Pages → Build and deployment → GitHub Actions**. Para generar el build manualmente:

```bash
flutter build web
```

## API Colombia

El cliente de solo lectura está en [`lib/features/colombia/data/colombia_api.dart`](lib/features/colombia/data/colombia_api.dart) y consulta `https://api-colombia.com/api/v1` para departamentos, municipios y atractivos turísticos. Los datos de TourInvest permanecen en Firestore.

## Estructura

```text
lib/
├── core/          # configuración común, navegación, tema y utilidades
├── features/      # autenticación, inversionista, empresas, analista y admin
└── shared/        # componentes reutilizables
test/              # pruebas Flutter
web/               # plantilla e iconos de Flutter Web
android/           # plataforma Android
```
