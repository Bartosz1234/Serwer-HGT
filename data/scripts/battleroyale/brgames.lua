action = TalkAction("/brgames")

function action.onSay(player, words, param)
    mprint(player, "**Battle Royale Games**")

    for k, v in pairs(BRGames) do
        if v ~= nil then
            mprint(player, "    : " .. k)
        end
    end
end

action:separator(" ")
action:register()