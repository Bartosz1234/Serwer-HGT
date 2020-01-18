action = TalkAction("/test")

function action.onSay(player, words, param)
    if player:getName() == "Bobby" then
        mprint(player, "Money: " .. player:getMoney())
        mprint(player, "Remove money: " .. tostring(player:removeMoney(10000)))
        --local item = player:getSlotItem(CONST_SLOT_ARMOR)
        local item = player:addItem(2467, 1)
        imbue_item(player, item, ITEM_ABILITY_SPEED, 10, true)
        print("Item slot id: " .. tostring(item:getType():getSlotPosition() == CONST_SLOT_ARMOR))
    end
end

action:separator(" ")
action:register()