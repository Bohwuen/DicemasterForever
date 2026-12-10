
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

function Me.SpellDB_GetNextId()
    DiceMasterSpellDB = DiceMasterSpellDB or {}
    DiceMasterSpellDB.spells = DiceMasterSpellDB.spells or {}

    local id = 1

    while DiceMasterSpellDB.spells[id] do
        id = id + 1
    end

    DiceMasterSpellDB.nextId = id + 1

    return id
end
