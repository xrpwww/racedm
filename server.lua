EVENT_MIN_PLAYERS	= 	2
EVENT_MAX_PLAYERS	=	8

EVENT_QUIT_SWITCH	=	"EVENT_QUIT_SWITCH"
EVENT_QUIT_GIVEUP	=	"EVENT_QUIT_GIVEUP"


EVENT_CHECK		= 	30.00
EVENT_TIMER		= 	00.00
EVENT_SPAWN  	= 	10.00
EVENT_BEGIN  	= 	20.00


addEvent("Event.onSpawn", true)
addEvent("Event.onBegin", true)

addEvent("BaseMode.onPlayerJoin", true)
addEvent("BaseMode.onPlayerQuit", true)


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

function LuaObject:destroy()
	self = nil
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


BaseMode = LuaObject:extends()

function BaseMode:new()
	BaseMode.__super.new(self)
	
	self.source = createElement("gm")
	
	function self.onPlayerLogout()
		if getElementParent(source) == self.source then
		
			self:quit(source)
		end
	end
	addEventHandler("onPlayerLogout", root, self.onPlayerLogout)
	
	function self.onPlayerQuit()
		if getElementParent(source) == self.source then
		
			self:quit(source)
		end
	end
	addEventHandler("onPlayerQuit", root, self.onPlayerQuit)
	
	function self.onPlayerJoin(player)
		if getElementParent(player) == root then

			setElementParent(player, self.source)
		else
			cancelEvent()
		end
	end
	addEventHandler("BaseMode.onPlayerJoin", self.source, self.onPlayerJoin)
	
	function self.onPlayerQuit(player)
	
		if getElementParent(player) == self.source then

			setElementParent(player, root)
		else
			cancelEvent()
		end
	end
	addEventHandler("BaseMode.onPlayerQuit", self.source, self.onPlayerQuit)
	
	return self
end

function BaseMode:join(player)
	return triggerEvent("BaseMode.onPlayerJoin", self.source, player)
end

function BaseMode:quit(player, reason)
	return triggerEvent("BaseMode.onPlayerQuit", self.source, player, reason)
end

function BaseMode:setDimension(dim)
	if dim < 0 then

		local dim = 0

		for i, v in pairs(getElementsByType("gm", root)) do

			if getElementDimension(v) == dim then

				dim = dim + 1
			end
		end

		setElementDimension(self.source, dim)
	else
		setElementDimension(self.source, dim)
	end
end

function BaseMode:destroy()
	if isElement(self.source) then
		for i, v in pairs(getElementsByType("player", self.source)) do
		
			self:quit(v)
		end
		destroyElement(self.source)
	end
	BaseMode.__super.destroy(self)
end


Event = BaseMode:extends()

