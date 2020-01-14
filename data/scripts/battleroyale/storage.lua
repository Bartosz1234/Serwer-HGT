action = TalkAction("/storage")

function action.onSay(player, words, param)
    local params = split(param)
    local val = tonumber(params[1])

    if #params == 2 then
        player:setStorageValue(tonumber(params[1]), tonumber(params[2]))
    end
    player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "Storage(" .. val .."): " .. player:getStorageValue(val))
end

action:separator(" ")
action:register()