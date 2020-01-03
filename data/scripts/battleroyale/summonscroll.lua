action = TalkAction("/scroll")


function action.onSay(player, words, param)
    if player:getName() ~= 'Bobby' then
        return
    end
    if param == '' then
        return
    end
    mprint(player, "here")

    local monster = MonsterType(param)
    if not monster then
        return
    end

    local item = player:addItem(5952, 1)
    player:getPosition():sendMagicEffect(15)
    item:setAttribute(ITEM_ATTRIBUTE_NAME, "Scroll of Summon " .. param)
end

action:separator(" ")
action:register()

local scroll = Action()
scroll:id(5952)

function scroll.onUse(player, item, fromPosition, target, toPosition, isHotkey)
    local words = split(item:getName())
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
    player:getPosition():sendMagicEffect(6)
end

scroll:register()