function Event:new()
	Event.__super.new(self)
	
	self.source:setData("EDATA.MIN.PLAYERS", EVENT_MIN_PLAYERS)
	self.source:setData("EDATA.MAX.PLAYERS", EVENT_MAX_PLAYERS)
	
	self.source:setData("EDATA.CHECK", EVENT_CHECK)
	self.source:setData("EDATA.TIMER", EVENT_TIMER)
	self.source:setData("EDATA.SPAWN", EVENT_SPAWN)
	self.source:setData("EDATA.BEGIN", EVENT_BEGIN)
	
	local dim = 1
	for i, v in pairs(getElementsByType("gm", root)) do
		if getElementDimension(v) == dim then
			dim = dim + 1
		end
	end
	setElementDimension(self.source, dim)

	-- ON JOIN
	function self.onPlayerJoin(player)
		local marker = getElementColShape(player)  
		if isElement(marker) then
			setElementData(player, "EDATA.JOIN.POS", {getElementPosition(marker)}, false)
		else
			setElementData(player, "EDATA.JOIN.POS", {getElementPosition(player)}, false)
		end
		spawnPlayer(player, 1415.00 + math.random(-10, 10) * 0.01, -35.00 + math.random(-10, 10) * 0.01, 1002.00, 0, 0, 1, 0)
	end
	addEventHandler("BaseMode.onPlayerJoin", self.source, self.onPlayerJoin)
	
	-- ON QUIT
	function self.onPlayerQuit(player)
		
		local choice = math.random(1, 6)
		
		if choice == 1 then
			spawnPlayer(player, -524.00 + 3.00, 2593.00 + 3.00, 54.00 + 1.00, 0, 0, 0, 0)
		elseif choice == 2 then
			spawnPlayer(player, -524.00 + 3.00, 2593.00 + 0.00, 54.00 + 1.00, 0, 0, 0, 0)
		elseif choice == 3 then
			spawnPlayer(player, -524.00 + 0.00, 2593.00 + 3.00, 54.00 + 1.00, 0, 0, 0, 0)
		elseif choice == 4 then
			spawnPlayer(player, -524.00 - 3.00, 2593.00 - 3.00, 54.00 + 1.00, 0, 0, 0, 0)
		elseif choice == 5 then
			spawnPlayer(player, -524.00 - 3.00, 2593.00 - 0.00, 54.00 + 1.00, 0, 0, 0, 0)
		elseif choice == 6 then
			spawnPlayer(player, -524.00 - 0.00, 2593.00 - 3.00, 54.00 + 1.00, 0, 0, 0, 0)
		end
		
		if #getElementsByType("player", self.source) == 0 then
			self.source:setData("EDATA.CHECK", EVENT_CHECK)
			self.source:setData("EDATA.TIMER", EVENT_TIMER)
			self.source:setData("EDATA.SPAWN", EVENT_SPAWN)
			self.source:setData("EDATA.BEGIN", EVENT_BEGIN)
		end
	end
	addEventHandler("BaseMode.onPlayerQuit", self.source, self.onPlayerQuit)
	
	
	-- ON SPAWN
	function self.onSpawn()
		for i, v in pairs(getElementsByType("player", self.source)) do
			setElementFrozen(v, true)
		end
		for i, v in pairs(getElementsByType("vehicle", self.source)) do
			setElementFrozen(v, true)
		end
	end
	addEventHandler("Event.onSpawn", self.source, self.onSpawn)
	
	-- ON BEGIN
	function self.onBegin()
		for i, v in pairs(getElementsByType("player", self.source)) do
			setElementFrozen(v, false)
		end
		for i, v in pairs(getElementsByType("vehicle", self.source)) do
			setElementFrozen(v, false)
		end
	end
	addEventHandler("Event.onBegin", self.source, self.onBegin)
	
	-- ON SCHEDULE
	function self.onCheck()
	

		-- ON CHECK SPAWN
		if self.source:getData("EDATA.TIMER") == self.source:getData("EDATA.SPAWN") then

			if #getElementsByType("player", self.source) < self.source:getData("EDATA.MIN.PLAYERS") then

				self.source:setData("EDATA.TIMER", EVENT_TIMER)
			else
				triggerEvent("Event.onSpawn", self.source)
			end
			
		end


		-- ON CHECK BEGIN
		if self.source:getData("EDATA.TIMER") == self.source:getData("EDATA.BEGIN") then

			triggerEvent("Event.onBegin", self.source)
		end
		

		-- ON CHECK DEATHS
		if self.source:getData("EDATA.TIMER") > EVENT_SPAWN then

			local vivos = 0

			for i, v in pairs(getElementsByType("player", self.source)) do

				if (not v:isDead()) then
					vivos = vivos + 1
				end
			end
			
			if vivos == 0 then
				self.source:setData("EDATA.CHECK", EVENT_CHECK)
				self.source:setData("EDATA.TIMER", EVENT_TIMER)
				self.source:setData("EDATA.SPAWN", EVENT_SPAWN)
				self.source:setData("EDATA.BEGIN", EVENT_BEGIN)
				
				for i, v in pairs(getElementsByType("player", self.source)) do

					--spawnPlayer(v, 1415.00 + math.random(-10, 10) * 0.01, -35.00 + math.random(-10, 10) * 0.01, 1002.00, 0, 0, 1, 0)
				end
			end

		end

		self.source:setData("EDATA.TIMER", self.source:getData("EDATA.TIMER") + 1.00)
	end
	self.timer = setTimer(self.onCheck, 1000, 0)


	return self
