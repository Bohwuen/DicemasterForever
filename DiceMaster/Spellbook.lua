-------------------------------------------------------------------------------
-- Dice Master: Libro de Conjuros - Fase 1 (Motor de Datos)
-------------------------------------------------------------------------------

local Me = DiceMaster4
local L = LibStub("AceLocale-3.0"):GetLocale("DiceMaster")

-- Función de encriptación local (copia exacta de Me.Encrypt)
local function EncryptData(data)
    local b = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
    return ((data:gsub('.', function(x) 
        local r, b = '', x:byte()
        for i = 8, 1, -1 do r = r .. (b % 2^i - b % 2^(i-1) > 0 and '1' or '0') end
        return r;
    end) .. '0000'):gsub('%d%d%d?%d?%d?%d?', function(x)
        if (#x < 6) then return '' end
        local c = 0
        for i = 1, 6 do c = c + (x:sub(i, i) == '1' and 2^(6-i) or 0) end
        return b:sub(c+1, c+1)
    end) .. ({ '', '==', '=' })[#data % 3 + 1])
end

-- Estado del selector múltiple de hechizos
local pickerOffset = 0
local pickerSpells = {}
local pickerSelected = {}
local pickerLocked = {}

local PICKER_SPELLS_PER_PAGE = 42

-- =========================================================================
-- 0. INICIALIZACIÓN
-- =========================================================================

function Me.Spellbook_Init()
    -- Aseguramos que existe el libro del perfil.
    if not Me.Profile.spellbook then
        Me.Profile.spellbook = {}
    end

    -- Las páginas siguen siendo independientes por perfil.
    if not Me.Profile.spellbook.pages then
        Me.Profile.spellbook.pages = { {} }
    end
end


-- Llamamos a la inicialización al cargar el archivo
-- Me.Spellbook_Init()

-- =========================================================================
-- 1. FUNCIONES CRUD (Crear, Leer, Actualizar, Borrar)
-- =========================================================================

-- Crea un hechizo nuevo y lo guarda en la base de datos (sin ponerlo en la grid aún)

function Me.Spellbook_CreateSpell(name, icon, desc)
    local id = Me.SpellDB_GetNextId()
    DiceMasterSpellDB.nextId = id + 1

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

    DiceMasterSpellDB.spells[id] = spell

    print("|cff00ff00[DiceMaster]|r Hechizo creado en la biblioteca compartida:", id, "-", spell.name)

    return spell
end


-- Obtiene un hechizo por su ID desde la biblioteca compartida.
function Me.Spellbook_GetSpell(id)
    return DiceMasterSpellDB.spells[id]
end

-- Actualiza un hechizo existente en la biblioteca compartida.
function Me.Spellbook_UpdateSpell(id, data)
    local spell = DiceMasterSpellDB.spells[id]
    if not spell then return false end

    for k, v in pairs(data) do
        spell[k] = v
    end

    print("|cff00ff00[DiceMaster]|r Hechizo actualizado:", spell.name)
    return true
end

-- Lista todos los hechizos de la biblioteca compartida.
function Me.Spellbook_ListSpells()
    print("|cff00ff00[DiceMaster]|r --- BIBLIOTECA DE HECHIZOS ---")

    for id, spell in pairs(DiceMasterSpellDB.spells) do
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
-- 3. SERIALIZACIÓN (Base64)
-- =========================================================================

-- Exporta un hechizo a Base64
function Me.Spellbook_ExportSpell(id)
    local spell = Me.Spellbook_GetSpell(id)
    if not spell then
        print("|cffff0000[DiceMaster]|r " .. L["Spell not found."])
        return
    end

    -- Construir la tabla de exportación
    local exportTable = {
        name = spell.name,
        school = spell.school,
        desc = spell.desc,
        icon = spell.icon,
        castTime = spell.castTime,
        range = spell.range,
        cooldown = spell.cooldown,
        manaCost = spell.manaCost,
        chargeType = spell.chargeType,
        rollType = spell.rollType,
        rollDice = spell.rollDice,
        rollMod = spell.rollMod,
        hitRollStat = spell.hitRollStat,
        damageType = spell.damageType
    }

    -- Serializar y encriptar
    local serialized = Me:Serialize(exportTable)
    local base64 = EncryptData(serialized)
    
    -- Abrir el diálogo de exportación con el código
    StaticPopup_Show("DICEMASTER4_EXPORTSPELL", spell.name, nil, base64)
    
end


-- Importa un hechizo desde Base64 a la biblioteca compartida.
function Me.Spellbook_ImportSpell(base64)
    if not base64 or base64 == "" then return false end

    -- Decodificar Base64.
    local decoded = Me:Decode(base64)
    if not decoded then
        print("|cffff0000[DiceMaster]|r Código inválido.")
        return false
    end

    -- Deserializar.
    local success, spell = Me:Deserialize(decoded)
    if not success or type(spell) ~= "table" then
        print("|cffff0000[DiceMaster]|r Código inválido o corrupto.")
        return false
    end

    -- Asegurar que la biblioteca está inicializada.
    DiceMasterSpellDB = DiceMasterSpellDB or {}
    DiceMasterSpellDB.spells = DiceMasterSpellDB.spells or {}

    -- Recuperar el siguiente ID disponible.
    local newId = Me.SpellDB_GetNextId()
    spell.id = newId

    while DiceMasterSpellDB.spells[newId] do
        newId = newId + 1
    end

    -- Asignar un ID local nuevo.
    spell.id = newId
    DiceMasterSpellDB.nextId = newId + 1

    -- Guardar en la biblioteca compartida.
    DiceMasterSpellDB.spells[newId] = spell

    print("|cff00ff00[DiceMaster]|r Hechizo importado a la biblioteca compartida: "
        .. (spell.name or "Desconocido") .. " (ID: " .. newId .. ")")

    return true
end



-- Borra un hechizo de la biblioteca compartida y de las páginas de todos los perfiles.

function Me.Spellbook_DeleteSpell(id)
    local spell = DiceMasterSpellDB.spells[id]
    if not spell then return false end

    local name = spell.name or "Desconocido"

    -- Eliminar la definición de la biblioteca compartida.
    DiceMasterSpellDB.spells[id] = nil

    -- Eliminar sus referencias de las páginas de todos los perfiles.
    if Me.db and Me.db.profiles then
        for profileName, profileData in pairs(Me.db.profiles) do
            local spellbook = profileData.spellbook

            if spellbook and spellbook.pages then
                for _, page in ipairs(spellbook.pages) do
                    for slotIndex, slotId in pairs(page) do
                        if slotId == id then
                            page[slotIndex] = nil
                        end
                    end
                end
            end
        end
    end

    -- Actualizar el siguiente ID disponible.
    Me.SpellDB_GetNextId()

    print("|cff00ff00[DiceMaster]|r Hechizo eliminado de la biblioteca compartida:", name)

    return true
end


-- =========================================================================
-- MENÚ CONTEXTUAL DEL SELECTOR DE HECHIZOS
-- =========================================================================

StaticPopupDialogs["DICEMASTER4_DELETESPELL"] = {
    text = "¿Seguro que quieres eliminar el hechizo \"%s\" de la biblioteca compartida?\n\nEsta acción también lo quitará de todos los libros de hechizos.",
    button1 = YES,
    button2 = NO,
    OnAccept = function(self, data)
        if Me.Spellbook_DeleteSpell(data) then
            Me.SpellbookPicker_BuildList()
            Me.SpellbookPicker_RefreshScroll(true)
            Me.SpellbookPicker_RefreshGrid()
            Me.Spellbook_UpdateGrid()
        end
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

function Me.SpellbookPicker_ShowContextMenu(button)
    if not button or not button.spellID then return end

    local spellID = button.spellID
    local spell = Me.Spellbook_GetSpell(spellID)

    if not spell then return end

    local menu = {
        {
            text = spell.name or "Hechizo sin nombre",
            isTitle = true,
            notCheckable = true,
        },
        {
            text = "Editar hechizo",
            notCheckable = true,
            func = function()
                Me.SpellEditor_Open(spellID)
            end,
        },
        {
            text = "Eliminar de la biblioteca",
            notCheckable = true,
            func = function()
                StaticPopup_Show(
                    "DICEMASTER4_DELETESPELL",
                    spell.name or "Hechizo sin nombre",
                    nil,
                    spellID
                )
            end,
        },
    }

    local menuFrame = _G["DiceMasterSpellPickerMenu"]

    if not menuFrame then
        menuFrame = CreateFrame(
            "Frame",
            "DiceMasterSpellPickerMenu",
            UIParent,
            "UIDropDownMenuTemplate"
        )
    end

    UIDropDownMenu_Initialize(menuFrame, function(self, level)
        for _, item in ipairs(menu) do
            local info = UIDropDownMenu_CreateInfo()

            for key, value in pairs(item) do
                info[key] = value
            end

            UIDropDownMenu_AddButton(info, level)
        end
    end, "MENU")

    ToggleDropDownMenu(1, nil, menuFrame, "cursor", 0, 0)
end

-- =========================================================================
-- 4. COMANDOS DE CHAT PARA PRUEBAS
-- =========================================================================

SLASH_DMSPELL1 = "/dmspell"
SlashCmdList["DMSPELL"] = function(msg)
    local cmd, rest = msg:match("^(%S*)%s*(.*)$")
    rest = rest or ""

    if cmd == "create" then
        local spellName = rest ~= "" and rest or "Nuevo Hechizo"
        Me.Spellbook_CreateSpell(spellName, nil, "Hechizo de prueba")

    elseif cmd == "list" then
        print("|cffffd100--- Hechizos en la Biblioteca Compartida ---|r")

        local found = false

        for id, spell in pairs(DiceMasterSpellDB.spells) do
            if type(spell) == "table" then
                print("|cff00ff00ID " .. id .. ":|r " .. (spell.name or "Sin nombre"))
                found = true
            end
        end

        if not found then
            print("No hay hechizos en la biblioteca.")
        end

    elseif cmd == "add" then
        local spellName = rest

        if spellName == "" then
            print("|cffff0000[DiceMaster]|r Uso: /dmspell add <Nombre del Hechizo>")
            return
        end

        -- Buscar el hechizo en la biblioteca compartida.
        local foundID = nil

        for id, spell in pairs(DiceMasterSpellDB.spells) do
            if type(spell) == "table"
                and type(spell.name) == "string"
                and string.lower(spell.name) == string.lower(spellName) then
                foundID = id
                break
            end
        end

        if foundID then
            -- Obtener las páginas del perfil activo.
            Me.Profile.spellbook = Me.Profile.spellbook or {}
            Me.Profile.spellbook.pages = Me.Profile.spellbook.pages or { {} }

            local pageIndex = Me.Spellbook_CurrentPage or 1
            Me.Profile.spellbook.pages[pageIndex] = Me.Profile.spellbook.pages[pageIndex] or {}

            local page = Me.Profile.spellbook.pages[pageIndex]
            local slotFound = false

            -- Buscar el primer espacio libre.
            for i = 1, 42 do
                if not page[i] then
                    page[i] = foundID
                    slotFound = true

                    print("|cff00ff00[DiceMaster]|r Hechizo '" .. spellName
                        .. "' añadido al slot " .. i
                        .. " de la página " .. pageIndex .. ".")

                    break
                end
            end

            if not slotFound then
                print("|cffff0000[DiceMaster]|r La página " .. pageIndex .. " está llena.")
            else
                if Me.Spellbook_UpdateGrid then
                    Me.Spellbook_UpdateGrid()
                end
            end
        else
            print("|cffff0000[DiceMaster]|r No se encontró ningún hechizo con el nombre: " .. spellName)
        end

    elseif cmd == "delete" then
        local id = tonumber(rest)
        if id then
            Me.Spellbook_DeleteSpell(id)
        end

    elseif cmd == "addpage" then
        Me.Spellbook_AddPage()

    elseif cmd == "export" then
        local id = tonumber(rest)
        if id then
            Me.Spellbook_ExportSpell(id)
        end

    elseif cmd == "import" then
        if rest ~= "" then
            Me.Spellbook_ImportSpell(rest)
        end

    elseif cmd == "resetids" then
        print("|cffff0000[DiceMaster]|r Este comando está deshabilitado.")
        print("Los IDs son globales y no deben renumerarse porque las páginas de los perfiles los utilizan.")

    elseif cmd == "wipe" then
        -- Vaciar únicamente las páginas del perfil activo.
        Me.Profile.spellbook = Me.Profile.spellbook or {}
        Me.Profile.spellbook.pages = { {} }
        Me.Spellbook_CurrentPage = 1

        print("|cff00ff00[DiceMaster]|r Páginas del libro del perfil actual vaciadas. La biblioteca compartida se conserva.")

        if Me.Spellbook_UpdateGrid then
            Me.Spellbook_UpdateGrid()
        end
    
    elseif cmd == "importdialog" then
        StaticPopup_Show("DICEMASTER4_IMPORTSPELL")

    elseif cmd == "setslot" then
        local page, slot, id = rest:match("^(%d+)%s+(%d+)%s+(%d+)$")

        if page and slot and id then
            Me.Spellbook_SetSlot(tonumber(page), tonumber(slot), tonumber(id))
            print("|cff00ff00[DiceMaster]|r Hechizo " .. id .. " colocado en página " .. page .. ", slot " .. slot)
        else
            print("Uso: /dmspell setslot <pagina> <slot> <id>")
        end

    else
        print("|cff00ff00[DiceMaster]|r " .. L["Available commands:"])
        print("  /dmspell create <name> - " .. L["Creates a new spell"])
        print("  /dmspell list - " .. L["Lists all spells in the library"])
        print("  /dmspell add <name> - " .. L["Adds a spell to the current page"])
        print("  /dmspell setslot <page> <slot> <id> - " .. L["Sets a spell in a specific slot"])
        print("  /dmspell delete <id> - " .. L["Deletes a spell from the library"])
        print("  /dmspell addpage - " .. L["Adds a new page"])
        print("  /dmspell export <id> - " .. L["Exports a spell to Base64"])
        print("  /dmspell importdialog - " .. L["Opens the spell import dialog"])
        print("  /dmspell import <code> - " .. L["Imports a spell from a Base64 code"])
        print("  /dmspell wipe - " .. L["Clears the current profile's spell pages"])
    end
end

-- =========================================================================
-- 5. UI DE LA GRID (Pestaña de Conjuros)
-- =========================================================================

Me.Spellbook_CurrentPage = 1
local SPELLS_PER_PAGE = 36

local function InitializeGrid()
    local frame = DiceMasterSpellbookFrame
    if not frame or frame.slots_initialized then return end
    
    frame.slots_initialized = true
    frame.buttons = {}
    
    -- FONDO DE PERGAMINO (reemplaza al fondo negro)
    local bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetTexture("Interface/QuestFrame/UI-QuestLog-BookCover")
    bg:SetPoint("TOPLEFT", frame, "TOPLEFT", 5, -5)
    bg:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -5, 5)
    bg:SetTexCoord(0, 1, 0, 1) -- Ajusta si quieres recortar la textura
    -- Opcional: darle un tinte marrón
    bg:SetVertexColor(0.8, 0.7, 0.5)
    
    local numColumns = 6
    local numRows = 7  -- AÑADIDAS 3 FILAS (antes 4)
    local buttonSize = 37
    local spacingX = 8
    local spacingY = 8
    
    -- Calcular el ancho total de la grid para centrarla
    local totalWidth = (numColumns * buttonSize) + ((numColumns - 1) * spacingX)
    local startX = (frame:GetWidth() - totalWidth) / 2
    local startY = -20 -- Margen superior
    
    for row = 1, numRows do
        for col = 1, numColumns do
            local index = ((row - 1) * numColumns) + col
            
            local button = CreateFrame("Button", "DiceMasterSpellbookSlot"..index, frame, "DiceMasterItemButton")
            button:SetSize(buttonSize, buttonSize)
            -- Posicionar centrado horizontalmente
            button:SetPoint("TOPLEFT", frame, "TOPLEFT", startX + (col - 1) * (buttonSize + spacingX), startY - (row - 1) * (buttonSize + spacingY))
            button.slotIndex = index
            
            -- Ajustar el tamaño de la textura del icono
            button.icon:SetSize(buttonSize, buttonSize)
            button.icon:SetPoint("CENTER")
            
            -- Scripts
            button:SetScript("OnClick", function(self, mouseButton)
                local spell = DiceMaster4.Spellbook_GetSlot(DiceMaster4.Spellbook_CurrentPage, self.slotIndex)
                if spell then
                    print("|cff00ff00[DiceMaster]|r Has hecho clic en el hechizo:", spell.name, "(ID:", spell.id, ")")
                end
            end)
            
            button:SetScript("OnEnter", function(self)
                local spell = DiceMaster4.Spellbook_GetSlot(DiceMaster4.Spellbook_CurrentPage, self.slotIndex)
                if spell then
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:AddLine(spell.name, 1, 1, 1)
                    GameTooltip:AddLine("ID: " .. spell.id, 0.5, 0.5, 0.5)
                    GameTooltip:Show()
                end
            end)
            button:SetScript("OnLeave", function(self)
                GameTooltip:Hide()
            end)
            
            button:Hide()
            frame.buttons[index] = button
        end
    end
end


function Me.Spellbook_Update()
    local frame = DiceMasterSpellbookFrame
    if not frame then return end

    -- Actualizar la cuadrícula del contenedor XML
    if Me.Spellbook_UpdateGrid then
        Me.Spellbook_UpdateGrid()
    end

    -- Obtener la página actual
    local pages = Me.Profile.spellbook.pages
    local currentPage = Me.Spellbook_CurrentPage or 1
    local page = pages[currentPage] or {}

    -- Mostrar u ocultar el título
    if frame.Title then
        if #page > 0 then
            frame.Title:Hide()
        else
            frame.Title:Show()
        end
    end

    -- Actualizar paginación
    if frame.prevPage then
        if currentPage <= 1 then
            frame.prevPage:Disable()
        else
            frame.prevPage:Enable()
        end
    end

    if frame.nextPage then
        if currentPage >= #pages then
            frame.nextPage:Disable()
        else
            frame.nextPage:Enable()
        end
    end
end


-------------------------------------------------------------------------------
-- LANZAMIENTO DE HECHIZOS (Conectado a StatsFrame y Dice.lua)
-------------------------------------------------------------------------------

-- =========================================================================
-- COMPROBAR Y CONSUMIR MANÁ
-- =========================================================================

function Me.Spellbook_CheckMana(spellID)
    local spell = Me.Spellbook_GetSpell(spellID)
    if not spell then return false end

    local manaCost = tonumber(spell.manaCost) or 0
    local currentMana = Me.Profile.mana or 0

    if manaCost > 0 and currentMana < manaCost then
        UIErrorsFrame:AddMessage(
            "No tienes suficiente maná para lanzar " .. spell.name,
            1.0, 0.0, 0.0
        )
        return false
    end

    if manaCost > 0 then
        Me.ModMana(-manaCost)
    end

    return true
end


-- =========================================================================
-- PRUEBA DE LANZAMIENTO (1 CLIC)
-- =========================================================================

function Me.Spellbook_CastSpell(spellID)
    local spell = Me.Spellbook_GetSpell(spellID)
    if not spell then return end


        local hitRollString = "1d20"
        local statName = spell.hitRollStat or "none"
        local statBonus = 0

        if statName ~= "none" and Me.Profile.skills then
            for _, skill in ipairs(Me.Profile.skills) do
                if skill.name == statName and skill.type ~= "header" then
                    statBonus = Me.GetModifiersFromSkillGUID(skill.guid, true)
                    break
                end
            end
        end

        if statBonus > 0 then
            hitRollString = hitRollString .. "+" .. statBonus
        end

        Me.Roll(hitRollString, "Prueba de " .. spell.name)

end


-- =========================================================================
-- TIRADA DE DAÑO / SANACIÓN (DOBLE CLIC)
-- =========================================================================



function Me.Spellbook_RollEffect(spellID)
    local spell = Me.Spellbook_GetSpell(spellID)
    if not spell then
        print("|cffff0000[DiceMaster]|r Hechizo inexistente.")
        return
    end

    local diceToRoll = "1d6"
    local modifier = 0
    local statBonus = 0
    local rollType = spell.rollType or ""
    local dualRolls = nil

    ---------------------------------------------------------------
    -- Helper: construir tirada de daño de un arma
    ---------------------------------------------------------------
    local function BuildWeaponDamageRoll(weapon, spellMultiplier, spellMod)
        local dice = weapon.roll or "1d6"

        local weaponMultiplier = math.max(1, math.floor(tonumber(weapon.damageMultiplier) or 1))
        spellMultiplier = math.max(1, math.floor(tonumber(spellMultiplier) or 1))

        local damageMod = tonumber(weapon.damageMod) or 0
        spellMod = tonumber(spellMod) or 0

        local count, sides, sign, bonus = dice:match(
            "^%s*(%d*)[dD](%d+)%s*([+-]?)%s*(%d*)%s*$"
        )

        if not count then
            return nil
        end

        -- Combinar los multiplicadores del arma y del hechizo
        count = (tonumber(count) or 1) * weaponMultiplier * spellMultiplier

        -- Combinar los modificadores
        bonus = tonumber(bonus) or 0

        if sign == "-" then
            bonus = -bonus
        end

        bonus = bonus + damageMod + spellMod

        local result = tostring(count) .. "D" .. sides

        if bonus > 0 then
            result = result .. "+" .. bonus
        elseif bonus < 0 then
            result = result .. bonus
        end

        return result
    end

    ---------------------------------------------------------------
    -- Helper: añadir un modificador numérico a una fórmula de dados
    ---------------------------------------------------------------
    local function AddModifierToRoll(roll, amount)
        amount = tonumber(amount) or 0

        local count, sides, sign, bonus = roll:match(
            "^%s*(%d*)[dD](%d+)%s*([+-]?)%s*(%d*)%s*$"
        )

        if not sides then
            return nil
        end

        count = tonumber(count) or 1
        bonus = tonumber(bonus) or 0

        if sign == "-" then
            bonus = -bonus
        end

        local totalMod = bonus + amount
        local result = tostring(count) .. "D" .. sides

        if totalMod > 0 then
            result = result .. "+" .. totalMod
        elseif totalMod < 0 then
            result = result .. totalMod
        end

        return result
    end

    ---------------------------------------------------------------
    -- Helper: añadir cargas (dados extra) a una fórmula de dados
    ---------------------------------------------------------------
    local function AddChargesToDice(roll, charges)
        local count, sides, sign, mod = roll:match(
            "^%s*(%d*)[dD](%d+)([+-]?)(%d*)%s*$"
        )

        if not count then
            return nil
        end

        count = (count == "" and 1 or tonumber(count)) + charges
        sides = tonumber(sides)

        local originalMod = (mod == "" and 0 or tonumber(mod))

        if sign == "-" then
            originalMod = -originalMod
        end

        local result = count .. "D" .. sides

        if originalMod > 0 then
            result = result .. "+" .. originalMod
        elseif originalMod < 0 then
            result = result .. originalMod
        end

        return result
    end

    ---------------------------------------------------------------
    -- Daño o sanación de hechizo
    ---------------------------------------------------------------
    if rollType == "spell_damage" or rollType == "spell_healing" then
        diceToRoll = spell.rollDice or "1d6"
        modifier = tonumber(spell.rollMod) or 0

        local damageModifiers = Me.Profile.damageModifiers or {}

        if rollType == "spell_damage" then
            local damageType = spell.damageType or "Físico"

            local generalBonus = tonumber(damageModifiers.spellDamage)
                or tonumber(Me.Profile.spellDamage) or 0

            local typeBonus = tonumber(damageModifiers[damageType]) or 0

            statBonus = generalBonus + typeBonus
        else
            statBonus = tonumber(damageModifiers.spellHealing)
                or tonumber(Me.Profile.spellHealing) or 0
        end

    ---------------------------------------------------------------
    -- Daño de armas
    ---------------------------------------------------------------
    elseif rollType:find("weapon_", 1, true) then

        local rightWeapon = nil
        local leftWeapon = nil
        local twoHandWeapon = nil

        if Me.Profile.weapons then
            for _, w in ipairs(Me.Profile.weapons) do
                if w.rightHand then rightWeapon = w end
                if w.leftHand  then leftWeapon  = w end
                if w.twoHands  then twoHandWeapon = w end
            end
        end

        if rollType == "weapon_dual" then
            if not rightWeapon or not leftWeapon then
                print("|cffff0000[DiceMaster]|r Necesitas un arma en cada mano.")
                return
            end

            local rightRoll = BuildWeaponDamageRoll(
                rightWeapon, spell.weaponMultiplier, spell.weaponMod
            )
            if not rightRoll then
                print("|cffff0000[DiceMaster]|r Fórmula de daño del arma derecha no válida.")
                return
            end

            local leftRoll = BuildWeaponDamageRoll(
                leftWeapon, spell.weaponMultiplier, spell.weaponMod
            )
            if not leftRoll then
                print("|cffff0000[DiceMaster]|r Fórmula de daño del arma izquierda no válida.")
                return
            end

            dualRolls = {
                right = rightRoll,
                left  = leftRoll,
            }
        else
            local targetWeapon = nil

            if rollType == "weapon_right" then
                targetWeapon = rightWeapon
            elseif rollType == "weapon_left" then
                targetWeapon = leftWeapon
            elseif rollType == "weapon_twohand" then
                targetWeapon = twoHandWeapon
            end

            if not targetWeapon then
                print("|cffff0000[DiceMaster]|r No tienes el arma requerida equipada.")
                return
            end

            diceToRoll = BuildWeaponDamageRoll(
                targetWeapon, spell.weaponMultiplier, spell.weaponMod
            )
            if not diceToRoll then
                print("|cffff0000[DiceMaster]|r Fórmula de daño del arma no válida.")
                return
            end

            modifier = 0
        end
    end

    ---------------------------------------------------------------
    -- Gestión de cargas
    ---------------------------------------------------------------
    local charges = 0
    local consumeCharges = false

    if spell.chargeType == "gain1" then
        Me.ModifyCharges(1)

    elseif spell.chargeType == "gain2" then
        Me.ModifyCharges(2)

    elseif spell.chargeType == "consume_mod"
        or spell.chargeType == "consume_dice" then

        charges = Me.Profile.charges.count or 0

        if charges <= 0 then
            print("|cffff0000[DiceMaster]|r No tienes cargas para consumir.")
            return
        end

        consumeCharges = true

        if spell.chargeType == "consume_mod" then
            statBonus = statBonus + charges

        elseif spell.chargeType == "consume_dice" then
            if dualRolls then
                dualRolls.right = AddChargesToDice(dualRolls.right, charges)
                dualRolls.left  = AddChargesToDice(dualRolls.left,  charges)

                if not dualRolls.right or not dualRolls.left then
                    print("|cffff0000[DiceMaster]|r Fórmula de dados no válida en doble empuñadura.")
                    return
                end
            else
                local newDice = AddChargesToDice(diceToRoll, charges)
                if not newDice then
                    print("|cffff0000[DiceMaster]|r Fórmula de dados no válida: " .. tostring(diceToRoll))
                    return
                end
                diceToRoll = newDice
            end
        end
    end

    ---------------------------------------------------------------
    -- Construir y ejecutar las tiradas
    ---------------------------------------------------------------
    if dualRolls then
        local finalMod = modifier + statBonus

        local rightFinal = AddModifierToRoll(dualRolls.right, finalMod)
        local leftFinal  = AddModifierToRoll(dualRolls.left,  finalMod)

        if not rightFinal or not leftFinal then
            print("|cffff0000[DiceMaster]|r Fórmula final no válida en doble empuñadura.")
            return
        end

        if consumeCharges then
            Me.ModifyCharges(-charges)
        end

        Me.Roll(rightFinal, "Daño (mano derecha): " .. spell.name)
        Me.Roll(leftFinal,  "Daño (mano izquierda): " .. spell.name)

        Me.Spellbook_Update()
        return
    end

    -- Comportamiento habitual para una sola tirada
    local finalMod = modifier + statBonus
    local rollString = AddModifierToRoll(diceToRoll, finalMod)

    if not rollString then
        print("|cffff0000[DiceMaster]|r Fórmula de dados no válida: " .. tostring(diceToRoll))
        return
    end

    if consumeCharges then
        Me.ModifyCharges(-charges)
    end

    local rollLabel = rollType == "spell_healing"
        and "Sanación de "
        or "Daño de "

    Me.Roll(rollString, rollLabel .. spell.name)

    Me.Spellbook_Update()
end

    -- Función para llenar el menú con los hechizos de la BD

local function InitSpellAssignMenu(dropdown, slotIndex)
    local info = UIDropDownMenu_CreateInfo()
    
    -- Opción para limpiar el slot
    info.text = "|cffff0000Vaciar Slot|r"
    info.func = function()
        Me.Profile.spellbook.pages[Me.Spellbook_CurrentPage][slotIndex] = nil
        Me.Spellbook_UpdateGrid() -- Actualizar la rejilla visualmente
    end
    UIDropDownMenu_AddButton(info)

    -- Separador
    info = UIDropDownMenu_CreateInfo()
    info.text = "--- Tus Hechizos ---"
    info.isTitle = true
    UIDropDownMenu_AddButton(info)

    -- Listar todos los hechizos de la base de datos
    -- Mostrar los hechizos de la biblioteca compartida.
    for spellID, spell in pairs(DiceMasterSpellDB.spells) do
        if type(spell) == "table" then
            info = UIDropDownMenu_CreateInfo()
            info.text = spell.name or "Hechizo sin nombre"
            info.icon = spell.icon

            info.func = function()
                -- Asegurar que existen las páginas del perfil.
                Me.Profile.spellbook.pages = Me.Profile.spellbook.pages or { {} }

                local currentPage = Me.Spellbook_CurrentPage or 1
                Me.Profile.spellbook.pages[currentPage] = Me.Profile.spellbook.pages[currentPage] or {}

                -- Asignar el ID global al slot seleccionado.
                Me.Profile.spellbook.pages[currentPage][slotIndex] = spellID

                Me.Spellbook_UpdateGrid()

                print("|cff00ff00[DiceMaster]|r " .. info.text .. " asignado al slot " .. slotIndex)
            end

            UIDropDownMenu_AddButton(info)
        end
    end
end

local SpellbookContextMenu = CreateFrame(
    "Frame",
    "DiceMasterSpellbookContextMenu",
    UIParent,
    "UIDropDownMenuTemplate"
)

-- Función para actualizar la rejilla visual (llámala al abrir el libro o cambiar de página)

function Me.Spellbook_UpdateGrid()
    local frame = DiceMasterSpellbookFrame
    if not frame or not frame.grid then return end

    -- Conservar los botones existentes
    frame.grid.buttons = frame.grid.buttons or {}
    local buttons = frame.grid.buttons

    local pageNumber = Me.Spellbook_CurrentPage or 1
    local page = Me.Profile.spellbook.pages[pageNumber]

    if not page then
        page = {}
        Me.Profile.spellbook.pages[pageNumber] = page
    end

    local columns = 6

    for i = 1, 42 do
        local spellID = page[i]
        local btn = buttons[i]

        -- Crear el botón solamente si todavía no existe
        if not btn then
            btn = CreateFrame("Button", nil, frame.grid)
            btn:SetSize(37, 37)
            btn.slotIndex = i
            btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
            btn:RegisterForDrag("LeftButton")

            local gridWidth = frame.grid:GetWidth()
            local totalWidth = columns * 38
            local startX = (gridWidth - totalWidth) / 2

            btn:SetPoint(
                "TOPLEFT",
                frame.grid,
                "TOPLEFT",
                startX + ((i - 1) % columns) * 38,
                -math.floor((i - 1) / columns) * 38
            )

            -- Texturas de la casilla
            btn:SetNormalTexture("Interface\\Buttons\\UI-Quickslot")
            btn:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")
            btn:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")

            -- Ampliar el fondo de la casilla
            local normalTexture = btn:GetNormalTexture()
            if normalTexture then
                normalTexture:ClearAllPoints()
                normalTexture:SetPoint("TOPLEFT", -4, 4)
                normalTexture:SetPoint("BOTTOMRIGHT", 4, -4)
            end

            -- Icono del hechizo
            btn.icon = btn:CreateTexture(nil, "ARTWORK")
            btn.icon:SetPoint("TOPLEFT", 3, -3)
            btn.icon:SetPoint("BOTTOMRIGHT", -3, 3)

           -- Arrastrar hechizos entre casillas
            btn:RegisterForDrag("LeftButton")
            btn:SetMovable(true)

            btn:SetScript("OnDragStart", function(self)
                if not self.spellID then return end

                Me.Spellbook_DraggedSlot = self.slotIndex
                

                -- Sonido al coger el hechizo
                PlaySound(SOUNDKIT.UI_CURSOR_PICKUP_OBJECT)
            end)

            btn:SetScript("OnDragStop", function(self)
                self:SetAlpha(1)

                local sourceSlot = Me.Spellbook_DraggedSlot
                Me.Spellbook_DraggedSlot = nil

                if not sourceSlot then return end

                -- Obtener el botón situado bajo el cursor
                local focus

                if GetMouseFoci then
                    local foci = GetMouseFoci()
                    focus = foci and foci[1]
                elseif GetMouseFocus then
                    focus = GetMouseFocus()
                end

                -- Buscar la casilla receptora
                while focus and not focus.slotIndex do
                    focus = focus:GetParent()
                end

                if not focus then return end

                local targetSlot = focus.slotIndex

                if targetSlot == sourceSlot then return end

                local currentPage = Me.Profile.spellbook.pages[Me.Spellbook_CurrentPage or 1]
                if not currentPage then return end

                -- Intercambiar posiciones
                currentPage[sourceSlot], currentPage[targetSlot] =
                    currentPage[targetSlot], currentPage[sourceSlot]

                -- Sonido de movimiento de hechizo
                    PlaySound(SOUNDKIT.IG_ABILITY_ICON_DROP)    
                Me.Spellbook_UpdateGrid()
            end)

            -- Clic derecho: menú contextual
            btn:SetScript("OnClick", function(self, mouseButton)
                if not self.spellID then return end

                -- GUARDAR EL ID DEL HECHIZO SELECCIONADO
                Me.Spellbook_SelectedSpellID = self.spellID

                -- COMPROBAR SI ESTAMOS EN MODO EXPORTACIÓN
                if Me.Spellbook_ExportMode and mouseButton == "LeftButton" then
                    Me.Spellbook_HandleExportClick(self.spellID)
                    return
                end

                if mouseButton == "RightButton" then
                    local menu = {
                        {
                            text = "Opciones del hechizo",
                            isTitle = true,
                            notCheckable = true,
                        },
                        {
                            text = "Editar hechizo",
                            notCheckable = true,
                            func = function()
                                Me.SpellEditor_Open(self.spellID)
                            end,
                        },
                        {
                            text = "Quitar del libro",
                            notCheckable = true,
                            func = function()
                                local currentPage = Me.Profile.spellbook.pages[Me.Spellbook_CurrentPage]
                                if currentPage then
                                    currentPage[self.slotIndex] = nil
                                end
                                Me.Spellbook_UpdateGrid()
                            end,
                        },
                    }

                    UIDropDownMenu_Initialize(SpellbookContextMenu, function(self, level)
                        for _, info in ipairs(menu) do
                            local entry = UIDropDownMenu_CreateInfo()
                            entry.text = info.text
                            entry.isTitle = info.isTitle
                            entry.notCheckable = true
                            entry.func = info.func

                            UIDropDownMenu_AddButton(entry, level)
                        end
                    end, "MENU")

                    ToggleDropDownMenu(1, nil, SpellbookContextMenu, "cursor", 0, 0)
                else

                    -- Gestionar clic simple y doble clic
                    if self.clickTimer then
                        -- Segundo clic: cancelar el lanzamiento y ejecutar el daño
                        self.clickTimer:Cancel()
                        self.clickTimer = nil

                        Me.Spellbook_RollEffect(self.spellID)

                    else
                        -- Primer clic: esperar para distinguir clic simple de doble
                        local spellID = self.spellID

                        self.clickTimer = C_Timer.NewTimer(0.25, function()
                            self.clickTimer = nil

                            -- Comprobar y consumir maná únicamente si es un clic simple
                            if not Me.Spellbook_CheckMana(spellID) then
                                return
                            end

                            -- Ejecutar la tirada de lanzamiento
                            Me.Spellbook_CastSpell(spellID)
                        end)
                    end

                end
            end)

            buttons[i] = btn
        end

        btn:Show()

        -- Actualizar contenido de la casilla
        if spellID then
            local spell = Me.Spellbook_GetSpell(spellID)

            if spell then
                btn.spellID = spellID
                btn.icon:SetTexture(spell.icon or "Interface/Icons/inv_misc_questionmark")

                btn:SetScript("OnEnter", function(self)
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:SetText(spell.name, 1, 1, 1)
                    GameTooltip:AddLine(spell.desc or "", 1, 0.82, 0, true)
                    GameTooltip:Show()
                end)

                btn:SetScript("OnLeave", function()
                    GameTooltip:Hide()
                end)
            else
                btn.spellID = nil
                btn.icon:SetTexture(nil)
                btn:SetScript("OnEnter", nil)
                btn:SetScript("OnLeave", nil)
            end
        else
            btn.spellID = nil
            btn.icon:SetTexture(nil)
            btn:SetScript("OnEnter", nil)
            btn:SetScript("OnLeave", nil)
        end
    end
end

-------------------------------------------------------------------------------
-- DICEMASTER: SELECTOR MULTIPLE DE HECHIZOS
-------------------------------------------------------------------------------

-- Crea el borde visual de un botón si todavía no existe.
local function SpellbookPicker_SetBorder(button, color)
    if not button.pickerBorder then
        button.pickerBorder = {}

        local points = {
            { "TOPLEFT", "TOPRIGHT", 1, 2 },
            { "BOTTOMLEFT", "BOTTOMRIGHT", 1, 2 },
            { "TOPLEFT", "BOTTOMLEFT", 2, 1 },
            { "TOPRIGHT", "BOTTOMRIGHT", 2, 1 },
        }

        for i, point in ipairs(points) do
            local texture = button:CreateTexture(nil, "OVERLAY")
            texture:SetColorTexture(1, 0.75, 0, 1)

            if i <= 2 then
                texture:SetHeight(2)
                texture:SetPoint(point[1], button, point[1], 0, 0)
                texture:SetPoint(point[2], button, point[2], 0, 0)
            else
                texture:SetWidth(2)
                texture:SetPoint(point[1], button, point[1], 0, 0)
                texture:SetPoint(point[2], button, point[2], 0, 0)
            end

            button.pickerBorder[i] = texture
        end
    end

    for _, texture in ipairs(button.pickerBorder) do
        if color then
            texture:SetColorTexture(color[1], color[2], color[3], 1)
            texture:Show()
        else
            texture:Hide()
        end
    end
end

-------------------------------------------------------------------------------
-- Actualiza el aspecto de un botón según su estado.
-------------------------------------------------------------------------------

local function SpellbookPicker_UpdateButton(button)
    local entry = button.entry

    if not entry then
        button:SetAlpha(1)
        SpellbookPicker_SetBorder(button, nil)
        return
    end

    local spellKey = tostring(entry.id)

    if pickerLocked[spellKey] then
        -- Ya está en la página: marcado y bloqueado.
        button:SetAlpha(1)
        SpellbookPicker_SetBorder(button, { 0.3, 0.8, 0.3 })

    elseif pickerSelected[spellKey] then
        -- Seleccionado para añadir.
        button:SetAlpha(1)
        SpellbookPicker_SetBorder(button, { 1, 0.75, 0 })

    else
        button:SetAlpha(1)
        SpellbookPicker_SetBorder(button, nil)
    end
end

-------------------------------------------------------------------------------
-- Reconstruye la lista de hechizos disponibles.
-------------------------------------------------------------------------------


function Me.SpellbookPicker_BuildList()
    wipe(pickerSpells)
    wipe(pickerSelected)
    wipe(pickerLocked)

    local currentSpellbook = Me.Profile.spellbook

    if not currentSpellbook then return end

    -- Recorrer la biblioteca compartida.
    for id, spell in pairs(DiceMasterSpellDB.spells) do
        if type(spell) == "table" then
            table.insert(pickerSpells, {
                id = id,
                data = spell,
            })
        end
    end

    -- Ordenar por nombre y después por ID.
    table.sort(pickerSpells, function(a, b)
        local nameA = (a.data.name or ""):lower()
        local nameB = (b.data.name or ""):lower()

        if nameA == nameB then
            return a.id < b.id
        end

        return nameA < nameB
    end)

    -- Identificar hechizos que ya están en la página actual.
    local pageIndex = Me.Spellbook_CurrentPage or 1
    local page = currentSpellbook.pages
        and currentSpellbook.pages[pageIndex] or {}

    for _, spellID in pairs(page) do
        if spellID then
            pickerLocked[tostring(spellID)] = true
        end
    end
end

-- Filtra la biblioteca compartida por nombre.
function Me.SpellbookPicker_SearchChanged(searchText)
    searchText = (searchText or ""):lower()

    -- Reconstruir la lista visible sin borrar las selecciones.
    wipe(pickerSpells)

    for id, spell in pairs(DiceMasterSpellDB.spells) do
        if type(spell) == "table" then
            local spellName = (spell.name or ""):lower()

            -- Búsqueda parcial por nombre.
            if searchText == "" or string.find(spellName, searchText, 1, true) then
                table.insert(pickerSpells, {
                    id = id,
                    data = spell,
                })
            end
        end
    end

    -- Mantener el orden alfabético.
    table.sort(pickerSpells, function(a, b)
        local nameA = (a.data.name or ""):lower()
        local nameB = (b.data.name or ""):lower()

        if nameA == nameB then
            return a.id < b.id
        end

        return nameA < nameB
    end)

    -- Reiniciar el desplazamiento y actualizar la cuadrícula.
    Me.SpellbookPicker_RefreshScroll(true)
    Me.SpellbookPicker_RefreshGrid()
end

-------------------------------------------------------------------------------
-- Actualiza la cuadrícula del selector.
-------------------------------------------------------------------------------

function Me.SpellbookPicker_RefreshGrid()
    local frame = DiceMasterSpellbookPicker
    if not frame then return end

    for i, button in ipairs(frame.icons) do
        local entry = pickerSpells[pickerOffset + i]

        if entry then
            button.entry = entry
            button.spellID = entry.id

            local icon = entry.data.icon or "Interface/Icons/INV_Misc_QuestionMark"

            if type(icon) == "string" and icon:find("^file:") then
                icon = tonumber(icon:sub(6)) or icon
            end

            button:SetNormalTexture(icon)
            button:Show()

            SpellbookPicker_UpdateButton(button)
        else
            button.entry = nil
            button.spellID = nil

            local texture = button:GetNormalTexture()
            if texture then
                texture:SetTexture(nil)
            end

            button:Hide()
            SpellbookPicker_SetBorder(button, nil)
        end
    end
end

-------------------------------------------------------------------------------
-- Actualiza el rango de desplazamiento.
-------------------------------------------------------------------------------

function Me.SpellbookPicker_RefreshScroll(reset)
    local frame = DiceMasterSpellbookPicker
    if not frame then return end

        if reset then
        pickerOffset = 0
    end

    local maxOffset = math.max(0, math.ceil(
        (#pickerSpells - PICKER_SPELLS_PER_PAGE) / 7
    ))

    frame.selectorFrame.scroller:SetMinMaxValues(0, maxOffset)

    if reset then
        frame.selectorFrame.scroller:SetValue(0)
    else
        Me.SpellbookPicker_ScrollChanged(
            frame.selectorFrame.scroller:GetValue()
        )
    end
end

-------------------------------------------------------------------------------
-- Desplazamiento de la cuadrícula.
-------------------------------------------------------------------------------

function Me.SpellbookPicker_ScrollChanged(value)
    pickerOffset = math.floor(value) * 7
    Me.SpellbookPicker_RefreshGrid()
end

-------------------------------------------------------------------------------
-- Seleccionar o deseleccionar un hechizo.
-------------------------------------------------------------------------------

function Me.SpellbookPicker_ToggleSelection(button)
    local entry = button.entry
    if not entry then return end

    local spellKey = tostring(entry.id)

    -- No permitir seleccionar hechizos que ya están en esta página.
    if pickerLocked[spellKey] then
        return
    end

    pickerSelected[spellKey] = not pickerSelected[spellKey] or nil

    SpellbookPicker_UpdateButton(button)
    PlaySound(54129)
end

-------------------------------------------------------------------------------
-- Información emergente del hechizo.
-------------------------------------------------------------------------------

function Me.SpellbookPicker_ShowTooltip(button)
    local entry = button.entry
    if not entry then return end

    local spell = entry.data
    if not spell then return end

    local spellKey = tostring(entry.id)

    GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
    GameTooltip:AddLine(spell.name or "Hechizo sin nombre", 1, 0.82, 0)

    GameTooltip:AddLine("ID: " .. entry.id, 0.7, 0.7, 0.7)

    if spell.desc and spell.desc ~= "" then
        GameTooltip:AddLine(spell.desc, 1, 1, 1, true)
    end

    if pickerLocked[spellKey] then
        GameTooltip:AddLine("Ya está en esta página", 0.3, 1, 0.3)
    elseif pickerSelected[spellKey] then
        GameTooltip:AddLine("Seleccionado", 1, 0.75, 0)
    end

    GameTooltip:Show()
end

-------------------------------------------------------------------------------
-- Abrir el selector.
-------------------------------------------------------------------------------

function Me.SpellbookPicker_Open()
    if not Me.Profile then return end

    if not Me.Profile.spellbook then
        Me.Spellbook_Init()
    end

    local frame = DiceMasterSpellbookPicker
    if not frame then
        print("|cffff0000[DiceMaster]|r No se ha encontrado la ventana SpellbookPicker.")
        return
    end

    -- Limpiar el buscador al abrir.
    if frame.searchBox then
        frame.searchBox:SetText("")
        frame.searchBox:ClearFocus()
    end

    -- Cargar nuevamente toda la biblioteca.
    Me.SpellbookPicker_BuildList()

    pickerOffset = 0

    Me.SpellbookPicker_RefreshScroll(true)
    Me.SpellbookPicker_RefreshGrid()

    frame:Show()
end

-------------------------------------------------------------------------------
-- Cerrar el selector sin modificar el libro.
-------------------------------------------------------------------------------

function Me.SpellbookPicker_Close()
    if DiceMasterSpellbookPicker then
        DiceMasterSpellbookPicker:Hide()
    end

    wipe(pickerSelected)
end

-------------------------------------------------------------------------------
-- Confirmar y añadir los hechizos seleccionados.
-------------------------------------------------------------------------------


function Me.SpellbookPicker_Confirm()
    local spellbook = Me.Profile and Me.Profile.spellbook
    if not spellbook then return end

    spellbook.pages = spellbook.pages or { {} }

    local pageIndex = Me.Spellbook_CurrentPage or 1
    local page = spellbook.pages[pageIndex]

    if not page then
        page = {}
        spellbook.pages[pageIndex] = page
    end

    local added = 0
    local remaining = 0

    -- Recorrer la lista ordenada de hechizos.
    for _, entry in ipairs(pickerSpells) do
        local spellKey = tostring(entry.id)

        if pickerSelected[spellKey] and not pickerLocked[spellKey] then
            -- Comprobar que el hechizo sigue existiendo.
            if DiceMasterSpellDB.spells[entry.id] then
                local freeSlot

                -- Buscar el primer espacio libre.
                for slot = 1, 42 do
                    if page[slot] == nil then
                        freeSlot = slot
                        break
                    end
                end

                if freeSlot then
                    -- Guardar únicamente el ID global.
                    page[freeSlot] = entry.id
                    added = added + 1
                else
                    remaining = remaining + 1
                end
            end
        end
    end

    -- Actualizar la cuadrícula.
    if Me.Spellbook_Update then
        Me.Spellbook_Update()
    elseif Me.Spellbook_UpdateGrid then
        Me.Spellbook_UpdateGrid()
    end

    Me.SpellbookPicker_Close()

    if added > 0 then
        print("|cff00ff00[DiceMaster]|r Se han añadido " .. added .. " hechizo(s) al libro.")
    end

    if remaining > 0 then
        print("|cffff9900[DiceMaster]|r No había espacio para " .. remaining .. " hechizo(s).")
    end

    if added == 0 and remaining == 0 then
        print("|cffff9900[DiceMaster]|r No has seleccionado ningún hechizo.")
    end
end

-------------------------------------------------------------------------------
-- DIÁLOGO DE IMPORTACIÓN DE HECHIZOS
-------------------------------------------------------------------------------
StaticPopupDialogs["DICEMASTER4_IMPORTSPELL"] = {
    text = L["Paste a spell import code below and select 'Import'."],
    button1 = L["Import"],
    button2 = L["Cancel"],
    OnShow = function (self, data)
        self.EditBox:SetText("")
        self.EditBox:SetFocus()
    end,
    OnAccept = function (self, data)
        local importCode = self.EditBox:GetText()
        if not importCode or importCode == "" then
            UIErrorsFrame:AddMessage(L["Invalid import code."], 1.0, 0.0, 0.0)
            return
        end

        -- 1. Desencriptar (Base64 -> String Lua)
        local decoded = Me.Decrypt(importCode)
        
        -- 2. Evaluar el string Lua para obtener la tabla
        T = nil
        RunScript("T=" .. decoded)

        -- 3. Verificar y guardar
        if T and type(T) == "table" and T.name then
            local newSpell = Me.Spellbook_CreateSpell(T.name, T.icon, T.desc)
            if newSpell then
                for k, v in pairs(T) do
                    newSpell[k] = v
                end
                print("|cff00ff00[DiceMaster]|r " .. string.format(L["Spell '%s' imported successfully (ID: %d)."], T.name, newSpell.id))
            end
        else
            UIErrorsFrame:AddMessage(L["Corrupt spell data. Unable to import code."], 1.0, 0.0, 0.0)
        end
    end,
    hasEditBox = true,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

-------------------------------------------------------------------------------
-- DIÁLOGO DE EXPORTACIÓN DE HECHIZOS
-------------------------------------------------------------------------------
StaticPopupDialogs["DICEMASTER4_EXPORTSPELL"] = {
    text = "Copia el código de exportación de '%s':",
    button1 = "Copiar",
    button2 = "Cerrar",
    OnShow = function (self, data)
        self.EditBox:SetText(data or "")
        self.EditBox:HighlightText()
        self.EditBox:SetFocus()
    end,
    OnAccept = function (self, data)
        -- Al pulsar "Copiar", seleccionamos todo el texto del EditBox
        self.EditBox:HighlightText()
        self.EditBox:SetFocus()
        print("|cff00ff00[DiceMaster]|r Código seleccionado. Pulsa Ctrl+C para copiarlo.")
    end,
    hasEditBox = true,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}
function Me.Spellbook_ExportSelectedSpell()
    -- Obtenemos el ID del hechizo seleccionado actualmente en la rejilla
    -- (Asumimos que guardas el ID del último hechizo clicado en una variable)
    local selectedID = Me.Spellbook_SelectedSpellID
    
    if not selectedID then
        print("|cffff0000[DiceMaster]|r " .. L["No spell selected. Click a spell in the book first."])
        return
    end

    local spell = Me.Spellbook_GetSpell(selectedID)
    if not spell then
        print("|cffff0000[DiceMaster]|r " .. L["Spell not found."])
        return
    end

    -- Construir la tabla de exportación
    local exportTable = {
        name = spell.name,
        school = spell.school,
        desc = spell.desc,
        icon = spell.icon,
        castTime = spell.castTime,
        range = spell.range,
        cooldown = spell.cooldown,
        manaCost = spell.manaCost,
        chargeType = spell.chargeType,
        rollType = spell.rollType,
        rollDice = spell.rollDice,
        rollMod = spell.rollMod,
        hitRollStat = spell.hitRollStat,
        damageType = spell.damageType
    }

    -- Serializar y encriptar
    local serialized = Me:Serialize(exportTable)
    local base64 = Me.Encrypt(serialized)
    
    -- Mostrar en el chat
    print("|cff00ff00[DiceMaster]|r " .. L["Export code for '%s':"]:format(spell.name))
    print(base64)
    print(L["Copy this code and paste it in the web."])
end

-------------------------------------------------------------------------------
-- SISTEMA DE EXPORTACIÓN CON CURSOR
-------------------------------------------------------------------------------

-- Variable global para saber si estamos en modo exportación
Me.Spellbook_ExportMode = false
Me.Spellbook_ExportSpellID = nil

-- Función para activar el modo exportación
function Me.Spellbook_StartExportMode()
    Me.Spellbook_ExportMode = true
    Me.Spellbook_ExportSpellID = nil
    
    -- Cambiar el cursor a una varita o similar
    SetCursor("CAST_CURSOR")
    
    -- Mostrar un mensaje en pantalla
    UIErrorsFrame:AddMessage("Haz clic en un hechizo del libro para exportarlo.", 1.0, 1.0, 0.0, 3.0)
    
    print("|cff00ff00[DiceMaster]|r Modo exportación activado. Haz clic en un hechizo del libro.")
end

-- Función para desactivar el modo exportación
function Me.Spellbook_StopExportMode()
    Me.Spellbook_ExportMode = false
    Me.Spellbook_ExportSpellID = nil
    
    -- Restaurar el cursor
    ResetCursor()
end

-- Función que se llama cuando haces clic en un hechizo mientras estás en modo exportación
function Me.Spellbook_HandleExportClick(spellID)
    if not Me.Spellbook_ExportMode then return false end
    
    local spell = Me.Spellbook_GetSpell(spellID)
    if not spell then return true end
    
    -- Generar el código
    Me.Spellbook_ExportSpell(spellID)
    
    -- Desactivar el modo
    Me.Spellbook_StopExportMode()
    
    return true
end