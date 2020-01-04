action = TalkAction("/spawnnear")

function action.onSay(player, words, param)
    spawnMonsterNearPlayer(param, player)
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
            offset.x = 8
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
        if monster then
            position:sendMagicEffect(11)
            doSpawn = false
        end
    end
end

action:separator(" ")
action:register()