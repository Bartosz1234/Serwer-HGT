local SCROLL_TYPE_EXPERIENCE = 1
local SCROLL_TYPE_HASTE = 2
local SCROLL_TYPE_SDSCROLL = 3
local SCROLL_TYPE_HEALTH = 4
local SCROLL_ID = 5952

local loot_table = { -- {random rolls below this number, Item ID, Item count}
    {25, 7620, 20}, -- Mana Potion
    {30, SCROLL_ID, SCROLL_TYPE_HEALTH}, -- Scroll of health
    {50, 2268, 20}, -- SD
    {60, SCROLL_ID, SCROLL_TYPE_SDSCROLL}, -- Scroll of Haste
    {70, 2293, 15}, -- MWALL
    {75, 2278, 5},  -- Paralyze
    {80, 2352, 1},  -- Crystal Arrow
    {90, SCROLL_ID, SCROLL_TYPE_EXPERIENCE}, -- Scroll of Experience
    {100, SCROLL_ID, SCROLL_TYPE_HASTE} -- Scrol of Haste
}

local scroll_table = {
    {60, "small"},
    {90, "medium"},
    {100, "large"}
}

local chest = Action()

function givePlayerRandomItem(player, chest)
    local val = math.random(1, 100)
    for i = 1, #loot_table do
        if loot_table[i][1] >= val then
            local item = ''
            local count = 0

            if loot_table[i][2] == SCROLL_ID then -- If this is a scroll, figure out the proper experience/haste
                item = player:addItem(loot_table[i][2], 1)
                count = 1
                setupScroll(item, loot_table[i][3])
            else
                count = loot_table[i][3]
                item = player:addItem(loot_table[i][2], count)
                setupAttributes(item)
            end


            chest:getPosition():sendMagicEffect(40)
            chest:remove()

            local outputstr = "+" .. count .. " " .. item:getName()
            if count > 1 then
                outputstr = outputstr .. "s"
            end
            player:say(outputstr, TALKTYPE_MONSTER_SAY)
            return
        end
    end
end 

function setupAttributes(item)
    if item:getId() == 2352 then -- Crystal arrow
        item:setAttribute(ITEM_ATTRIBUTE_NAME, "pathfinder arrow")
        item:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Finds the safest place around.")
    end
end

function setupScroll(item, scroll_type)
    local scroll_val = "small"

    local val = math.random(1, 100)
    for i = 1, #scroll_table do
        if scroll_table[i][1] >= val then
            scroll_val = scroll_table[i][2]
            break
        end
    end

    if scroll_type == SCROLL_TYPE_EXPERIENCE then
        item:setAttribute(ITEM_ATTRIBUTE_NAME, "scroll of " .. scroll_val .. " experience")
    elseif scroll_type == SCROLL_TYPE_HASTE then
        item:setAttribute(ITEM_ATTRIBUTE_NAME, "scroll of " .. scroll_val .. " haste")
    elseif scroll_type == SCROLL_TYPE_SDSCROLL then
        item:setAttribute(ITEM_ATTRIBUTE_NAME, "scroll of " .. scroll_val .. " sudden death damage")
    elseif scroll_type == SCROLL_TYPE_HEALTH then
        item:setAttribute(ITEM_ATTRIBUTE_NAME, "scroll of " .. scroll_val .. " health")
    end
end

function chest.onUse(player, item, fromPosition, itemEx, toPosition, isHotkey) -- now we can design the action itself
    if player:getStorageValue(spectate_storage_id) == 1 then
        return
    end
    
    local brGame = getBRGameWithChest(item)
    brGame:doSpawnChest(item:getPosition())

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
