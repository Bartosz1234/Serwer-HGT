-- Splits a string with spaces
function split(string)
    local output = {}
    for i in string.gmatch(param, "%S+") do
        table.insert(i, output)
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
        local item = player:getSlotItem(i)
        if item ~= nil then
            item:remove()
        end
    end
end

function createCorpse(player, killer)
    -- Create blood
    local blood = Game.createItem(2016, 1, player:getPosition())
    blood:setAttribute(ITEM_ATTRIBUTE_FLUIDTYPE, 2)

    -- Create corpse and description
    local corpse = Game.createItem(3058, 1, player:getPosition())
    local desc = "You recognize " .. player:getName() .. ". He was killed by "
    if not killer:isPlayer() then
        desc = desc .. "a "
    end
    desc = desc .. killer:getName() .. "."
    corpse:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, desc)

    -- Move all items to the corpse
    for i = CONST_SLOT_HEAD, CONST_SLOT_AMMO do
        local item = player:getSlotItem(i)
        if item ~= nil then
            item:moveTo(corpse)
        end
    end
end
