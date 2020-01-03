action = CreatureEvent("PlayerLogOutOfBRGame")
action:type("logout")

function action.onLogout(player)
    local brGame = getBRGameWithPlayer(player)
    if brGame ~= nil then
        print("Found a game with the player " .. player:getName())
        brGame:removePlayer(player)
    else
        print("Could not find a game with player " .. player:getName())
    end
    return true
end

action:register()