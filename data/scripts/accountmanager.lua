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

-- Show modal window on log in
local login = CreatureEvent("accManagerLogin")
login:type("login")

function login.onLogin(player)
    if player:getName() == "Account Manager" then
        info[player:getGuid()] = {
            accountName = "",
            password = "",
            charName = ""
        }
        
        local condition = Condition(CONDITION_MUTED)
        condition:setParameter(CONDITION_PARAM_TICKS, 60*10000000)
        player:addCondition(condition)

        showAccountModalWindow(player)
        mprint(player, "Account manager logged in!")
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

    local accountText = "Account: " .. playerInfo.accountName .. "\nPassword: " .. playerInfo.password .. "\nCharacter: " .. playerInfo.charName
    local line = "--------------------"
    
    local title = "Create Account"
    local desc = accountText .. "\n" .. line .. "\n\n" .. "Use the following to create an account:"

    mainWindow = ModalWindow(1000, title, desc)

    mainWindow:addChoice(1, "Enter Account Name")
    mainWindow:addChoice(2, "Enter Password")
    mainWindow:addChoice(3, "Enter Character Name")

    if playerInfo.accountName ~= "" and playerInfo.password ~= "" and playerInfo.charName ~= "" then
        mainWindow:addButton(102, "Create")
    end

    mainWindow:addButton(100, "Enter")
    mainWindow:addButton(101, "Cancel")
    mainWindow:setDefaultEnterButton(100)
    mainWindow:setDefaultEscapeButton(101)

    mainWindow:sendToPlayer(player)
    player:setStorageValue(playerStorageId, mainWindowId)
end

local modalWindow = CreatureEvent("modalWindowMain")

function modalWindow.onModalWindow(player, modalWindowId, buttonId, choiceId)
    if modalWindowId == mainWindowId then
        player:unregisterEvent("modalWindowMain")
    end

    if buttonId == 100 then 
        player:showTextDialog(1951, "", true, 20)
        player:registerEvent("EditText")
        player:setStorageValue(playerStorageId, choiceId + 1000)
        return true
    end

    if buttonId == 101 then
        player:remove()
    end
    return true
end

modalWindow:register()

local editAccountName = CreatureEvent("EditText")
function editAccountName.onTextEdit(player, item, text)
    player:unregisterEvent("EditText")
    local id = player:getStorageValue(playerStorageId)

    if id == accountNameWindowId then
        info[player:getGuid()].accountName = splitLine(text)[1]
    elseif id == passwordWindowId then
        info[player:getGuid()].password = splitLine(text)[1]
    elseif id == characterNameWindowId then
        info[player:getGuid()].charName = splitLine(text)[1]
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
    end
end
move:aid(3000)
move:register()