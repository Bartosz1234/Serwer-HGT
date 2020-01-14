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
        broadcastDeath(creature, killer)
        return false
    end
end
death:register()

function broadcastDeath(creature, killer)
    if killer ~= nil then
        if killer:isMonster() then
            broadcastMessage(creature:getName() .. " has been killed by a " .. killer:getName() .. "!", 31)
            broadcastMessage(creature:getName() .. " has been killed by a " .. killer:getName() .. "!", 36)
        else
            broadcastMessage(creature:getName() .. " has been killed by " .. killer:getName() .. "!", 31)
            broadcastMessage(creature:getName() .. " has been killed by " .. killer:getName() .. "!", 36)

            local playerKiller = Player(killer:getName())
            playerKiller:setStorageValue(storage_battle_token, playerKiller:getStorageValue(storage_battle_token) + 1)
            sendBroadcastMessage(playerKiller, "You earned 1 battle token for killing " .. creature:getName() .. "!")
        end
    else
        broadcastMessage(creature:getName() .. " has been killed!", 31)
        broadcastMessage(creature:getName() .. " has been killed!", 36)
    end
end

local login = CreatureEvent("RegisterPlayerKilledInBRGame")
function login.onLogin(player)
    player:registerEvent("PlayerKilledInBRGame")
    return true
end

login:register()