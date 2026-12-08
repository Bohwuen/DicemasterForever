local Me = DiceMaster4
local L = LibStub("AceLocale-3.0"):GetLocale("DiceMaster")

Me.SpellEditor_EditingSpellID = nil

function Me.SpellEditor_Open( spellID )
    -- 1. Declaramos el frame UNA SOLA VEZ
    local frame = DiceMasterSpellEditor
    if not frame then return end
    
    Me.SpellEditor_EditingSpellID = spellID
    
    -- 2. Actualizar icono si hay uno guardado
    if frame.IconButton and Me.Profile.spellIcon then
        frame.IconButton.icon:SetTexture(Me.Profile.spellIcon)
    end
    
    if spellID then
        local spell = Me.Spellbook_GetSpell(spellID)
        if spell then
            frame.Name:SetText(spell.name or "")
            frame.School:SetText(spell.school or "")
            frame.CastSection.CastTime:SetText(tostring(spell.castTime or 0))
            frame.CastSection.Range:SetText(tostring(spell.range or 0))
            frame.CastSection.Cooldown:SetText(tostring(spell.cooldown or 0))
            frame.CastSection.ManaCost:SetText(tostring(spell.manaCost or 0))
            
            frame.RollSection.RollDice:SetText(spell.rollDice or "1d6")
            frame.RollSection.RollMod:SetText(spell.rollMod or "0")
            
            frame.Desc.EditBox:SetText(spell.desc or "")
            
            -- IMPORTANTE: Solo actualizamos el icono aquí si el hechizo tiene uno
            if spell.icon then
                frame.IconButton.icon:SetTexture(spell.icon)
            else
                frame.IconButton.icon:SetTexture("Interface/Icons/inv_misc_questionmark")
            end
            
            -- Cargar Desplegables (Hit Roll, Charge Type, Roll Type, Damage Type)
            if frame.RollSection.HitRoll then
                local hitStat = spell.hitRollStat or "none"
                UIDropDownMenu_SetSelectedValue(frame.RollSection.HitRoll, hitStat)
                -- Si es "none" mostramos "Ninguno", si no, el nombre de la stat
                UIDropDownMenu_SetText(frame.RollSection.HitRoll, hitStat == "none" and "Ninguno" or hitStat)
            end

            local chargeType = spell.chargeType or "none"
            UIDropDownMenu_SetSelectedValue(frame.ChargeSection.ChargeType, chargeType)

            local chargeTexts = {
                none = "Ninguno (No consume cargas)",
                gain1 = "Aumenta 1 carga",
                gain2 = "Aumenta 2 cargas",
                consume_mod = "Consume todas las cargas -> Modificador",
                consume_dice = "Consume todas las cargas -> Cantidad de dados",
            }

            UIDropDownMenu_SetText(
                frame.ChargeSection.ChargeType,
                chargeTexts[chargeType] or "Ninguno (No consume cargas)"
            )
            
            local rollType = spell.rollType or "none"
            UIDropDownMenu_SetSelectedValue(frame.RollSection.RollType, rollType)

            local rollTexts = {
                none = "Ninguno (No hace daño)",
                spell_damage = "Daño de Hechizo",
                spell_healing = "Sanación de Hechizo",
                weapon_right = "Daño de Arma (Mano Derecha)",
                weapon_left = "Daño de Arma (Mano Izquierda)",
                weapon_dual = "Daño de Armas Dobles",
                weapon_twohand = "Daño de Arma a Dos Manos",
            }

            UIDropDownMenu_SetText(
                frame.RollSection.RollType,
                rollTexts[rollType] or "Ninguno (No hace daño)"
            )
            
            UIDropDownMenu_SetSelectedValue(frame.RollSection.DamageType, spell.damageType or "Físico")
            UIDropDownMenu_SetText(frame.RollSection.DamageType, spell.damageType or "Físico")
        end
    else
        -- Limpiar todo para un hechizo nuevo
        frame.Name:SetText("")
        frame.School:SetText("")
        frame.CastSection.CastTime:SetText("0")
        frame.CastSection.Range:SetText("0")
        frame.CastSection.Cooldown:SetText("0")
        frame.CastSection.ManaCost:SetText("0")
        frame.RollSection.RollDice:SetText("1d6")
        frame.RollSection.RollMod:SetText("0")
        frame.Desc.EditBox:SetText("")
        frame.IconButton.icon:SetTexture("Interface/Icons/inv_misc_questionmark")
        
        -- Limpiar Desplegables
        if frame.RollSection.HitRoll then
            UIDropDownMenu_SetSelectedValue(frame.RollSection.HitRoll, "none")
            UIDropDownMenu_SetText(frame.RollSection.HitRoll, "Ninguno")
        end

        UIDropDownMenu_SetSelectedValue(frame.ChargeSection.ChargeType, "none")
        UIDropDownMenu_SetText(frame.ChargeSection.ChargeType, "Ninguno")
        
        UIDropDownMenu_SetSelectedValue(frame.RollSection.RollType, "none")
        UIDropDownMenu_SetText(frame.RollSection.RollType, "Ninguno")
        
        UIDropDownMenu_SetSelectedValue(frame.RollSection.DamageType, "Físico")
        UIDropDownMenu_SetText(frame.RollSection.DamageType, "Físico")
    end
    
    frame:Show()
