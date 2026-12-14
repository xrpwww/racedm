LuaObject = {}
LuaObject.__index = LuaObject
LuaObject.__name = "LuaObject"

function LuaObject:new()

end

function LuaObject:extends()
	local cls = setmetatable({}, self)
	for k, v in pairs(self) do
		cls[k] = v
	end
	cls.__index = cls
	cls.__super = self
	

	for k, v in pairs(_G) do
		if v == cls then
			cls.__name = v
		end
	end
	
	return cls
end

function LuaObject:implements(...) 
	for _, cls in ipairs({...}) do
		for k, v in pairs(cls) do
			self[k] = v
		end
	end
end

function LuaObject:isObject(obj)
	local mt = getmetatable(obj)
	while mt do
		if mt == self then
			return true
		end
		mt = getmetatable(obj)
	end
	return false
end

function LuaObject:getName()
	return self.__name
end

function LuaObject:getSuper()
	return self.__super
end

function LuaObject:__call(...)
	local obj = setmetatable({class = self}, self)
	obj:new(...)
	return obj
end


List = LuaObject:extends()

function List:new()
	List.__super.new(self)
	self.tb = {}
	return self
end

function List:append(obj)
	table.insert(self.tb, obj)
end

function List:isin(obj)
	for i, v in pairs(self.tb) do
		if v == obj then
			return true
		end
	end	
	return false
end

function List:clear()
	self.tb = {}
end

function List:copy()
	local list = List()
	list:extend(self)
	return list
end

function List:count(obj)
	local c = 0
	for k, v in pairs(self.tb) do
		if v == obj then
			c = c + 1
		end
	end
	return c
end

function List:extend(seq)
	for k, v in ipairs(seq.tb) do
		table.insert(self.tb, v)
	end
end

function List:index(obj)
	for k, v in ipairs(self.tb) do
		if v == obj then
			return k
		end
	end
end

function List:get(index)
	return self.tb[index]
end

function List:insert(index, obj)
	table.insert(self.tb, index, obj)
end

function List:pop(index)
	return table.remove(self.tb, index)
end

function List:remove(obj)
	for k, v in ipairs(self.tb) do
		if v == obj then
			return table.remove(self.tb, k)
		end
	end
end

function List:reverse()

	local i, j = 1, #self.tb
	
	while i < j do
	
		self.tb[i], self.tb[j] = self.tb[j], self.tb[i]
		
		i = i + 1
		j = j - 1
	end
end

function List:iter() 
	return ipairs(self.tb) 
end

function List:len()
	return #self.tb
end


Dict = LuaObject:extends()

function Dict:new()
	Dict.__super.new(self)
	self.tb = {}
	return self
end

function Dict:clear()
	self.tb = {}
end

function Dict:set(c, value)
	self.tb[c] = value
end

function Dict:get(c, default)
	if self.tb[c] then
		return self.tb[c]
	end
	return default
end

function Dict:hasc(c)
	return self.tb[c] ~= nil
end

function Dict:setDefault(c, default)
	if not self.tb[c] then
		self.tb[c] = default
	end
	return self.tb[c]
end

function Dict:update(dict)
	for k, v in ipairs(dict.tb) do
		self.tb[k] = v
	end
end

function Dict:pop(c, default)
	if self.tb[c] then
		default = self.tb[c]
	end
	self.tb[c] = nil
	return default
end

function Dict:iter()
	return ipairs(self.tb)
end

function Dict:len()
	return #self.tb
end



local RACE_DM_CHECKPOINT = {}

local RACE_DM_RACEPICKUP = {}

