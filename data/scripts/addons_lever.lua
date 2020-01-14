storage_battle_token = 3004
local outfits = {
    {128, "Citizen", 25},
    {129, "Hunter", 25},
    {130, "Mage", 25},
    {131, "Knight", 25},
    {132, "Nobleman", 25},
    {133, "Summoner", 25},
    {134, "Warrior", 25},
    {143, "Barbarian", 25},
    {144, "Druid", 25},
    {145, "Wizard", 25},
    {146, "Oriental", 25},
    {151, "Pirate", 25},
    {152, "Assassin", 25},
    {153, "Beggar", 25},
    {154, "Shaman", 25},
    {251, "Norseman", 25},
    {268, "Nightmare", 25},
    {273, "Jester", 25},
    {278, "Brotherhood", 25},
    {289, "Demon Hunter", 25},
    {325, "Yalaharian", 25},
    {335, "Warmaster", 25},
    {367, "Wayfarer", 25},
    {430, "Afflicted", 25},
    {432, "Elementalist", 25},
    {463, "Deepling", 25},
    {465, "Insectoid", 25},
    {472, "Entrepreneur", 25},
    {512, "Crystal Warlord", 25},
    {516, "Soil Guardian", 25},
    {541, "Demon", 25},
    {574, "Cave Explorer", 25},
    {577, "Dream Warden", 25},
    {610, "Glooth Engineer", 25},
    {633, "Champion", 25},
    {634, "Conjurer", 25},
    {637, "Beastmaster", 25},
    {665, "Chaos Acolyte", 25},
    {667, "Death Herald", 25},
    {684, "Ranger", 25},
    {695, "Ceremonial Garb", 25},
    {697, "Puppeteer", 25},
    {699, "Spirit Caller", 25},
    {725, "Evoker", 25},
    {733, "Seawaver", 25},
    {746, "Recruiter", 25},
    {750, "Sea Dog", 25},
    {760, "Royal Pumpkin", 25},
    {846, "Rift Warrior", 25},
    {853, "Winter Warden", 25},
    {873, "Philosopher", 25},
    {884, "Arena Champion", 25},
    {899, "Lupine Warden", 25},
    {75, "Gamemaster", 500},
}

function showAddonWindow(player)
    player:registerEvent("modalWindowSelectAddon")

    local title = "Buy Outfits and Addons"
    local desc = "Battle Tokens: " .. player:getStorageValue(storage_battle_token)
    desc = desc .. "\n-------------------\n"

    local modal = ModalWindow(1002, title, desc)
    for i = 1, #outfits do
        local outfit = hasOutfit(player, outfits[i][1])
        if (not outfit.outfit or not outfit.addonOne or not outfit.addonTwo) then
            modal:addChoice(i, outfits[i][2])
        end
    end

    modal:addButton(100, "Continue")
    modal:setDefaultEnterButton(100)
    modal:addButton(101, "Cancel")
    modal:setDefaultEscapeButton(101)

    modal:sendToPlayer(player)
end

function hasOutfit(player, outfit)
    return {
        outfit=player:hasOutfit(outfit),
        addonOne=player:hasOutfit(outfit, 1),
        addonTwo=player:hasOutfit(outfit, 2)}
end

local modalWindowSelectAddon = CreatureEvent("modalWindowSelectAddon")
function modalWindowSelectAddon.onModalWindow(player, modalWindowId, buttonId, choiceId)
    player:unregisterEvent("modalWindowSelectAddon")

    if buttonId == 100 then
        showSingleAddonWindow(player, choiceId)
        player:setStorageValue(storage_battle_token + 1, choiceId)
    end

    return true
end
modalWindowSelectAddon:register()

function showSingleAddonWindow(player, index)
    player:registerEvent("modalWindowAddon")

    local title = "Buy " .. outfits[index][2] .. " outfit"
    local desc = "Battle Tokens: " .. player:getStorageValue(storage_battle_token)
    desc = desc .. "\n-------------------\n"
    local modal = ModalWindow(1002, title, desc)
    
    -- Outfit
    local outfitInfo = hasOutfit(player, outfits[index][1])
    if not outfitInfo.outfit then
        modal:addChoice(1, "[" .. outfits[index][3] .. "]: Buy " .. outfits[index][2] .. " outfit")
    end

    -- Addons
    if outfits[index][2] ~= "Gamemaster" then
        if not outfitInfo.addonOne then
            modal:addChoice(2, "[" .. outfits[index][3] .. "]: Buy " .. outfits[index][2] .. " first addon")
        end
        if not outfitInfo.addonTwo then
            modal:addChoice(3, "[" .. outfits[index][3] .. "]: Buy " .. outfits[index][2] .. " second addon")
        end
    end

    modal:addButton(100, "Buy")
    modal:setDefaultEnterButton(100)
    modal:addButton(101, "Cancel")
    modal:setDefaultEscapeButton(101)

    modal:sendToPlayer(player)
end

local modalWindowAddon = CreatureEvent("modalWindowAddon")
function modalWindowAddon.onModalWindow(player, modalWindowId, buttonId, choiceId)
    player:unregisterEvent("modalWindowAddon")

    if buttonId == 100 then
        local idx = player:getStorageValue(storage_battle_token + 1)
        local cost = outfits[idx][3]
        if player:getStorageValue(storage_battle_token) >= cost then
            -- add outfit show success
            player:setStorageValue(storage_battle_token, player:getStorageValue(storage_battle_token) - cost)
            
            local addon = choiceId - 1

            if addon == 0 then
                player:addOutfit(outfits[idx][1])
            else
                player:addOutfitAddon(outfits[idx][1], addon)
            end
            
            player:getPosition():sendMagicEffect(15)
            showGenericMessageWindow(player, "Success", "Purchase was successful.")
        else
            showGenericMessageWindow(player, "Error", "You do not have enough battle tokens!")
        end
    end
    if buttonId == 101 then
        showAddonWindow(player)
    end

    return true
end
modalWindowAddon:register()

function showGenericMessageWindow(player, title, message)
    player:registerEvent("modalWindowGeneric")

    modal = ModalWindow(1004, title, message)
    modal:addButton(100, "Continue")
    modal:setDefaultEnterButton(100)
    modal:setDefaultEscapeButton(100)

    modal:sendToPlayer(player)
end

local modalWindowGeneric = CreatureEvent("modalWindowGeneric")
function modalWindowGeneric.onModalWindow(player, modalWindowId, buttonId, choiceId)
    player:unregisterEvent("modalWindowGeneric")

    if buttonId == 100 then
        showAddonWindow(player)
    end

    return true
end
modalWindowGeneric:register()

-- Addon lever
local lever = Action()
function lever.onUse(player, item, fromPosition, itemEx, toPosition, isHotkey)
    showAddonWindow(player)

    if item:getId() == 1945 then
        item:transform(1946)
    elseif item:getId() == 1946 then
        item:transform(1945)
    end
end
lever:aid(7513)
lever:register()

-- Login battle tokens
local login = CreatureEvent("loginBattleToken")
function login.onLogin(player)
    if player:getStorageValue(storage_battle_token) == -1 then
        player:setStorageValue(storage_battle_token, 0)
    end
    return true
end
login:register()
