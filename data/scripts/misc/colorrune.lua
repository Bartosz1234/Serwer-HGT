action = TalkAction("/colorrune")
local uid = 0;

function action.onSay(player, words, param)
    if not player:getGroup():getAccess() then
        return true
    end

    local item = player:addItem(2746, 1)
    item:setAttribute(ITEM_ATTRIBUTE_NAME, "Colorful Rose")
    uid = item:getUniqueId()
    for k, v in pairs(player:getOutfit()) do
        mprint(player, k .. ": " .. v)
    end
end

action:register()

useAction = Action()
local colorPlayer

function useAction.onUse(player, item, fromPosition, itemEx, toPosition, isHotkey)
    changeColor(player:getName(), 1, "lookHead")
    changeColor(player:getName(), 3, "lookBody")
    changeColor(player:getName(), 5, "lookLegs")
    changeColor(player:getName(), 7, "lookFeet")
    item:remove()
    colorPlayer = player;
    return true
end


local colors_bw = {
    0, 19, 38, 57, 76, 95, 114
}
local colors_green = {
    5, 25, 44, 63, 82, 101, 120
}

function changeColor(player, value, outfitPos)
    local myPlayer = Player(player)
    if myPlayer == nil then
        return
    end
    if value > #colors_bw then
        value = 1
    end
    local outfit = myPlayer:getOutfit()
    outfit[outfitPos] = colors_bw[value];
    myPlayer:setOutfit(outfit)
    addEvent(changeColor, 50, myPlayer:getName(), value + 1, outfitPos)
end

useAction:id(2746)
useAction:register()