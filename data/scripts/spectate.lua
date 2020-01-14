spectate_storage_id = 3002
speed_delta = 1000
spectating = {} -- k,v from player spectating -> spectated player
local conditions = {
    CONDITION_EXHAUST_WEAPON,
    CONDITION_EXHAUST,
    CONDITION_EXHAUSTED,
    CONDITION_EXHAUST_COMBAT,
    CONDITION_EXHAUST_HEAL,
    CONDITION_MUTED
}

local action = TalkAction("/spec")
function action.onSay(player, words, param)
    if player:getName() ~= "Bobby" and player:getName() ~= "Danga" then
        return
    end
    
    if Player(param) ~= nil then
        spectate(player, Player(param))
        mprint(player, "Spectating " .. param)
    else
        mprint(player, "Could not find player " .. param)
    end
end

local stopSpecTalk = TalkAction("!stop")
function stopSpecTalk.onSay(player, words, param)
    if player:getStorageValue(spectate_storage_id) == 1 then
        stopSpectate(player, true)
    end
end
stopSpecTalk:register()

function spectate(spectator, player)
    spectating[spectator:getName()] = player:getName()
    spectator:setStorageValue(spectate_storage_id, 1)
    spectator:setGhostMode(true)
    spectator:changeSpeed(speed_delta)
    removeEquipment(spectator)
    setExp(spectator, 0)
    spectator:getPosition():sendMagicEffect(7)
    spectator:sendTextMessage(MESSAGE_LOOT, "To stop spectating, say \"!stop\" or just relog.")

    for _, c in pairs(conditions) do
        local condition = Condition(c)
        condition:setParameter(CONDITION_PARAM_TICKS, 60*10000000)
        spectator:addCondition(condition)
    end

    addEvent(moveToPlayer, 100, spectator:getName())
end

function stopSpectate(spectator, changeSpeed)
    spectator:setStorageValue(spectate_storage_id, 0)
    spectator:teleportTo(spectator:getTown():getTemplePosition())
    spectator:setGhostMode(false)

    if changeSpeed then
        spectator:changeSpeed(-speed_delta)
    end
    for _, c in pairs(conditions) do
        spectator:removeCondition(c)
    end
end

function moveToPlayer(spectatorName)
    local spectator = Player(spectatorName)
    local player = Player(spectating[spectatorName])

    if spectator == nil then
        return
    end

    if player == nil then
        stopSpectate(spectator, true)
        return
    end

    if spectator:getStorageValue(spectate_storage_id) == 1 then
        if spectator:getPosition() ~= player:getPosition() then
            local pos = player:getPosition()
            spectator:teleportTo(pos, true)
        end
    end

    addEvent(moveToPlayer, 100, spectatorName)
end

action:separator(" ")
action:register()

-- Reset storage
local loginSpectate = CreatureEvent("LoginSpectate")
function loginSpectate.onLogin(player)
    if player:getStorageValue(spectate_storage_id) == 1 then
        stopSpectate(player, false)
    end
    return true
end
loginSpectate:register()

-- Creatures re target
local retarget = CreatureEvent("RetargetThink")
function retarget.onThink(creature, interval)
    local target = creature:getTarget()
    if target ~= nil then
        if target:isPlayer() then
            local player = Player(target:getName())
            if player:getStorageValue(spectate_storage_id) == 1 then
                for spec, ply in pairs(spectating) do
                    if spec == player:getName() then
                        creature:addTarget(Player(ply))
                        creature:selectTarget(Player(ply))
                        print("Retargeting from " .. spec .. " to " .. ply)
                        return
                    end
                end
            end
        end
    end

end
retarget:register()