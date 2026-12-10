local Me = DiceMaster4
local L = LibStub("AceLocale-3.0"):GetLocale("DiceMaster")

Me.SpellEditor_EditingSpellID = nil

function Me.SpellEditor_Open( spellID )
    local frame = DiceMasterSpellEditor
    if not frame then return end
    
    Me.SpellEditor_EditingSpellID = spellID
    
    -- Actualizar títulos traducidos (accediendo directamente a frame)
    frame.headerText:SetText(L["Spell Editor"])
    frame.Name.Title:SetText(L["Name"])
    frame.School.Title:SetText(L["School"])
    frame.CastTime.Title:SetText(L["Cast Time (s)"])
    frame.Range.Title:SetText(L["Range (m)"])
    frame.Cooldown.Title:SetText(L["Cooldown (s)"])
    frame.ManaCost.Title:SetText(L["Mana Cost"])
    frame.TitleCharges:SetText(L["Effect on Charges"])
    frame.TitleHitRoll:SetText(L["Hit Roll (Acierto)"])
    frame.TitleRollType:SetText(L["Roll Type"])
    frame.RollDice.Title:SetText(L["Dice"])
    frame.RollMod.Title:SetText(L["Mod"])
    frame.WeaponMultiplier.Title:SetText("Multiplicador")
    frame.WeaponMod.Title:SetText(L["Adicional Mod"])
    frame.TitleDamageType:SetText(L["Damage Type"])
    frame.Desc.Title:SetText(L["Description"])
    frame.SaveButton:SetText(L["Save"])
    frame.CloseButton:SetText(L["Close"])
    
    if frame.IconButton and Me.Profile.spellIcon then
        frame.IconButton.icon:SetTexture(Me.Profile.spellIcon)
    end
    
    if spellID then
        local spell = Me.Spellbook_GetSpell(spellID)
        if spell then
            frame.Name:SetText(spell.name or "")
            frame.School:SetText(spell.school or "")
            frame.CastTime:SetText(tostring(spell.castTime or 0))
            frame.Range:SetText(tostring(spell.range or 0))
            frame.Cooldown:SetText(tostring(spell.cooldown or 0))
            frame.ManaCost:SetText(tostring(spell.manaCost or 0))
            
            frame.RollDice:SetText(spell.rollDice or "1d6")
            frame.RollMod:SetText(spell.rollMod or "0")

            frame.WeaponMultiplier:SetText(tostring(spell.weaponMultiplier or 1))
            frame.WeaponMod:SetText(tostring(spell.weaponMod or 0))
                        
            frame.Desc.EditBox:SetText(spell.desc or "")
            
            if spell.icon then
                frame.IconButton.icon:SetTexture(spell.icon)
            else
                frame.IconButton.icon:SetTexture("Interface/Icons/inv_misc_questionmark")
            end
            
            -- Cargar Desplegables
            if frame.HitRoll then
                local hitStat = spell.hitRollStat or "none"
                UIDropDownMenu_SetSelectedValue(frame.HitRoll, hitStat)
                UIDropDownMenu_SetText(frame.HitRoll, hitStat == "none" and L["None"] or hitStat)
            end

            local chargeType = spell.chargeType or "none"
            UIDropDownMenu_SetSelectedValue(frame.ChargeType, chargeType)

            local chargeTexts = {
                none = L["None (No consume charges)"],
                gain1 = L["Gain 1 charge"],
                gain2 = L["Gain 2 charges"],
                consume_mod = L["Consume all charges -> Modifier"],
                consume_dice = L["Consume all charges -> Dice count"],
            }

            UIDropDownMenu_SetText(frame.ChargeType, chargeTexts[chargeType] or L["None (No consume charges)"])
            
            local rollType = spell.rollType or "none"
            UIDropDownMenu_SetSelectedValue(frame.RollType, rollType)

            local rollTexts = {
                none = L["None (No damage)"],
                spell_damage = L["Spell Damage"],
                spell_healing = L["Spell Healing"],
                weapon_right = L["Weapon Damage (Right Hand)"],
                weapon_left = L["Weapon Damage (Left Hand)"],
                weapon_dual = L["Dual Wield Damage"],
                weapon_twohand = L["Two-Handed Weapon Damage"],
            }

            UIDropDownMenu_SetText(frame.RollType, rollTexts[rollType] or L["None (No damage)"])
            local isWeaponRoll = rollType:find("weapon_", 1, true) ~= nil
                if isWeaponRoll then
                    frame.RollDice:Hide()
                    frame.RollMod:Hide()
                    frame.WeaponMultiplier:Show()
                    frame.WeaponMod:Show()
                else
                    frame.RollDice:Show()
                    frame.RollMod:Show()
                    frame.WeaponMultiplier:Hide()
                    frame.WeaponMod:Hide()
                end
            UIDropDownMenu_SetSelectedValue(frame.DamageType, spell.damageType or "Físico")
            UIDropDownMenu_SetText(frame.DamageType, spell.damageType or "Físico")
        end
    else
        -- Limpiar todo para un hechizo nuevo
        frame.Name:SetText("")
        frame.School:SetText("")
        frame.CastTime:SetText("0")
        frame.Range:SetText("0")
        frame.Cooldown:SetText("0")
        frame.ManaCost:SetText("0")
        frame.RollDice:SetText("1d6")
        frame.RollMod:SetText("0")
        frame.WeaponMultiplier:SetText("1")
        frame.WeaponMod:SetText("0")

        frame.RollDice:Show()
        frame.RollMod:Show()
        frame.WeaponMultiplier:Hide()
        frame.WeaponMod:Hide()
        frame.Desc.EditBox:SetText("")
        frame.IconButton.icon:SetTexture("Interface/Icons/inv_misc_questionmark")
        
        if frame.HitRoll then
            UIDropDownMenu_SetSelectedValue(frame.HitRoll, "none")
            UIDropDownMenu_SetText(frame.HitRoll, L["None"])
        end

        UIDropDownMenu_SetSelectedValue(frame.ChargeType, "none")
        UIDropDownMenu_SetText(frame.ChargeType, L["None (No consume charges)"])
        
        UIDropDownMenu_SetSelectedValue(frame.RollType, "none")
        UIDropDownMenu_SetText(frame.RollType, L["None (No damage)"])
        
        UIDropDownMenu_SetSelectedValue(frame.DamageType, "Físico")
        UIDropDownMenu_SetText(frame.DamageType, "Físico")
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

    local castTime = tonumber(frame.CastTime:GetText()) or 0
    local range = tonumber(frame.Range:GetText()) or 0
    local cooldown = tonumber(frame.Cooldown:GetText()) or 0
    local manaCost = tonumber(frame.ManaCost:GetText()) or 0

    local rollDice = frame.RollDice:GetText()
    local rollMod = frame.RollMod:GetText()
    local weaponMultiplier = math.max(1, tonumber(frame.WeaponMultiplier:GetText()) or 1)
    local weaponMod = tonumber(frame.WeaponMod:GetText()) or 0

    local chargeType = UIDropDownMenu_GetSelectedValue(frame.ChargeType) or "none"
    local rollType = UIDropDownMenu_GetSelectedValue(frame.RollType) or "none"
    local damageType = UIDropDownMenu_GetSelectedValue(frame.DamageType) or "Físico"
    local hitRollStat = UIDropDownMenu_GetSelectedValue(frame.HitRoll) or "none"

    if name == "" then
        print("|cffff0000[DiceMaster]|r " .. L["The spell must have a name."])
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
        weaponMultiplier = weaponMultiplier,
        weaponMod = weaponMod,
        damageType = damageType,
        hitRollStat = hitRollStat,
    }

    if Me.SpellEditor_EditingSpellID then
        Me.Spellbook_UpdateSpell(Me.SpellEditor_EditingSpellID, spellData)
        print("|cff00ff00[DiceMaster]|r " .. L["Spell updated."])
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
        { text = L["None"], value = "none" },
        { text = L["Spell Damage"], value = "spellDamage" },
        { text = L["Spell Healing"], value = "spellHealing" },
        { text = L["Maximum Health"], value = "healthMaxBase" },
        { text = L["Maximum Mana"], value = "manaMaxBase" },
    }

    for _, stat in ipairs(stats) do
        local info = UIDropDownMenu_CreateInfo()
        info.text = stat.text
        info.value = stat.value
        info.func = function() 
            UIDropDownMenu_SetSelectedValue(self, stat.value)
            UIDropDownMenu_SetText(self, stat.text)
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
            Me.SpellEditor_SelectedDamageType = dmgType
        end
        UIDropDownMenu_AddButton(info)
    end
