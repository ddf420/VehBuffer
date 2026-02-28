---@diagnostic disable: undefined-doc-name
---------------------------------
-- SCRIPT DEVELOPED BY mokou_real
-- Version 0.3
--------------------------------
util.require_natives("3407a")

---------------------------
-- CONSTANTS 
---------------------------
LocalPed = players.user_ped()
-- Default values of vehicle HPs. 
BodyHealth = 1000
BodyMultiplier = 1.0
EngineHealth = 1000
EngineMultiplier = 1.0
TuningRange = 200

--------------------------
--------------------------
-- UTILITY FUNCTIONS
--------------------------
--------------------------	
---
---
--------------------------
-- GET VEHICLES IN RANGE
--------------------------
---@param player Player
---@param radius number
---@return Entity[]
local function get_veh_in_player_range(player, radius)
	local vehs = {}
	local playerPed = PLAYER.GET_PLAYER_PED_SCRIPT_INDEX(player)
	local playerVeh = PED.GET_VEHICLE_PED_IS_IN(playerPed, false)
	local pos = players.get_position(player)
	
	for _, veh in ipairs(entities.get_all_vehicles_as_handles()) do
        local vehPos = ENTITY.GET_ENTITY_COORDS(veh, true)
        if pos:distance(vehPos) <= radius then 
            table.insert(vehs, veh) 
        end
	end
	return vehs
end
--------------------------
--------------------------
-- MAIN FUNCTION
--------------------------
--------------------------

local buffVehicle = function(veh)
    local currentHealth = VEHICLE.GET_VEHICLE_BODY_HEALTH(veh)
    util.toast("Stock health: " .. currentHealth)
    NETWORK.SET_NETWORK_ID_EXISTS_ON_ALL_MACHINES(NETWORK.VEH_TO_NET(veh), true)
    ENTITY.SET_ENTITY_AS_MISSION_ENTITY(veh, false, true)
    NETWORK.SET_NETWORK_ID_ALWAYS_EXISTS_FOR_PLAYER(NETWORK.VEH_TO_NET(veh), players.user(), true)
    ENTITY.SET_ENTITY_CAN_BE_DAMAGED(veh, true)
    ENTITY.SET_ENTITY_MAX_HEALTH(veh, (BodyMultiplier * BodyHealth))
    ENTITY.SET_ENTITY_HEALTH(veh, (BodyMultiplier * BodyHealth), 0, 0)
    VEHICLE.SET_VEHICLE_STRONG(veh, true)
    VEHICLE.SET_VEHICLE_CAN_BE_VISIBLY_DAMAGED(veh, false)
    VEHICLE.SET_VEHICLE_EXPLODES_ON_HIGH_EXPLOSION_DAMAGE(veh, false)
    VEHICLE.SET_VEHICLE_BODY_HEALTH(veh, BodyMultiplier * BodyHealth)
    VEHICLE.SET_VEHICLE_ENGINE_HEALTH(veh, (EngineMultiplier * 5000) - 4000)
    VEHICLE.SET_VEHICLE_ENGINE_CAN_DEGRADE(veh, false)
    VEHICLE.SET_VEHICLE_CAN_BE_VISIBLY_DAMAGED(veh, false)

    local vehicleModel = ENTITY.GET_ENTITY_MODEL(veh)
    if VEHICLE.IS_THIS_MODEL_A_PLANE(vehicleModel) or VEHICLE.IS_THIS_MODEL_A_HELI(vehicleModel)
    then
        VEHICLE.SET_PLANE_ENGINE_HEALTH(veh, (EngineMultiplier * 5000) - 4000) 
        VEHICLE.SET_PLANE_RESIST_TO_EXPLOSION(veh, true)
    end
    if VEHICLE.IS_THIS_MODEL_A_PLANE(vehicleModel) then
        VEHICLE.SET_PLANE_PROPELLER_HEALTH(veh, BodyMultiplier * BodyHealth)
    elseif VEHICLE.IS_THIS_MODEL_A_HELI(vehicleModel) then
        VEHICLE.SET_HELI_MAIN_ROTOR_HEALTH(veh, BodyMultiplier * BodyHealth)
        VEHICLE.SET_HELI_TAIL_ROTOR_HEALTH(veh, BodyMultiplier * BodyHealth)
    end
end

local buffPV = function()
    local playerVeh = entities.get_user_vehicle_as_handle(true)
    buffVehicle(playerVeh)
end

local buffVehicleInRange = function()
	local nearbyVehs = get_veh_in_player_range(players.user(), TuningRange)
	for _, veh in ipairs(nearbyVehs) do
		if not ENTITY.DOES_ENTITY_EXIST(veh) or ENTITY.IS_ENTITY_DEAD(veh, false) then
			goto continue
		end
		buffVehicle(veh)
        VEHICLE.SET_VEHICLE_LIVERY(veh, 0)
        VEHICLE.REMOVE_VEHICLE_MOD(veh, 48)
		::continue::
	end
end

--------------------------
-- OPTIONS
--------------------------
menu.slider(menu.my_root(), "Buff Target Range", {"setbuffrange"}, "", 5, 500, 100, 10, function(value)
    TuningRange = value
end)

menu.slider(menu.my_root(), "Body Health Multiplier", {"vehbodymult"}, "", 1, 100, 1, 1, function(value)
    BodyMultiplier = value
end)

menu.slider(menu.my_root(), "Engine Health Multiplier", {"vehengmult"}, "", -4, 100, 1, 1, function(value)
    EngineMultiplier = value
end)

menu.action(menu.my_root(), 
    "Buff Vehicle", 
    {"buffveh"}, 
    "Buff player vehicle in the specified range to the HP or HP multipliers toggled.", 
    function()
         buffPV()
    end
)

menu.action(menu.my_root(), 
    "Buff Vehicle In Range", 
    {"Buffvehrange"}, 
    "Buff all vehicle in the specified range to the HP or HP multipliers toggled.", 
    function()
         buffVehicleInRange()
    end
)