end




function Me.SpellEditor_Close()
    DiceMasterSpellEditor:Hide()
    Me.SpellEditor_EditingSpellID = nil
end


function Me.SpellEditor_Save()
    local frame = DiceMasterSpellEditor
    if not frame then return end

    local name = frame.Name:GetText()
    local school = frame.School:GetText()
    local desc = frame.Desc.EditBox:GetText()
    local icon = frame.IconButton.icon:GetTexture()
        or "Interface/Icons/inv_misc_questionmark"

    local castTime = tonumber(frame.CastSection.CastTime:GetText()) or 0
    local range = tonumber(frame.CastSection.Range:GetText()) or 0
    local cooldown = tonumber(frame.CastSection.Cooldown:GetText()) or 0
    local manaCost = tonumber(frame.CastSection.ManaCost:GetText()) or 0

    local rollDice = frame.RollSection.RollDice:GetText()
    local rollMod = frame.RollSection.RollMod:GetText()

    local chargeType = UIDropDownMenu_GetSelectedValue(
        frame.ChargeSection.ChargeType
    ) or "none"

    local rollType = UIDropDownMenu_GetSelectedValue(
        frame.RollSection.RollType
    ) or "none"

    local damageType = UIDropDownMenu_GetSelectedValue(
        frame.RollSection.DamageType
    ) or "Físico"

    local hitRollStat = UIDropDownMenu_GetSelectedValue(
        frame.RollSection.HitRoll
    ) or "none"

    if name == "" then
        print("|cffff0000[DiceMaster]|r The spell must have a name.")
        return
    end

    local spellData = {
        name = name,
        school = school,
        desc = desc,
        icon = icon,
        castTime = castTime,
        range = range,
        cooldown = cooldown,
        manaCost = manaCost,
        chargeType = chargeType,
        rollType = rollType,
        rollDice = rollDice,
        rollMod = rollMod,
        damageType = damageType,
        hitRollStat = hitRollStat,
    }

    if Me.SpellEditor_EditingSpellID then
        Me.Spellbook_UpdateSpell(
            Me.SpellEditor_EditingSpellID,
            spellData
        )
        print("|cff00ff00[DiceMaster]|r Hechizo actualizado.")
    else
        local newSpell = Me.Spellbook_CreateSpell(name, icon, desc)

        if newSpell then
            for k, v in pairs(spellData) do
                newSpell[k] = v
            end

            Me.SpellEditor_EditingSpellID = newSpell.id
        end
    end

    Me.Spellbook_UpdateGrid()

    -- Actualizar el Picker si permanece abierto.
    if DiceMasterSpellbookPicker and DiceMasterSpellbookPicker:IsShown() then
        local searchText = ""

        if DiceMasterSpellbookPicker.searchBox then
            searchText = DiceMasterSpellbookPicker.searchBox:GetText()
        end

        Me.SpellbookPicker_SearchChanged(searchText)
    end

    Me.SpellEditor_Close()
end


function Me.SpellEditor_StatModifiers_OnLoad(self)
    local stats = {
        { text = "Ninguno", value = "none" },
        { text = "Daño de Hechizos", value = "spellDamage" },
        { text = "Sanación de Hechizos", value = "spellHealing" },
        { text = "Salud Máxima", value = "healthMaxBase" },
        { text = "Maná Máximo", value = "manaMaxBase" },
        -- Puedes añadir más estadísticas de tu StatsFrame aquí
    }

    for _, stat in ipairs(stats) do
        local info = UIDropDownMenu_CreateInfo()
        info.text = stat.text
        info.value = stat.value
        info.func = function() 
            UIDropDownMenu_SetSelectedValue(self, stat.value)
            UIDropDownMenu_SetText(self, stat.text)
            -- Guardamos la elección temporalmente
            Me.SpellEditor_SelectedStat = stat.value 
        end
        UIDropDownMenu_AddButton(info)
    end
