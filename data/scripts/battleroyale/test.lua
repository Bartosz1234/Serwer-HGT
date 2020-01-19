action = TalkAction("/test")

function action.onSay(player, words, param)
    if player:getName() == "Bobby" then
        --local item = player:getSlotItem(CONST_SLOT_ARMOR)
        local item = player:getSlotItem(CONST_SLOT_LEFT)
        imbue_item(player, item, ITEM_ABILITY_MANALEECHCHANCE, 100, true)
        imbue_item(player, item, ITEM_ABILITY_MANALEECHAMOUNT, 100, true)
    end
end

action:separator(" ")
action:register()