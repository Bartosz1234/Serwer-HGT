action = CreatureEvent()

function action.onLogin(player)
    addEvent(moveSummons, 1000, player:getName())

    return true
end

function moveSummons(playerName)
    local player = Player(playerName)
    if player == nil then
        addEvent(moveSummons, 1000, playerName)
        return
    end
    for k, v in pairs(player:getSummons()) do
        if v ~= nil then
            if v:getPosition().z ~= player:getPosition().z or v:getPosition():getDistance(player:getPosition()) > 9 then
                v:getPosition():sendMagicEffect(38)
                v:teleportTo(player:getPosition())
                v:getPosition():sendMagicEffect(38)
            end
        end
    end
    addEvent(moveSummons, 100, playerName)
end

action:register()

