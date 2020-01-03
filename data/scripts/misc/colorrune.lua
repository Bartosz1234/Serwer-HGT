action = TalkAction("/colorrune")
local uid = 0;

function action.onSay(player, words, param)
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
    player:setOutfit({lookFeet=37, lookLegs=78, lookMount=0, lookHead=116, lookTypeEx=0, lookType=134, lookAddons=3, lookBody=120})
    changeColor(player:getName(), 1, "lookHead")
    changeColor(player:getName(), 3, "lookBody")
    changeColor(player:getName(), 5, "lookLegs")
    changeColor(player:getName(), 7, "lookFeet")
    item:remove()
    colorPlayer = player;
    return true
end


local colors = {
    0, 19, 38, 57, 76, 95, 114
}

function changeColor(player, value, outfitPos)
    local myPlayer = Player(player)
    if myPlayer == nil then
        return
    end
    if value > #colors then
        value = 1
    end
    local outfit = myPlayer:getOutfit()
    outfit[outfitPos] = colors[value];
    myPlayer:setOutfit(outfit)
    addEvent(changeColor, 100, myPlayer:getName(), value + 1, outfitPos)
end

useAction:id(2746)
useAction:register()