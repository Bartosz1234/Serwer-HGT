local action = CreatureEvent("BRCreatureKill")

function action.onKill(creature, target)
    local brGame = getBRGameWithPlayerName(creature:getName())
    if brGame ~= nil then
        local val = brGame:tryRemoveMonster(target)
    end
    return true
end

action:register()

local login = CreatureEvent("RegisterBRCreatureKill")

function login.onLogin(player)
    player:registerEvent("BRCreatureKill")
    return true
end

login:register()