local chest = Action()

local loot_table = {
    {30, 7620, 20}, -- {random rolls below this number, Item ID, Item count}
    {50, 2268, 20},
    {60, 2304, 30},
    {100, 2376, 1}
}

function givePlayerRandomItem(player, chest)
    local val = math.random(1, 100)
    for i = 1, #loot_table do
        if loot_table[i][1] >= val then
            player:addItem(loot_table[i][2], loot_table[i][3])
            chest:getPosition():sendMagicEffect(40)
            chest:remove()
            return
        end
    end
end 

function chest.onUse(player, item, fromPosition, itemEx, toPosition, isHotkey) -- now we can design the action itself
    mprint(player, "We used this item: " .. item.itemid)
    givePlayerRandomItem(player, item)    
    return true
end

chest:aid(7500)
chest:register()