-------------------------------------------------------------------------------
-- Dice Master: Libro de Conjuros - Fase 1 (Motor de Datos)
-------------------------------------------------------------------------------

local Me = DiceMaster4
local L = LibStub("AceLocale-3.0"):GetLocale("DiceMaster")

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
    -- Aseguramos que la tabla existe
    if not Me.Profile.spellbook then
        Me.Profile.spellbook = {}
    end
    if not Me.Profile.spellbook.pages then
        Me.Profile.spellbook.pages = { {} } -- Una página inicial vacía
    end
    if not Me.Profile.spellbook.nextId then
        Me.Profile.spellbook.nextId = 1
    end
end

-- Llamamos a la inicialización al cargar el archivo
-- Me.Spellbook_Init()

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
-- 3. SERIALIZACIÓN (Base64)
-- =========================================================================

-- Exporta un hechizo a Base64
function Me.Spellbook_ExportSpell(id)
    local spell = Me.Spellbook_GetSpell(id)
    if not spell then
        print("|cffff0000[DiceMaster]|r Hechizo no encontrado.")
        return
    end

    -- Serializamos la tabla a string
    local serialized = Me:Serialize(spell)
    -- Codificamos a Base64
    local base64 = Me:Encode(serialized)
    
    print("|cff00ff00[DiceMaster]|r Código de exportación de '" .. spell.name .. "':")
    print(base64)
    return base64
end

-- Importa un hechizo desde Base64
function Me.Spellbook_ImportSpell(base64)
    if not base64 or base64 == "" then return false end

    -- Decodificamos de Base64
    local decoded = Me:Decode(base64)
    if not decoded then
        print("|cffff0000[DiceMaster]|r Código inválido.")
        return false
    end

    -- Deserializamos
    local success, spell = Me:Deserialize(decoded)
    if not success or type(spell) ~= "table" then
        print("|cffff0000[DiceMaster]|r Código inválido o corrupto.")
        return false
    end

    -- Asignamos un nuevo ID para evitar conflictos
    local newId = Me.Profile.spellbook.nextId
    Me.Profile.spellbook.nextId = newId + 1
    spell.id = newId

    -- Guardamos
    Me.Profile.spellbook[newId] = spell
    print("|cff00ff00[DiceMaster]|r Hechizo importado: " .. (spell.name or "Desconocido") .. " (ID: " .. newId .. ")")
    return true
end


