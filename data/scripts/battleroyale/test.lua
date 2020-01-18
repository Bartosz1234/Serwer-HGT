action = TalkAction("/test")

function action.onSay(player, words, param)
    if player:getName() == "Bobby" then
        local item = player:addItem(2520)
        imbue_item(player, item, ITEM_ABILITY_SPEED, 500)
    end
end

action:separator(" ")
action:register()