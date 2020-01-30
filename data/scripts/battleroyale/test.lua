action = TalkAction("/test")

function action.onSay(player, words, param)
    if player:getGroup():getAccess() then
        --local item = player:getSlotItem(CONST_SLOT_ARMOR)
        local item = player:addItem(2183, 1)
        imbue_item(player, item, ITEM_ABILITY_CRITICALHITCHANCE, 100, true)
        imbue_item(player, item, ITEM_ABILITY_CRITICALHITAMOUNT, 200, true)

        local item2 = player:addItem(2183, 1)
        imbue_item(player, item2, ITEM_ABILITY_LIFELEECHCHANCE, 100, true)
        imbue_item(player, item2, ITEM_ABILITY_LIFELEECHAMOUNT, 200, true)
    end
end

action:separator(" ")
action:register()