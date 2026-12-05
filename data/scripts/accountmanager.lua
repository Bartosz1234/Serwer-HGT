-- Local variables that will be set (hopefully instanced not global, we will see)
local info = {}
local accountName = ""
local password = ""
local charName = ""
local mainWindowId = 1000
local accountNameWindowId = 1001
local passwordWindowId = 1002
local characterNameWindowId = 1003
local playerStorageId = 3001
local mainWindow = nil

local name_blacklist = {
    "gm", "god", "admin"
}

-- Show modal window on log in
local login = CreatureEvent("accManagerLogin")
login:type("login")

function login.onLogin(player)
    if player:getName() == "Account Manager" then
        player:setDirection(2)
        player:teleportTo(player:getTown():getTemplePosition())
        info[player:getGuid()] = {
            accountName = "",
            password = "",
            charName = ""
        }
        
        local condition = Condition(CONDITION_MUTED)
        condition:setParameter(CONDITION_PARAM_TICKS, 60*10000000)
        player:addCondition(condition)

        showAccountModalWindow(player)
    end

    return true 
end
login:register()

local login = CreatureEvent("accManagerLogin")

function setupWindowText(window, player)
    local playerInfo = info[player:getGuid()]

    local accountText = "Account: " .. playerInfo.accountName .. "\nPassword: " .. playerInfo.password .. "\nCharacter: " .. playerInfo.charName
    local line = "--------------------"
    
    local title = "Create Account"
    local desc = accountText .. "\n" .. line .. "\n\n" .. "Use the following to create an account:"

    window.setTitle(title)
    window.setMessage(desc)
end

-- Show the base modal window
function showAccountModalWindow(player)
    player:registerEvent("modalWindowMain")
    local playerInfo = info[player:getGuid()]

    if playerInfo.accountName == nil then
        playerInfo.accountName = ""
    end   
    if playerInfo.password == nil then
        playerInfo.password = ""
    end   
    if playerInfo.charName == nil then
        playerInfo.charName = ""
    end

    local accountText = "Account: " .. playerInfo.accountName .. "\nPassword: " .. playerInfo.password .. "\nCharacter: " .. playerInfo.charName
    local line = "--------------------"
    
    local title = "Create Account"
    local desc = accountText .. "\n" .. line .. "\n\n" .. "Use the following to create an account:"

    mainWindow = ModalWindow(1000, title, desc)

    mainWindow:addChoice(1, "Enter Account Name")
    mainWindow:addChoice(2, "Enter Password")
    mainWindow:addChoice(3, "Enter Character Name")

    mainWindow:addButton(100, "Enter")
    mainWindow:addButton(101, "Cancel")
    mainWindow:setDefaultEnterButton(100)
    mainWindow:setDefaultEscapeButton(101)

    if playerInfo.accountName ~= "" and playerInfo.password ~= "" and playerInfo.charName ~= "" then
        mainWindow:addButton(102, "Create")
    end

    mainWindow:sendToPlayer(player)
    player:setStorageValue(playerStorageId, mainWindowId)
end

local modalWindow = CreatureEvent("modalWindowMain")

function modalWindow.onModalWindow(player, modalWindowId, buttonId, choiceId)
    if modalWindowId == mainWindowId then
        player:unregisterEvent("modalWindowMain")
    end

    if buttonId == 100 then 
        player:showTextDialog(1951, "", true, 17)
        player:registerEvent("EditText")
        player:setStorageValue(playerStorageId, choiceId + 1000)
        return true
    end

    if buttonId == 101 then
        player:remove()
    end

    if buttonId == 102 then
        local playerInfo = info[player:getGuid()]
        createAccountAndPlayer(player, playerInfo.accountName, playerInfo.password, playerInfo.charName)
    end

    return true
end

modalWindow:register()

local editAccountName = CreatureEvent("EditText")
function editAccountName.onTextEdit(player, item, text)
    player:unregisterEvent("EditText")
    local id = player:getStorageValue(playerStorageId)

    local firstLine = trim(splitLine(text or "")[1] or "")

    if id == accountNameWindowId then
        info[player:getGuid()].accountName = firstLine
    elseif id == passwordWindowId then
        info[player:getGuid()].password = firstLine
    elseif id == characterNameWindowId then
        local name = firstLine
        local output = ""
        for _, word in pairs(split(name)) do
            output = output .. string.sub(word, 1, 1):upper() .. string.sub(word, 2):lower() .. " "
        end
        output = trim(output)
        info[player:getGuid()].charName = output
    end

    showAccountModalWindow(player)
end
editAccountName:register()

-- If the player moves or talks, log out
move = MoveEvent()
move:type("stepout")
function move.onStepOut(creature, item, fromPosition, toPosition)
    if creature:getName() == "Account Manager" then
        creature:teleportTo(fromPosition)
        creature:setDirection(2)
		showAccountModalWindow(creature)
    end
end
move:aid(3000)
move:register()