-- Borra un hechizo de la base de datos y de cualquier página
function Me.Spellbook_DeleteSpell(id)
    if not Me.Profile.spellbook[id] then return false end

    local name = Me.Profile.spellbook[id].name
    Me.Profile.spellbook[id] = nil

    -- Eliminar de todas las páginas del libro
    for pageIndex, page in ipairs(Me.Profile.spellbook.pages) do
        for slotIndex, slotId in pairs(page) do
            if slotId == id then
                page[slotIndex] = nil
            end
        end
    end

    -- Comprobar si todavía quedan hechizos guardados
    local remaining = 0

    for key, spell in pairs(Me.Profile.spellbook) do
        if type(key) == "number" and type(spell) == "table" then
            remaining = remaining + 1
        end
    end

    -- Reiniciar el contador si la biblioteca está vacía
    if remaining == 0 then
        Me.Profile.spellbook.nextId = 1
    end

    print("|cff00ff00[DiceMaster]|r Hechizo eliminado:", name)
    return true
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
        -- MEJORA: Ahora muestra los IDs junto a los nombres
        print("|cffffd100--- Hechizos en la Base de Datos ---|r")
        if Me.Profile.spellbook then
            for id, spell in pairs(Me.Profile.spellbook) do
                if type(id) == "number" and type(spell) == "table" then
                    print("|cff00ff00ID " .. id .. ":|r " .. (spell.name or "Sin nombre"))
                end
            end
        else
            print("No hay hechizos en la base de datos.")
        end

    elseif cmd == "add" then
        -- NUEVO: Añade un hechizo al primer slot libre buscando por nombre
        local spellName = rest
        if spellName == "" then
            print("|cffff0000[DiceMaster]|r Uso: /dmspell add <Nombre del Hechizo>")
            return
        end

        -- Buscar el ID del hechizo por nombre
        local foundID = nil
        if Me.Profile.spellbook then
            for id, spell in pairs(Me.Profile.spellbook) do
                if type(id) == "number" and type(spell) == "table" and string.lower(spell.name) == string.lower(spellName) then
                    foundID = id
                    break
                end
            end
        end

        if foundID then
            -- Encontrar el primer slot vacío en la página actual
            Me.Profile.spellbook.pages = Me.Profile.spellbook.pages or { {} }
            local pageIndex = Me.Spellbook_CurrentPage or 1
            Me.Profile.spellbook.pages[pageIndex] = Me.Profile.spellbook.pages[pageIndex] or {}
            local page = Me.Profile.spellbook.pages[pageIndex]
            
            local slotFound = false
            for i = 1, 42 do
                if not page[i] then
                    page[i] = foundID
                    slotFound = true
                    print("|cff00ff00[DiceMaster]|r Hechizo '" .. spellName .. "' añadido al slot " .. i .. " de la página " .. pageIndex .. ".")
                    break
                end
            end

            if not slotFound then
                print("|cffff0000[DiceMaster]|r La página " .. pageIndex .. " está llena.")
            else
                if Me.Spellbook_UpdateGrid then Me.Spellbook_UpdateGrid() end
            end
        else
            print("|cffff0000[DiceMaster]|r No se encontró ningún hechizo con el nombre: " .. spellName)
        end

    elseif cmd == "delete" then
        local id = tonumber(rest)
        if id then Me.Spellbook_DeleteSpell(id) end
        
    elseif cmd == "addpage" then
        Me.Spellbook_AddPage()
        
    elseif cmd == "export" then
        local id = tonumber(rest)
        if id then Me.Spellbook_ExportSpell(id) end
        
    elseif cmd == "import" then
        if rest ~= "" then Me.Spellbook_ImportSpell(rest) end
        
    elseif cmd == "resetids" then
        local maxId = 0
        for id, _ in pairs(Me.Profile.spellbook) do
            if type(id) == "number" and id > maxId then
                maxId = id
            end
        end
        Me.Profile.spellbook.nextId = maxId + 1
        print("|cff00ff00[DiceMaster]|r Contador de IDs reseteado. Próximo ID:", Me.Profile.spellbook.nextId)
        
    elseif cmd == "wipe" then
        Me.Profile.spellbook = { pages = { {} }, nextId = 1 }
        print("|cff00ff00[DiceMaster]|r Base de datos de hechizos borrada. Contador reiniciado.")
        
    elseif cmd == "setslot" then
        local page, slot, id = rest:match("^(%d+)%s+(%d+)%s+(%d+)$")
        if page and slot and id then
            Me.Spellbook_SetSlot(tonumber(page), tonumber(slot), tonumber(id))
            print("|cff00ff00[DiceMaster]|r Hechizo " .. id .. " colocado en página " .. page .. ", slot " .. slot)
        else
            print("Uso: /dmspell setslot <pagina> <slot> <id>")
        end
    else
        print("|cff00ff00[DiceMaster]|r Comandos disponibles:")
        print("  /dmspell create <nombre> - Crea un hechizo nuevo")
        print("  /dmspell list - Muestra todos los hechizos y sus IDs")
        print("  /dmspell add <nombre> - Añade un hechizo al primer slot libre")
        print("  /dmspell setslot <pagina> <slot> <id> - Coloca un hechizo en un slot específico")
        print("  /dmspell delete <id> - Borra un hechizo")
        print("  /dmspell addpage - Añade una página nueva")
        print("  /dmspell export <id>")
        print("  /dmspell import <codigo_base64>")
        print("  /dmspell resetids")
        print("  /dmspell wipe")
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
function Me.Spellbook_CastSpell( spellID, targetName )
    local spell = Me.Spellbook_GetSpell( spellID )
    if not spell then return end

    -- 1. COMPROBAR MANÁ
    local manaCost = tonumber(spell.manaCost) or 0
    local currentMana = Me.Profile.mana or 0
    if manaCost > 0 and currentMana < manaCost then
        UIErrorsFrame:AddMessage( "No tienes suficiente maná para lanzar " .. spell.name, 1.0, 0.0, 0.0 )
        return
    end

    -- 2. CONSUMIR RECURSOS
    if manaCost > 0 then Me.ModMana(-manaCost) end

    -- 1. TIRADA DE ACIERTO (HIT ROLL)
    local hitRollString = "1d20"
    local statName = spell.hitRollStat or "none"
    local statBonus = 0
    
    if statName ~= "none" and Me.Profile.skills then
        for _, skill in ipairs(Me.Profile.skills) do
            if skill.name == statName and skill.type ~= "header" then
                statBonus = (tonumber(skill.rank) or 0) + (tonumber(skill.tempRank) or 0)
                break
            end
        end
    end
    
    if statBonus > 0 then
        hitRollString = "1d20+" .. statBonus
    end
    
    -- Lanzamos la tirada de acierto
    Me.Roll(hitRollString, "Prueba de " .. spell.name)

    -- 3. CALCULAR TIRADA DE DAÑO/SANACIÓN
    local diceToRoll = "1d6" -- Valor por defecto
    local modifier = 0       -- Valor por defecto
    local statBonus = 0
    
    -- Comprobar si es una tirada de hechizo (usa los campos del editor)
    if spell.rollType == "spell_damage" or spell.rollType == "spell_healing" then
        -- Usamos lo que el jugador escribió en el editor
        diceToRoll = spell.rollDice or "1d6"
        modifier = tonumber(spell.rollMod) or 0
        
        if spell.rollType == "spell_damage" then
            statBonus = Me.Profile.spellDamage or 0
        else
            statBonus = Me.Profile.spellHealing or 0
        end
        
    -- Comprobar si es una tirada de arma (IGNORA el editor y busca en el StatsFrame)
    elseif spell.rollType:find("weapon_") then
        local targetWeapon = nil
        
        -- Buscar el arma correspondiente en el perfil del jugador
        if Me.Profile.weapons then
            for _, w in ipairs(Me.Profile.weapons) do
                if spell.rollType == "weapon_right" and w.rightHand then
                    targetWeapon = w; break
                elseif spell.rollType == "weapon_left" and w.leftHand then
                    targetWeapon = w; break
                elseif spell.rollType == "weapon_twohand" and w.twoHands then
                    targetWeapon = w; break
                elseif spell.rollType == "weapon_dual" and w.rightHand and w.leftHand then
                    -- Lógica para armas dobles (podrías sumar ambas)
                    targetWeapon = w; break 
                end
            end
        end
        
        if targetWeapon then
            -- Extraemos el dado y el modificador del arma equipada
            diceToRoll = targetWeapon.roll or "1d6"
            modifier = tonumber(targetWeapon.damageMod) or 0
            -- Opcional: Podrías sumar también el spellDamage aquí si quieres
            -- statBonus = Me.Profile.spellDamage or 0 
        else
            -- Si no se encuentra el arma, mostramos error o usamos 1d1 (golpe desarmado)
            print("|cffff0000[DiceMaster]|r No tienes el arma requerida equipada.")
            diceToRoll = "1d1" 
        end
    end

    -- 4. GESTIONAR CARGAS (Nueva Lógica)
    local charges = 0
    if spell.chargeType == "consume_mod" or spell.chargeType == "consume_dice" then
        -- Asumiendo que las cargas actuales se guardan en el perfil
        charges = Me.Profile.spellCharges or 0 
        
        if spell.chargeType == "consume_mod" then
            statBonus = statBonus + charges
        elseif spell.chargeType == "consume_dice" then
            -- Convierte cargas en dados (ej: 3 cargas = 3d6)
            diceToRoll = charges .. "d6" 
        end
        Me.Profile.spellCharges = 0 -- Consumir todas las cargas
    elseif spell.chargeType == "gain1" then
        Me.Profile.spellCharges = (Me.Profile.spellCharges or 0) + 1
    elseif spell.chargeType == "gain2" then
        Me.Profile.spellCharges = (Me.Profile.spellCharges or 0) + 2
    end

    -- 5. EJECUTAR TIRADA
    local finalMod = modifier + statBonus
    local rollString = diceToRoll
    if finalMod > 0 then rollString = rollString .. "+" .. finalMod end
    
    -- Usamos el motor de Dice.lua
    Me.Roll( rollString, "Daño de: " .. spell.name )

    -- 6. MENSAJE
    local msg = string.format( "|cff00ff00%s|r lanza |cffffd100%s|r.", Me.GetPlayerFullName(), spell.name )
    if targetName then msg = string.format( "|cff00ff00%s|r lanza |cffffd100%s|r contra %s.", Me.GetPlayerFullName(), spell.name, targetName ) end
    SendChatMessage( msg, "SAY" )
    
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
    if Me.Profile.spells then
        for spellID, spell in pairs(Me.Profile.spells) do
            info = UIDropDownMenu_CreateInfo()
            info.text = spell.name
            info.icon = spell.icon
            info.func = function()
                -- Asignar este hechizo al slot
                Me.Profile.spellbook.pages[Me.Spellbook_CurrentPage] = Me.Profile.spellbook.pages[Me.Spellbook_CurrentPage] or {}
                Me.Profile.spellbook.pages[Me.Spellbook_CurrentPage][slotIndex] = spellID
                Me.Spellbook_UpdateGrid() -- Actualizar la rejilla visualmente
                print("|cff00ff00[DiceMaster]|r " .. spell.name .. " asignado al slot " .. slotIndex)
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

    -- Limpiar botones anteriores
    if frame.grid.buttons then
        for _, btn in ipairs(frame.grid.buttons) do btn:Hide() end
    end
    frame.grid.buttons = {}

    local page = Me.Profile.spellbook.pages[Me.Spellbook_CurrentPage or 1] or {}
    
    local columns = 6
    local rows = 7

    for i = 1, 42 do
        local spellID = page[i]
        
        -- Crear el botón (aunque esté vacío)
        local btn = frame.grid.buttons[i]
        if not btn then
            btn = CreateFrame("Button", nil, frame.grid)
            btn:SetSize(32, 32)
            btn.slotIndex = i
            btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
            btn:SetPoint("TOPLEFT", ((i-1)%columns) * 38, -math.floor((i-1)/columns) * 38)
            
            
            btn.icon = btn:CreateTexture(nil, "ARTWORK")
            btn.icon:SetAllPoints()
            
            btn:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
            
            -- Script para lanzar el hechizo
            btn:SetScript("OnClick", function(self, mouseButton)
                if not self.spellID then return end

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
                                local page = Me.Profile.spellbook.pages[Me.Spellbook_CurrentPage]
                                if page then
                                    page[self.slotIndex] = nil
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
                    Me.Spellbook_CastSpell(self.spellID, UnitName("target"))
                end
            end)
            
            table.insert(frame.grid.buttons, btn)
        end
        btn:Show()

        -- Si hay un hechizo en este slot, mostrar su icono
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
                btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
            else
                btn.spellID = nil
                btn.icon:SetTexture("Interface/Icons/inv_misc_questionmark")
            end
        else
            btn.spellID = nil
            btn.icon:SetTexture(nil) -- O una textura de slot vacío
        end
    end
