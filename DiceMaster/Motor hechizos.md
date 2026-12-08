# 📘 PROYECTO DICEMASTER: FOREVER - ESTADO ACTUAL

## 1. Resumen del Proyecto
Porteo y expansión del addon **DiceMaster** (originalmente para Retail) a **WoW: Forever**. El objetivo principal es crear un **Libro de Conjuros** y una **Hoja de Personaje** para rol, aprovechando la infraestructura de tiradas y rasgos del addon original, pero adaptada a las peculiaridades de Forever (nombres con apellido, APIs rotas, etc.).

## 2. Estado Actual (Lo que ya funciona)
Hemos superado la fase más crítica de adaptación y tenemos una base sólida.

### 2.1. Sistema de Nombres (Sanitizador)
- **Función `Me.GetCleanPlayerName(name)`**: Limpia y unifica cualquier nombre (con o sin apellido, con guiones, con reino).
- **Función `Me.GetPlayerFullName()`**: Devuelve el nombre completo del jugador.
- **Función `Me.IsSamePlayer(a, b)`**: Compara nombres de forma segura.
- **Aplicado en**: `Dice.lua`, `Comm.lua`, `Inspect.lua`, `RollTracker.lua`.

### 2.2. Motor de Tiradas y RollTracker
- **Patrón Universal**: `SYSTEM_ROLL_PATTERN = "^(.-)%s*(%d+)%s*%((%d+)%-(%d+)%)"` captura tiradas en cualquier idioma.
- **Filtro de Chat**: `RollFilter` intercepta y oculta los mensajes nativos.
- **Emparejamiento**: `CheckRolls` fuerza `tonumber` y asegura que el modificador se mantenga.
- **Inspector**: El evento `PLAYER_TARGET_CHANGED` en `Events.lua` ahora abre la inspección correctamente (se eliminó `UnitIsPlayer` que fallaba en Forever).
- **Model Picker**: Se cambió `PlayerModel` por `Model` para evitar crashes fatales.

### 2.3. Libro de Conjuros (Fase 1 y 2)
- **Motor de Datos (`Spellbook.lua`)**:
  - CRUD completo: Crear, Leer, Actualizar, Borrar hechizos.
  - Sistema de páginas y slots (`Me.Profile.spellbook.pages`).
  - Exportar/Importar en Base64.
  - Comandos de chat: `/dmspell create`, `list`, `delete`, `setslot`, `export`, `import`, `wipe`, `resetids`.
- **Interfaz Gráfica (Grid)**:
  - Integrada como pestaña lateral en el TraitEditor.
  - **42 slots** (6 columnas x 7 filas) con fondo de pergamino.
  - Paginación con botones (Anterior/Siguiente).
  - Los hechizos se muestran con su icono.

### 2.4. Editor de Hechizos Básico (`SpellEditor`)
- Ventana con estilo visual de los editores de DiceMaster (`SimplePanelTemplate`).
- Campos funcionales: Nombre, Escuela, Descripción, Icono (selector abierto).
- Guarda los datos en `Me.Profile.spellbook`.

### 2.5. Panel de Estatus (Hoja de Personaje)
- **Sección General**:
  - Salud (Base + Modificador).
  - Recurso (Base + Modificador).
  - Velocidad (Base + Modificador).
  - Lógica de sincronización: al modificar el modificador, el valor máximo y actual se ajustan (Opción B: el actual se llena hasta el nuevo máximo).
- **Sección Habilidades**:
  - Lista dinámica que lee de `Profile.skills` (tanto cabeceras como habilidades).
  - Cada habilidad tiene su valor base (bloqueado) y su modificador externo (editable).

---

## 3. Archivos Modificados/Creados
| Archivo | Estado | Notas |
|---|---|---|
| `Dice.lua` | Modificado | Sanitizador, patrón universal, filtros. |
| `Comm.lua` | Modificado | Uso de `Me.GetCleanPlayerName`. |
| `Inspect.lua` | Modificado | Nombres limpios, `PLAYER_TARGET_CHANGED`. |
| `RollTracker.lua` | Modificado | Iconos, nombres, comprobaciones. |
| `Events.lua` | Modificado | Eliminado `UnitIsPlayer` para Forever. |
| `Ui/Editors/SpellEditor.xml` | **Creado** | Ventana del editor. |
| `Editors/SpellEditor.lua` | **Creado** | Lógica del editor. |
| `Spellbook.lua` | **Creado** | Motor de datos. |
| `Ui/Editors/StatsFrame.xml` | **Creado** | Estructura del panel de estatus. |
| `Editors/StatsFrame.lua` | **Creado** | Lógica del panel de estatus. |
| `Ui/Ui.xml` | Modificado | Inclusión de los nuevos XML. |
| `DiceMaster.toc` | Modificado | Carga de los nuevos archivos. |

