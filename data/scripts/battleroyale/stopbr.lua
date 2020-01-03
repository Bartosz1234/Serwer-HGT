action = TalkAction("/stopbr")

function action.onSay(player, words, param)
    local id = param
    local brGame = getBRGame(id)

    if brGame ~= nil then
        print("Stopping Battle Royale game: " .. id)
        brGame:stopGame()
        BRGames[tonumber(id)] = nil
    end
end

action:separator(" ")
action:register()