end


-- Añade un hechizo guardado a la página actual del libro
function Me.SpellEditor_AddToSpellbook()
    local spellID = Me.SpellEditor_EditingSpellID

    -- Comprobar que el hechizo tiene un ID guardado
    if not spellID or not Me.Spellbook_GetSpell(spellID) then
        print("|cffff0000[DiceMaster]|r Primero debes guardar el hechizo.")
        return
    end

    local spellbook = Me.Profile.spellbook
    if not spellbook or not spellbook.pages then
        print("|cffff0000[DiceMaster]|r No se ha encontrado el libro de conjuros.")
        return
    end

    -- Obtener la página actual
    local pageNumber = Me.Spellbook_CurrentPage or 1

    if not spellbook.pages[pageNumber] then
        spellbook.pages[pageNumber] = {}
    end

    local page = spellbook.pages[pageNumber]

    -- Comprobar si el hechizo ya está en esta página
    for i = 1, 42 do
        if page[i] == spellID then
            print("|cffff0000[DiceMaster]|r Este hechizo ya está en esta página.")
            return
        end
    end

    -- Buscar la primera casilla libre
    for i = 1, 42 do
        if not page[i] then
            page[i] = spellID

            Me.Spellbook_UpdateGrid()

            print("|cff00ff00[DiceMaster]|r Hechizo añadido al libro.")
            return
        end
    end

    -- Si no hay casillas libres
    print("|cffff0000[DiceMaster]|r Esta página del libro está llena.")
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
    local spellID = button.spellID

    if not spellID then
        button:SetAlpha(1)
        SpellbookPicker_SetBorder(button, nil)
        return
    end

    if pickerLocked[spellID] then
        -- Ya está en la página: marcado y bloqueado.
        button:SetAlpha(0.45)
        SpellbookPicker_SetBorder(button, { 0.3, 0.8, 0.3 })
    elseif pickerSelected[spellID] then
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