---

## 4. Próximos Pasos (Hoja de Ruta)

### Fase 3: Terminar el Editor de Hechizos
- [ ] Añadir los campos de **lanzamiento** (Tiempo, Rango, Cooldown).
- [ ] Añadir los campos de **tirada** (Fórmula de acierto, Fórmula de daño, Modificador).
- [ ] Hacer que el botón de **icono** funcione y actualice la textura.

### Fase 4: Terminar el Panel de Estatus
- [ ] Añadir las secciones de **Modificadores** (Daño, Sanación, Crítico, Celeridad).
- [ ] Añadir las secciones de **Defensas** (Armadura, Esquiva, Bloqueo).
- [ ] Añadir las secciones de **Resistencias** (Fuego, Escarcha, Naturaleza, Sombra, Arcano).

### Fase 5: Motor de Lanzamiento (`Spellbook_CastSpell`)
- [ ] Consumir recursos (Salud, Maná).
- [ ] Calcular modificadores (usando los valores del Panel de Estatus).
- [ ] Hacer la tirada de acierto.
- [ ] Enviar el resultado al **SpellTracker**.
- [ ] Aplicar estados y ejecutar efectos.

### Fase 6: Crear el SpellTracker
- [ ] Panel de seguimiento de lanzamientos.
- [ ] Botones de "Tirar Daño" y "Fallo".
- [ ] Sincronización con el Master.

### Fase 7: Páginas y Drag & Drop
- [ ] Implementar la paginación real.
- [ ] Mover hechizos entre slots y páginas.

---

## 5. Notas Técnicas para el Futuro
- **No tocar `PlayerModel`** (usar `Model` en Forever).
- **No usar `SetNormalTexture`** en `DiceMasterItemButton`; usar `button.icon:SetTexture`.
- **Cuidado con `Me` en el XML**: usar `DiceMaster4` (variable global).
- **Evitar lógica compleja en el XML**: derivar a funciones en Lua.
- **Los nombres siempre deben pasar por `Me.GetCleanPlayerName`**.

---

**Última actualización:** Diciembre 2026.

# 🎲 PROYECTO DICEMASTER - PROGRESO 07/12/2026

## Resumen del Día
Hoy nos hemos centrado en **conectar el Editor de Hechizos con el Panel de Estatus (StatsFrame)** y en la **creación de la Biblioteca de Hechizos**. Hemos pasado de tener un editor básico a un sistema completo de rol.

## ✅ Logros Alcanzados

### 1. Editor de Hechizos (SpellEditor) - Rediseño Completo
*   **Nuevos Campos:** Se añadieron los campos de *Tiempo de Lanzamiento*, *Rango*, *Cooldown*, *Coste de Maná* y *Descripción*.
*   **Lógica de Cargas:** Se implementó el sistema de Cargas con las opciones:
    *   Aumentar 1 o 2 cargas.
    *   Consumir cargas para convertirlas en modificadores de daño.
    *   Consumir cargas para convertirlas en cantidad de dados.
*   **Tipos de Tirada:** Se creó un desplegable para elegir el origen del daño:
    *   Daño/Sanación de Hechizo (usa las stats del perfil).
    *   Daño de Armas (lee automáticamente el arma equipada en el StatsFrame).
*   **Hit Roll (Acierto):** Se reincorporó el desplegable de Acierto, conectado a las Habilidades del StatsFrame (Fuerza, Inteligencia, etc.).
*   **Icono:** Se solucionó el bug que impedía actualizar la textura del icono al seleccionar uno nuevo.

