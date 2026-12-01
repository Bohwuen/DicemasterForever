-------------------------------------------------------------------------------
-- Dice Master: Libro de Conjuros - Fase 1 (Motor de Datos)
-------------------------------------------------------------------------------

local Me = DiceMaster4
local L = LibStub("AceLocale-3.0"):GetLocale("DiceMaster")

-- Inicializar la tabla de hechizos si no existe
if not Me.Profile.spellbook then
    Me.Profile.spellbook = {}
end
if not Me.Profile.spellbook.pages then
    Me.Profile.spellbook.pages = { {} } -- Una página inicial vacía
end
if not Me.Profile.spellbook.nextId then
    Me.Profile.spellbook.nextId = 1
end

-- =========================================================================
-- 1. FUNCIONES CRUD (Crear, Leer, Actualizar, Borrar)
-- =========================================================================

-- Crea un hechizo nuevo y lo guarda en la base de datos (sin ponerlo en la grid aún)
function Me.Spellbook_CreateSpell(name, icon, desc)
    local id = Me.Profile.spellbook.nextId
    Me.Profile.spellbook.nextId = id + 1

    local spell = {
        id = id,
        name = name or "Nuevo Hechizo",
        icon = icon or "Interface/Icons/inv_misc_questionmark",
        school = "Fuego",
        desc = desc or "",
        castTime = "INSTANT",
        range = "30YD",
        cooldown = "NONE",
        resourceType = "Ninguno",
        resourceCost = 0,
        requiresRoll = true,
        rollFormula = "1d20",
        statRequired = "Ninguno",
        requiresDamage = false,
        damageFormula = "1d6",
        damageModSource = "Ninguno",
        damageType = "Daño",
        appliesState = "Ninguno",
        stateTarget = "TARGET",
        effects = {}
    }

    Me.Profile.spellbook[id] = spell
    print("|cff00ff00[DiceMaster]|r Hechizo creado con ID:", id, "-", spell.name)
    return spell
end

-- Obtiene un hechizo por su ID
function Me.Spellbook_GetSpell(id)
    return Me.Profile.spellbook[id]
end

-- Actualiza un hechizo existente
function Me.Spellbook_UpdateSpell(id, data)
    if not Me.Profile.spellbook[id] then return false end
    for k, v in pairs(data) do
        Me.Profile.spellbook[id][k] = v
    end
    print("|cff00ff00[DiceMaster]|r Hechizo actualizado:", Me.Profile.spellbook[id].name)
    return true
end

-- Borra un hechizo de la base de datos y de cualquier página
function Me.Spellbook_DeleteSpell(id)
    if not Me.Profile.spellbook[id] then return false end
    
    -- Eliminar de la base de datos
    local name = Me.Profile.spellbook[id].name
    Me.Profile.spellbook[id] = nil

    -- Eliminar de todas las páginas de la grid
    for pageIndex, page in ipairs(Me.Profile.spellbook.pages) do
        for slotIndex, slotId in ipairs(page) do
            if slotId == id then
                page[slotIndex] = nil
            end
        end
    end
    
    print("|cff00ff00[DiceMaster]|r Hechizo eliminado:", name)
    return true
end

-- Lista todos los hechizos en el chat
function Me.Spellbook_ListSpells()
    print("|cff00ff00[DiceMaster]|r --- LISTA DE HECHIZOS ---")
    for id, spell in pairs(Me.Profile.spellbook) do
        if type(spell) == "table" and spell.name then
            print("ID:", id, "| Nombre:", spell.name, "| Icono:", spell.icon)
        end
    end
    print("|cff00ff00[DiceMaster]|r -------------------------")
end

-- =========================================================================
-- 2. SISTEMA DE PÁGINAS Y SLOTS
-- =========================================================================

-- Añade una nueva página vacía
function Me.Spellbook_AddPage()
    table.insert(Me.Profile.spellbook.pages, {})
    print("|cff00ff00[DiceMaster]|r Página añadida. Total:", #Me.Profile.spellbook.pages)
end

-- Coloca un hechizo en un slot específico de una página
function Me.Spellbook_SetSlot(pageIndex, slotIndex, spellId)
    if not Me.Profile.spellbook.pages[pageIndex] then return end
    Me.Profile.spellbook.pages[pageIndex][slotIndex] = spellId
end

-- Obtiene el hechizo de un slot específico
function Me.Spellbook_GetSlot(pageIndex, slotIndex)
    if not Me.Profile.spellbook.pages[pageIndex] then return nil end
    local id = Me.Profile.spellbook.pages[pageIndex][slotIndex]
    if id then return Me.Spellbook_GetSpell(id) end
    return nil
end

-- =========================================================================
-- 3. COMANDOS DE CHAT PARA PRUEBAS
-- =========================================================================

SLASH_DMSPELL1 = "/dmspell"
SlashCmdList["DMSPELL"] = function(msg)
    local cmd, arg1, arg2 = msg:match("^(%S*)%s*(.-)%s*(.-)$")
    
    if cmd == "create" then
        Me.Spellbook_CreateSpell(arg1, nil, "Hechizo de prueba")
    elseif cmd == "list" then
        Me.Spellbook_ListSpells()
    elseif cmd == "delete" then
        local id = tonumber(arg1)
        if id then Me.Spellbook_DeleteSpell(id) end
    elseif cmd == "addpage" then
        Me.Spellbook_AddPage()
    elseif cmd == "setslot" then
        local page = tonumber(arg1)
        local slot = tonumber(arg2)
        print("Uso: /dmspell setslot <pagina> <slot> <id>")
    else
        print("|cff00ff00[DiceMaster]|r Comandos disponibles:")
        print("  /dmspell create <nombre>")
        print("  /dmspell list")
        print("  /dmspell delete <id>")
        print("  /dmspell addpage")
    end
end