action = TalkAction("/stopbr")

function action.onSay(player, words, param)
    if player:getName() ~= "Bobby" and player:getName() ~= "Mark" then
        return
    end
    
    local id = param
    local brGame = getBRGame(id)

    if brGame ~= nil then
        mprint(player, "Stopping Battle Royale game: " .. id)
        brGame:stopGame()
    end
end

action:separator(" ")
action:register()