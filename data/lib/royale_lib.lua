
br_monster_table = {
    {46, 55, "Orc Berserker", 5, 5},
    {50, 65, "Crypt Shambler", 2, 7},
    {55, 65, "Crypt Shambler", 2, 6}, -- Zerkers are gone so double down on crypt shamblers
    {65, 999, "Fire Elemental", 5, 7},
    {40, 55, "Dragon", 5, 13},
    {50, 70, "Giant Spider", 7, 13},
    {55, 70, "Dragon Lord", 10, 13},
    {70, 80, "Hydra", 20, 13},
    {75, 80, "Serpent Spawn", 25, 30},
    {80, 90, "Behemoth", 35, 13},
    {90, 999, "Demon", 50, 13},
}
startPos = Position(940, 920, 1)
endPos = Position(1065, 1073, 15)

counter_ids = {1617, 1618, 1620, 1621}

lever_positions = {
    Position(1037, 978, 7),
    Position(977, 1034, 7),
}

-- Splits a string with spaces
function split(string)
    local output = {}
    for i in string:gmatch("%S+") do
        table.insert(output, i)
    end
    return output
end

-- Splits a string with spaces
function splitLine(string)
    local output = {}
    for i in string:gmatch("[^\r\n]+") do
        table.insert(output, i)
    end
    return output
end
-- Forces monster say on a player
function mprint(player, words)
    player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, words)
end

-- Sets a players EXP to a given value
function setExp(player, value)
    local diff = value - player:getExperience()

    if diff > 0 then
        player:addExperience(diff)
    else
        player:removeExperience(diff * -1)
    end
end

local removeConditions = {
    CONDITION_POISON,
    CONDITION_FIRE,
    CONDITION_ENERGY,
    CONDITION_BLEEDING,
    CONDITION_PARALYZE,
    CONDITION_DRUNK,
    CONDITION_EXHAUST_WEAPON,
    CONDITION_EXHAUST,
    CONDITION_EXHAUSTED,
    CONDITION_DROWN,
    CONDITION_FREEZING,
    CONDITION_DAZZLED,
    CONDITION_CURSED,
    CONDITION_EXHAUST_COMBAT,
    CONDITION_EXHAUST_HEAL,
    CONDITION_SPELLCOOLDOWN,
    CONDITION_SPELLGROUPCOOLDOWN,
}
function removeAllConditions(player)
    for i = 1, #removeConditions do
        player:removeCondition(removeConditions[i], CONDITIONID_COMBAT, 0, true)
        player:setSkullTime(0)
    end
end

function removeEquipment(player)
    for i = CONST_SLOT_HEAD, CONST_SLOT_AMMO do
--        if i ~= CONST_SLOT_BACKPACK then
            local item = player:getSlotItem(i)
            if item ~= nil then
                item:remove()
            end
--        else
--            local item = player:getSlotItem(i)
--            for a = 1, item:getCapacity() do
--                print("Checking item bp slot " .. a)
--                local bp_item = item:getItem(a)
--                if bp_item ~= nil then
--                    print("bp item is not nil, id: " .. bp_item:getId())
--                    bp_item:remove()
--                end
--            end
--        end
    end
end

function createCorpse(player, killer)
    -- Create blood
    local blood = Game.createItem(2016, 1, player:getPosition())
    blood:setAttribute(ITEM_ATTRIBUTE_FLUIDTYPE, 2)

    -- Create corpse and description
    local corpse = Game.createItem(3058, 1, player:getPosition())
    local desc = "You recognize " .. player:getName() .. "."

    if killer ~= nil then
        desc = desc .. " He was killed by "
        if not killer:isPlayer() then
            desc = desc .. "a "
        end
        desc = desc .. killer:getName() .. "."
    end
    corpse:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, desc)

    -- Move all items to the corpse
    for i = CONST_SLOT_HEAD, CONST_SLOT_AMMO do
        local item = player:getSlotItem(i)
        if item ~= nil then
            item:moveTo(corpse)
        end
    end
end

