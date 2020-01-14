
action = TalkAction("/broadcast")
function action.onSay(player, words, param)
    if player:getName() ~= "Bobby" and player:getName() ~= "Mark" then
        return
    end

	broadcastMessage("Server is saving game in one minute. Please logout.", tonumber(param))
end

action:separator(" ")
action:register()
