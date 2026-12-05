action = TalkAction("/testitem")

ids = {2461, 2467, 2468, 2643, 2200}

function action.onSay(player, words, param)
    if not player:getGroup():getAccess() then
        return true
    end

    for i = 1, #ids do
        local item = player:addItem(ids[i], 1)
    end
end

action:register()
