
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