### 2. Panel de Estatus (StatsFrame) - Sección de Armas
*   **Armas Dinámicas:** Ahora las armas tienen 3 líneas:
    1.  Nombre personalizado y checkboxes de equipo (Izq/Der/2M).
    2.  Desplegable de Tipo de Arma (conectado a una base de datos de armas: Espada, Maza, etc.) y Hit Roll.
    3.  Dado, Modificador y Tipo de Daño.
*   **Tiradas Directas:** Se añadieron dos botones de dados junto a cada arma para lanzar el Acierto y el Daño directamente desde la hoja de personaje, enviando el mensaje al chat.

### 3. Biblioteca y Libro de Conjuros
*   **Base de Datos:** Los hechizos se guardan globalmente.
*   **Comando `/dmspell`:** Se mejoraron los comandos de chat para gestionar la biblioteca:
    *   `/dmspell list` ahora muestra los IDs de los hechizos.
    *   `/dmspell add <nombre>` añade un hechizo al primer slot libre.
    *   `/dmspell setslot` permite asignar un hechizo a un slot específico.
*   **Rejilla del Libro:** Se preparó la lógica para que el libro de conjuros lea de la base de datos y se actualice visualmente.

## 🐛 Bugs Solucionados
*   **Error de sintaxis en `SpellEditor_Save`:** Se corrigieron las tablas `spellData` duplicadas y las comas faltantes.
*   **Error `attempt to index field 'RollHit'`:** Se eliminaron las referencias al antiguo campo y se actualizó al nuevo `HitRoll`.
*   **Solapamiento visual:** Se aumentó la altura del `RollSection` en el XML para que los campos de daño y descripción no se pisen.
*   **Error `attempt to index global 'frame'`:** Se corrigió la declaración duplicada de `local frame` en `SpellEditor_Open`.

## 🚀 Próximos Pasos
*   [ ] Terminar de pulir el sistema de Cargas (falta UI para ver las cargas actuales).
*   [ ] Implementar el botón de "Clic Derecho" en la rejilla del libro para asignar hechizos visualmente.
*   [ ] Empezar con el **SpellTracker** (rastreador de hechizos lanzados).

# 📘 PROYECTO DICEMASTER: FOREVER
## Estado actual — 07/12/2026

## 1. Resumen del proyecto

Porteo y expansión del addon **DiceMaster** (originalmente desarrollado para Retail) a **WoW: Forever**.

El objetivo principal es crear un sistema de rol que incluya:

- Un **Libro de Conjuros** con biblioteca de hechizos, páginas y selección de conjuros.
- Una **Hoja de Personaje** con estadísticas, habilidades, armas, modificadores y defensas.
- Un **Editor de Hechizos** conectado con las estadísticas del personaje.
- Un futuro motor de lanzamiento y seguimiento de hechizos.

Se aprovecha la infraestructura original de tiradas y rasgos de DiceMaster, adaptándola a las particularidades de Forever: nombres con apellido, diferencias de API y funciones que no están disponibles o se comportan de forma distinta.

---

# 2. Estado actual del proyecto

## 2.1. Sistema de nombres (sanitizador)

**Estado: Implementado.**

Se ha creado un sistema para normalizar los nombres de los personajes y evitar errores de identificación entre jugadores.

Funciones principales:

- `Me.GetCleanPlayerName(name)`: limpia y unifica nombres, apellidos, guiones y nombres de reino.
- `Me.GetPlayerFullName()`: devuelve el nombre completo del jugador.
- `Me.IsSamePlayer(a, b)`: compara nombres de forma segura.

Aplicado en:

- `Dice.lua`
- `Comm.lua`
- `Inspect.lua`
- `RollTracker.lua`

## 2.2. Motor de tiradas y RollTracker

**Estado: Adaptado y funcional.**

- **Patrón universal:** `SYSTEM_ROLL_PATTERN = "^(.-)%s*(%d+)%s*%((%d+)%-(%d+)%)"` permite capturar tiradas independientemente del idioma.
- **Filtro de chat:** `RollFilter` intercepta y oculta los mensajes nativos.
- **Emparejamiento:** `CheckRolls` fuerza la conversión mediante `tonumber` y conserva correctamente el modificador.
- **Inspector:** el evento `PLAYER_TARGET_CHANGED` de `Events.lua` abre la inspección correctamente. Se eliminó `UnitIsPlayer`, que daba problemas en Forever.
- **Model Picker:** se sustituyó `PlayerModel` por `Model` para evitar cierres inesperados.

