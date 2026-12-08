# Proyecto: Porteo y Expansión de DiceMaster para WoW: Forever

## 1. Contexto General
Estamos porteando el addon **DiceMaster** (originalmente para Retail) a **WoW: Forever**. 
- **Repositorio:** [https://github.com/Bohwuen/DicemasterForever](https://github.com/Bohwuen/DicemasterForever) (rama `main`).
- **Estado actual:** El addon carga, la UI está arreglada, las tiradas funcionan, el RollTracker es visible, y se ha centralizado el manejo de nombres.

## 2. Problemas Resueltos (Parches aplicados)
Estos son los cambios clave que ya están implementados y **no deben revertirse** sin consultar:

### 2.1. Centralización de Nombres (El "Sanitizador")
- **Problema:** En Forever, los personajes tienen nombre y apellido. Las APIs de chat/comm devuelven formatos variables (`"Nombre Apellido"`, `"Nombre-Apellido"`, `"Nombre-Reino"`, con colores, etc.).
- **Solución:** Se crearon 3 funciones centrales en `Dice.lua`:
  - `Me.GetCleanPlayerName(name)`: Limpia y unifica cualquier formato a `"Nombre Apellido"`.
  - `Me.GetPlayerFullName()`: Devuelve el nombre completo del jugador local, limpio.
  - `Me.IsSamePlayer(a, b)`: Compara dos nombres de forma segura.
- **Uso:** Cualquier nombre que entre por Chat, Comm o ServerRoll **debe** pasar por `Me.GetCleanPlayerName` antes de tocar una tabla.

### 2.2. Sistema de Tiradas (`Dice.lua`)
- **Patrón Universal:** Se sustituyó `RANDOM_ROLL_RESULT` por `SYSTEM_ROLL_PATTERN = "^(.-)%s*(%d+)%s*%((%d+)%-(%d+)%)"`. Esto permite capturar tiradas en cualquier idioma y con nombres con espacios.
- **Emparejamiento:** Se forzó el uso de números (`tonumber`) en `CheckRolls` para evitar fallos por strings. Se asegura que el modificador (`+3`, `+5`, etc.) no se pierda.
- **Filtro:** `RollFilter` intercepta y oculta los mensajes nativos del sistema. El addon los reimprime con su propio formato (`PrintRoll` o `PrintDiceMasterRoll`).

### 2.3. RollTracker y Comm
- **`Comm.lua`:** Se eliminaron los parches manuales de guiones. Ahora usa `Me.GetCleanPlayerName(sender)` en `OnCommMessage`.
- **`RollTracker.lua`:** Se eliminaron las comprobaciones `UnitIsPlayer` (que fallan en Forever) y los parches de `UnitFullName`. Ahora usa `Me.IsSamePlayer` y `Me.GetCleanPlayerName` en `OnRollMessage`, `OnVanillaRollMessage` y `OnChatMessage`.
- **Visual:** Los textos del RollTracker usan capas `OVERLAY` (parche necesario para Forever).

### 2.4. Animación del Panel de Dados
- **Problema:** El `ModelScene` 3D de Retail mostraba una textura verde rota en Forever.
- **Solución:** En el XML (`Ui.xml`), se comentó la línea `actor:SetModelByFileID(1828709);` dentro del `<ModelScene>`. **NO se borró el bloque entero**, para mantener el polvo brillante y el sonido.
- **`DiceMaster.lua`:** Las funciones `Me.RollButtonClicked()` y `Me.RollMenu_OnClick()` mantienen la llamada a `ModelScene:Show()`, pero sin el modelo 3D.

### 2.5. Traducciones (`Locale/`)
- Se han añadido las claves para los Rasgos por defecto (`L["Trait "]`, `L["One"]`, etc.).
- Se ha corregido el uso de comas en las tablas de `Config.lua` (los `;` de Retail daban error).

### 2.6. Errores de API de Forever
- **`SetPortraitToTexture`:** Eliminada. Se sustituyó por `objeto:SetTexture(ruta)` en `TraitEditor.lua`.
- **`UnitIsPlayer`:** Se evita su uso directo con nombres con apellido. Se usan comprobaciones seguras.

## 3. Andamios de Pruebas (Pendientes de limpiar antes de Release)
En `Dice.lua` hay código de debug que **debe eliminarse** antes de una versión final:
- Función `Me.__TestSystemMessage`.
- Variables `Me.__playerServerRolls` y `Me.__playerRollInfo` en `Dice_Init`.
- Cualquier `print("...DEBUG...")` olvidado.

## 4. Proyecto a Medio Plazo: Libro de Conjuros (Spellbook)
**Idea:** Reutilizar la infraestructura de DiceMaster (Rasgos, Efectos, Tiradas) para crear un sistema de **Libro de Conjuros** para rol. Los objetos de "Tienda" e "Inventario" son redundantes en el servidor (se usa Total RP3), por lo que sus pestañas laterales pueden reconvertirse.

### 4.1. Fases del proyecto
1. **Estudio:** Analizar la pestaña "Tienda" (`DiceMasterTraitEditorShopFrame`) en `TraitEditor.xml`.
2. **Clonación:** Crear una nueva pestaña "Conjuros" (`DiceMasterTraitEditorSpellbookTab`) y su marco (`DiceMasterSpellbookFrame`), sin tocar el editor de Rasgos.
3. **Datos:** Usar los Rasgos existentes (`Profile.traits`) con un campo nuevo `isSpell = true` (o una tabla nueva `Profile.spells`).
4. **Lanzamiento:** Al hacer clic en un conjuro, hacer una tirada (`Me.Roll`), ejecutar efectos (`ExecuteEffects`) y consumir cargas/maná.
5. **Plantillas:** Añadir conjuros de ejemplo (Bola de Fuego, Curar Heridas, etc.).

### 4.2. Próximo paso inmediato
- Localizar el bloque `<Frame name="DiceMasterTraitEditorShopFrame">` en `TraitEditor.xml`.
- Clonarlo y renombrarlo para la nueva pestaña de Conjuros.

## 5. Cómo probar en local (sin segunda cuenta)
- **Simular tirada ajena con addon:** `/run DiceMaster4.Dice_OnRollMessage({c=1, a=1, b=20, m=5}, 100, "JugadorFalso-Apodo"); DiceMaster4.__TestSystemMessage("JugadorFalso-Apodo", 15, 1, 20)`
- **Simular tirada ajena sin addon:** `/run DiceMaster4.__TestSystemMessage("JugadorFalso-Apodo", 42, 1, 100)`
- **Simular icono de raid:** `/run DiceMaster4.OnChatMessage("{rt1}", "JugadorFalso-Apodo")`
- **Simular mensaje de addon:** `/run local msg = DiceMaster4:Serialize("TARGET", {ta = 8}); DiceMaster4:OnCommMessage("DCM4", msg, "PARTY", "JugadorFalso-Apodo")`

## 6. Notas finales
- El contexto de esta conversación está llegando a su límite. Si se necesita asistencia adicional, usar este documento como "traspaso de contexto" para un nuevo chat.
- Prioridad actual: Terminar de pulir el addon base y luego empezar con el Libro de Conjuros.

# Proyecto: Porteo y Expansión de DiceMaster para WoW: Forever

## 1. Contexto General

Estamos porteando y ampliando el addon **DiceMaster**, originalmente desarrollado para Retail, para adaptarlo a **WoW: Forever**.

- **Repositorio:** [https://github.com/Bohwuen/DicemasterForever](https://github.com/Bohwuen/DicemasterForever)
- **Rama:** `main`
- **Cliente de referencia:** WoW: Forever 1.60.1 (71309), interfaz 16001.
- **Estado actual:** El addon carga, la interfaz principal está adaptada, las tiradas funcionan, el RollTracker es visible y se ha centralizado el manejo de nombres.
- **Desarrollo actual:** Libro de Conjuros, Editor de Hechizos y Hoja de Personaje.

Los cambios y adaptaciones descritos como implementados no deben revertirse sin consultarlo previamente.

---

## 2. Problemas Resueltos y Adaptaciones Aplicadas

### 2.1. Centralización de Nombres (Sanitizador)

**Problema:**

En Forever, los personajes tienen nombre y apellido. Las APIs de chat y comunicación pueden devolver formatos variables:

- `"Nombre Apellido"`
- `"Nombre-Apellido"`
- `"Nombre-Reino"`
- Nombres con colores u otros formatos.

**Solución:**

Se crearon tres funciones centrales en `Dice.lua`:

- `Me.GetCleanPlayerName(name)`: limpia y unifica cualquier formato a `"Nombre Apellido"`.
- `Me.GetPlayerFullName()`: devuelve el nombre completo del jugador local, limpio.
- `Me.IsSamePlayer(a, b)`: compara dos nombres de forma segura.

**Uso:**

Cualquier nombre que entre por Chat, Comm o ServerRoll debe pasar por `Me.GetCleanPlayerName` antes de utilizarse como clave o identificador en una tabla.

### 2.2. Sistema de Tiradas (`Dice.lua`)

- **Patrón universal:** Se sustituyó `RANDOM_ROLL_RESULT` por:

  `SYSTEM_ROLL_PATTERN = "^(.-)%s*(%d+)%s*%((%d+)%-(%d+)%)"`

  Permite capturar tiradas en cualquier idioma y con nombres que contienen espacios.

- **Emparejamiento:** Se fuerza el uso de `tonumber` en `CheckRolls` para evitar fallos por cadenas de texto.

- **Modificadores:** Se conserva correctamente el modificador de las tiradas (`+3`, `+5`, etc.).

- **Filtro:** `RollFilter` intercepta y oculta los mensajes nativos del sistema. El addon los reimprime con su propio formato mediante `PrintRoll` o `PrintDiceMasterRoll`.

### 2.3. RollTracker y Comm

- **`Comm.lua`:** Se eliminaron los parches manuales de guiones. Ahora utiliza `Me.GetCleanPlayerName(sender)` en `OnCommMessage`.
- **`RollTracker.lua`:** Se eliminaron las comprobaciones `UnitIsPlayer` y los parches de `UnitFullName`. Ahora utiliza `Me.IsSamePlayer` y `Me.GetCleanPlayerName` en `OnRollMessage`, `OnVanillaRollMessage` y `OnChatMessage`.
- **Visual:** Los textos del RollTracker utilizan capas `OVERLAY`, adaptación necesaria para Forever.

### 2.4. Animación del Panel de Dados

**Problema:**

El `ModelScene` 3D de Retail mostraba una textura verde rota en Forever.

**Solución:**

En el XML (`Ui.xml`) se comentó la línea:

`actor:SetModelByFileID(1828709);`

dentro del bloque `ModelScene`.

No se eliminó el bloque completo, para conservar el polvo brillante y el sonido.

En `DiceMaster.lua`, las funciones `Me.RollButtonClicked()` y `Me.RollMenu_OnClick()` mantienen la llamada a `ModelScene:Show()`, pero sin cargar el modelo 3D problemático.

### 2.5. Traducciones (`Locale/`)

- Se añadieron las claves necesarias para los Rasgos por defecto (`L["Trait "]`, `L["One"]`, etc.).
- Se corrigió el uso de comas en las tablas de `Config.lua`, ya que los puntos y comas de Retail provocaban errores.

### 2.6. Errores de API de Forever

- **`SetPortraitToTexture`:** Eliminada y sustituida por `objeto:SetTexture(ruta)` en `TraitEditor.lua`.
- **`UnitIsPlayer`:** Se evita su uso directo en comprobaciones relacionadas con nombres con apellido.
- **`PlayerModel`:** Sustituido por `Model` en las partes adaptadas.
- **Sonidos:** Se están utilizando las APIs de sonido compatibles con el cliente de Forever. Hay que evitar asumir que todos los identificadores de `SOUNDKIT` de Retail están disponibles.

---

## 3. Andamios de Pruebas y Debug

En `Dice.lua` existe código de depuración que debe revisarse antes de una versión final:

- Función `Me.__TestSystemMessage`.
- Variables `Me.__playerServerRolls` y `Me.__playerRollInfo` en `Dice_Init`.
- Cualquier `print("...DEBUG...")` que haya quedado olvidado.

Estas herramientas se mantienen mientras sean necesarias para las pruebas locales. No eliminarlas durante el desarrollo sin comprobar antes sus dependencias.

---

## 4. Libro de Conjuros (Spellbook)

### 4.1. Objetivo

Crear un sistema de Libro de Conjuros para rol, reutilizando la infraestructura de DiceMaster y adaptándola a las necesidades de los personajes.

Los objetos de Tienda e Inventario resultan redundantes en este servidor, ya que se utiliza Total RP3. Por ello, sus espacios de interfaz se pueden reconvertir.

El sistema debe permitir:

- Crear y editar hechizos.
- Guardar una biblioteca de hechizos.
- Organizar los hechizos en páginas.
- Lanzar pruebas y realizar tiradas de daño o sanación.
- Gestionar maná y cargas.
- Consultar y modificar los hechizos sin depender de una pantalla independiente del narrador.

### 4.2. Almacenamiento y estructura de datos

Se ha implementado el almacenamiento del Libro de Conjuros en:

- `Me.Profile.spellbook`: biblioteca de hechizos.
- `Me.Profile.spellbook.pages`: organización de los identificadores de hechizos por páginas.
- `Me.Spellbook_CurrentPage`: página actualmente seleccionada.

El sistema utiliza identificadores de hechizo y no duplica los datos completos de cada conjuro en cada casilla.

La cuadrícula activa utiliza **42 casillas por página (6 columnas × 7 filas)**.

Se dispone también de funciones para gestionar las páginas y los espacios de la cuadrícula.

### 4.3. Funcionalidades implementadas

El archivo principal es `SpellBook.lua`.

Se han desarrollado:

- Crear, consultar y eliminar hechizos.
- Añadir hechizos a la biblioteca.
- Organizar hechizos en páginas.
- Cambiar de página.
- Exportar e importar bibliotecas mediante Base64.
- Gestión de identificadores.
- Comandos de administración y pruebas.

Comandos `/dmspell` disponibles:

| Comando    | Función                       |
| ---------- | ----------------------------- |
| `create`   | Crear hechizo                 |
| `list`     | Listar hechizos               |
| `delete`   | Eliminar hechizo              |
| `setslot`  | Asignar hechizo a una casilla |
| `add`      | Añadir hechizo                |
| `export`   | Exportar biblioteca           |
| `import`   | Importar biblioteca           |
| `wipe`     | Vaciar biblioteca             |
| `resetids` | Reiniciar identificadores     |

### 4.4. Interfaz del Libro de Conjuros

El Libro está integrado como una pestaña lateral del `TraitEditor`.

Archivos relacionados:

- `SpellBook.lua`
- `Ui/Editors/TraitEditor.xml`
- `Ui/Pickers/SpellbookPicker.xml`
- `Ui/Ui.xml`

Características implementadas:

- Cuadrícula de 42 casillas.
- Distribución de 6 × 7.
- Paginación.
- Fondo y elementos visuales propios.
- Botón «Crear Hechizo» en la parte superior izquierda.
- Botón compacto en la parte superior derecha para abrir el selector de hechizos.
- Cuadrícula separada del resto de elementos de la interfaz.

**Gestión de casillas:**

- Los 42 botones se mantienen creados y se reutilizan al actualizar la cuadrícula.
- Las casillas vacías conservan el mismo tamaño que las ocupadas.
- Los iconos no deben tapar los bordes de las casillas.
- Se ha ajustado la textura normal de los botones para mejorar su visibilidad.
- Se utiliza `UI-Quickslot` como textura normal, manteniendo el aspecto de las casillas.

### 4.5. Selector de Hechizos (`SpellbookPicker`)

Se ha implementado un selector múltiple para incorporar hechizos guardados a una página.

Características:

- Muestra los hechizos disponibles en la biblioteca.
- Permite seleccionar varios hechizos.
- Resalta las selecciones con un borde dorado.
- Diferencia los hechizos que ya están incluidos en la página.
- Impide volver a seleccionar hechizos ya incorporados.
- Añade los hechizos seleccionados a las casillas libres.
- Informa si no quedan suficientes casillas.
- Cancelar no modifica el contenido del libro.

Se han probado los casos de biblioteca vacía y página llena.

**Decisión de diseño:**

El selector es el único mecanismo de interfaz para incorporar hechizos guardados al Libro. Se eliminó el antiguo botón de añadir desde el Editor de Hechizos y también la función obsoleta `Me.SpellEditor_AddToSpellbook()`.

### 4.6. Arrastrar y soltar hechizos

Se ha implementado la reorganización de hechizos mediante arrastrar y soltar.

Comportamiento:

- Arrastrar un hechizo a una casilla vacía mueve el hechizo.
- Arrastrarlo a una casilla ocupada intercambia las posiciones.
- La operación modifica los identificadores de la página actual.
- Al terminar, se actualiza la cuadrícula.

Se corrigió la detección de la casilla de destino durante `OnDragStop`, utilizando `GetMouseFoci()` y `GetMouseFocus()`.

**Importante:**

No utilizar `SetAlpha(0.5)` durante el arrastre, ya que provoca que el hechizo se vea apagado. Los botones deben conservar su opacidad normal.

Los sonidos de recogida y colocación se están adaptando a los identificadores disponibles en Forever. Se debe comprobar su funcionamiento antes de considerar esta parte terminada.

### 4.7. Editor de Hechizos

Archivos:

- `Editors/SpellEditor.lua`
- `Ui/Editors/SpellEditor.xml`

El Editor permite crear y modificar hechizos.

Campos y configuraciones:

- Nombre.
- Escuela de magia.
- Descripción.
- Icono.
- Tiempo de lanzamiento.
- Rango.
- Tiempo de reutilización (cooldown).
- Coste de maná.
- Tipo de tirada.
- Habilidad asociada a la prueba de lanzamiento.
- Configuración de cargas.

**Sistema de cargas:**

- Ganar una carga.
- Ganar dos cargas.
- Consumir cargas para añadir un modificador.
- Consumir cargas para modificar los dados de la tirada.

**Tipos de tirada:**

- Daño de hechizo.
- Sanación de hechizo.
- Daño con arma equipada.

El sistema de daño de armas consulta las armas configuradas en la Hoja de Personaje.

El icono del hechizo se actualiza correctamente en el Editor y los hechizos se guardan en `Me.Profile.spellbook`.

El Editor se utiliza exclusivamente para crear y editar hechizos. La incorporación al Libro se realiza mediante `SpellbookPicker`.

### 4.8. Sistema de lanzamiento: clic simple y doble clic

**Objetivo de diseño:**

Centralizar el lanzamiento de hechizos en el propio Libro de Conjuros. Se pretende evitar la necesidad de desarrollar un sistema de gestión de hechizos independiente en la pantalla del narrador.

El sistema propuesto utiliza los siguientes controles:

| Acción               | Resultado                                                                     |
| -------------------- | ----------------------------------------------------------------------------- |
| Clic izquierdo       | Prueba de lanzamiento: 1d20 + habilidad asociada.                             |
| Doble clic izquierdo | Tirada de daño o sanación, sin ejecutar previamente la prueba de lanzamiento. |
| Clic derecho         | Abrir el menú contextual del hechizo.                                         |
| Arrastrar y soltar   | Reorganizar hechizos en la cuadrícula.                                        |

**Gestión de recursos:**

- El maná se comprueba y consume al iniciar la acción.
- El coste se aplica una sola vez, incluso cuando se realiza un doble clic.
- El doble clic cancela la prueba de lanzamiento pendiente y ejecuta directamente el efecto.
- Las cargas se gestionan según la configuración del hechizo.
- Las tiradas utilizan el sistema habitual de DiceMaster.

**Comunicación:**

No se enviarán mensajes automáticos al chat mediante `SendChatMessage()`. Los jugadores podrán acompañar sus tiradas con emotes y acciones de rol.

**Funciones previstas en `SpellBook.lua`:**

- `Me.Spellbook_CheckMana(spellID)`: comprueba y consume el maná.
- `Me.Spellbook_CastSpell(spellID)`: realiza la prueba de lanzamiento.
- `Me.Spellbook_RollEffect(spellID)`: ejecuta la tirada de daño, sanación o arma y gestiona las cargas.

La detección de doble clic se plantea mediante un temporizador corto (`C_Timer.NewTimer`), que debe probarse en Forever.

**Estado:** Diseño acordado y código propuesto. Pendiente de integración y pruebas en el cliente.

### 4.9. Decisión sobre la pantalla del narrador

Se ha decidido que el Libro de Conjuros sea la interfaz principal para utilizar los hechizos.

La mecánica de clic simple y doble clic permite evitar duplicar funciones en la pantalla del narrador.

Por tanto, no se desarrollará de entrada un sistema independiente de gestión de hechizos para el narrador. Si más adelante se necesita consultar o administrar hechizos de otros jugadores, se valorará como una funcionalidad complementaria, no como un sistema paralelo de lanzamiento.

---

## 5. Hoja de Personaje (StatsFrame)

### 5.1. Objetivo

Desarrollar una hoja de personaje integrada con DiceMaster que permita consultar y modificar las estadísticas utilizadas por los hechizos, las tiradas y el sistema de rol.

Archivos:

- `Editors/StatsFrame.lua`
- `Ui/Editors/StatsFrame.xml`

### 5.2. Estadísticas generales

Se han implementado:

- Salud.
- Maná o recurso.
- Velocidad.

Las estadísticas utilizan valores base y modificadores.

**Salud y maná:**

Al modificar el máximo mediante el modificador, se recalcula el máximo y el valor actual se ajusta al nuevo máximo.

**Velocidad:**

- La base 100 es editable.
- Se guarda en `Me.db.profile.speed`.
- El modificador se gestiona independientemente mediante `speedMod`.

### 5.3. Habilidades

El sistema lee las habilidades de `Profile.skills`.

- Muestra cabeceras y habilidades.
- Los valores base son de solo lectura.
- Los modificadores son editables.
- Las habilidades se utilizan para calcular las pruebas de lanzamiento de los hechizos.

### 5.4. Armas

Se ha desarrollado una sección dinámica de armas.

Cada arma dispone de tres líneas:

1. Nombre personalizado y selección de mano izquierda, mano derecha o dos manos.
2. Tipo de arma y habilidad asociada a la tirada de acierto.
3. Dado de daño, modificador y tipo de daño.

Las armas configuradas se utilizan también en el Editor de Hechizos para realizar tiradas de daño con arma equipada.

Se han corregido errores relacionados con `weaponsFrame` y problemas de distribución que provocaban solapamientos.

### 5.5. Tiradas desde la Hoja de Personaje

Se han conectado las tiradas directas de:

- Acierto.
- Daño.

Estas utilizan los datos de las habilidades y armas configuradas.

### 5.6. Diseño visual

Se ha establecido un fondo de mármol para el StatsFrame:

`Interface\FrameGeneral\UI-Background-Marble`

Se han adaptado los paneles para conservar los bordes dorados y eliminar los fondos opacos de los marcos principales.

Los paneles principales son:

- `generalFrame`
- `weaponsFrame`
- `modifiersFrame`
- `resistancesFrame`
- `skillsFrame`

Los elementos de entrada y desplegables utilizan plantillas nativas de Blizzard, como `InputBoxTemplate`, `UIDropDownMenuTemplate` y `UICheckButtonTemplate`. Sus bordes y fondos requieren un tratamiento independiente del de los paneles principales.

**Pendiente:** terminar de armonizar visualmente los marcos pequeños y comprobar que el resultado es consistente en todas las secciones.

---

## 6. Archivos Principales del Proyecto

| Archivo                          | Responsabilidad                               |
| -------------------------------- | --------------------------------------------- |
| `Dice.lua`                       | Tiradas, nombres y funciones centrales        |
| `DiceMaster.lua`                 | Funciones principales del addon               |
| `Comm.lua`                       | Comunicación entre jugadores                  |
| `Inspect.lua`                    | Inspección de personajes                      |
| `RollTracker.lua`                | Seguimiento de tiradas                        |
| `Events.lua`                     | Eventos del addon                             |
| `SpellBook.lua`                  | Biblioteca, páginas y lanzamiento de hechizos |
| `Editors/SpellEditor.lua`        | Creación y edición de hechizos                |
| `Ui/Editors/SpellEditor.xml`     | Interfaz del Editor de Hechizos               |
| `Editors/StatsFrame.lua`         | Hoja de Personaje                             |
| `Ui/Editors/StatsFrame.xml`      | Interfaz de la Hoja de Personaje              |
| `Ui/Pickers/SpellbookPicker.xml` | Selector de hechizos                          |
| `Ui/Editors/TraitEditor.xml`     | Pestañas y contenedor del Libro               |
| `Ui/Ui.xml`                      | Elementos generales de interfaz               |
| `DiceMaster.toc`                 | Registro de archivos del addon                |

---

## 7. Cómo probar en local (sin segunda cuenta)

### Simular tirada ajena con addon

`/run DiceMaster4.Dice_OnRollMessage({c=1, a=1, b=20, m=5}, 100, "JugadorFalso-Apodo"); DiceMaster4.__TestSystemMessage("JugadorFalso-Apodo", 15, 1, 20)`

### Simular tirada ajena sin addon

`/run DiceMaster4.__TestSystemMessage("JugadorFalso-Apodo", 42, 1, 100)`

### Simular icono de raid

`/run DiceMaster4.OnChatMessage("{rt1}", "JugadorFalso-Apodo")`

### Simular mensaje de addon

`/run local msg = DiceMaster4:Serialize("TARGET", {ta = 8}); DiceMaster4:OnCommMessage("DCM4", msg, "PARTY", "JugadorFalso-Apodo")`

Estas pruebas dependen de las funciones de debug indicadas anteriormente.

---

## 8. Hoja de Ruta

### Prioridad 1: Terminar de pulir la Hoja de Personaje

- [x] Estadísticas generales.
- [x] Salud y maná con modificadores.
- [x] Velocidad base editable.
- [x] Habilidades y modificadores.
- [x] Sección dinámica de armas.
- [x] Tiradas de acierto y daño.
- [x] Terminar de armonizar los marcos y elementos visuales.
- [x] Revisar el botón de añadir armas y la gestión de las filas.

### Prioridad 2: Consolidar el Libro de Conjuros

- [x] Biblioteca de hechizos.
- [x] Páginas de 42 casillas.
- [x] Selector múltiple.
- [x] Bloqueo de hechizos ya incluidos.
- [x] Reorganización mediante arrastrar y soltar.
- [x] Editor de Hechizos.
- [x] Configuración de daño, sanación y armas.
- [x] Configuración de cargas.
- [x] Eliminación del antiguo botón de añadir desde el Editor.
- [x] Integrar el sistema de clic simple y doble clic.
- [x] Comprobar el consumo de maná en clic simple y doble clic.
- [ ] Comprobar la gestión de cargas.
- [x] Verificar sonidos de arrastrar y soltar.
- [x] Comprobar que el menú contextual y el arrastre siguen funcionando con el nuevo sistema de clics.

### Prioridad 3: Integración del sistema

- [ ] Comprobar la comunicación entre StatsFrame, SpellEditor y SpellBook.
- [ ] Verificar todos los tipos de tirada.
- [ ] Comprobar la persistencia de los datos al recargar la interfaz.
- [ ] Revisar las importaciones y exportaciones de bibliotecas.
- [ ] Evaluar si el narrador necesita herramientas complementarias de consulta, sin duplicar el sistema de lanzamiento.

### Prioridad 4: Limpieza y preparación para Release

- [ ] Eliminar los andamios de debug que ya no sean necesarios.
- [ ] Revisar errores de Lua y XML.
- [ ] Comprobar traducciones pendientes.
- [ ] Verificar compatibilidad con el cliente actual de Forever.
- [ ] Preparar una versión estable.

---

## 9. Notas Técnicas y Criterios de Desarrollo

- No asumir que las APIs de Retail funcionan igual en Forever.
- Comprobar la disponibilidad de funciones, texturas, sonidos y plantillas antes de utilizarlos.
- No modificar bloques funcionales completos cuando el cambio requerido afecta únicamente a una parte.
- Evitar duplicar funciones y mecanismos de gestión.
- Mantener la compatibilidad con los nombres completos de los personajes.
- Realizar cambios pequeños y probarlos antes de continuar con el siguiente.
- No eliminar código de depuración mientras siga siendo necesario para las pruebas.
- Mantener las funcionalidades ya corregidas salvo que exista una razón técnica para modificarlas.

---

## 10. Traspaso de Contexto

Este documento recoge el estado del proyecto para continuar el desarrollo en futuras conversaciones.

**Prioridad actual:** terminar de pulir la Hoja de Personaje y consolidar el Libro de Conjuros. El siguiente paso funcional es integrar y probar el sistema de clic simple y doble clic para el lanzamiento de hechizos, manteniendo el menú contextual y el arrastre de casillas.

El objetivo arquitectónico es que el Libro de Conjuros centralice la creación, organización y utilización de hechizos, sin necesidad de desarrollar un sistema paralelo de lanzamiento en la pantalla del narrador.



