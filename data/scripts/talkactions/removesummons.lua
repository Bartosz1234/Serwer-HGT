action = TalkAction("/removesummons")

function action.onSay(player, words, param)
    local summons = player:getSummons()
    for k, v in pairs(summons) do
        v:remove()
    end
end

action:register()