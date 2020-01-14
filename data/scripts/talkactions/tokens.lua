action = TalkAction("!tokens")
function action.onSay(player, words, param)
    mprint(player, "You have " .. player:getStorageValue(storage_battle_token) .. " battle tokens!")
end

action:separator(" ")
action:register()
