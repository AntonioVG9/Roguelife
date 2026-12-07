# Diseño del juego

Decisiones de diseño de RogueLife. Cada bloque se anota cuando se decide, con las alternativas que se descartaron y por qué. Los valores numéricos son provisionales y se ajustarán probando el juego.

## Visión general: el bucle de juego

Estructura de tipo roguelite: cada semana es un intento temporal, y parte de lo conseguido se conserva en un avatar permanente que se enfrenta a un jefe mayor cada cuatro semanas.

```
Tareas ──▶ Estadísticas de la semana ──▶ Jefe semanal
                                             │ parte se traspasa
                                             ▼
                                     Avatar permanente ──▶ Jefe mensual
                                                          (cada vez más difícil)
```

## 1. Recompensa de una tarea

### Decisión

Cada tarea tiene una **dificultad** y una **categoría**. Completarla da XP según su dificultad y alimenta la **estadística semanal** de su categoría.

### Dificultades

| Dificultad | XP |
|---|---|
| Fácil | 10 |
| Media | 25 |
| Difícil | 50 |

Valores provisionales, definidos en un único punto del dominio (`TaskDifficulty`). Una tarea difícil vale cinco fáciles para que no compense llenar la lista de tareas triviales.

### Categorías

Cuatro categorías **fijas, definidas por el juego** (no las crea el usuario).

| Nombre en el juego | Categoría base | Qué recoge | Ejemplos |
|---|---|---|---|
| Fortaleza | Físico | Cuerpo y salud | Ejercicio, dormir, comer bien |
| Saber | Intelecto | Pensar y aprender | Estudiar, programar, trabajo mental |
| Temple | Voluntad | Obligaciones y disciplina | Papeleo, recados, limpiar |
| Alma | Espíritu | Lo que te recarga | Meditar, quedar con amigos, crear |

**Cómo distinguir Temple de Alma:** ¿lo hago por obligación o porque me recarga? La primera es Temple; la segunda, Alma.

El nombre que ve el jugador es solo texto de la interfaz, independiente del código (`physical`, `intellect`, `willpower`, `spirit`). La interfaz muestra siempre una línea de ayuda bajo cada nombre.

**Riesgo conocido:** en español, *fortaleza* y *temple* pueden leerse ambos como fortaleza interior, lo que podría confundir Físico con Voluntad. Se mitiga con la línea de ayuda. Revisar cuando la app se use en la práctica.

### Alternativas descartadas

- **Todas las tareas valen lo mismo:** no premia el esfuerzo y permite acumular XP con tareas triviales.
- **Solo dificultad, sin categorías:** el avatar tendría una única dimensión de progreso.
- **Categorías creadas por el usuario:** el combate necesita saber qué significa cada estadística.
- **Fuerza, Destreza, Voluntad, Inteligencia:** se solapan en la vida real y dejan sin cubrir descanso, relaciones o creatividad.


### Edición de tareas

- El título, la descripción y el día previsto se pueden cambiar siempre.
- La dificultad y la categoría determinan el XP, así que **solo se pueden
  cambiar mientras la tarea está pendiente**. Si no, se podría completar una
  tarea fácil y subirla de dificultad después para ganar XP sin esfuerzo.
- Para cambiarlas en una tarea completada hay que desmarcarla antes.
- Pendiente: las tareas completadas en una semana ya cerrada quedarán
  bloqueadas por completo.



### Estado

Implementado: `Task` guarda dificultad, categoría y fecha de completado (migración de la base de datos a la versión 2).

## 2. Progresión en dos capas

### Estadísticas semanales (temporales)

Una por categoría. **No se guardan: se calculan** sumando el XP de las tareas completadas durante la semana. Empiezan de cero cada semana.

### Avatar permanente

Una estadística por categoría. Solo crece mediante el traspaso tras el jefe semanal, y es lo que se enfrenta al jefe mensual.

### Jefe semanal y traspaso

| Resultado | Qué se traspasa al avatar |
|---|---|
| Victoria | El 15 % de cada estadística semanal |
| Derrota | El jugador elige **una** de las cuatro estadísticas y solo esa se traspasa (se asume el mismo 15 %) |
| Semana sin tareas | Nada que traspasar |