local function SpellbookPicker_BuildList()
    wipe(pickerSpells)
    wipe(pickerSelected)
    wipe(pickerLocked)

    local spellbook = Me.Profile.spellbook
    if not spellbook then return end

    -- Obtener los hechizos guardados, ignorando pages y nextId.
    for key, spell in pairs(spellbook) do
        if type(key) == "number" and type(spell) == "table" then
            table.insert(pickerSpells, {
                id = key,
                data = spell,
            })
        end
    end

    table.sort(pickerSpells, function(a, b)
        return a.id < b.id
    end)

    -- Identificar los hechizos que ya están en la página actual.
    local pageIndex = Me.Spellbook_CurrentPage or 1
    local page = spellbook.pages and spellbook.pages[pageIndex] or {}

    for _, spellID in pairs(page) do
        if spellID then
            pickerLocked[spellID] = true
        end
    end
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
            button.spellID = entry.id

            local icon = entry.data.icon or "Interface/Icons/INV_Misc_QuestionMark"

            if type(icon) == "string" and icon:find("^file:") then
                icon = tonumber(icon:sub(6)) or icon
            end

            button:SetNormalTexture(icon)
            button:Show()

            SpellbookPicker_UpdateButton(button)
        else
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
    local spellID = button.spellID
    if not spellID then return end

    -- No permitir seleccionar hechizos que ya están en esta página.
    if pickerLocked[spellID] then
        return
    end

    pickerSelected[spellID] = not pickerSelected[spellID] or nil

    SpellbookPicker_UpdateButton(button)
    PlaySound(54129)
