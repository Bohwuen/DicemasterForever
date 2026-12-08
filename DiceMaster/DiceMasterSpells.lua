
-- =========================================================================
-- DICEMASTER SPELL DATABASE
-- Biblioteca global de hechizos, independiente de los perfiles.
-- =========================================================================

DiceMasterSpellDB = DiceMasterSpellDB or {}

local Me = DiceMaster4

function Me.SpellDB_Init()
    DiceMasterSpellDB.spells = DiceMasterSpellDB.spells or {}
    DiceMasterSpellDB.nextId = DiceMasterSpellDB.nextId or 1
end


-- =========================================================================
-- MIGRACIÓN DE HECHIZOS DESDE LOS PERFILES ANTIGUOS
-- =========================================================================

function Me.SpellDB_Migrate()
    if not Me.db or not Me.db.profiles then
        return
    end

    local migrated = 0

    for profileName, profileData in pairs(Me.db.profiles) do
        local oldSpellbook = profileData.spellbook

        if oldSpellbook then
            for key, spell in pairs(oldSpellbook) do
                if type(key) == "number" and type(spell) == "table" then

                    -- Comprobar si ya existe este hechizo
                    -- procedente del mismo perfil e identificador.
                    local alreadyExists = false

                    for _, existingSpell in pairs(DiceMasterSpellDB.spells) do
                        if existingSpell._migrationSource
                            and existingSpell._migrationSource.profile == profileName
                            and existingSpell._migrationSource.id == key then
                            alreadyExists = true
                            break
                        end
                    end

                    if not alreadyExists then
                        local newSpell = {}

                        for field, value in pairs(spell) do
                            newSpell[field] = value
                        end

                        local newID = DiceMasterSpellDB.nextId

                        newSpell.id = newID
                        newSpell._migrationSource = {
                            profile = profileName,
                            id = key,
                        }

                        DiceMasterSpellDB.spells[newID] = newSpell
                        DiceMasterSpellDB.nextId = newID + 1

                        migrated = migrated + 1
                    end
                end
            end
        end
    end

    print("|cff00ff00DiceMaster:|r Hechizos migrados: " .. migrated)
end



-- =========================================================================
-- LIMPIEZA DE LOS SPELLBOOK ANTIGUOS
-- =========================================================================

function Me.SpellDB_CleanupOldData()
    if not Me.db or not Me.db.profiles then
        return
    end

    for profileName, profileData in pairs(Me.db.profiles) do
        local oldSpellbook = profileData.spellbook

        if oldSpellbook then
            local allMigrated = true

            -- Comprobar únicamente las definiciones de hechizos.
            for key, spell in pairs(oldSpellbook) do
                if type(key) == "number" and type(spell) == "table" then
                    local found = false

                    for _, newSpell in pairs(DiceMasterSpellDB.spells) do
                        if newSpell._migrationSource
                            and newSpell._migrationSource.profile == profileName
                            and newSpell._migrationSource.id == key then
                            found = true
                            break
                        end
                    end

                    if not found then
                        allMigrated = false
                        break
                    end
                end
            end

            if allMigrated then
                -- Conservar las páginas y eliminar las definiciones antiguas.
                profileData.spellbook = {
                    pages = oldSpellbook.pages or { {} },
                }

                print("|cff00ff00DiceMaster:|r Hechizos antiguos limpiados: " .. profileName)
            else
                print("|cffff0000DiceMaster:|r Migración incompleta: " .. profileName)
            end
        end
    end
end