## 2.3. Libro de Conjuros

**Estado: Motor de datos e interfaz básica implementados. Selector múltiple funcional.**

### Motor de datos (`SpellBook.lua`)

- CRUD de hechizos:
  - Crear.
  - Leer.
  - Actualizar.
  - Eliminar.
- Biblioteca de hechizos almacenada en `Me.Profile.spellbook`.
- Sistema de páginas y casillas mediante `Me.Profile.spellbook.pages`.
- Cada página dispone de **42 slots**.
- Exportación e importación mediante Base64.
- Comandos de chat `/dmspell`:
  - `create`
  - `list`
  - `delete`
  - `setslot`
  - `add`
  - `export`
  - `import`
  - `wipe`
  - `resetids`

La biblioteca conserva los datos de los hechizos. Las páginas del libro almacenan sus identificadores, evitando duplicar los datos de cada conjuro.

### Interfaz gráfica

- Integrada como pestaña lateral en el `TraitEditor`.
- Rejilla de **42 casillas**, distribuidas en 6 columnas y 7 filas.
- Fondo de pergamino.
- Paginación mediante botones de anterior y siguiente.
- Visualización de los iconos de los hechizos.
- Integración con el editor de hechizos.

### Selector múltiple (`SpellbookPicker`)

**Estado: Implementado y probado.**

Se ha creado una ventana independiente para seleccionar hechizos de la biblioteca y añadirlos al libro.

Características:

- Muestra los hechizos guardados en la biblioteca.
- Permite seleccionar varios hechizos antes de confirmar.
- Los seleccionados muestran un borde dorado.
- Los hechizos que ya están en la página actual aparecen bloqueados y diferenciados visualmente.
- El botón **«Añadir seleccionados»** incorpora los hechizos a las primeras casillas libres.
- Si no hay espacio suficiente, añade los que caben y avisa de los restantes.
- Cancelar cierra el selector sin modificar el libro.
- No duplica los datos: añade los identificadores de los hechizos a los slots de la página.

Se han probado la apertura, los iconos, los tooltips, la selección múltiple, el bloqueo de hechizos ya añadidos, la cancelación, la biblioteca vacía y el caso de página llena.

## 2.4. Editor de Hechizos (`SpellEditor`)

**Estado: Editor funcional con campos principales y conexión con StatsFrame.**

Se ha rediseñado el editor para permitir configurar los datos necesarios para los futuros lanzamientos.

### Campos implementados

- Nombre.
- Escuela.
- Descripción.
- Icono mediante selector.
- Tiempo de lanzamiento.
- Rango.
- Cooldown.
- Coste de maná.

### Sistema de cargas

Se ha implementado la configuración de cargas con las siguientes posibilidades:

- Aumentar una o dos cargas.
- Consumir cargas para convertirlas en modificadores de daño.
- Consumir cargas para convertirlas en cantidad de dados.

### Tipos de tirada

Se ha añadido un desplegable para seleccionar el origen del daño:

- **Daño/Sanación de hechizo:** utiliza las estadísticas del perfil.
- **Daño de armas:** obtiene los datos del arma correspondiente en `StatsFrame`.

### Hit Roll (tirada de acierto)

- Desplegable conectado con las habilidades del personaje.
- Permite seleccionar el atributo o habilidad que se utilizará para determinar el acierto.

### Iconos

Se corrigió el problema que impedía actualizar la textura del icono al seleccionar uno nuevo.

### Guardado

Los hechizos se guardan en `Me.Profile.spellbook` mediante la lógica de guardado del editor.

## 2.5. Panel de Estatus (`StatsFrame`)

**Estado: Estructura principal implementada y en desarrollo.**

El panel constituye la hoja de personaje y proporciona los valores que utilizarán posteriormente los hechizos y las tiradas.

### Sección General

Incluye:

- Salud.
- Recurso (maná).
- Velocidad.

Cada estadística dispone de un valor base y un modificador.

**Sincronización de Salud y Maná:**

- Al modificar el modificador, se recalcula el máximo.
- El valor actual se ajusta al nuevo máximo.
- Se utiliza la opción B: el recurso actual se rellena hasta el nuevo máximo.

**Velocidad:**

