action = TalkAction("/brplayers")

function action.onSay(player, words, param)
    if not player:getGroup():getAccess() then
        return
    end
    
    if param == nil then
        return
    end

    local brGame = BRGames[tonumber(param)]
    if brGame == nil then
        mprint(player, "No Game with ID " .. param .. "!")
        return
    end
    mprint(player, "Players: " .. brGame:getPlayersString())
end

action:separator(" ")
action:register()