local RACE_DM_MAPS = {
	"10Lap Hotring",
	"3Lap Dirtring",
	"5Lap 8track",
	"A Walk in the Park",
	"Airport Dogfight",
	"Airport Speedway",
	"Apache Assault",
	"BADlands BLASTAround",
	"Bandito",
	"Bay Area Circuit",
	"Bloodring",
	"Blow the Dam",
	"Boating BLASTAround",
	"Bobcat BLASTAround",
	"Break",
	"Chiliad Climb",
	"ChrML Easy",
	"ChrML Hard",
	"Degeneration Of X",
	"Desert Dogfight",
	"Destruction Derby",
	"Dock Bikes",
	"Dockside BLASTAround",
	"Drift",
	"Dune Buggy",
	"Errand",
	"Farewell My Love",
	"Farm2City",
	"Find the Cock",
	"Freeroam",
	"High Noon",
	"Home in the Hills",
	"Hot Route",
	"Hydra Race",
	"Island",
	"Just Another Bike Race",
	"KWK DRIFT CITY",
	"KWK SPEED FOR WEED",
	"Long Way Round",
	"LS Airport",
	"LS Trenches",
	"LV Sprint",
	"MidAir Mayhem",
	"Miniputt",
	"Monster BLASTAround",
	"mx_sky",
	"Offroad BLASTAround",
	"Predator Zone",
	"Quarry Run",
	"RC Air War",
	"RC War Z",
	"Runway 69",
	"Rustler Rampage",
	"Sandking",
	"Santos Drive",
	"Sea Dragon",
	"Sea Hunter",
	"Sea Rustler",
	"Sewers",
	"SF by Night",
	"Smugglers Run",
	"Sparrow Storm",
	"Special Delivery",
	"Squalo Race",
	"Stunt",
	"Suburban Speedway",
	"Super Hydra Race",
	"Technical Itch",
	"The Panopticon",
	"Vinewood BLASTAround",
	"Vortex",
	"Wu Zi Mu"
}


function onElementDataChange(c, v, pv)
	if c == "EDATA.TIMER" then
		if pv >= source:getData("EDATA.SPAWN") and pv < source:getData("EDATA.BEGIN") then
			for i, v in pairs(getElementsByType("player", source)) do
				setTimer(setPedControlState, 100, 1, v, "horn", true)
				setTimer(setPedControlState, 250, 1, v, "horn", false)	
			end
		end
	end
end
addEventHandler("onClientElementDataChange", resourceRoot, onElementDataChange)


function onElementDataChange(c, v, pv)
	if c == "EDATA.TIMER" then
		if pv == source:getData("EDATA.BEGIN") then
			for i, v in pairs(getElementsByType("player", source)) do
				setTimer(setPedControlState, 100, 1, v, "horn", true)
				setTimer(setPedControlState, 900, 1, v, "horn", false)	
			end
		end
	end
end
addEventHandler("onClientElementDataChange", resourceRoot, onElementDataChange)


local screenWidth, screenHeight = guiGetScreenSize ( ) 