- El valor base predeterminado es 100.
- La casilla del valor base ahora es editable.
- El valor se guarda en `Me.db.profile.speed`.
- El modificador se mantiene independiente en `Me.db.profile.speedMod`.

### Sección de Habilidades

- Lee los datos de `Profile.skills`.
- Admite cabeceras y habilidades.
- Cada habilidad tiene un valor base y un modificador externo editable.
- Los valores base permanecen bloqueados para evitar modificaciones accidentales.

### Sección de Armas

Se ha desarrollado una estructura dinámica para gestionar las armas del personaje.

Cada arma dispone de tres líneas:

1. Nombre personalizado y opciones de equipamiento:
   - Mano izquierda.
   - Mano derecha.
   - Dos manos.
2. Desplegable de tipo de arma y selección de `Hit Roll`.
3. Dado, modificador y tipo de daño.

Características adicionales:

- Los tipos de arma se obtienen de una base de datos de armas.
- El editor de hechizos puede consultar el arma equipada para calcular el daño.
- Se incorporaron botones para realizar directamente las tiradas de acierto y daño desde la hoja de personaje.
- Se está trabajando en los controles de gestión de armas, incluida su incorporación a la hoja.

---

# 3. Archivos modificados y creados

| Archivo | Estado | Función |
|---|---|---|
| `Dice.lua` | Modificado | Sanitizador, patrón universal y filtros de tiradas. |
| `Comm.lua` | Modificado | Normalización de nombres. |
| `Inspect.lua` | Modificado | Nombres limpios e inspección de objetivos. |
| `RollTracker.lua` | Modificado | Iconos, nombres y comprobaciones. |
| `Events.lua` | Modificado | Adaptación de eventos para Forever. |
| `SpellBook.lua` | Creado / ampliado | Biblioteca, páginas, comandos y selector múltiple. |
| `Editors/SpellEditor.lua` | Creado / ampliado | Lógica del editor de hechizos. |
| `Ui/Editors/SpellEditor.xml` | Creado / ampliado | Interfaz del editor. |
| `Editors/StatsFrame.lua` | Creado / ampliado | Lógica de la hoja de personaje. |
| `Ui/Editors/StatsFrame.xml` | Creado | Estructura del panel de estatus. |
| `Ui/Pickers/SpellbookPicker.xml` | Creado | Interfaz del selector múltiple. |
| `Ui/Ui.xml` | Modificado | Inclusión de los nuevos XML. |
| `DiceMaster.toc` | Modificado | Carga de los nuevos archivos. |
| `Ui/Editors/TraitEditor.xml` | Modificado | Integración del Libro de Conjuros en el editor de rasgos. |

---

# 4. Bugs solucionados

## 4.1. Editor de hechizos

- Corregidas tablas `spellData` duplicadas y comas faltantes en `SpellEditor_Save`.
- Eliminadas referencias al antiguo campo `RollHit`, sustituyéndolas por `HitRoll`.
- Corregido el solapamiento visual entre los campos de daño y descripción aumentando la altura de `RollSection`.
- Corregida la declaración duplicada de `local frame` en `SpellEditor_Open`.
- Corregida la actualización de la textura del icono al seleccionar uno nuevo.

## 4.2. Panel de estatus

- Corregido el acceso a `weaponsFrame` cuando todavía no existía.
- Ajustada la distribución de las estadísticas y modificadores para evitar solapamientos.
- Corregida la estructura de las secciones de armas.
- Añadida la posibilidad de editar el valor base de Velocidad.

## 4.3. Libro de Conjuros

- Corregida la duplicación de `Spellbook_DeleteSpell`, dejando una única definición.
- Corregido el uso de `SetNormalTexture(nil)` en el selector de hechizos. Para limpiar la textura se utiliza el objeto de textura del botón mediante `GetNormalTexture()` y `SetTexture(nil)`.
- Corregida la actualización de la rejilla y la selección de hechizos.
- Verificado el bloqueo de hechizos que ya están incluidos en la página actual.

---

# 5. Hoja de ruta

## Fase 3: Terminar el Editor de Hechizos

**Estado: Parcialmente completada.**

