# Diseño del juego

Decisiones de diseño de RogueLife. Cada bloque se anota cuando se decide, con las alternativas que se descartaron y por qué.

## 1. Recompensa de una tarea

### Decisión

Cada tarea tiene una **dificultad** y una **categoría**. Completarla da XP según su dificultad y alimenta la estadística de su categoría. Cómo se calcula esa estadística se define en el bloque 2.

### Dificultades

| Dificultad | XP |
|---|---|
| Fácil | 10 |
| Media | 25 |
| Difícil | 50 |

Valores provisionales. Una tarea difícil vale cinco fáciles para que no compense llenar la lista de tareas triviales. Se centralizarán en un único punto del dominio para poder ajustarlos sin tocar el resto.

### Categorías

Cuatro categorías **fijas, definidas por el juego** (no las crea el usuario).

| Nombre en el juego | Categoría base | Qué recoge | Ejemplos |
|---|---|---|---|
| Fortaleza | Físico | Cuerpo y salud | Ejercicio, dormir, comer bien |
| Saber | Intelecto | Pensar y aprender | Estudiar, programar, trabajo mental |
| Temple | Voluntad | Obligaciones y disciplina | Papeleo, recados, limpiar |
| Alma | Espíritu | Lo que te recarga | Meditar, quedar con amigos, crear |

**Cómo distinguir Temple (Voluntad) de Alma (Espíritu):** ¿lo hago por obligación o porque me recarga? La primera es Temple; la segunda, Alma.

### Nombres

El nombre que ve el jugador es solo texto de la interfaz, independiente del código, donde las categorías serán `physical`, `intellect`, `willpower` y `spirit`. Cambiarlo más adelante no afecta a los datos guardados.

La interfaz mostrará siempre una línea de ayuda bajo cada nombre (por ejemplo, **Temple** · *Obligaciones y disciplina*) para que la categoría se entienda a primera vista.

Nombres considerados y no elegidos: Vigor (Físico); Arcano e Ingenio (Intelecto); Tesón y Pacto (Voluntad); Ánima y Llama (Espíritu).

**Riesgo conocido:** en español, *fortaleza* y *temple* pueden leerse ambos como fortaleza interior, lo que podría confundir Físico con Voluntad. Se mitiga con la línea de ayuda. Revisar cuando la app se use en la práctica.

### Alternativas descartadas

- **Todas las tareas valen lo mismo:** no premia el esfuerzo y permite acumular XP con tareas triviales.
- **Solo dificultad, sin categorías:** más simple, pero el avatar tendría una única dimensión de progreso.
- **Categorías creadas por el usuario:** el combate contra el jefe necesita saber qué significa cada estadística, y eso no es posible con categorías libres.
- **Fuerza, Destreza, Voluntad, Inteligencia:** mejor para el combate, pero se solapan entre sí en la vida real y dejan sin cubrir descanso, relaciones o creatividad.

### Consecuencias técnicas

- `Task` incorpora los campos `difficulty` y `category`.
- Primera migración de Drift (`schemaVersion` de 1 a 2). Las tareas existentes recibirán valores por defecto.
- Dificultad y categoría son `enum` del dominio, no tablas.