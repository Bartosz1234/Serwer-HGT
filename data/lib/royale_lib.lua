-- Splits a string with spaces
function split(string)
    local output = {}
    for i in string.gmatch(param, "%S+") do
        table.insert(i, output)
    end
    return output
end

-- Forces monster say on a player
function mprint(player, words)
    player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, words)
end

-- Sets a players EXP to a given value
function setExp(player, value)
    local diff = value - player:getExperience()

    if diff > 0 then
        player:addExperience(diff)
    else
        player:removeExperience(diff * -1)
    end
end