- [x] Añadir nombre, escuela y descripción.
- [x] Añadir tiempo de lanzamiento, rango y cooldown.
- [x] Añadir coste de maná.
- [x] Implementar configuración de cargas.
- [x] Implementar selección del origen del daño.
- [x] Conectar `Hit Roll` con las habilidades del personaje.
- [x] Corregir la actualización del icono.
- [ ] Terminar de pulir la visualización y gestión de las cargas actuales.
- [ ] Revisar y validar todos los campos antes de iniciar el motor de lanzamiento.

## Fase 4: Terminar el Panel de Estatus

**Estado: Parcialmente completada.**

- [x] Crear la sección General.
- [x] Implementar Salud, Maná y Velocidad con base y modificador.
- [x] Permitir editar el valor base de Velocidad.
- [x] Crear la sección de Habilidades.
- [x] Crear la estructura dinámica de Armas.
- [x] Conectar las armas con el sistema de tiradas del editor.
- [x] Añadir tiradas directas de acierto y daño desde la hoja.
- [ ] Terminar de pulir la gestión de armas.
- [ ] Añadir la sección de Modificadores:
  - Daño.
  - Sanación.
  - Crítico.
  - Celeridad.
- [ ] Añadir la sección de Defensas:
  - Armadura.
  - Esquiva.
  - Bloqueo.
- [ ] Añadir la sección de Resistencias:
  - Fuego.
  - Escarcha.
  - Naturaleza.
  - Sombra.
  - Arcano.

## Fase 5: Motor de Lanzamiento (`Spellbook_CastSpell`)

**Estado: Pendiente.**

- [ ] Consumir recursos (Salud y Maná).
- [ ] Calcular modificadores utilizando los valores de `StatsFrame`.
- [ ] Resolver la tirada de acierto.
- [ ] Calcular daño o sanación.
- [ ] Aplicar los efectos de las cargas.
- [ ] Enviar el resultado al `SpellTracker`.
- [ ] Aplicar estados y ejecutar efectos.

## Fase 6: Crear el SpellTracker

**Estado: Pendiente.**

- [ ] Crear el panel de seguimiento de lanzamientos.
- [ ] Mostrar los hechizos lanzados.
- [ ] Añadir botón «Tirar Daño».
- [ ] Añadir botón «Fallo».
- [ ] Sincronizar los resultados con el Master.
- [ ] Gestionar los estados y efectos de los lanzamientos.

## Fase 7: Páginas y Drag & Drop

**Estado: Parcialmente completada.**

- [x] Crear la estructura de páginas.
- [x] Implementar los botones de paginación.
- [x] Implementar la asignación de hechizos mediante identificadores.
- [x] Crear el selector múltiple para añadir hechizos a una página.
- [ ] Implementar la paginación completa y su revisión.
- [ ] Implementar el movimiento de hechizos entre slots.
- [ ] Implementar el movimiento de hechizos entre páginas.
- [ ] Implementar la asignación visual mediante clic derecho o interacción equivalente.

---

# 6. Notas técnicas importantes para el futuro

- **No utilizar `PlayerModel` en Forever.** Usar `Model`.
- **No utilizar `SetNormalTexture(nil)`** para limpiar texturas de botones. Utilizar el objeto de textura correspondiente, por ejemplo `button.icon:SetTexture(nil)` o la textura devuelta por `GetNormalTexture()`.
- **Cuidado con `Me` en XML:** utilizar `DiceMaster4`, ya que `Me` es una variable local de Lua.
- Evitar lógica compleja en XML. Las operaciones y comprobaciones deben implementarse en Lua.
- Los nombres de los jugadores deben pasar por `Me.GetCleanPlayerName` cuando se comparen o utilicen para identificar jugadores.
- Mantener separada la biblioteca de hechizos de las páginas del libro. Las páginas deben almacenar identificadores, no copias completas de los hechizos.
- Antes de eliminar una función, comprobar que no existen referencias desde Lua o XML.
- Evitar duplicar definiciones de funciones. Especialmente en `SpellBook.lua`, comprobar que solo exista una implementación de cada función.
- Comprobar la compatibilidad de las funciones de API antes de utilizarlas en Forever.
- Mantener el código XML lo más declarativo posible y centralizar la lógica de interfaz en funciones Lua.

---

# 7. Próximo objetivo de desarrollo

El siguiente objetivo recomendado es **terminar de consolidar el `StatsFrame` y el `SpellEditor` antes de comenzar el motor de lanzamiento**.

