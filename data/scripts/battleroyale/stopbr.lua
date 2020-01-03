action = TalkAction("/stopbr")

function action.onSay(player, words, param)
    if player:getName() ~= "Bobby" then
        return
    end
    
    local id = param
    local brGame = getBRGame(id)

    if brGame ~= nil then
        mprint(player, "Stopping Battle Royale game: " .. id)
        brGame:stopGame()
        BRGames[tonumber(id)] = nil
    end
end

action:separator(" ")
action:register()