\# \*\*RogueLife\*\*



Una aplicación de gestión de tareas gamificada: cada tarea completada hace progresar a tu avatar, y cada semana te enfrentas a un jefe final cuyo resultado depende de tu constancia y productividad durante esa semana.



\## Idea 



RogueLife transforma la productividad personal en una experiencia tipo videojuego (roguelike-inspired), convirtiendo tareas cotidianas en progresión real de un personaje. 



\## Stack tecnológico



\- \*\*Flutter / Dart\*\* — Framework multiplataforma (Android e iOS)- \*\*SQLite\*\* (local, por ahora) — persistencia de datos



\- \*\*Node.js\*\* (planeado) — Backend para sincronización futura



\## Arquitectura 



El proyecto sigue una estructura en capas para mantener la lógica de negocio independiente de la fuente de datos (local o remota):



lib/



├── core/           # Utilidades y configuración compartida



├── domain/         # Entidades y lógica de negocio pura



├── data/           # Acceso a datos (local, y en el futuro, remoto)



└── presentation/   # Pantallas y widgets



\## Estado actual



🚧 En desarrollo activo. Proyecto personal / TFG.



\## Cómo correrlo



```bash

flutter pub get

flutter run

```



\## Autor



Antonio VG — @AntonioVG9

