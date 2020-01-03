local chest = Action()

function chest.onUse(player, item, fromPosition, itemEx, toPosition, isHotkey) -- now we can design the action itself
    mprint(player, "We used this item: " .. item.itemid)
    return true
end

chest:aid(7500)
chest:register()