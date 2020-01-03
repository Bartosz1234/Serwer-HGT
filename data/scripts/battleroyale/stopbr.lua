action = TalkAction("/stopbr")

function action.onSay(player, words, param)
    local id = param
    local brGame = getBRGame(id)

    if brGame ~= nil then
        print("Stopping Battle Royale game: " .. id)
        brGame:stopGame()
    end
end

action:separator(" ")
action:register()