Orden de trabajo propuesto:

1. Terminar los controles de gestión de armas.
2. Completar las secciones de modificadores, defensas y resistencias.
3. Revisar la persistencia de todos los valores de la hoja de personaje.
4. Terminar la visualización y gestión de cargas del editor.
5. Definir las reglas de cálculo del lanzamiento.
6. Comenzar `Spellbook_CastSpell`.
7. Desarrollar el `SpellTracker`.

La prioridad es que los datos del personaje y los hechizos estén correctamente guardados y conectados antes de implementar los cálculos y la sincronización entre jugadores.

---

[x] Eliminado el antiguo botón «Añadir al libro» del SpellEditor.
[x] Eliminada la función obsoleta Me.SpellEditor_AddToSpellbook().
[x] El único mecanismo para incorporar hechizos al libro es ahora el SpellbookPicker.

**Última actualización: 7 de diciembre de 2026.**

**Estado general:** infraestructura de nombres y tiradas adaptada; biblioteca de hechizos y selector múltiple funcionales; editor de hechizos y hoja de personaje en desarrollo avanzado; motor de lanzamiento y SpellTracker pendientes.

Proyecto DiceMaster: Forever
Estado y registro de trabajo --- 8 de diciembre de 2026
Este documento actualiza el estado del proyecto tomando como base el
informe anterior (7 de diciembre de 2026) y añade las tareas de
depuración realizadas el 8 de diciembre.
1. Objetivo del proyecto
Adaptar y ampliar DiceMaster para WoW: Forever, aprovechando los
sistemas originales de tiradas y rasgos y desarrollando herramientas de
rol:
- Libro de Conjuros y biblioteca de hechizos.
- Editor de Hechizos.
- Hoja de Personaje (StatsFrame).
- Futuro motor de lanzamiento y seguimiento (SpellTracker).
La adaptación debe tener en cuenta las diferencias de API y
comportamiento de WoW: Forever.
2. Estado general
Se mantiene como base el estado descrito en el informe anterior:
- Sistema de normalización de nombres implementado.
- Motor de tiradas y RollTracker adaptados.
- Biblioteca de hechizos y selector múltiple funcionales.
- Editor de hechizos conectado con los datos del personaje.
- StatsFrame en desarrollo avanzado.
- Motor completo de lanzamiento y SpellTracker todavía pendientes.
3. Trabajo realizado el 8 de diciembre
3.1. Depuración del aspecto apagado de los hechizos
Se investigó por qué algunos iconos de hechizos aparecían visualmente
apagados.

Durante la revisión se comprobaron varios componentes:
- Me.Spellbook_UpdateGrid(): la cuadrícula principal crea sus
  botones manualmente y asigna la textura del icono. En el código
  revisado no se encontró una instrucción que desaturase o redujese la
  opacidad inicial de esos iconos.
- Me.Spellbook_CastSpell(): se comprobó que la función se ocupa de
  la tirada y no modifica directamente el aspecto de los botones.
- DiceMasterSpellbookPickerButton: su XML corresponde a la plantilla
  del selector, no a la cuadrícula principal.
- DiceMasterSpellButton y SpellButton.lua: se revisaron sus
  elementos y métodos visuales. No se encontró en ellos la causa
  concreta.
- DiceMasterItemButton: se comprobó su plantilla XML. Incluye una
  textura searchOverlay negra con alfa 0.8, pero está oculta por
  defecto. La plantilla, por sí sola, no explicaba el problema.
- Me.ItemButton_Init(): se comprobó que incorpora métodos al botón y
  configura los scripts OnEnter, OnLeave y OnUpdate; no aplica
  directamente una transparencia al icono.
3.2. Causa localizada
El origen estaba en la actualización visual de los botones del
SpellbookPicker, en la rama que trata los hechizos que ya están
asignados a la página actual:
if pickerLocked[spellKey] then
    -- Ya está en la página: marcado y bloqueado.
    button:SetAlpha(0.45)
    SpellbookPicker_SetBorder(button, { 0.3, 0.8, 0.3 })
La instrucción button:SetAlpha(0.45) reducía la opacidad del botón
completo. Se cambió a:
if pickerLocked[spellKey] then
    -- Ya está en la página: marcado y bloqueado.
    button:SetAlpha(1)
    SpellbookPicker_SetBorder(button, { 0.3, 0.8, 0.3 })
