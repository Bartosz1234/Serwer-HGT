action = TalkAction("/spawnnear")

function action.onSay(player, words, param)
    spawnMonsterNearPlayer(param, player)
end

action:separator(" ")
action:register()