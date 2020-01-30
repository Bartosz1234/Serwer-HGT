local imbuements = {
    [CONST_SLOT_HEAD] = {
        {ITEM_ABILITY_HEALTHGAIN, "Health Regeneration", 50, false, 10000}, -- Ability enum, name, value (additive), is%, cost
        {ITEM_ABILITY_MANAGAIN, "Mana Regeneration", 50, false, 10000}, -- Ability enum, name, value (additive), is%, cost
        {ITEM_ABILITY_MAXHITPOINTS, "Max Health", 200, false, 10000}, -- Ability enum, name, value (additive), is%, cost
        {ITEM_ABILITY_MAXMANAPOINTS, "Max Mana", 200, false, 10000}, -- Ability enum, name, value (additive), is%, cost
    },
    [CONST_SLOT_NECKLACE] = {
        nil,
    },
    [CONST_SLOT_BACKPACK] = {
        {ITEM_ABILITY_INVISIBLE, "Invisibility", 1, false, 5000}, -- Ability enum, name, value (additive), is%, cost
        {ITEM_ABILITY_MANASHIELD, "Mana Shield", 1, false, 5000}, -- Ability enum, name, value (additive), is%, cost
    },-
    [CONST_SLOT_ARMOR] = {
        {ITEM_ABILITY_ABSORBDEATH, "Death Protection", 10, true, 10000}, -- Ability enum, name, value (additive), is%, cost
        {ITEM_ABILITY_ABSORBICE, "Ice Protection", 20, true, 5000}, -- Ability enum, name, value (additive), is%, cost
        {ITEM_ABILITY_MANASHIELD, "Mana Shield", 1, false, 5000}, -- Ability enum, name, value (additive), is%, cost
    },
    [CONST_SLOT_RIGHT] = {
        {ITEM_ABILITY_ABSORBDEATH, "Death Protection", 10, true, 10000}, -- Ability enum, name, value (additive), is%, cost
        {ITEM_ABILITY_ABSORBICE, "Ice Protection", 20, true, 5000}, -- Ability enum, name, value (additive), is%, cost
    },
    [CONST_SLOT_LEFT] = {
    },
    [CONST_SLOT_LEGS] = {
        {ITEM_ABILITY_LIFELEECHAMOUNT, "Life Leech Amount", 20, true, 10000}, -- Ability enum, name, value (additive), is%, cost
        {ITEM_ABILITY_MANALEECHAMOUNT, "Mana Leech Amount", 20, true, 10000}, -- Ability enum, name, value (additive), is%, cost
        {ITEM_ABILITY_CRITICALHITCHANCE, "Critical Hit Chance", 20, true, 10000}, -- Ability enum, name, value (additive), is%, cost
    },
    [CONST_SLOT_FEET] = {
        {ITEM_ABILITY_SPEED, "Speed", 100, false, 10000}, -- Ability enum, name, value (additive), is%, cost
    },
    [CONST_SLOT_RING] = {
        nil,
    },
    [CONST_SLOT_AMMO] = {
        nil,
    },
}

local playerCurrentlyImbueing = {} -- [player:getName()] -> (slot)

local crystal = Action()
crystal:id(10614)

function crystal.onUse(player, item, fromPosition, target, toPosition, isHotkey)
    local equipped, slot = isEquipped(player, target)
    if equipped then
        if slot == CONST_SLOT_LEFT then
            genericModalWindow(player, "Error", "You cannot imbue weapons.")
        else
            imbueModalWindow(player, slot)
        end
    else
        genericModalWindow(player, "Error", "You must imbue an equipped item!")
    end
end
crystal:register()

function isEquipped(player, item)
    for i = CONST_SLOT_HEAD, CONST_SLOT_AMMO do
        local equip = player:getSlotItem(i)
        if equip ~= nil and item ~= nil then
            if equip:getUniqueId() == item:getUniqueId() then
                return true, i
            end
        end
    end
    return false, nil
end

function imbueModalWindow(player, slot)
    local title = "Imbue Item"
    local message = "Purchase an imbuement below:"
    modal = ModalWindow(1004, title, message)
    local choices = 0
    playerCurrentlyImbueing[player:getName()] = slot

    for i, imbuement in pairs(imbuements[slot]) do
        if imbuement ~= nil then
            local choice = "[" .. imbuement[5] .. "] " .. imbuement[2] .. " +" .. imbuement[3]
            if imbuement[4] then
                choice = choice .. "%"
            end
            modal:addChoice(i, choice)
            choices = choices + 1
        end
    end
 
    if choices > 0 then
        modal:addButton(100, "Imbue")
        modal:setDefaultEnterButton(100)
        modal:addButton(101, "Cancel")
        modal:setDefaultEscapeButton(101)
    else
        modal:addButton(101, "Cancel")
        modal:setDefaultEnterButton(101)
        modal:setDefaultEscapeButton(101)
    end
    
    player:registerEvent("imbueModalWindowEvent")
    modal:sendToPlayer(player)
end

local imbueModalWindowEvent = CreatureEvent("imbueModalWindowEvent")
function imbueModalWindowEvent.onModalWindow(player, modalWindowId, buttonId, choiceId)
    player:unregisterEvent("imbueModalWindowEvent")

    if buttonId == 100 then
        local slot = playerCurrentlyImbueing[player:getName()]
        local imbuement = imbuements[slot][choiceId]
        if imbuement ~= nil then
            if player:removeMoney(imbuement[5]) then
                addImbuement(player, player:getSlotItem(slot), imbuement)
                player:getPosition():sendMagicEffect(40)
            else
                genericModalWindow(player, "Error", "You do not have enough money!")
            end
        end
    end
    return true
end
imbueModalWindowEvent:register()


function addImbuement(player, item, imbuement)
    local amount = imbuement[3]

    -- To match the client side speed values
    if imbuement[1] == ITEM_ABILITY_SPEED then
        amount = amount * 2
    end

    if imbuement[1] == ITEM_ABILITY_HEALTHGAIN then
        item:setAbility(ITEM_ABILITY_HEALTHTICKS, 1000)
        item:setAbility(ITEM_ABILITY_REGENERATION, 1)
    end
    if imbuement[1] == ITEM_ABILITY_MANAGAIN then
        item:setAbility(ITEM_ABILITY_MANATICKS, 2000)
        item:setAbility(ITEM_ABILITY_REGENERATION, 1)
    end
    if imbuement[1] == ITEM_ABILITY_LIFELEECHAMOUNT then
        item:setAbility(ITEM_ABILITY_LIFELEECHCHANCE, 100)
    end
    if imbuement[1] == ITEM_ABILITY_MANALEECHAMOUNT then
        item:setAbility(ITEM_ABILITY_MANALEECHCHANCE, 100)
    end
    if imbuement[1] == ITEM_ABILITY_CRITICALHITCHANCE then
        item:setAbility(ITEM_ABILITY_CRITICALHITAMOUNT, 50)
    end

    imbue_item(player, item, imbuement[1], amount, true)
end

function genericModalWindow(player, title, message)
    player:registerEvent("genericModalWindow")

    modal = ModalWindow(1004, title, message)
    modal:addButton(100, "Ok")
    modal:setDefaultEnterButton(100)
    modal:setDefaultEscapeButton(100)

    modal:sendToPlayer(player)
end

local modalWindowGeneric = CreatureEvent("genericModalWindow")
function modalWindowGeneric.onModalWindow(player, modalWindowId, buttonId, choiceId)
    player:unregisterEvent("genericModalWindow")
    return true
end
modalWindowGeneric:register()