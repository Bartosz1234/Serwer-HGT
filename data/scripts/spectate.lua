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
    if player:getName() ~= "Bobby" then
        return
    end
    
    if Player(param) ~= nil then
        spectate(player, Player(param))
        mprint(player, "Spectating " .. param)
    else
        showSpectateWindow(player)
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

function resetSpectators()
    for k, v in pairs(spectating) do
        if k:getStorageValue(spectate_storage_id) == 1 then
            stopSpectate(Player(k), true)
        end
    end
end

function stopSpectate(spectator, changeSpeed)
    if spectator:getStorageValue(spectate_storage_id) == 0 then
        return
    end
    spectator:setStorageValue(spectate_storage_id, 0)
    spectator:teleportTo(spectator:getTown():getTemplePosition())
    spectator:setGhostMode(false)
    spectating[spectator:getName()] = nil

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
    player:setStorageValue(spectate_storage_id, 0)
    return true
end
loginSpectate:register()

-- Spectate lever
local specLever = Action()

function specLever.onUse(player, item, fromPosition, itemEx, toPosition, isHotkey)
    showSpectateWindow(player)

    if item:getId() == 1945 then
        item:transform(1946)
    elseif item:getId() == 1946 then
        item:transform(1945)
    end
end
specLever:aid(7510)
specLever:register()

function showSpectateWindow(player)
    -- Modal window
    local playerCount = 0
    for k, game in pairs(BRGames) do
        for _, player in pairs(game.players) do
            playerCount = playerCount + 1
        end
    end

    local desc = "Players:"
    if playerCount == 0 then
        desc = desc .. "\n<None>"
    end
    local modal = ModalWindow(1001, "Spectate Player", desc)

    if playerCount > 0 then
        modal:addButton(100, "Spectate")
        modal:setDefaultEnterButton(100)
    else
        modal:setDefaultEnterButton(101)
    end
    
    modal:addButton(101, "Cancel")
    modal:setDefaultEscapeButton(101)

    for k, game in pairs(BRGames) do
        for _, player in pairs(game.players) do
            modal:addChoice(player:getGuid(), player:getName())
        end
    end

    modal:sendToPlayer(player)
    player:registerEvent("modalWindowSpectate")
end

local modalWindowSpectate = CreatureEvent("modalWindowSpectate")
function modalWindowSpectate.onModalWindow(player, modalWindowId, buttonId, choiceId)
    if modalWindowId == mainWindowId then
        player:unregisterEvent("modalWindowSpectate")
    end

    if buttonId == 100 then 
        for k, p in pairs(Game.getPlayers()) do
            if p:getGuid() == choiceId then
                print("Found player: " .. p:getName())
                spectate(player, p)
                return
            end
        end

    end

    return true
end
modalWindowSpectate:register()