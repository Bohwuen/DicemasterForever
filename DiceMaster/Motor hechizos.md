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