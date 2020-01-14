
action = TalkAction("/outfit")
function action.onSay(player, words, param)
    if player:getName() ~= "Bobby" and player:getName() ~= "Mark" and not player:getGroup():getAccess() then
        return
    end

    for k, v in pairs(player:getOutfit()) do
        mprint(player, k .. "=" .. v)
    end

    if param ~= '' then
        player:setOutfit({lookType=tonumber(param)})
    end
end

action:separator(" ")
action:register()
