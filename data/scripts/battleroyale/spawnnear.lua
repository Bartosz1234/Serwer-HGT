action = TalkAction("/spawnnear")

function action.onSay(player, words, param)
    if not player:getGroup():getAccess() then
        return true
    end

    spawnMonsterNearPlayer(param, player)
    return false
end

action:separator(" ")
action:register()