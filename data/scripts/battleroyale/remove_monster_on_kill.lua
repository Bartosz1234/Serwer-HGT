local action = CreatureEvent("BRCreatureKill")

function action.onKill(creature, target)
    local position = target:getPosition()

    -- Scroll creation chance
    local randScroll = math.random(1, 10)
    if randScroll == 1 then
        addEvent(createScrollOnMonster, 100, position, target:getName())
    end

    -- Add money for the kill
    giveMoneyForKill(creature, target)

    -- Remove monster from BRGame instance
    local brGame = getBRGameWithPlayerName(creature:getName())
    if brGame ~= nil then
        local val = brGame:tryRemoveMonster(target)
    end
    return true
end

function giveMoneyForKill(player, monster)
    for k, v in ipairs(br_monster_table) do
        if v[3] == monster:getName() then
            player:addItem(2152, v[4])
            return
        end
    end
end

function createScrollOnMonster(position, creatureName)
    local item = Game.createItem(5952, 1, position)
    item:setAttribute(ITEM_ATTRIBUTE_NAME, "scroll of summon " .. creatureName)
    addEvent(sendMagic, 1, position, 40)
    addEvent(sendMagic, 300, position, 40)
    addEvent(sendMagic, 600, position, 40)
end

function sendMagic(position, effect)
    position:sendMagicEffect(effect)
end

action:register()

local login = CreatureEvent("RegisterBRCreatureKill")

function login.onLogin(player)
    player:registerEvent("BRCreatureKill")
    return true
end

login:register()