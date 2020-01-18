action = TalkAction("/test")

function action.onSay(player, words, param)
    if player:getName() == "Bobby" then
        local item = player:addItem(2467, 1)
        item:setAbility(ITEM_ABILITY_ABSORBDEATH, 100)
    end
end

action:separator(" ")
action:register()