Ganar nunca sale peor que perder: con la victoria suben las cuatro estadísticas, con la derrota solo una.

### Jefe mensual

- Su dificultad se **fija al empezar el ciclo** y no cambia durante él.
- Al terminar el ciclo, el siguiente jefe es más difícil (se asume que sube por tiempo, no por victoria).
- Se enfrenta con las estadísticas del avatar permanente.

### Qué se guarda y qué se calcula

- **Se calcula:** las estadísticas semanales, a partir de las tareas completadas y su fecha.
- **Se guarda:** el resultado de cada combate semanal, con la elección del jugador y la cantidad exacta que se traspasó. Así, editar o borrar una tarea pasada no cambia el avatar con carácter retroactivo, y una decisión del jugador no se puede recalcular.
- **El avatar** es la suma de los traspasos guardados.

### Alternativas descartadas

- **Solo estadísticas permanentes, sin reinicio semanal:** quien se concentra en una categoría ve las otras paradas, y una mala racha pesa para siempre.
- **Nivel global más estadísticas:** dos sistemas que equilibrar y explicar al jugador.
- **Perder sin traspasar nada:** una semana mala (enfermedad, exámenes, un viaje) sería cero progreso permanente, con riesgo de que el jugador abandone.

## 3. Semanas y ciclos

### Decisión

- **Semana:** natural, de lunes a domingo.
- **Ciclo (el "mes"):** 4 semanas naturales contadas desde que el jugador empieza. Hay 13 ciclos al año. El jefe mensual llega al terminar la cuarta semana.
- **Semana de inicio:** cuenta como la semana 1 del primer ciclo (a confirmar).

### Primera semana parcial

Hay combate semanal si quedan **al menos 5 días jugables**, contando el de inicio.

| Día de inicio | Días jugables | Jefe semanal |
|---|---|---|
| Lunes | 7 | Sí |
| Martes | 6 | Sí |
| Miércoles | 5 | Sí |
| Jueves | 4 | No (exenta) |
| Viernes | 3 | No (exenta) |
| Sábado | 2 | No (exenta) |
| Domingo | 1 | No (exenta) |

En una semana exenta no hay combate. Las estadísticas de esa semana se traspasan igualmente, con el **7,5 %** de cada una de las cuatro (la mitad que en una victoria).

### Redondeo

Las estadísticas del avatar son **números enteros**. Cada traspaso se redondea al entero más cercano, con la mitad hacia arriba (1,5 pasa a 2). Se calcula con aritmética entera, expresando el porcentaje en milésimas (150 = 15 %), para que el resultado sea exacto y reproducible entre dispositivos.

Alternativas descartadas: redondear hacia abajo (una semana floja podía traspasar 0) y usar decimales (errores de coma flotante y más complejidad en pantalla).


### Alternativas descartadas

- **Mes natural:** coincide con el calendario, pero hay meses de 4 y de 5 semanas, así que el avatar crecería de forma desigual, y haría falta una regla para las semanas que cruzan dos meses.
- **Semana exenta igual que una derrota** (elegir una estadística y traspasar el 15 %): más simple, pero igualaba "sin pelea" con "derrota" y perdía el matiz de que el jugador no ha tenido ocasión de combatir.
### Consecuencias técnicas

- Hay que **guardar la fecha de inicio** del jugador, un dato nuevo (probablemente en una tabla de estado del juego, con su migración). Para instalaciones ya existentes habrá que decidir qué fecha se usa.
- La lógica de semanas y ciclos recibirá la fecha como parámetro (reloj inyectado), para probarla en tests sin esperar días reales.

## Pendiente

- **Bloque 4, el jefe y el combate:** qué determina ganar, si el avatar ayuda en el jefe semanal, formato (texto) y cómo escala cada jefe.
- **Bloque 5, el jefe mensual:** qué pasa al ganar y al perder.
- **Confirmaciones:** la derrota traspasa el mismo 15 %; el jefe mensual sube por tiempo y no por victoria; la semana de inicio cuenta en el ciclo; las semanas se miden con la hora local del dispositivo.