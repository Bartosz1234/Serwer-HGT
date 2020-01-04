action = TalkAction("/scroll")
HASTE_STORAGE = 3000

function action.onSay(player, words, param)
    if player:getName() ~= 'Bobby' and player:getName() ~= 'Greg' then
        return
    end
    if param == '' then
        return
    end

    local item = player:addItem(5952, 1)
    player:getPosition():sendMagicEffect(15)
    item:setAttribute(ITEM_ATTRIBUTE_NAME, "scroll of " .. param)
end

action:separator(" ")
action:register()

local scroll = Action()
scroll:id(5952)


function scroll.onUse(player, item, fromPosition, target, toPosition, isHotkey)
    local words = split(item:getName())
    if words[3] == 'summon' then
        summonScroll(player, item, fromPosition, target, toPosition, isHotkey, words)
        return true 
    end

    if words[4] == 'experience' then
        expScroll(player, item, fromPosition, target, toPosition, isHotkey, words)
        return true 
    end

    if words[4] == 'haste' then
        hasteScroll(player, item, fromPosition, target, toPosition, isHotkey, words)
    end

    if words[4] == 'sudden' then
        damageScroll(player, item, fromPosition, target, toPosition, isHotkey, words)
    end
end

function damageScroll(player, item, fromPosition, target, toPosition, isHotkey, words)
    mprint(player, "damage scroll: " .. words[3])
    if string.lower(words[3]) == 'small' then
        player:setStorageValue(3001, player:getStorageValue(3001) + 2)
    elseif string.lower(words[3]) == 'medium' then
        player:setStorageValue(3001, player:getStorageValue(3001) + 4)
    elseif string.lower(words[3]) == 'large' then
        player:setStorageValue(3001, player:getStorageValue(3001) + 6)
    end

    player:getPosition():sendMagicEffect(32)
    item:remove()
end

function hasteScroll(player, item, fromPosition, target, toPosition, isHotkey, words)
    local val = 0
    if string.lower(words[3]) == 'small' then
        val = 50
    elseif string.lower(words[3]) == 'medium' then
        val = 100
    elseif string.lower(words[3]) == 'large' then
        val = 200
    end
    
    if player:getStorageValue(HASTE_STORAGE) == -1 then
        player:setStorageValue(HASTE_STORAGE, 0)
    end
    player:changeSpeed(val)    
    player:setStorageValue(HASTE_STORAGE, player:getStorageValue(HASTE_STORAGE) + val)
    player:getPosition():sendMagicEffect(32)
    item:remove()
end

function expScroll(player, item, fromPosition, target, toPosition, isHotkey, words)
    local val = 0
    if string.lower(words[3]) == 'small' then
        val = 600000
    elseif string.lower(words[3]) == 'medium' then
        val = 1200000
    elseif string.lower(words[3]) == 'large' then
        val = 3000000
    end
    player:addExperience(val)
    player:getPosition():sendMagicEffect(49)
    item:remove()
end

function summonScroll(player, item, fromPosition, target, toPosition, isHotkey, words)
    local name = ""

    for i = 4, #words do
        name = name .. words[i]
        if i < #words then
            name = name .. " "
        end
    end
	local position = player:getPosition()
    local summon = Game.createMonster(name, position, true)
    player:addSummon(summon)
    player:say("AK TIR " .. string.upper(name), TALKTYPE_MONSTER_SAY)
    item:remove()   

    if not summon then
        return
    end
    summon:getPosition():sendMagicEffect(12)
    summon:changeSpeed(summon:getSpeed())
    player:getPosition():sendMagicEffect(6)
end

scroll:register()

local login = CreatureEvent("setvalues")

function login.onLogin(player)
    player:setStorageValue(3000, 0)
    player:setStorageValue(3001, 10)
    return true
end

login:register()