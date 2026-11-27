# TourInvest

TourInvest es una plataforma para explorar oportunidades de inversión en empresas turísticas de Colombia. Reúne información de empresas, herramientas de seguimiento y funciones de análisis en una aplicación web.

## Plataforma

La aplicación está publicada para su uso en producción. La autenticación y los datos de la plataforma utilizan Firebase. El despliegue web se gestiona automáticamente mediante GitHub Actions.

## Funcionalidades

- **Inversionistas:** consulta de empresas, seguimiento de portafolio y gestión de alertas.
- **Analistas:** consulta de empresas, indicadores de liquidez y elaboración de reportes y recomendaciones.
- **Administradores:** gestión de usuarios, roles y empresas.
- **Exploración turística:** consulta de departamentos, municipios y atractivos de Colombia.

Las funciones disponibles dependen del rol asignado a cada cuenta.

## Tecnologías

- Flutter para la aplicación web.
- Firebase Authentication para el acceso a cuentas.
- Cloud Firestore para los datos de la plataforma.
- API Colombia para información pública de destinos turísticos.
- GitHub Actions y GitHub Pages para la publicación web.

## Estructura del proyecto

```text
lib/
├── core/          # navegación, tema, utilidades y servicios comunes
├── features/      # autenticación, empresas y módulos por rol
└── shared/        # componentes compartidos
assets/            # imágenes y recursos visuales
web/               # recursos de la aplicación web
android/           # plataforma Android
test/              # pruebas automatizadas
```
