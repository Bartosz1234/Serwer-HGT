action = TalkAction("/storage")

function action.onSay(player, words, param)
    local val = tonumber(param)
    player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "Storage(" .. val .."): " .. player:getStorageValue(val))
end

action:separator(" ")
action:register()