end

function Me.SpellEditor_DamageType_OnLoad(self)
    local damageTypes = { "Físico", "Fuego", "Frío", "Naturaleza", "Sombra", "Arcano", "Vil", "Luz" }

    for _, dmgType in ipairs(damageTypes) do
        local info = UIDropDownMenu_CreateInfo()
        info.text = dmgType
        info.value = dmgType
        info.func = function() 
            UIDropDownMenu_SetSelectedValue(self, dmgType)
            UIDropDownMenu_SetText(self, dmgType)
            Me.SpellEditor_SelectedDamageType = dmgType -- Guardamos temporalmente
        end
        UIDropDownMenu_AddButton(info)
    end
end

function Me.SpellEditor_HitRoll_OnLoad(self)
    local info = UIDropDownMenu_CreateInfo()
    info.text = "Ninguno (Solo 1d20)"
    info.value = "none"
    info.func = function() 
        UIDropDownMenu_SetSelectedValue(self, "none")
        UIDropDownMenu_SetText(self, "Ninguno")
    end
    UIDropDownMenu_AddButton(info)

    -- Agregar las Habilidades dinámicamente
    if Me.Profile.skills then
        for _, skill in ipairs(Me.Profile.skills) do
            if skill.type ~= "header" then
                info = UIDropDownMenu_CreateInfo()
                info.text = skill.name
                info.value = skill.name
                info.func = function() 
                    UIDropDownMenu_SetSelectedValue(self, skill.name)
                    UIDropDownMenu_SetText(self, skill.name)
                end
                UIDropDownMenu_AddButton(info)
            end
        end
    end
end

-- 1. Función para llenar el desplegable de Cargas
function Me.SpellEditor_ChargeType_OnLoad(self)
    local options = {
        { text = "Ninguno (No consume cargas)", value = "none" },
        { text = "Aumenta 1 carga", value = "gain1" },
        { text = "Aumenta 2 cargas", value = "gain2" },
        { text = "Consume todas las cargas -> Modificador", value = "consume_mod" },
        { text = "Consume todas las cargas -> Cantidad de dados", value = "consume_dice" },
    }

    for _, opt in ipairs(options) do
        local info = UIDropDownMenu_CreateInfo()
        info.text = opt.text
        info.value = opt.value
        info.func = function() 
            UIDropDownMenu_SetSelectedValue(self, opt.value)
            UIDropDownMenu_SetText(self, opt.text)
        end
        UIDropDownMenu_AddButton(info)
    end
end

-- 2. Función para llenar el desplegable de Tipo de Tirada (Daño/Sanación/Armas)
function Me.SpellEditor_RollType_OnLoad(self)
    local options = {
        { text = "Ninguno (No hace daño)", value = "none" },
        { text = "Daño de Hechizo", value = "spell_damage" },
        { text = "Sanación de Hechizo", value = "spell_healing" },
        { text = "Daño de Arma (Mano Derecha)", value = "weapon_right" },
        { text = "Daño de Arma (Mano Izquierda)", value = "weapon_left" },
        { text = "Daño de Armas Dobles", value = "weapon_dual" },
        { text = "Daño de Arma a Dos Manos", value = "weapon_twohand" },
    }

    for _, opt in ipairs(options) do
        local info = UIDropDownMenu_CreateInfo()
        info.text = opt.text
        info.value = opt.value
        info.func = function() 
            UIDropDownMenu_SetSelectedValue(self, opt.value)
            UIDropDownMenu_SetText(self, opt.text)
            
            -- Ocultar/Mostrar campos según la selección
            if opt.value:find("weapon_") then
                DiceMasterSpellEditor.RollSection.RollDice:Hide()
                DiceMasterSpellEditor.RollSection.RollMod:Hide()
            else
                DiceMasterSpellEditor.RollSection.RollDice:Show()
                DiceMasterSpellEditor.RollSection.RollMod:Show()
            end
        end
        UIDropDownMenu_AddButton(info)
    end
end