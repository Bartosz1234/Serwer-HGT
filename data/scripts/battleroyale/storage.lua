action = TalkAction("/storage")

function action.onSay(player, words, param)
    if not player:getGroup():getAccess() then
        return true
    end

    local params = split(param)
    local val = tonumber(params[1])
    if not val then
        player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "Usage: /storage key [value]")
        return false
    end

    if #params == 2 then
        player:setStorageValue(val, tonumber(params[2]))
    end
    player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "Storage(" .. val .."): " .. player:getStorageValue(val))
    return false
end

action:separator(" ")
action:register()