end

-------------------------------------------------------------------------------
-- Información emergente del hechizo.
-------------------------------------------------------------------------------

function Me.SpellbookPicker_ShowTooltip(button)
    local spellID = button.spellID
    if not spellID then return end

    local spell = Me.Spellbook_GetSpell(spellID)
    if not spell then return end

    GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
    GameTooltip:AddLine(spell.name or "Hechizo sin nombre", 1, 0.82, 0)

    if spell.desc and spell.desc ~= "" then
        GameTooltip:AddLine(spell.desc, 1, 1, 1, true)
    end

    if pickerLocked[spellID] then
        GameTooltip:AddLine("Ya está en esta página", 0.3, 1, 0.3)
    elseif pickerSelected[spellID] then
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

    SpellbookPicker_BuildList()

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
    if not spellbook or not spellbook.pages then return end

    local pageIndex = Me.Spellbook_CurrentPage or 1
    local page = spellbook.pages[pageIndex]

    if not page then
        page = {}
        spellbook.pages[pageIndex] = page
    end

    local added = 0
    local remaining = 0

    -- Recorrer la lista ordenada para mantener un orden estable.
    for _, entry in ipairs(pickerSpells) do
        local spellID = entry.id

        if pickerSelected[spellID] and not pickerLocked[spellID] then
            local freeSlot

            for slot = 1, 42 do
                if page[slot] == nil then
                    freeSlot = slot
                    break
                end
            end

            if freeSlot then
                page[freeSlot] = spellID
                added = added + 1
            else
                remaining = remaining + 1
            end
        end
    end

    -- Actualizar la cuadrícula del libro.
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
