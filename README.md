# RogueLife

[![CI](https://github.com/AntonioVG9/Roguelife/actions/workflows/ci.yml/badge.svg)](https://github.com/AntonioVG9/Roguelife/actions/workflows/ci.yml)

Una aplicación móvil de gestión de tareas gamificada: cada tarea completada hace progresar a tu avatar, y cada semana te enfrentas a un jefe final cuyo resultado depende de lo que hayas conseguido.

<img src="docs/screenshots/task-list.png" alt="Pantalla de lista de tareas" width="280">

> 🚧 Proyecto en desarrollo activo (Trabajo de Fin de Grado). Ver el [estado del proyecto](#estado-del-proyecto).

## Idea

RogueLife convierte la productividad personal en una experiencia tipo videojuego, inspirada en los roguelike: las tareas cotidianas se transforman en progresión real de un personaje.

## Stack

- **Flutter / Dart**: una única base de código para Android e iOS.
- **Riverpod**: gestión de estado e inyección de dependencias.
- **Drift (SQLite)**: persistencia local.
- **Supabase** *(planificado)*: autenticación, base de datos en la nube y sincronización.

## Arquitectura

El código se organiza en capas para que la lógica del juego no dependa de cómo se guardan los datos ni de cómo se dibujan:

```
lib/
├── core/            # Providers que conectan las capas
├── domain/          # Entidades y contratos. Dart puro, sin Flutter
│   ├── entities/
│   └── repositories/
├── data/            # Implementaciones de los contratos
│   ├── database/    # Esquema de Drift
│   └── repositories/
└── presentation/    # Pantallas, widgets y estado
```

```
presentation ──▶ domain ◀── data
```

`domain` no depende de ninguna otra capa. `presentation` y `data` dependen de él, y solo conocen los **contratos** (`TaskRepository`), nunca las implementaciones concretas. Por eso cambiar el almacenamiento solo requiere tocar `data/` y una línea de `core/providers.dart`.

### Decisiones técnicas

| Decisión | Motivo |
|---|---|
| Flutter en lugar de Kotlin nativo | Android e iOS con un único código |
| Patrón repositorio | Permite pasar de datos locales a un backend sin reescribir la app |
| Riverpod | Estado compartido entre pantallas e implementaciones sustituibles en tests |
| Drift sobre SQLite | Consultas comprobadas al compilar, migraciones y base para la sincronización |
| Local-first | La app debe funcionar sin conexión; la nube se añade como sincronización |

## Tests

Hay tests unitarios del dominio y del estado, y una **batería de tests de contrato** que se ejecuta contra cada implementación de `TaskRepository` (en memoria y Drift). Cualquier implementación nueva debe pasar los mismos tests. GitHub Actions los ejecuta en cada `push`.

## Cómo ejecutarlo

Requiere [Flutter](https://docs.flutter.dev/get-started/install) 3.47.5 o superior.

```bash
flutter pub get
flutter run
```

Tests:

```bash
flutter test
```

Si modificas las tablas de Drift, regenera el código:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Estado del proyecto

- [x] Gestión de tareas: crear, completar y borrar
- [x] Persistencia local con Drift
- [x] Tests unitarios, tests de contrato e integración continua
- [ ] Sistema de progresión (experiencia y niveles)
- [ ] Avatar
- [ ] Jefe semanal
- [ ] Autenticación y sincronización con Supabase

## Autor

Antonio VG · [@AntonioVG9](https://github.com/AntonioVG9)