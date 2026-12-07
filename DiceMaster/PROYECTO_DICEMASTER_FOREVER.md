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