function createAccountAndPlayer(player, accountName, password, charName)
    -- Account name and password: letters and digits only (also keeps them safe inside SQL)
    if not accountName:match("^%w+$") or #accountName > 32 then
        showErrorWindow(player, "Account name must only contain letters and numbers!")
        return
    end

    if not password:match("^%w+$") or #password > 32 then
        showErrorWindow(player, "Password must only contain letters and numbers!")
        return
    end

    if #charName < 3 or #charName > 25 then
        showErrorWindow(player, "Character name must be 3 to 25 letters long!")
        return
    end

    -- Check alpha numeric
    if not isAlphaNum(charName) or containsNumber(charName) then
        showErrorWindow(player, "Character name must only contain letters!")
        return
    end

    -- Blacklist words
    local splitCharName = split(charName)
    for _, word in pairs(splitCharName) do
        for _, blacklistWord in pairs(name_blacklist) do
            if word:lower() == blacklistWord:lower() then
                showErrorWindow(player, "Character name contains an invalid word!")
                return
            end
        end
    end

    -- Optimize with only selecting what we need?
    local accountsId = db.storeQuery("SELECT * FROM `accounts`;")
    local playersId = db.storeQuery("SELECT * FROM `players`;")
    
    local isUniqueAccount = true
    local isUniqueCharName = true
    local maxAccountId = 0
    local maxPlayerId = 0
    local tmpAccountsId = accountsId
    -- Get max account id + 1
    if accountsId then
            repeat
            local dbAccountName = result.getDataString(accountsId, "name")
            local accountId = result.getDataInt(accountsId, "id")
            if accountId > maxAccountId then
                maxAccountId = accountId
            end
            if accountName == dbAccountName then
                isUniqueAccount = false
                break
            end
        until not result.next(accountsId)
    end

    if not isUniqueAccount then
        showErrorWindow(player, "Account name already exists!")
        return
    end

    if playersId then
        repeat
            local playerName = result.getDataString(playersId, "name")
            local playerId = result.getDataInt(playersId, "id")
            if playerId > maxPlayerId then
                maxPlayerId = playerId
            end
            if playerName:lower() == charName:lower() then
                isUniqueCharName = false
                break
            end
        until not result.next(playersId)
    end

    if not isUniqueCharName then
        showErrorWindow(player, "Character name already exists!")
        return
    end

    if accountsId then
        result.free(accountsId)
    end
    if playersId then
        result.free(playersId)
    end

    local safeAccountName = db.escapeString(accountName)
    local safePassword = db.escapeString(password)
    local safeCharName = db.escapeString(charName)

    db.query("INSERT INTO `accounts` (`id`, `name`, `password`, `secret`, `type`, `premdays`, `lastday`, `email`, `creation`) VALUES ('" .. (maxAccountId + 1) .. "', " .. safeAccountName .. ", SHA1(" .. safePassword .. "), NULL, '1', '999', '0', '', '0');")
    db.query("INSERT INTO `players` (`id`, `name`, `group_id`, `account_id`, `level`, `vocation`, `health`, `healthmax`, `experience`, `lookbody`, `lookfeet`, `lookhead`, `looklegs`, `looktype`, `lookaddons`, `maglevel`, `mana`, `manamax`, `manaspent`, `soul`, `town_id`, `posx`, `posy`, `posz`, `conditions`, `cap`, `sex`, `lastlogin`, `lastip`, `save`, `skull`, `skulltime`, `lastlogout`, `blessings`, `onlinetime`, `deletion`, `balance`, `offlinetraining_time`, `offlinetraining_skill`, `stamina`, `skill_fist`, `skill_fist_tries`, `skill_club`, `skill_club_tries`, `skill_sword`, `skill_sword_tries`, `skill_axe`, `skill_axe_tries`, `skill_dist`, `skill_dist_tries`, `skill_shielding`, `skill_shielding_tries`, `skill_fishing`, `skill_fishing_tries`) VALUES ('" .. (maxPlayerId + 1) .. "', " .. safeCharName .. ", '1', '" .. (maxAccountId + 1) .. "', '1', '6', '150', '150', '0', '0', '0', '0', '0', '128', '0', '0', '0', '0', '0', '0', '1', '0', '0', '0', 0x0, '40000', '1', '0', '0', '1', '0', '0', '0', '0', '0', '0', '0', '43200', '-1', '2520', '10', '0', '10', '0', '10', '0', '10', '0', '10', '0', '10', '0', '10', '0');")
    
    showCompleteWindow(player)
    print("Created account with id " .. (maxAccountId + 1) .. " with player name " .. charName .. "!")
end

-- Complete windows
function showCompleteWindow(player)
    player:registerEvent("modalWindowComplete")
    local title = "Complete"
    local desc = "Account creation was successful!"
    mainWindow = ModalWindow(1000, title, desc)

    mainWindow:addButton(100, "Logout")
    mainWindow:setDefaultEnterButton(100)
    mainWindow:setDefaultEscapeButton(100)

    mainWindow:sendToPlayer(player)
end

local modalWindowComplete = CreatureEvent("modalWindowComplete")
function modalWindowComplete.onModalWindow(player, modalWindowId, buttonId, choiceId)
    if modalWindowId == mainWindowId then
        player:unregisterEvent("modalWindowComplete")
    end

    if buttonId == 100 then 
        player:remove()
    end

    return true
end
modalWindowComplete:register()

-- Error windows
function showErrorWindow(player, message)
    player:registerEvent("modalWindowError")
    local title = "Error creating account"
    local desc = message
    mainWindow = ModalWindow(1000, title, desc)

    mainWindow:addButton(100, "Retry")
    mainWindow:setDefaultEnterButton(100)
    mainWindow:setDefaultEscapeButton(100)

    mainWindow:sendToPlayer(player)
end

local modalWindowError = CreatureEvent("modalWindowError")
function modalWindowError.onModalWindow(player, modalWindowId, buttonId, choiceId)
    if modalWindowId == mainWindowId then
        player:unregisterEvent("modalWindowError")
    end

    if buttonId == 100 then 
        showAccountModalWindow(player)
    end

    return true
end
modalWindowError:register()