function onRender()
	local gm = getElementParent(localPlayer)

	if gm ~= root then
	
		local edata_timer = gm:getData("EDATA.TIMER")
		local edata_spawn = gm:getData("EDATA.SPAWN")
		local edata_begin = gm:getData("EDATA.BEGIN")
		
		
		local hours = math.floor((edata_timer - 20) / 3600)
		local minutes = math.floor(((edata_timer - 20) % 3600) / 60)
		local secs = math.floor((edata_timer - 20) % 60)

		if edata_timer > edata_begin then
			dxDrawText(string.format("%02d:%02d:%02d", hours, minutes, secs), screenWidth/2-2, screenHeight/1.2-2, screenWidth/2-2, screenHeight/1.2-2, 0xFF000000, 2, "default" , "center", "center")
			dxDrawText(string.format("%02d:%02d:%02d", hours, minutes, secs), screenWidth/2, screenHeight/1.2, screenWidth/2, screenHeight/1.2, 0xFFFFFFFF, 2, "default" , "center", "center")
		end
		
		if edata_timer > edata_spawn and edata_timer <= edata_begin then
			dxDrawText(20-edata_timer, screenWidth/2-2, screenHeight/2-2, screenWidth/2-2, screenHeight/2-2, 0xFF000000, 4, "default" )
			dxDrawText(20-edata_timer, screenWidth/2, screenHeight/2, screenWidth/2, screenHeight/2, 0xFFFFFFFF, 4, "default" )
		end
	

		

		local rmod = gm:getData("EDATA.TIMER") % gm:getData("EDATA.CHECK")
		if rmod >= -10 and gm:getData("EDATA.TIMER") >= gm:getData("EDATA.CHECK") - 10 then
			if (#getElementsByType("player", gm) < gm:getData("EDATA.MIN.PLAYERS")) then
				dxDrawText("We need more players to start the event.", screenWidth/2-2, screenHeight/1.1-2, screenWidth/2-2, screenHeight/1.1-2, 0xFF000000, 2, "default" , "center", "center")
				dxDrawText("We need more players to start the event.", screenWidth/2, screenHeight/1.1, screenWidth/2, screenHeight/1.1, 0xFFFF0000, 2, "default"  , "center", "center")
			end
		end
	
	
		if edata_timer >= edata_spawn - 1 and edata_timer <= edata_spawn then
			if #getElementsByType("player", gm) < gm:getData("EDATA.MIN.PLAYERS") then
				dxDrawText("We need at least " .. gm:getData("EDATA.MIN.PLAYERS") .. " players.", screenWidth/2-2, screenHeight/1.1-2, screenWidth/2-2, screenHeight/1.1-2, 0xFF000000, 2, "default" , "center", "center")
				dxDrawText("We need at least " .. gm:getData("EDATA.MIN.PLAYERS") .. " players.", screenWidth/2, screenHeight/1.1, screenWidth/2, screenHeight/1.1, 0xFFFF0000, 2, "default"  , "center", "center")
		
			end
		end
		if edata_timer >= 0 and edata_timer <= edata_spawn then
			dxDrawText("Progress: " .. edata_timer .. "s Slots: " .. #getElementsByType("player", gm) .. " of " .. gm:getData("EDATA.MAX.PLAYERS") .. " Quit: F1", screenWidth/2-2, screenHeight/1.2-2, screenWidth/2-2, screenHeight/1.2-2, 0xFF000000, 2, "default" , "center", "center")
			dxDrawText("Progress: " .. edata_timer .. "s Slots: " .. #getElementsByType("player", gm) .. " of " .. gm:getData("EDATA.MAX.PLAYERS") .. " Quit: F1", screenWidth/2, screenHeight/1.2, screenWidth/2, screenHeight/1.2, 0xFFFFFFFF, 2, "default"  , "center", "center")
		end

	end
end
addEventHandler ( "onClientRender", root, onRender)


function onElementDataChange(c, v, pv)
	if localPlayer.parent == source then
		if c == "EDATA.RMAP" then
		
			for i, v in pairs(getElementsByType("marker", source)) do
				destroyElement(v)
			end
			
			for i, v in pairs(getElementsByType("blip", source)) do
				destroyElement(v)
			end
			
			for i, v in pairs(getElementsByType("object", source)) do
				destroyElement(v)
			end
			
			for i, v in pairs(getElementsByType("pickup", source)) do
				destroyElement(v)
			end
			

			local rmap = fileOpen("maps/" .. RACE_DM_MAPS[source:getData("EDATA.RMAP")] .. ".json")

			if rmap then
				for k, v in pairs(fromJSON(fileRead(rmap, fileGetSize(rmap)))) do
					if k == "map" then
						for k, v in pairs(v) do
							if k == "object" then
								for i, v in pairs(v) do
									local obc = createObject(tonumber(v["@model"]), tonumber(v["@posX"]), tonumber(v["@posY"]), tonumber(v["@posZ"]), tonumber(v["@rotX"]), tonumber(v["@rotY"]), tonumber(v["@rotZ"]))
	
									obc:setDimension(source.dimension)
									obc:setInterior(source.interior)
									
									setElementParent(obc, source)
								end
							end
						end
					end
					if k == "map" then
						for k, v in pairs(v) do
							if k == "racepickup" then
							
								RACE_DM_RACEPICKUP = {}
								
								for i, v in pairs(v) do
									RACE_DM_RACEPICKUP[i] = v		
								end	
							end
						end
					end
					if k == "map" then
						for k, v in pairs(v) do
							if k == "checkpoint" then
							
								RACE_DM_CHECKPOINT = {}
								
								for i, v in pairs(v) do
									RACE_DM_CHECKPOINT[i] = v		
								end	
							end
						end
					end
				end
			end
			fileClose(rmap)
		end
	end
end
addEventHandler("onClientElementDataChange", resourceRoot, onElementDataChange)


function onMarkerHit(e, m)
	if (m) then
		if (e == localPlayer) then
			local gm = getElementParent(e)
			if (gm ~= root) then
			
				for i, v in pairs(getElementsByType("marker", gm)) do
					destroyElement(v)
				end
				for i, v in pairs(getElementsByType("blip", gm)) do
					destroyElement(v)
				end
			
				if getElementData(e, "EDATA.CHECKPOINTS")+1 == #getElementsByType("marker", gm) then
					playSoundFrontEnd(46)
				else
					playSoundFrontEnd(32)
				end
				setElementData(e, "EDATA.CHECKPOINTS", getElementData(e, "EDATA.CHECKPOINTS") + 1)
				
			end
		end
	end
end
addEventHandler("onClientMarkerHit", root, onMarkerHit)


function onElementDataChange(c, v, pv)
	if (c == "EDATA.CHECKPOINTS") then
		
		if (type(pv) == "number") then
		
			local gm = getElementParent(source)
			if (gm ~= root) then
			
				for i, v in pairs(getElementsByType("marker", gm)) do
					destroyElement(v)
				end
				
				for i, v in pairs(getElementsByType("blip", gm)) do
					destroyElement(v)
				end
				
				if RACE_DM_CHECKPOINT[pv+1] ~= nil then

					
					if (pv+1 == #RACE_DM_CHECKPOINT) then 
						local c = createMarker(RACE_DM_CHECKPOINT[pv+1]["@posX"],RACE_DM_CHECKPOINT[pv+1]["@posY"],RACE_DM_CHECKPOINT[pv+1]["@posZ"]-4, "checkpoint", RACE_DM_CHECKPOINT[pv+1]["@size"],255, 0, 0, 255)
						setElementParent(c, gm)
						setElementDimension(c, getElementDimension(source))
						setElementInterior(c, getElementInterior(source))
					else
				
						local c = createMarker(RACE_DM_CHECKPOINT[pv+1]["@posX"],RACE_DM_CHECKPOINT[pv+1]["@posY"],RACE_DM_CHECKPOINT[pv+1]["@posZ"]-4, "checkpoint", RACE_DM_CHECKPOINT[pv+1]["@size"], 255, 0, 255, 255)
						setElementParent(c, gm)
						setElementDimension(c, getElementDimension(source))
						setElementInterior(c, getElementInterior(source))
					end
					local b = createBlip(RACE_DM_CHECKPOINT[pv+1]["@posX"],RACE_DM_CHECKPOINT[pv+1]["@posY"],RACE_DM_CHECKPOINT[pv+1]["@posZ"],56)
					setElementParent(b, gm)
					setElementDimension(b, getElementDimension(source))
					setElementInterior(b, getElementInterior(source))
				end
			end
		end
	end
end
addEventHandler("onClientElementDataChange", localPlayer, onElementDataChange)


function onPlayerWasted()
	if localPlayer.parent ~= root then
		for i, v in pairs(getElementsByType("marker", source)) do
			destroyElement(v)
		end
	end
end
addEventHandler ( "onClientPlayerWasted", resourceRoot, onPlayerWasted)


function onPlayerWasted()
	if localPlayer.parent ~= root then
		for i, v in pairs(getElementsByType("blip", source)) do
			destroyElement(v)
		end
	end
end
addEventHandler ( "onClientPlayerWasted", resourceRoot, onPlayerWasted)


function onPlayerWasted()
	if localPlayer.parent ~= root then
		for i, v in pairs(getElementsByType("object", source)) do
			destroyElement(v)
		end
	end
end
addEventHandler ( "onClientPlayerWasted", resourceRoot, onPlayerWasted)


function onPlayerWasted()
	if localPlayer.parent ~= root then
		for i, v in pairs(getElementsByType("pickup", source)) do
			destroyElement(v)
		end
	end
end
addEventHandler ( "onClientPlayerWasted", resourceRoot, onPlayerWasted)

