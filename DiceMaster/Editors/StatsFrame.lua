local Me = DiceMaster4
local L = LibStub("AceLocale-3.0"):GetLocale("DiceMaster")

Me.StatsFrame_Buttons = {}

function Me.StatsFrame_Update()
        -- Guardado automático de campos editables
        local function SetAutoSave(editBox, saveFunction)
            editBox.lastSavedText = editBox:GetText()

            local function Commit(self)
                local currentText = self:GetText()

                if currentText ~= self.lastSavedText then
                    saveFunction(self)
                    self.lastSavedText = self:GetText()
                end
            end

            editBox:SetScript("OnEnterPressed", function(self)
                Commit(self)
                self:ClearFocus()
            end)

            editBox:SetScript("OnEditFocusLost", Commit)
        end
    local frame = DiceMasterStatsFrame
    if not frame then return end

    -- Inicializar valores base si todavía no existen
    Me.db.profile.healthMaxBase = tonumber(Me.db.profile.healthMaxBase)
        or tonumber(Me.db.profile.healthMax)
        or 10

    Me.db.profile.manaMaxBase = tonumber(Me.db.profile.manaMaxBase)
        or tonumber(Me.db.profile.manaMax)
        or 10

    Me.db.profile.healthMod = tonumber(Me.db.profile.healthMod) or 0
    Me.db.profile.manaMod = tonumber(Me.db.profile.manaMod) or 0

    -- Limpiar
    for _, button in ipairs(Me.StatsFrame_Buttons) do
        button:Hide()
    end
    Me.StatsFrame_Buttons = {}

    local content = frame.ScrollFrame.Content
    content:SetHeight(10)
    
    local currentY = 0

    local function PlaceElement(element, height)
        element:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -currentY)
        currentY = currentY + height
    end

    local function CreateSectionHeader(text)
        local header = content:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        header:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -currentY)
        header:SetPoint("TOPRIGHT", content, "TOPRIGHT", 0, -currentY)
        header:SetJustifyH("CENTER")
        header:SetText("|cFFFFD100" .. text .. "|r")
        table.insert(Me.StatsFrame_Buttons, header)
        currentY = currentY + 25
    end


    -- =========================================================================
    -- 1. GENERAL
    -- =========================================================================
    local generalFrame = CreateFrame("Frame", nil, content, "BackdropTemplate")
    generalFrame:SetSize(280, 100)
    PlaceElement(generalFrame, 100)

    generalFrame:SetBackdrop({
        edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    generalFrame:SetBackdropBorderColor(0.65, 0.48, 0.22, 1)
    table.insert(Me.StatsFrame_Buttons, generalFrame)

    local generalTitle = generalFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    generalTitle:SetPoint("TOP", generalFrame, "TOP", 0, -7)
    generalTitle:SetText("|cFFFFD100" .. L["GENERAL"] .. "|r")



    local function CreateGeneralRow(labelText, baseValue, modValue, onSaveMod, onSaveBase)
    local row = CreateFrame("Frame", nil, generalFrame)
    row:SetSize(270, 20)

    local rowIndex = generalFrame.rowCount or 0
    row:SetPoint("TOPLEFT", generalFrame, "TOPLEFT", 10, -30 - (rowIndex * 22))
    generalFrame.rowCount = rowIndex + 1

    local label = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    label:SetPoint("LEFT", 0, 0)
    label:SetText(labelText)

    local baseBox = CreateFrame("EditBox", nil, row, "InputBoxTemplate")
    baseBox:SetAutoFocus(false)
    baseBox:SetSize(30, 18)
    baseBox:SetPoint("RIGHT", row, "RIGHT", -35, 0)
    baseBox:SetText(baseValue or 10)

    if onSaveBase then
        SetAutoSave(baseBox, function(self)
            local val = tonumber(self:GetText()) or baseValue or 10
            onSaveBase(val)
            self:SetText(tostring(val))
        end)
    end

    local modBox = CreateFrame("EditBox", nil, row, "InputBoxTemplate")
    modBox:SetAutoFocus(false)
    modBox:SetSize(30, 18)
    modBox:SetPoint("LEFT", baseBox, "RIGHT", 3, 0)
    modBox:SetText(modValue or 0)

    SetAutoSave(modBox, function(self)
        local val = tonumber(self:GetText()) or 0
        onSaveMod(val)
        self:SetText(tostring(val))
    end)

    table.insert(Me.StatsFrame_Buttons, row)
end


    CreateGeneralRow(L["HEALTH"],
        Me.db.profile.healthMaxBase or 10,
        Me.db.profile.healthMod or 0,

        -- Guardar modificador
        function(val)
            Me.db.profile.healthMod = val
            Me.db.profile.healthMax = (Me.db.profile.healthMaxBase or 10) + val
            Me.db.profile.health = Me.db.profile.healthMax

            Me.RefreshHealthbarFrame(
                DiceMasterChargesFrame.healthbar,
                Me.db.profile.health,
                Me.db.profile.healthMax,
                Me.db.profile.armor
            )
        end,

        -- Guardar máximo base
        function(val)
            Me.db.profile.healthMaxBase = val
            Me.db.profile.healthMax = val + (Me.db.profile.healthMod or 0)
            Me.db.profile.health = Me.db.profile.healthMax

            Me.RefreshHealthbarFrame(
                DiceMasterChargesFrame.healthbar,
                Me.db.profile.health,
                Me.db.profile.healthMax,
                Me.db.profile.armor
            )
        end
    )

    CreateGeneralRow(L["MANA"],
        Me.db.profile.manaMaxBase or 10,
        Me.db.profile.manaMod or 0,

        -- Guardar modificador
        function(val)
            Me.db.profile.manaMod = val
            Me.db.profile.manaMax = (Me.db.profile.manaMaxBase or 10) + val
            Me.db.profile.mana = Me.db.profile.manaMax

            Me.RefreshManabarFrame(
                DiceMasterChargesFrame.manabar,
                Me.db.profile.mana,
                Me.db.profile.manaMax
            )
        end,

        -- Guardar máximo base
        function(val)
            Me.db.profile.manaMaxBase = val
            Me.db.profile.manaMax = val + (Me.db.profile.manaMod or 0)
            Me.db.profile.mana = Me.db.profile.manaMax

            Me.RefreshManabarFrame(
                DiceMasterChargesFrame.manabar,
                Me.db.profile.mana,
                Me.db.profile.manaMax
            )
        end
    )

    CreateGeneralRow(L["SPEED"], Me.db.profile.speed or 100, Me.db.profile.speedMod or 0,
        function(val)
            Me.db.profile.speedMod = val
        end,
        function(val)
            Me.db.profile.speed = val
        end
    )


    -- =========================================================================
    -- 2. ARMAS
    -- =========================================================================

    local WEAPON_DB = {
        { id = "espada_1m", name = "Espada a una mano", roll = "1D6", damageType = "Cortante" },
        { id = "espada_2m", name = "Espada a dos manos", roll = "1D8", damageType = "Cortante" },
        { id = "maza_1m", name = "Maza a una mano", roll = "1D6", damageType = "Contundente" },
        { id = "maza_2m", name = "Maza a dos manos", roll = "1D8", damageType = "Contundente" },
        { id = "hacha_1m", name = "Hacha a una mano", roll = "1D6", damageType = "Seccionador" },
        { id = "hacha_2m", name = "Hacha a dos manos", roll = "1D8", damageType = "Seccionador" },
        { id = "arco", name = "Arco", roll = "1D6", damageType = "Punzante" },
        { id = "ballesta", name = "Ballesta", roll = "1D6", damageType = "Punzante y Penetrante" },
        { id = "armas_fuego", name = "Armas de fuego", roll = "1D6", damageType = "Punzante y Penetrante" },
        { id = "baston", name = "Bastón", roll = "1D6", damageType = "Incapacitante" },
        { id = "varita", name = "Varita", roll = "1D6", damageType = "Daño mágico" },
        { id = "daga", name = "Daga", roll = "1D4", damageType = "Punzante" },
        { id = "armas_puno", name = "Armas de puño", roll = "1D4", damageType = "Incapacitante/Cortante/Punzante" },
        { id = "armas_asta", name = "Armas de asta", roll = "1D8", damageType = "Incapacitante/Cortante/Punzante" },
        { id = "escudo", name = "Escudo", roll = "1D4", damageType = "Contundente" },
    }

    Me.Profile.weapons = Me.Profile.weapons or {}
    Me.Profile.weaponSlots = math.max(1, math.min(5, Me.Profile.weaponSlots or 2))

    local weaponsFrame = CreateFrame("Frame", nil, content, "BackdropTemplate")
    weaponsFrame:SetSize(280, 0)
    weaponsFrame:SetBackdrop({
        edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    weaponsFrame:SetBackdropBorderColor(0.65, 0.48, 0.22, 1)

    local weaponsTitle = weaponsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    weaponsTitle:SetPoint("TOP", weaponsFrame, "TOP", 0, -7)
    weaponsTitle:SetText("|cFFFFD100" .. L["WEAPONS"] .. "|r")
    table.insert(Me.StatsFrame_Buttons, weaponsFrame)

    local function InitWeaponTypeDropdown(dropdown, weaponIndex, rowFrame)
        local info = UIDropDownMenu_CreateInfo()
        for _, wType in ipairs(WEAPON_DB) do
            info = UIDropDownMenu_CreateInfo()
            info.text = wType.name
            info.value = wType.id
            info.func = function(self)
                local weapon = Me.Profile.weapons[weaponIndex]
                weapon.typeId = wType.id
                weapon.typeName = wType.name
                weapon.roll = wType.roll
                weapon.damageType = wType.damageType
                
                UIDropDownMenu_SetSelectedValue(dropdown, wType.id)
                UIDropDownMenu_SetText(dropdown, wType.name)
                
                rowFrame.rollBox:SetText(wType.roll)
                rowFrame.damageLabel:SetText(wType.damageType)
            end
            UIDropDownMenu_AddButton(info)
        end
    end

    local function InitWeaponHitRollDropdown(dropdown, weaponIndex)
        local info = UIDropDownMenu_CreateInfo()
        
        info.text = "Ninguno"
        info.value = "none"
        info.func = function(self)
            Me.Profile.weapons[weaponIndex].hitStat = "none"
            Me.Profile.weapons[weaponIndex].hitStatText = "Ninguno"
            UIDropDownMenu_SetSelectedValue(dropdown, "none")
            UIDropDownMenu_SetText(dropdown, "Ninguno")
        end
        UIDropDownMenu_AddButton(info)

        if Me.Profile.skills then
            for _, skill in ipairs(Me.Profile.skills) do
                if skill.type ~= "header" and skill.showOnMenu then
                    info = UIDropDownMenu_CreateInfo()
                    info.text = skill.name
                    info.value = skill.name
                    info.func = function(self)
                        Me.Profile.weapons[weaponIndex].hitStat = skill.name
                        Me.Profile.weapons[weaponIndex].hitStatText = skill.name
                        UIDropDownMenu_SetSelectedValue(dropdown, skill.name)
                        UIDropDownMenu_SetText(dropdown, skill.name)
                    end
                    UIDropDownMenu_AddButton(info)
                end
            end
        end
    end

    for i = 1, Me.Profile.weaponSlots do
        local weaponIndex = i
        local weapon = Me.Profile.weapons[i] or {
            name = "Arma " .. i,
            roll = "1d6",
            damageType = "Físico",
            hitStat = "none",
            hitStatText = "Ninguno",
            damageMod = "0",
            damageMultiplier = 1
        }

        weapon.hitStat = weapon.hitStat or "none"
        weapon.hitStatText = weapon.hitStatText or "Ninguno"
        weapon.damageMod = weapon.damageMod or "0" -- NUEVO CAMPO
        weapon.damageMultiplier = tonumber(weapon.damageMultiplier) or 1
        Me.Profile.weapons[weaponIndex] = weapon

        local row = CreateFrame("Frame", nil, weaponsFrame)
        row:SetSize(260, 80)
        row:SetPoint("TOPLEFT", weaponsFrame, "TOPLEFT", 10, -30 - ((weaponIndex - 1) * 82))

        -- ================= FILA 1: Nombre y Equipamiento =================
        local nameBox = CreateFrame("EditBox", nil, row, "InputBoxTemplate")
        nameBox:SetSize(100, 18)
        nameBox:SetPoint("TOPLEFT", row, "TOPLEFT", 0, -2)
        nameBox:SetAutoFocus(false)
        nameBox:SetText(weapon.name or "")
        local function SaveWeaponName(self)
            Me.Profile.weapons[weaponIndex].name = self:GetText()
        end

        SetAutoSave(nameBox, function(self)
            Me.Profile.weapons[weaponIndex].name = self:GetText()
        end)

        nameBox:SetScript("OnEditFocusLost", SaveWeaponName)

        local leftBox = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
        leftBox:SetSize(20, 20)
        leftBox:SetPoint("TOPLEFT", row, "TOPLEFT", 100, -1)
        leftBox:SetChecked(weapon.leftHand or false)
        leftBox:SetScript("OnClick", function(self) Me.Profile.weapons[weaponIndex].leftHand = self:GetChecked() end)
        local leftLabel = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        leftLabel:SetPoint("LEFT", leftBox, "RIGHT", 0, 0)
        leftLabel:SetText("Izq.")

        local rightBox = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
        rightBox:SetSize(20, 20)
        rightBox:SetPoint("TOPLEFT", row, "TOPLEFT", 140, -1)
        rightBox:SetChecked(weapon.rightHand or false)
        rightBox:SetScript("OnClick", function(self) Me.Profile.weapons[weaponIndex].rightHand = self:GetChecked() end)
        local rightLabel = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        rightLabel:SetPoint("LEFT", rightBox, "RIGHT", 0, 0)
        rightLabel:SetText("Der.")

        local twoHandsBox = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
        twoHandsBox:SetSize(20, 20)
        twoHandsBox:SetPoint("TOPLEFT", row, "TOPLEFT", 180, -1)
        twoHandsBox:SetChecked(weapon.twoHands or false)
        twoHandsBox:SetScript("OnClick", function(self) Me.Profile.weapons[weaponIndex].twoHands = self:GetChecked() end)
        local twoHandsLabel = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        twoHandsLabel:SetPoint("LEFT", twoHandsBox, "RIGHT", 0, 0)
        twoHandsLabel:SetText("2M")

        local removeButton = CreateFrame("Button", nil, row, "UIPanelCloseButton")
        removeButton:SetSize(20, 20)
        removeButton:SetPoint("TOPRIGHT", row, "TOPRIGHT", 0, -1)
        if Me.Profile.weaponSlots <= 1 then removeButton:Disable() end
        removeButton:SetScript("OnClick", function()
            if Me.Profile.weaponSlots <= 1 then return end
            table.remove(Me.Profile.weapons, weaponIndex)
            Me.Profile.weaponSlots = Me.Profile.weaponSlots - 1
            Me.StatsFrame_Update()
        end)

        -- ================= FILA 2: Tipo de Arma y Hit Roll =================
        local typeDropdown = CreateFrame("Button", nil, row, "UIDropDownMenuTemplate")
        typeDropdown:SetSize(120, 22)
        typeDropdown:SetPoint("TOPLEFT", row, "TOPLEFT", -15, -24)
        UIDropDownMenu_SetWidth(typeDropdown, 90, 5)
        UIDropDownMenu_Initialize(typeDropdown, function() InitWeaponTypeDropdown(typeDropdown, weaponIndex, row) end)
        
        local initialTypeName = weapon.typeName or "Selecc. Arma"
        UIDropDownMenu_SetSelectedValue(typeDropdown, weapon.typeId or "")
        UIDropDownMenu_SetText(typeDropdown, initialTypeName)

        local hitDropdown = CreateFrame("Button", nil, row, "UIDropDownMenuTemplate")
        hitDropdown:SetSize(120, 22)
        hitDropdown:SetPoint("TOPLEFT", row, "TOPLEFT", 80, -24)
        UIDropDownMenu_SetWidth(hitDropdown, 80, 5)
        UIDropDownMenu_Initialize(hitDropdown, function() InitWeaponHitRollDropdown(hitDropdown, weaponIndex) end)
        
        UIDropDownMenu_SetSelectedValue(hitDropdown, weapon.hitStat)
        UIDropDownMenu_SetText(hitDropdown, weapon.hitStatText)

        -- BOTÓN HIT ROLL (Movido a la derecha)
        local rollHitBtn = CreateFrame("Button", nil, row)
        rollHitBtn:SetSize(16, 16)
        rollHitBtn:SetPoint("TOPRIGHT", row, "TOPRIGHT", -2, -28)
        rollHitBtn:SetNormalTexture("Interface/Buttons/UI-GroupLoot-Dice-Up")
        rollHitBtn:SetPushedTexture("Interface/Buttons/UI-GroupLoot-Dice-Down")
        rollHitBtn:SetHighlightTexture("Interface/Buttons/UI-GroupLoot-Dice-Highlight", "ADD")
        rollHitBtn:SetScript("OnClick", function()

            local bonus = 0
            local statName = Me.Profile.weapons[weaponIndex].hitStat

            if statName and statName ~= "none" and Me.Profile.skills then
                for _, skill in ipairs(Me.Profile.skills) do
                    if skill.name == statName and skill.type ~= "header" then
                        bonus = Me.GetModifiersFromSkillGUID(skill.guid, true)
                        break
                    end
                end
            end

            if statName and statName ~= "none" and Me.Profile.skills then
                for _, skill in ipairs(Me.Profile.skills) do
                    if skill.name == statName and skill.type ~= "header" then
                        bonus = (tonumber(skill.rank) or 0) + (tonumber(skill.tempRank) or 0)
                        break
                    end
                end
            end
            
            local rollString = "1d20"
            if bonus > 0 then rollString = "1d20+" .. bonus end
            
            Me.Roll(rollString, "Prueba de " .. (Me.Profile.weapons[weaponIndex].typeName or "Arma") .. "")
        end)
        rollHitBtn:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText("Tirar Acierto")
            GameTooltip:AddLine("Usa el arma actual con la habilidad seleccionada.", 1, 1, 1)
            GameTooltip:Show()
        end)
        rollHitBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

        -- ================= FILA 3: Dado, Modificador, Tipo de Daño =================
        local rollLabel = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        rollLabel:SetPoint("TOPLEFT", row, "TOPLEFT", 0, -58)
        rollLabel:SetText("Dado:")

        local rollBox = CreateFrame("EditBox", nil, row, "InputBoxTemplate")
        rollBox:SetSize(35, 18)
        rollBox:SetPoint("LEFT", rollLabel, "RIGHT", 5, 0)
        rollBox:SetAutoFocus(false)
        rollBox:SetText(weapon.roll or "")
        SetAutoSave(rollBox, function(self)
            Me.Profile.weapons[weaponIndex].roll = self:GetText()
        end)
        row.rollBox = rollBox

        -- NUEVA CAJA: Modificador de daño (para poner +1, +2, etc.)
        local modBox = CreateFrame("EditBox", nil, row, "InputBoxTemplate")
        modBox:SetSize(25, 18)
        modBox:SetPoint("LEFT", rollBox, "RIGHT", 2, 0)
        modBox:SetAutoFocus(false)
        modBox:SetText(weapon.damageMod or "")
        SetAutoSave(modBox, function(self)
            Me.Profile.weapons[weaponIndex].damageMod = self:GetText()
        end)

        local damageLabel = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        damageLabel:SetPoint("LEFT", multiplierBox, "RIGHT", 5, 0)
        damageLabel:SetText(weapon.damageType or "Físico")
        row.damageLabel = damageLabel

        -- BOTÓN DAÑO (Movido a la derecha)
        local rollDamageBtn = CreateFrame("Button", nil, row)
        rollDamageBtn:SetSize(16, 16)
        rollDamageBtn:SetPoint("TOPRIGHT", row, "TOPRIGHT", -2, -60)
        rollDamageBtn:SetNormalTexture("Interface/Buttons/UI-GroupLoot-Dice-Up")
        rollDamageBtn:SetPushedTexture("Interface/Buttons/UI-GroupLoot-Dice-Down")
        rollDamageBtn:SetHighlightTexture("Interface/Buttons/UI-GroupLoot-Dice-Highlight", "ADD")
        rollDamageBtn:SetScript("OnClick", function()
            local weapon = Me.Profile.weapons[weaponIndex]
            if not weapon then return end

            local dice = weapon.roll or "1D6"
            local dmgType = weapon.damageType or "Físico"

            local multiplier = math.max(1, math.floor(tonumber(weapon.damageMultiplier) or 1))
            local damageMod = tonumber(weapon.damageMod) or 0

            -- Separar cantidad de dados, caras y modificador de la tirada original
            local count, sides, sign, bonus = dice:match(
                "^%s*(%d*)[dD](%d+)%s*([+-]?)%s*(%d*)%s*$"
            )

            if not count then
                print("|cffff0000DiceMaster: formato de dado de daño no válido: " .. dice .. "|r")
                return
            end

            -- Calcular cantidad final de dados
            count = tonumber(count) or 1
            count = count * multiplier

            -- Conservar el modificador original y sumar el modificador del arma
            bonus = tonumber(bonus) or 0

            if sign == "-" then
                bonus = -bonus
            end

            bonus = bonus + damageMod

            -- Construir la tirada definitiva
            local finalDice = tostring(count) .. "D" .. sides

            if bonus > 0 then
                finalDice = finalDice .. "+" .. bonus
            elseif bonus < 0 then
                finalDice = finalDice .. bonus
            end

            Me.Roll(finalDice, "Daño " .. dmgType)
        end)
        rollDamageBtn:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText("Tirar Daño")
            GameTooltip:AddLine("Usa el dado del arma + el modificador.", 1, 1, 1)
            GameTooltip:Show()
        end)
        rollDamageBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

        table.insert(Me.StatsFrame_Buttons, row)
    end

    local hasAddButton = Me.Profile.weaponSlots < 5
    local weaponsFrameHeight = 40 + (Me.Profile.weaponSlots * 82)

    if hasAddButton then
        local addButton = CreateFrame("Button", nil, weaponsFrame, "UIPanelButtonTemplate")
        addButton:SetSize(110, 20)
        addButton:SetPoint("TOPLEFT", weaponsFrame, "TOPLEFT", 10, -30 - (Me.Profile.weaponSlots * 82))
        addButton:SetText(L["ADD_WEAPON"])
        addButton:SetScript("OnClick", function()
            Me.Profile.weaponSlots = Me.Profile.weaponSlots + 1
            Me.StatsFrame_Update()
        end)

        table.insert(Me.StatsFrame_Buttons, addButton)
        weaponsFrameHeight = weaponsFrameHeight + 24
    end

    weaponsFrame:SetHeight(weaponsFrameHeight)
    PlaceElement(weaponsFrame, weaponsFrameHeight + 10)



    -- =========================================================================
    -- 3. MODIFICADORES
    -- =========================================================================

    Me.Profile.damageModifiers = Me.Profile.damageModifiers or {}

    -- Migrar los valores anteriores para no perder la configuración guardada.
    Me.Profile.damageModifiers.spellDamage =
        tonumber(Me.Profile.damageModifiers.spellDamage)
        or tonumber(Me.Profile.spellDamage) or 0

    Me.Profile.damageModifiers.spellHealing =
        tonumber(Me.Profile.damageModifiers.spellHealing)
        or tonumber(Me.Profile.spellHealing) or 0

    local modifiersFrame = CreateFrame("Frame", nil, content, "BackdropTemplate")
    modifiersFrame:SetSize(280, 236)
    PlaceElement(modifiersFrame, 236)

    modifiersFrame:SetBackdrop({
        edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    modifiersFrame:SetBackdropBorderColor(0.65, 0.48, 0.22, 1)

    local modifiersTitle = modifiersFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    modifiersTitle:SetPoint("TOP", 0, -7)
    modifiersTitle:SetText("|cFFFFD100" .. L["MODIFIERS"] .. "|r")

    -- Una única función para todas las filas.
    local function CreateModifierRow(labelText, profileKey, yPos)
        Me.Profile.damageModifiers[profileKey] =
            tonumber(Me.Profile.damageModifiers[profileKey]) or 0

        local label = modifiersFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        label:SetPoint("TOPLEFT", modifiersFrame, "TOPLEFT", 10, yPos)
        label:SetText(labelText)

        local valueBox = CreateFrame("EditBox", nil, modifiersFrame, "InputBoxTemplate")
        valueBox:SetSize(45, 18)
        valueBox:SetPoint("TOPRIGHT", modifiersFrame, "TOPRIGHT", -12, yPos)
        valueBox:SetAutoFocus(false)
        valueBox:SetNumeric(true)
        valueBox:SetText(tostring(Me.Profile.damageModifiers[profileKey]))

        SetAutoSave(valueBox, function(self)
            local value = tonumber(self:GetText()) or 0
            Me.Profile.damageModifiers[profileKey] = value
            self:SetText(tostring(value))
        end)

        valueBox:SetScript("OnEscapePressed", function(self)
            self:SetText(tostring(Me.Profile.damageModifiers[profileKey]))
            self.lastSavedText = self:GetText()
            self:ClearFocus()
        end)
    end

    -- Todas las entradas comparten la misma tabla y distribución.
    local modifierRows = {
        { L["SPELL_DAMAGE"], "spellDamage" },
        { L["SPELL_HEALING"], "spellHealing" },
        { L["PHYSICAL_DAMAGE"], "Físico" },
        { L["FIRE_DAMAGE"], "Fuego" },
        { L["FROST_DAMAGE"], "Frío" },
        { L["NATURE_DAMAGE"], "Naturaleza" },
        { L["SHADOW_DAMAGE"], "Sombra" },
        { L["ARCANE_DAMAGE"], "Arcano" },
        { L["FEL_DAMAGE"], "Vil" },
        { L["HOLY_DAMAGE"], "Luz" },
    }

    local yPos = -25

    for _, modifier in ipairs(modifierRows) do
        CreateModifierRow(modifier[1], modifier[2], yPos)
        yPos = yPos - 19
    end

    table.insert(Me.StatsFrame_Buttons, modifiersFrame)

    -- =========================================================================
    -- 4. RESISTENCIAS
    -- =========================================================================
    local resistancesFrame = CreateFrame("Frame", nil, content, "BackdropTemplate")
    resistancesFrame:SetSize(280, 200)
    
    -- Forzamos un salto extra para que no se superponga con Modificadores.
    -- Le sumamos 10 píxeles de margen extra.
    PlaceElement(resistancesFrame, 210) 
    resistancesFrame:SetBackdrop({
        edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    resistancesFrame:SetBackdropBorderColor(0.65, 0.48, 0.22, 1)

    local resistancesTitle = resistancesFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    resistancesTitle:SetPoint("TOP", 0, -7)
    resistancesTitle:SetText("|cFFFFD100RESISTENCIAS|r")

    Me.Profile.resistances = Me.Profile.resistances or {}
    local resTypes = { "Físico", "Fuego", "Frío", "Naturaleza", "Sombra", "Arcano", "Vil", "Luz" }
    local yPos = 55
    for _, res in ipairs(resTypes) do
        local label = resistancesFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        label:SetPoint("LEFT", resistancesFrame, "LEFT", 10, yPos)
        label:SetText(res .. ":")
        
        local valueBox = CreateFrame("EditBox", nil, resistancesFrame, "InputBoxTemplate")
        valueBox:SetAutoFocus(false)
        valueBox:SetSize(45, 18)
        valueBox:SetPoint("RIGHT", resistancesFrame, "RIGHT", -12, yPos)
        Me.Profile.resistances[res] = tonumber(Me.Profile.resistances[res]) or 0
        valueBox:SetAutoFocus(false)
        valueBox:SetNumeric(true)
        valueBox:SetText(tostring(Me.Profile.resistances[res]))

        SetAutoSave(valueBox, function(self)
            local value = tonumber(self:GetText()) or 0
            Me.Profile.resistances[res] = value
            self:SetText(tostring(value))
        end)

        valueBox:SetScript("OnEscapePressed", function(self)
            self:SetText(tostring(Me.Profile.resistances[res]))
            self.lastSavedText = self:GetText()
            self:ClearFocus()
        end)
        
        yPos = yPos - 20
    end
    table.insert(Me.StatsFrame_Buttons, resistancesFrame)

    -- =========================================================================
    -- 5. HABILIDADES
    -- =========================================================================

    Me.Profile.skills = Me.Profile.skills or {}

    local skillsFrame = CreateFrame("Frame", nil, content, "BackdropTemplate")
    skillsFrame:SetSize(280, 100)

    skillsFrame:SetBackdrop({
        edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    skillsFrame:SetBackdropBorderColor(0.65, 0.48, 0.22, 1)

    local skillsTitle = skillsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    skillsTitle:SetPoint("TOP", skillsFrame, "TOP", 0, -7)
    skillsTitle:SetText("|cFFFFD100" .. (L["SKILLS"] or "HABILIDADES") .. "|r")

    table.insert(Me.StatsFrame_Buttons, skillsFrame)

    Me.Profile.skills = Me.Profile.skills or {}
    for i = 1, #Me.Profile.skills do
        local skillIndex = i
        local skill = Me.Profile.skills[i]
        local row = CreateFrame("Frame", nil, skillsFrame)
        row:SetSize(260, 20)

        local rowIndex = i - 1
        row:SetPoint(
            "TOPLEFT",
            skillsFrame,
            "TOPLEFT",
            10,
            -30 - (rowIndex * 22)
        )

        if skill.type == "header" then
            local headerLabel = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            headerLabel:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
            headerLabel:SetPoint("TOPRIGHT", row, "TOPRIGHT", 0, 0)
            headerLabel:SetJustifyH("CENTER")
            headerLabel:SetText("|cFFFFD100" .. skill.name .. "|r")
        else
            local label = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            label:SetPoint("LEFT", 0, 0)

            local effectiveRank = Me.GetModifiersFromSkillGUID(skill.guid, true)
            label:SetText(skill.name)

            local readOnlyBox = CreateFrame("EditBox", nil, row, "InputBoxTemplate")
            readOnlyBox:SetSize(25, 18)
            readOnlyBox:SetPoint("RIGHT", row, "RIGHT", -55, 0)
            local effectiveRank = Me.GetModifiersFromSkillGUID(skill.guid, true)
            readOnlyBox:SetText(effectiveRank)
            readOnlyBox:SetAutoFocus(false)
            readOnlyBox:SetEnabled(false)
            readOnlyBox:SetTextColor(0.5, 0.5, 0.5)

            local editBox = CreateFrame("EditBox", nil, row, "InputBoxTemplate")
            editBox:SetSize(25, 18)
            editBox:SetPoint("RIGHT", row, "RIGHT", -10, 0)
            editBox:SetAutoFocus(false)
            editBox:SetText(skill.tempRank or 0)
            SetAutoSave(editBox, function(self)
                local value = tonumber(self:GetText()) or 0
                Me.Profile.skills[skillIndex].tempRank = value
                self:SetText(tostring(value))
            end)
        end
        table.insert(Me.StatsFrame_Buttons, row)
    end

    -- Ajustar la altura final del content
    local skillsFrameHeight = 40 + (#Me.Profile.skills * 22)
    skillsFrame:SetHeight(skillsFrameHeight)
    PlaceElement(skillsFrame, skillsFrameHeight + 10)
    content:SetHeight(math.max(currentY, 10))
end