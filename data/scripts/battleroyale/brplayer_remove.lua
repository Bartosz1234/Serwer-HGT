action = CreatureEvent("PlayerLogOutOfBRGame")
action:type("logout")

function action.onLogout(player)
    local brGame = getBRGameWithPlayerName(player:getName())
    if brGame ~= nil then
        print("Found a game with the player " .. player:getName())
        brGame:removePlayer(player)
    else
        player:teleportTo(player:getTown():getTemplePosition()) -- Still teleport them to the temple
        print("Could not find a game with player " .. player:getName())
    end

    return true
end

action:register()

death = CreatureEvent("PlayerKilledInBRGame")
death:type("preparedeath")

function death.onPrepareDeath(creature, killer)
    print("creature death.. " .. creature:getName())
    local brGame = getBRGameWithPlayerName(creature:getName())
    if brGame == nil then
        return true
    else
        -- Gotta manually create a corpse and drop everything they had
        createCorpse(creature, killer)
        brGame:removePlayer(creature)
        return false
    end
end
death:register()

local login = CreatureEvent("RegisterPlayerKilledInBRGame")
function login.onLogin(player)
    player:registerEvent("PlayerKilledInBRGame")
    return true
end

login:register()