Con este cambio, los hechizos bloqueados siguen identificándose mediante
el borde verde, pero ya no se muestran atenuados.

Resultado comunicado: el usuario localizó el origen y aplicó el
cambio de opacidad. La causa confirmada es la instrucción
SetAlpha(0.45) en la rama pickerLocked del selector.
3.3. Comprobación pendiente recomendada
Conviene verificar que la función que refresca la cuadrícula del
selector restablece button:SetAlpha(1) en las demás ramas o antes de
evaluar cada estado. Así se evita que un botón reutilizado conserve una
opacidad anterior al cambiar de estado, página o búsqueda.

Esta comprobación es una recomendación preventiva; no debe considerarse
una corrección adicional ya realizada.
4. Componentes y archivos relacionados con esta incidencia
  Componente                          Qué se revisó
  Spellbook.lua                     Lógica de la cuadrícula principal y
funciones del libro

  SpellbookPicker                   Estado visual de hechizos
seleccionados y bloqueados

  DiceMasterSpellbookPickerButton   Plantilla XML del selector

  DiceMasterSpellButton             Plantilla XML de botones de hechizo

  SpellButton.lua                   Métodos visuales de botones de
hechizo

  DiceMasterItemButton              Plantilla XML de botones de objeto
Me.ItemButton_Init()              Inicialización y scripts del botón
La modificación identificada corresponde a la lógica Lua del
SpellbookPicker, en la condición pickerLocked[spellKey]. No se ha
establecido que sea necesario modificar las plantillas XML revisadas.
5. Notas técnicas añadidas
- SetAlpha() aplicado al botón afecta al conjunto del botón y no
  únicamente al icono.
- Para indicar que un hechizo ya está asignado al libro, se puede
  conservar el borde verde sin reducir la opacidad.
- No atribuir automáticamente al libro principal un estado visual que
  pertenece al SpellbookPicker: son componentes distintos y deben
  revisarse por separado.
- Antes de modificar una plantilla XML, comprobar qué función y qué
  contexto crean realmente los botones afectados.
- Al depurar elementos visuales, rastrear tanto las instrucciones
  SetAlpha, SetDesaturated y SetVertexColor como los overlays,
  cooldowns y estados que puedan quedar activos.
6. Hoja de ruta
Se mantienen los siguientes objetivos del informe anterior:
Editor de Hechizos
- [x] Campos principales: nombre, escuela, descripción, icono,
  lanzamiento, rango, cooldown y coste.
- [x] Configuración de cargas.
- [x] Selección del origen del daño.
- [x] Conexión de Hit Roll con las habilidades.
- [ ] Pulir la visualización y gestión de las cargas actuales.
- [ ] Validar todos los campos antes del motor de lanzamiento.
Panel de Estatus (StatsFrame)
- [x] Secciones General, Habilidades y estructura de Armas.
- [x] Conexión de armas con las tiradas del editor.
- [ ] Terminar la gestión de armas.
- [ ] Añadir modificadores de daño, sanación, crítico y celeridad.
- [ ] Añadir defensas: armadura, esquiva y bloqueo.
- [ ] Añadir resistencias: fuego, escarcha, naturaleza, sombra y
  arcano.
Motor de lanzamiento y seguimiento
- [ ] Completar Spellbook_CastSpell.
- [ ] Consumir recursos y calcular modificadores.
- [ ] Resolver acierto, daño y sanación.
- [ ] Aplicar efectos y cargas.
- [ ] Crear SpellTracker y sincronizar resultados con el Master.
Libro de Conjuros
- [x] Biblioteca y selector múltiple.
- [x] Añadir hechizos a los slots mediante identificadores.
- [x] Corregir la atenuación no deseada de los botones bloqueados del
  selector.
- [ ] Completar y revisar la paginación.
- [ ] Implementar movimiento de hechizos entre slots y páginas.
- [ ] Implementar la asignación visual mediante clic derecho o
  interacción equivalente.
Última actualización: 8 de diciembre de 2026.

Estado de la incidencia visual: causa localizada en
button:SetAlpha(0.45) dentro de la rama pickerLocked del
SpellbookPicker; cambiado a button:SetAlpha(1).