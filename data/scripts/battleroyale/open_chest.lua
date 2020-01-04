local chest = Action()

local loot_table = { -- {random rolls below this number, Item ID, Item count}
    {30, 7620, 20}, -- Mana Potion
    {50, 2268, 20}, -- SD
    {60, 2304, 30}, -- GFB
    {80, 2293, 15}, -- MWALL
    {100, 2278, 5}  -- Paralyze
}

function givePlayerRandomItem(player, chest)
    local val = math.random(1, 100)
    for i = 1, #loot_table do
        if loot_table[i][1] >= val then
            local item = player:addItem(loot_table[i][2], loot_table[i][3])
            chest:getPosition():sendMagicEffect(40)
            chest:remove()
            local outputstr = "+" .. loot_table[i][3] .. " " .. item:getName()
            if loot_table[i][3] > 1 then
                outputstr = outputstr .. "s"
            end
            player:say(outputstr, TALKTYPE_MONSTER_SAY)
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

local debugChat = TalkAction("/lootchest")

function debugChat.onSay(player, words, param)
    if player:getName() ~= "Bobby" then
        return
    end
    
    local item = Game.createItem(1746, 1, player:getPosition())
    item:setAttribute(ITEM_ATTRIBUTE_ACTIONID, 7500)
    player:getPosition():sendMagicEffect(15)
end

debugChat:register()
