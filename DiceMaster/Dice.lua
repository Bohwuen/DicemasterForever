-------------------------------------------------------------------------------
-- Dice Master (C) 2023 <The League of Lordaeron> - Moon Guard
-------------------------------------------------------------------------------

--
-- Dice rolling code.
--

-------------------------------------------------------------------------------
local Me = DiceMaster4 

local L = LibStub("AceLocale-3.0"):GetLocale("DiceMaster")

local ROLL_TIMEOUT = 1.5   -- timeout before printing rolls normally
local CLEAN_TIME   = 5     -- timeout before we throw data away

-- Patrón universal agnóstico al idioma.
-- Captura: 1) Nombre (cualquier cosa), 2) Roll, 3) Min, 4) Max.
SYSTEM_ROLL_PATTERN = "^(.-)%s*(%d+)%s*%((%d+)%-(%d+)%)"

local doingDiceMasterRoll = false

local playerServerRolls = {}  --    (\_/)
local playerRollInfo    = {}  --   (='.'=)
local playerCleanTime   = {}  --   (")_(")

-------------------------------------------------------------------------------
-- Sanitizador central de nombres para WoW: Forever.
-------------------------------------------------------------------------------
function Me.GetCleanPlayerName( name )
    -- 1. GUARDIÁN PARA FOREVER: Si el valor es secreto, no podemos tocarlo.
    --    Devolvemos nil para que el addon ignore esta inspección.
    if issecretvalue and issecretvalue(name) then
        return nil
    end

    if type( name ) ~= "string" or name == "" then return nil end
    
    name = name:gsub( "|c%x%x%x%x%x%x%x%x", "" ):gsub( "|r", "" )
    
    -- Cortar en las frases del sistema de Forever
    name = name:match("^(.-)%s+tira%s+los%s+dados") or 
           name:match("^(.-)%s+obtiene") or 
           name:match("^(.-)%s+rolls") or 
           name

    name = name:gsub( "^%s+", "" ):gsub( "%s+$", "" )
    if name == "" then return nil end

    if name:find( " " ) and not name:find( "%-" ) then
        return name
    end

    if name:find( "%-" ) then
        local parts = {}
        for p in name:gmatch( "[^%-]+" ) do
            p = p:gsub( "^%s+", "" ):gsub( "%s+$", "" )
            if p ~= "" then parts[#parts+1] = p end
        end
        if #parts >= 3 then
            return parts[1] .. " " .. parts[2]
        elseif #parts == 2 then
            return parts[1] .. " " .. parts[2]
        elseif #parts == 1 then
            return parts[1]
        end
    end

    return name
end

-- Nombre completo del jugador local, normalizado.
function Me.GetPlayerFullName()
    local n, a = UnitFullName( "player" )
    if not n then return nil end
    return Me.GetCleanPlayerName( n .. ( a and ( " " .. a ) or "" ) )
end

-- Compara dos nombres normalizados.
function Me.IsSamePlayer( a, b )
    a, b = Me.GetCleanPlayerName( a ), Me.GetCleanPlayerName( b )
    if not a or not b then return false end
    return a == b
end

-------------------------------------------------------------------------------
-- Print a system message to chat.
-------------------------------------------------------------------------------
local function PrintSystemMessage( msg )
	local info = ChatTypeInfo["SYSTEM"]
	for i = 1, NUM_CHAT_WINDOWS do
		local frame = _G["ChatFrame" .. i]
		if frame then
			local registered = {GetChatWindowMessages(i)}
			for _,v in ipairs(registered) do
				if v == "SYSTEM" then
					frame:AddMessage( msg, info.r, info.g, info.b )
					break
				end
			end
		end
	end
end

-------------------------------------------------------------------------------
-- Format a dice type. e.g. "1D20+3"
-------------------------------------------------------------------------------
function Me.FormatDiceType( count, sides, mod )
	local dice = "D" .. sides;
	if count ~= 1 then
		dice = count .. dice
	end
	if mod > 0 then
		dice = dice .. "+" .. mod
	elseif mod < 0 then
		dice = dice .. mod
	end
	return dice
end

-------------------------------------------------------------------------------
-- Format a dice string. e.g. 1, 20, 3
-------------------------------------------------------------------------------
function Me.FormatDiceString( dice, modifier )
	if type( dice ) ~= "string" then return end
	local count, sides, modtype, mod = dice:match("^%s*(%d*)[dD](%d+)([+-]?)(%d*)%s*$")
	if not count or not sides then return end
	count    = count    == "" and 1 or tonumber(count)
	sides    = sides    == "" and 20 or tonumber(sides)
	modtype  = modtype  == "" and "+" or modtype
	mod      = mod      == "" and 0 or tonumber(mod)
	if modtype == "-" then mod = -mod end
	if modifier then
		if Me.db.global.enableD10 then
			count = count + modifier - 1
			else	
				mod = mod + modifier
		end
	end
	if Me.PermittedUse() and mod > 10 then mod = 10 end
	return Me.FormatDiceType( count, sides, mod )
end

-------------------------------------------------------------------------------
-- Colorizes a number if it's the minimum or maximum amount.
-------------------------------------------------------------------------------
local function ColoredRoll( roll, min, max )
	if max == nil then max = min; min = 1 end
	if min == 1 and max < 10 then return roll, "" end
	if roll == min then return "|cffff0000" .. roll .. "|r", "_CRITICAL_FAILURE" end
	if roll == max then return "|cff00ff00" .. roll .. "|r", "_CRITICAL_SUCCESS" end
	return roll, ""
end

-------------------------------------------------------------------------------
-- Version 2 with natural amounts and color codes for crits.
-------------------------------------------------------------------------------
local function FormatDiceMasterRoll_v2( name, you, count, sides, mod, rolls, rollType, logRoll )
	local sum = 0
	for k,v in pairs( rolls ) do sum = sum + v end
	
	if logRoll then
		if you then name = Me.GetPlayerFullName() end
		Me.OnRollMessage( name, you, count, sides, mod, sum, rollType )
	end
	
	local rollstring = ""
	local rollquality = 0;
	if count == 1 then
		rollstring, rollquality = ColoredRoll( sum + mod, 1 + mod, sides + mod )
		if sides >= 10 and (sum+mod == sides+mod or sum+mod == 1+mod) then
			rollstring = rollstring .. "!"
		end
	else
		rollstring, rollquality = ColoredRoll( rolls[1], sides )
		for i = 2,count do
			if i == count then
				if count > 2 then
					rollstring = rollstring .. L[", and "] .. ColoredRoll( rolls[i], sides )				
				else
					rollstring = rollstring .. L[" and "] .. ColoredRoll( rolls[i], sides )
				end
			else
				rollstring = rollstring .. L[", "] .. ColoredRoll( rolls[i], sides )
			end
		end
		rollstring = rollstring .. L[" = "] .. sum + mod		
	end
	
	local dice = Me.FormatDiceType( count, sides, mod )
	rollstring = rollstring .. " (" .. dice .. ")"
	
	if not you then
		if rollType then
			if UnitIsGroupLeader(name, LE_PARTY_CATEGORY_HOME) then
				Me.SecretEditor_OnEvent( "DM_ROLL", rollType )
				Me.SecretEditor_OnEvent( "DM_ROLL"..rollquality, rollType )
			end
			Me.SecretEditor_OnEvent( "ROLL", rollType )
			Me.SecretEditor_OnEvent( "ROLL"..rollquality, rollType )
			return L["(%s) %s rolls %s"]:format( rollType, name, rollstring )
		end
		return L["%s rolls %s"]:format( name, rollstring )
	else
		if rollType then
			Me.SecretEditor_OnEvent( "ROLL", rollType )
			Me.SecretEditor_OnEvent( "ROLL"..rollquality, rollType )
			Me.SecretEditor_OnEvent( "PLAYER_ROLL", rollType )
			Me.SecretEditor_OnEvent( "PLAYER_ROLL"..rollquality, rollType )
			return L["(%s) You roll %s"]:format( rollType, rollstring )
		end
		return L["You roll %s"]:format( rollstring )
	end
end

local function FormatDiceMasterRoll( name, you, count, sides, mod, rolls, rollType, logRoll )
	return FormatDiceMasterRoll_v2( name, you, count, sides, mod, rolls, rollType, logRoll )
end

-------------------------------------------------------------------------------
-- Format and print a Dice Master roll.
-------------------------------------------------------------------------------
local function PrintDiceMasterRoll( name, count, sides, mod, rolls, rollType, broadcast )
    local is_self = Me.IsSamePlayer( name, Me.GetPlayerFullName() )
	
	if IsInGroup() or not is_self then
		local msg = FormatDiceMasterRoll( name, false, count, sides, mod, rolls, rollType, true )
		PrintSystemMessage( msg )
		Me:SendMessage( "DiceMaster4_Roll", name, msg )
	else
		local msg = FormatDiceMasterRoll( name, true, count, sides, mod, rolls, rollType, true )
		PrintSystemMessage( msg )
		Me:SendMessage( "DiceMaster4_Roll", name, msg )
	end 
end

-------------------------------------------------------------------------------
-- Print a vanilla roll.
-------------------------------------------------------------------------------
local function PrintRoll( data )
	if data.handled then return end
	data.handled = true
	
	local msg = string.format( RANDOM_ROLL_RESULT, data.name, data.roll, data.min, data.max )
	PrintSystemMessage( msg )
	Me:SendMessage( "DiceMaster4_Roll", data.name, msg )
	Me.OnVanillaRollMessage( data.name, data.roll, data.min, data.max ) 
end

-------------------------------------------------------------------------------
-- Purge anything that's gotten too old in a player roll data table.
-------------------------------------------------------------------------------
local function CleanRollTable( t )
	if not t then return end
	local time = GetTime()
	while t[1] and time > t[1].time + CLEAN_TIME do
		table.remove( t, 1 )
	end
end

-------------------------------------------------------------------------------
-- Scan through roll data and see if we have a match between addon roll hints
-------------------------------------------------------------------------------
local function CheckRolls( name )
    local rollInfo    = playerRollInfo[name]
    local serverRolls = playerServerRolls[name]
    
    CleanRollTable( rollInfo  )
    CleanRollTable( serverRolls )
    
    if not rollInfo or not rollInfo[1] then return end
    if not serverRolls or not serverRolls[1] then return end
     
    while rollInfo[1] do
        local r = rollInfo[1]
        local rolls = {} 
        
        for i = 1, r.count do
            if not serverRolls[i] then return end 
            
            local sRoll = tonumber(serverRolls[i].roll) or 0
            local sMin  = tonumber(serverRolls[i].min) or 0
            local sMax  = tonumber(serverRolls[i].max) or 0
            local rMin  = tonumber(r.min) or 0
            local rMax  = tonumber(r.max) or 0
            
            table.insert( rolls, sRoll )
            
            if sMin ~= rMin or sMax ~= rMax then
                for i2 = 1, i do
                    PrintRoll( serverRolls[1] )
                    table.remove( serverRolls, 1 )
                end
                rolls = nil
                break 
            end
        end
        
        if rolls then
            if r.v then
                PrintRoll( serverRolls[1] )
                table.remove( serverRolls, 1 )
                table.remove( rollInfo, 1 )
            else
                for i = 1, r.count do
                    serverRolls[1].handled = true
                    table.remove( serverRolls, 1 )
                end
                table.remove( rollInfo, 1 )
                
                local mod = tonumber(r.mod) or 0
                local sides = tonumber(r.max) or 20

                if r.unit then
                    PrintDiceMasterRoll( r.unit, r.count, sides, mod, rolls, r.type, true )
                else
                    PrintDiceMasterRoll( name, r.count, sides, mod, rolls, r.type, true )
                end
            end
        end
    end
end

-------------------------------------------------------------------------------
-- Record player roll info from a Dice Master roll command.
-------------------------------------------------------------------------------
local function AddRollInfo( name, count, min, max, mod, vanilla, rollType )
	playerRollInfo[name] = playerRollInfo[name] or {}
	
	local data = {
		count = count or 1;
		min   = min or 1;
		max   = max or 100;
		mod   = mod or 0;
		v     = vanilla;
		type  = rollType;
		time  = GetTime();
	}
	
	table.insert( playerRollInfo[name], data ) 
	CheckRolls( name ) 
end

-------------------------------------------------------------------------------
-- Record a server /roll command result.
-------------------------------------------------------------------------------
local function AddServerRoll( name, roll, min, max )
    if not name then return end
    if not roll or not min or not max then return end
    
    playerServerRolls[name] = playerServerRolls[name] or {}
	 
	local data = {
		name    = name;
		roll    = roll;
		min     = min;
		max     = max;
		time    = GetTime();
		handled = false;
	}

	C_Timer.After( ROLL_TIMEOUT, function()
		PrintRoll( data )
	end)
	
	table.insert( playerServerRolls[name], data )
	CheckRolls( name )  
end

local function SendRollMessage( count, min, max, mod, vanilla, rollType )
	if IsInGroup()  then
		local data = {}
		if count and count ~= 1 then data.c = count end
		if min and min ~= 1 then data.a = min end
		if max and max ~= 100 then data.b = max end
		if mod and mod ~= 0 then data.m = mod end
		if vanilla then data.v = true end
		if rollType then data.t = rollType end
		
		local msg = Me:Serialize( "R", data )
		C_ChatInfo.SendAddonMessage( "DCM4", msg, "RAID" )
	end
	
	-- Usar el nombre completo limpiado localmente
	AddRollInfo( Me.GetPlayerFullName(), count, min, max, mod, vanilla, rollType )
end
 
-------------------------------------------------------------------------------
-- Do a roll.
-------------------------------------------------------------------------------
function Me.Roll( dice, rollType )
	local function UIError( msg )
		UIErrorsFrame:AddMessage( msg, 1.0, 0.0, 0.0 ); 
	end
	
	if type( dice ) ~= "string" then return UIError( "Invalid dice format." ) end
	
	local count, sides, modtype, mod = dice:match("^%s*(%d*)[dD](%d+)([+-]?)(%d*)%s*$")
	if not count then return UIError( "Invalid dice format." ) end
	
	count    = count    == "" and 1 or tonumber(count)
	sides    = sides    == "" and 20 or tonumber(sides)
	modtype  = modtype  == "" and "+" or modtype
	mod      = mod      == "" and 0 or tonumber(mod)
	rollType = rollType or nil
	
	if count == 0 then    return UIError( "You must have at least one die." )              end 
	if count > 20 then    return UIError( "You can only roll 20 dice at a time." )         end 
	if sides < 2 then     return UIError( "Must have at least two sides." )                end 
	if sides > 13476 then return UIError( "Dice cannot have more than 13476 sides." )      end
	
	if modtype == "-" then mod = -mod end
	
	SendRollMessage( count, 1, sides, mod, nil, rollType )
	
	doingDiceMasterRoll = true
	for i = 1, count do
		RandomRoll( 1, sides )
	end
	doingDiceMasterRoll = false
end

-------------------------------------------------------------------------------
local function RollFilter( self, event, msg, sender, ... )
	if msg:match( SYSTEM_ROLL_PATTERN ) then
		return true
	end 
	return false
end

-------------------------------------------------------------------------------
local function RollPartyFilter( self, event, msg, ... )
	if msg:match( "^<DiceMaster> .+ rolls" ) then
		if Me.db.char.showRaidRolls then
			msg = "|cffffff00" .. msg:sub( 14 ) .. "|r"
			return false, msg, ...
		end
		return true
	end
	return false
end

local function OnSystemMessage( message ) 
	local sender, roll, min, max = message:match( SYSTEM_ROLL_PATTERN )
	
	if sender then
		-- Sanitizamos el nombre que viene del servidor
		local cleanName = Me.GetCleanPlayerName( sender )
		if cleanName then
			AddServerRoll( cleanName, tonumber(roll), tonumber(min), tonumber(max) )
		end
		return true
	end 
end

-------------------------------------------------------------------------------
-- Hook for /roll command.
-------------------------------------------------------------------------------
local function OnRandomRoll( min, max )
	min = tonumber( min )
	max = tonumber( max )
	if not min or not max then return end
	min = floor( min )
	max = floor( max )
	if min < 0 or max < 0 or min > 1000000 or max > 1000000 or max < min then return end
	
	if not doingDiceMasterRoll then
		SendRollMessage( 1, min, max, 0, true, nil )
	end
end

-------------------------------------------------------------------------------
-- Handler for ROLL messages.
-------------------------------------------------------------------------------
function Me.Dice_OnRollMessage( data, dist, sender )
	if Me.IsSamePlayer( sender, Me.GetPlayerFullName() ) then return end
	AddRollInfo( sender, data.c, data.a, data.b, data.m, data.v, data.t, data.u )
end

-------------------------------------------------------------------------------
function Me.Dice_Init()
	ChatFrame_AddMessageEventFilter( "CHAT_MSG_SYSTEM",       RollFilter )
	ChatFrame_AddMessageEventFilter( "CHAT_MSG_PARTY",        RollPartyFilter )
	ChatFrame_AddMessageEventFilter( "CHAT_MSG_PARTY_LEADER", RollPartyFilter )
	ChatFrame_AddMessageEventFilter( "CHAT_MSG_RAID",         RollPartyFilter )
	ChatFrame_AddMessageEventFilter( "CHAT_MSG_RAID_LEADER",  RollPartyFilter )
	
	hooksecurefunc( "RandomRoll", OnRandomRoll ) 
	
	local f = CreateFrame("Frame")
f:RegisterEvent( "CHAT_MSG_SYSTEM" )
f:SetScript( "OnEvent", function( self, event, msg )
	if event == "CHAT_MSG_SYSTEM" then
		OnSystemMessage( msg )
	end
end)
end