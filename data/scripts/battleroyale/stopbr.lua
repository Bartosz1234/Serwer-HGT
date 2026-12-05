action = TalkAction("/stopbr")

function action.onSay(player, words, param)
    if not player:getGroup():getAccess() then
        return true
    end

    local id = tonumber(param) or 1
    local brGame = getBRGame(id)

    if brGame ~= nil then
        mprint(player, "Stopping Battle Royale game: " .. id)
        brGame:stopGame()
    end
end

action:separator(" ")
action:register()