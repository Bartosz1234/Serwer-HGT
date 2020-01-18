action = TalkAction("/test")

function action.onSay(player, words, param)
    if player:getName() == "Bobby" then
        local item = player:getSlotItem(CONST_SLOT_ARMOR)
        imbue_item(player, item, ITEM_ABILITY_SPEED, 10, true)
    end
end

action:separator(" ")
action:register()