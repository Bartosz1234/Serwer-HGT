action = TalkAction("/brgames")

function action.onSay(player, words, param)
    mprint(player, "**Battle Royale Games**")

    for k, v in pairs(BRGames) do
        mprint(player, "    : " .. k)
    end
end

action:separator(" ")
action:register()