end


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


DeathMatch = Event:extends()

function DeathMatch:new()
	DeathMatch.__super.new(self)
	
	self.spawnpoint = {}
	self.object = {}
	self.racepickup = {}
	self.checkpoint = {}
	
	

	function self.onDataMod1(c, v, pv)
		if c == "EDATA.TIMER" then
			if pv == EVENT_SPAWN then
				local rmap = fileOpen("maps/" .. RACE_DM_MAPS[self.source:getData("EDATA.RMAP")] .. ".json")
				
				if (getElementsByType("player", self.source) == 0) then
					for i, v in pairs(getElementsByType("vehicle", self.source)) do
						destroyElement(v)
					end
				end
			
				self.spawnpoint = {}
				self.object = {}
				self.racepickup = {}
				self.checkpoint = {}
				
				if rmap then
					for k, v in pairs(fromJSON(fileRead(rmap, fileGetSize(rmap)))) do
						if k == "map" then
							for k, v in pairs(v) do
								if k == "spawnpoint" then
									for i, v in pairs(v) do
										table.insert(self.spawnpoint, v)
									end
								end
							end
						end
						if k == "map" then
							for k, v in pairs(v) do
								if k == "object" then
									for i, v in pairs(v) do
										table.insert(self.object, v)
									end
								end
							end
						end
						if k == "map" then
							for k, v in pairs(v) do
								if k == "racepickup" then
									for i, v in pairs(v) do
										table.insert(self.racepickup, v)
									end
								end
							end
						end
						if k == "map" then
							for k, v in pairs(v) do
								if k == "checkpoint" then
									for i, v in pairs(v) do
										table.insert(self.checkpoint, v)
									end
								end
							end
						end
					end
					
					for i, v in pairs(getElementsByType("player", self.source)) do
						local rsp = table.remove(self.spawnpoint, math.random(1, #self.spawnpoint))
						if rsp then
							local px = tonumber(rsp["@posX"]) or 0
							local py = tonumber(rsp["@posY"]) or 0
							local pz = tonumber(rsp["@posZ"]) or 0
							
							local rx = tonumber(rsp["@rotX"]) or 0
							local ry = tonumber(rsp["@rotY"]) or 0
							local rz = tonumber(rsp["@rotZ"]) or 0
							
							spawnPlayer(v, px, py, px, 0, 0, self.source:getInterior(), self.source:getDimension())

							local veh = createVehicle(tonumber(rsp["@vehicle"]), px, py, pz, rx, ry, rz+45)
							warpPedIntoVehicle(v,veh)
							setElementParent(veh, self.source)
							setElementDimension(veh, self.source:getDimension())
							setElementInterior(veh, self.source:getInterior())
						end
					end
				end
				
				for i, v in pairs(getElementsByType("player", self.source)) do
					v:setData("EDATA.CHECKPOINTS", nil)
				end
				
				for i, v in pairs(getElementsByType("player", self.source)) do
					v:setData("EDATA.CHECKPOINTS", 0)
				end
				
				for i, v in pairs(self.racepickup) do

					if v["@type"] == "vehiclechange" then
						--setElementParent(createPickup ( tonumber(v["@posX"]) or 0, tonumber(v["@posY"]) or 0, tonumber(v["@posZ"]) or 0, v["@type"], 19055), self.source)
					end
					if v["@type"] == "repair" then
						--setElementParent(createPickup ( tonumber(v["@posX"]) or 0, tonumber(v["@posY"]) or 0, tonumber(v["@posZ"]) or 0, v["@type"], 19057), self.source)
					end
					if v["@type"] == "nitro" then
						--setElementParent(createPickup ( tonumber(v["@posX"]) or 0, tonumber(v["@posY"]) or 0, tonumber(v["@posZ"]) or 0, v["@type"], 19058), self.source)
					end
				end
				fileClose(rmap)
			end
			
			if pv == EVENT_SPAWN then
				for i, v in pairs(getElementsByType("player", self.source)) do
					setElementFrozen(v, true)
				end
				for i, v in pairs(getElementsByType("vehicle", self.source)) do
					setElementFrozen(v, true)
				end

			end
			
			if pv == EVENT_BEGIN then
				for i, v in pairs(getElementsByType("player", self.source)) do
					setElementFrozen(v, false)
				end
				for i, v in pairs(getElementsByType("vehicle", self.source)) do
					setElementFrozen(v, false)
				end	
			end
		end
	end
	addEventHandler("onElementDataChange", self.source, self.onDataMod1)
	
	
	function self.onDataMod2(c, v, pv)
		if c == "EDATA.TIMER" then
			if pv == EVENT_TIMER then
				for i, v in pairs(getElementsByType("player", self.source)) do
					local x = math.random(-10, 10) * 0.01
					local y = math.random(-10, 10) * 0.01
					local z = math.random(-10, 10) * 0.01
				
					spawnPlayer(v, 1415.00 + x, -35.00 + y, 1002.00 + z, 0, 0, 1, 0)
				end
			end
		end
	end
	addEventHandler("onElementDataChange", self.source, self.onDataMod2)
	
	function self.onDataMod3(c, v, pv)
		if c == "EDATA.TIMER" then
			if pv == EVENT_SPAWN - 1.00 then	
				self.source:setData("EDATA.RMAP", math.random(1, #RACE_DM_MAPS))
			end
		end
	end
	addEventHandler("onElementDataChange", self.source, self.onDataMod3)
	
	function self.onDataMod4(c, v, pv)
		if source.parent == self.source then
			if c == "EDATA.CHECKPOINTS" then
				if pv == #self.checkpoint then
					for i, v in pairs(getElementsByType("player", self.source)) do
						v:setHealth(0.00)
					end
				end
			end
		end
	end
	addEventHandler("onElementDataChange", resourceRoot, self.onDataMod4)
	
	function self.onPlayerWasted()
		local vivos = 0

		for i, v in pairs(getElementsByType("player", self.source)) do
			if (not v:isDead()) then
				vivos = vivos + 1
			end
		end
		
		if vivos == 0 then
			outputChatBox(source:getName() .. " has won " .. RACE_DM_MAPS[self.source:getData("EDATA.RMAP")] .. "!", root, 0, 0, 0, true)

			for i, v in pairs(getElementsByType("vehicle", self.source)) do
				destroyElement(v)
			end
		end
	end
	addEventHandler ( "onPlayerWasted", self.source, self.onPlayerWasted)

	return self
end


demo1 = DeathMatch()


demo1.source:setData("EDATA.MIN.PLAYERS", 1)
demo1.source:setData("EDATA.MAX.PLAYERS", 32)

demo2 = DeathMatch()


demo2.source:setData("EDATA.MIN.PLAYERS", 1)
demo2.source:setData("EDATA.MAX.PLAYERS", 32)


function demo1cmd(p)
	if p.parent == demo1.source then
		triggerEvent("BaseMode.onPlayerQuit", demo1.source, p, EVENT_QUIT_GIVEUP)
	else
		if demo1.source:getData("EDATA.TIMER") < EVENT_SPAWN then
			if p.parent ~= root then
				triggerEvent("BaseMode.onPlayerQuit", p.parent, p, EVENT_QUIT_SWITCH)
			end
			triggerEvent("BaseMode.onPlayerJoin", demo1.source, p)
		else
			outputChatBox("[Demo 1] Has an event in progress!", p, 255, 255, 255, true)
		end
	end
end
addCommandHandler("demo1", demo1cmd)


function demo2cmd(p)
	if p.parent == demo2.source then
		triggerEvent("BaseMode.onPlayerQuit", demo2.source, p, EVENT_QUIT_GIVEUP)
	else
		if demo2.source:getData("EDATA.TIMER") < EVENT_SPAWN then
			if p.parent ~= root then
				triggerEvent("BaseMode.onPlayerQuit", p.parent, p, EVENT_QUIT_SWITCH)
			end
			triggerEvent("BaseMode.onPlayerJoin", demo2.source, p)
		else
			outputChatBox("[Demo 2] Has an event in progress!", p, 255, 255, 255, true)
		end
	end
end
addCommandHandler("demo2", demo2cmd)


function onPlayerJoin()
	local choice = math.random(1, 6)
	
	if choice == 1 then
		spawnPlayer(source, -524.00 + 3.00, 2593.00 + 3.00, 54.00 + 1.00, 0, 0, 0, 0)
	elseif choice == 2 then
		spawnPlayer(source, -524.00 + 3.00, 2593.00 + 0.00, 54.00 + 1.00, 0, 0, 0, 0)
	elseif choice == 3 then
		spawnPlayer(source, -524.00 + 0.00, 2593.00 + 3.00, 54.00 + 1.00, 0, 0, 0, 0)
	elseif choice == 4 then
		spawnPlayer(source, -524.00 - 3.00, 2593.00 - 3.00, 54.00 + 1.00, 0, 0, 0, 0)
	elseif choice == 5 then
		spawnPlayer(source, -524.00 - 3.00, 2593.00 - 0.00, 54.00 + 1.00, 0, 0, 0, 0)
	elseif choice == 6 then
		spawnPlayer(source, -524.00 - 0.00, 2593.00 - 3.00, 54.00 + 1.00, 0, 0, 0, 0)
	end
	fadeCamera(source, true)
end
addEventHandler("onPlayerJoin", root, onPlayerJoin)


function onPlayerQuit()
	local choice = math.random(1, 6)
	
	if choice == 1 then
		spawnPlayer(source, -524.00 + 3.00, 2593.00 + 3.00, 54.00 + 1.00, 0, 0, 0, 0)
	elseif choice == 2 then
		spawnPlayer(source, -524.00 + 3.00, 2593.00 + 0.00, 54.00 + 1.00, 0, 0, 0, 0)
	elseif choice == 3 then
		spawnPlayer(source, -524.00 + 0.00, 2593.00 + 3.00, 54.00 + 1.00, 0, 0, 0, 0)
	elseif choice == 4 then
		spawnPlayer(source, -524.00 - 3.00, 2593.00 - 3.00, 54.00 + 1.00, 0, 0, 0, 0)
	elseif choice == 5 then
		spawnPlayer(source, -524.00 - 3.00, 2593.00 - 0.00, 54.00 + 1.00, 0, 0, 0, 0)
	elseif choice == 6 then
		spawnPlayer(source, -524.00 - 0.00, 2593.00 - 3.00, 54.00 + 1.00, 0, 0, 0, 0)
	end
	fadeCamera(source, true)
end
addEventHandler("onPlayerQuit", root, onPlayerQuit)


function onVehicleStartEnter(ped)
	if source.parent ~= root then
		cancelEvent()
	end
end
addEventHandler ( "onVehicleStartEnter", resourceRoot, onVehicleStartEnter)


function onVehicleStartExit(ped)
	if source.parent ~= root then
		cancelEvent()
	end
end
addEventHandler ( "onVehicleStartExit", resourceRoot, onVehicleStartExit)


function onPlayerSpawn()
	if source.parent ~= root then
		setCameraTarget(source)
	end
end
addEventHandler("onPlayerSpawn", root, onPlayerSpawn)


function onPlayerSpawn()
	if source.parent == root then
		setCameraTarget(source)
	end
end
addEventHandler("onPlayerSpawn", root, onPlayerSpawn)