function getChestSpawnPoints()
    local chestPositions = {}
    local locationItemId = 1617

    for x = startPos.x, endPos.x do
        for y = startPos.y, endPos.y do
            for z = startPos.z, endPos.z do
                local tile = Tile(Position(x, y, z))
                if tile ~= nil then
                    for _, id in pairs(counter_ids) do
                        local item = tile:getItemById(id)
                        if item ~= nil then
                            table.insert(chestPositions, Position(x, y, z))
                        end
                    end
                end
            end
        end
    end

    print("Found " .. #chestPositions .. " chest positions.")
    return chestPositions
end

function destroyAllMonsters()
    for x = startPos.x, endPos.x do
        for y = startPos.y, endPos.y do
            for z = startPos.z, endPos.z do
                local tile = Tile(Position(x, y, z))
                if tile ~= nil then
                    local monsters = tile:getCreatures()
                    if monsters ~= nil then
                        for k, v in pairs(monsters) do
                            if v:isMonster() then
                                v:remove()
                            end
                        end
                    end
                end
            end
        end
    end
end

function spawnRandomMonsterNearPlayer(player, tick)
    local monsters = {}
    for i = 1, #br_monster_table do
        if player:getLevel() >= br_monster_table[i][1] and player:getLevel() < br_monster_table[i][2] then
            if tick % br_monster_table[i][5] == 0 then
                table.insert(monsters, br_monster_table[i][3])
            end
        end
    end

    local ret = {}
    for i = 1, #monsters do
        local mon = spawnMonsterNearPlayer(monsters[i], player)
        if mon ~= nil then
            table.insert(ret, mon)
        end
    end

    return ret
end

function spawnMonsterNearPlayer(monsterName, player)
    local doSpawn = true
    local tries = 0

    while doSpawn and tries < 10 do
        local offset = {}
        local val = math.random(1, 4)
        if val == 1 then
            offset.x = -8
            offset.y = math.random(-10, 10)
        elseif val == 2 then
            offset.x = 9
            offset.y = math.random(-10, 10)
        elseif val == 3 then
            offset.x = math.random(-10, 10)
            offset.y = -6
        elseif val == 4 then
            offset.x = math.random(-10, 10)
            offset.y = 7
        end

        local position = Position(player:getPosition().x + offset.x, player:getPosition().y + offset.y, player:getPosition().z)
        local monster = Game.createMonster(monsterName, position, true)
        
        tries = tries + 1
        if monster ~= nil then
            position:sendMagicEffect(11)
            doSpawn = false
            return monster
        end
    end
end

function distance(a, b)
    return math.sqrt(math.pow(b.x - a.x, 2) + math.pow(b.y - a.y, 2))
end

function addGates(startPos, endPos)
    local gate_id = 9486
    for x = startPos.x, endPos.x do
        for y = startPos.y, endPos.y do
            for z = startPos.z, endPos.z do
                local item = Tile(Position(x, y, z)):getItemById(gate_id)
                if item == nil then
                    Game.createItem(gate_id, 1, Position(x, y, z))
                    Position(x, y, z):sendMagicEffect(11)
                end
            end
        end
    end
end

function removeGates(startPos, endPos)
    local gate_id = 9486
    for x = startPos.x, endPos.x do
        for y = startPos.y, endPos.y do
            for z = startPos.z, endPos.z do
                local item = Tile(Position(x, y, z)):getItemById(gate_id)
                if item ~= nil then
                    item:remove()
                    Position(x, y, z):sendMagicEffect(3)
                end
            end
        end
    end
end

function posstr(position)
    return "(" .. position.x .. ", " .. position.y .. ", " .. position.z .. ")"
end

function getDir(a, b)
    local dist = distance(a, b)

    local aPos = {x = a.x + .0, y = a.y + .0, a.z + .0}
    local bPos = {x = b.x + .0, y = b.y + .0, b.z + .0}
    local dir = {
        x = (bPos.x - aPos.x) / dist,
        y = (bPos.y - aPos.y) / dist,
        z = 0
    }
    
    return dir
end

function isAlphaNum(sIn)
    return (string.match(sIn,"[^%w%s]") == nil)
end

function isAlpha(sIn)
    return (string.match(sIn,"[^%w%d]") == nil)
end

function containsNumber(sIn)
    for c in string.gmatch(sIn, ".") do
        if tonumber(c) ~= nil then
            return true
        end
    end
    return false
end

function setupSpawnInventory(player)
    removeEquipment(player)
    player:addItem(1988, 1)
    player:addItem(7620, 1)
    player:addItem(7589, 1)
    player:addItem(7590, 1)
    player:addItem(2268, 1)
    player:addItem(2293, 1)
    player:addItem(2278, 1)
    player:addItem(2274, 1)
end

function sendText(message, position)
    local players = Game.getPlayers();

    if players ~= nil and #players >= 1 then
        players[1]:say(message, TALKTYPE_MONSTER_SAY, false, 0, position)
    end
end

function sendText(message, position, effect)
    local players = Game.getPlayers()

    if players ~= nil and #players >= 1 then
        players[1]:say(message, TALKTYPE_MONSTER_SAY, false, 0, position)

        if effect ~= nil and effect > 0 then
            position:sendMagicEffect(effect)
        end
    end
end

function resetLevers()
    for _, pos in pairs(lever_positions) do
        resetLever(pos)
    end
end

function resetLever(position)
    local item = Tile(position):getItemById(1946)

    if item ~= nil then
        item:transform(1945)
    end
end

function sendBroadcastMessage(player, message)
    player:sendTextMessage(MESSAGE_LOOT, message)
    player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE, message)
end

function trim(s)
    return (s:gsub("^%s*(.-)%s*$", "%1"))
 end
