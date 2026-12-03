-------------------------------------------------------------------------------
-- Dice Master (C) 2023 <The League of Lordaeron> - Moon Guard
-------------------------------------------------------------------------------

--
-- Event hooks.
--

-------------------------------------------------------------------------------
local Me = DiceMaster4

local eventMap = { }

-------------------------------------------------------------------------------
-- When the player changes their target.
--
function eventMap.PLAYER_TARGET_CHANGED()
    -- Limpiamos el nombre del target
    local name = Me.GetCleanPlayerName(UnitName("target"))
    
    if not name or name == "" then
        Me.Inspect_Open(nil)
        return
    end
    
    -- Solo si el target es un jugador (comprobación flexible)
    -- En Forever, UnitIsPlayer falla con apellidos, así que usamos UnitIsConnected
    if not UnitIsConnected("target") then
        Me.Inspect_Open(nil)
        return
    end
    
    -- Intentamos abrir la inspección con el nombre limpio
    Me.Inspect_Open(name)
end

-------------------------------------------------------------------------------
function Me:OnEvent( event, ... )
	
	if eventMap[event] then
		eventMap[event](...)
	end
	
end

-------------------------------------------------------------------------------
function Me.Events_Init()
	
	-- Register remaining events
	for k,_ in pairs( eventMap ) do
		Me:RegisterEvent( k, "OnEvent" )
	end
end