end

function Me.SpellEditor_HitRoll_OnLoad(self)
    local info = UIDropDownMenu_CreateInfo()
    info.text = L["None (Only 1d20)"]
    info.value = "none"
    info.func = function() 
        UIDropDownMenu_SetSelectedValue(self, "none")
        UIDropDownMenu_SetText(self, L["None"])
    end
    UIDropDownMenu_AddButton(info)

    if Me.Profile.skills then
        for _, skill in ipairs(Me.Profile.skills) do
            if skill.type ~= "header" and skill.showOnMenu then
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

function Me.SpellEditor_ChargeType_OnLoad(self)
    local options = {
        { text = L["None (No consume charges)"], value = "none" },
        { text = L["Gain 1 charge"], value = "gain1" },
        { text = L["Gain 2 charges"], value = "gain2" },
        { text = L["Consume all charges -> Modifier"], value = "consume_mod" },
        { text = L["Consume all charges -> Dice count"], value = "consume_dice" },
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

function Me.SpellEditor_RollType_OnLoad(self)
    local options = {
        { text = L["None (No damage)"], value = "none" },
        { text = L["Spell Damage"], value = "spell_damage" },
        { text = L["Spell Healing"], value = "spell_healing" },
        { text = L["Weapon Damage (Right Hand)"], value = "weapon_right" },
        { text = L["Weapon Damage (Left Hand)"], value = "weapon_left" },
        { text = L["Dual Wield Damage"], value = "weapon_dual" },
        { text = L["Two-Handed Weapon Damage"], value = "weapon_twohand" },
    }

    for _, opt in ipairs(options) do
        local info = UIDropDownMenu_CreateInfo()
        info.text = opt.text
        info.value = opt.value
        info.func = function() 
            UIDropDownMenu_SetSelectedValue(self, opt.value)
            UIDropDownMenu_SetText(self, opt.text)
            
            local frame = DiceMasterSpellEditor

            if opt.value:find("weapon_", 1, true) then
                frame.RollDice:Hide()
                frame.RollMod:Hide()

                frame.WeaponMultiplier:Show()
                frame.WeaponMod:Show()
            else
                frame.RollDice:Show()
                frame.RollMod:Show()

                frame.WeaponMultiplier:Hide()
                frame.WeaponMod:Hide()
            end
        end
        UIDropDownMenu_AddButton(info)
    end
end