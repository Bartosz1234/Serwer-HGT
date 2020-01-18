local starter = GlobalEvent()
starter:interval(1000)
local timer_running = false
br_game_entrance_storage = 3003

function starter.onThink(interval)
    local gameRunning = false
    -- For now we just check the first game
    if BRGames[1] ~= nil then
        return true
    end

    if #Game.getPlayers() > 0 and not timer_running then
        addEvent(startGameTimer, 1000, 20)
        timer_running = true
    end
    return true
end

local textPos = Position(1090, 1088, 7)
function startGameTimer(seconds)
    local playCount = 0
    for _, player in pairs(Game.getPlayers()) do
        if player:getStorageValue(br_game_entrance_storage) == 1 and not player:getGroup():getAccess() and player:getName() ~= "Account Manager" then
            playCount = playCount + 1
        end
    end

    if playCount == 0 then
        timer_running = false
        sendText("Not enough players to start the game!", textPos)
        return
    end
    
    if BRGames[1] ~= nil then
        timer_running = false
        return -- Don't start the game if one is running
    end
    
    if seconds == 0 then
        timer_running = false
        startGame()
    else
        sendText("Battle Royale game starting in " .. seconds .. " seconds!", textPos)
        addEvent(startGameTimer, 1000, seconds - 1)
    end
end

function startGame()
    local brGame = BRGame:create(1)
    brGame:startGame(brGame)
end

starter:register()

-- Login, leaving temple, and re entering temple
local leave = MoveEvent()
leave:type("stepin")
function leave.onStepIn(creature, item, fromPosition, toPosition)
    if creature:getStorageValue(br_game_entrance_storage) == 1 then
        creature:sendTextMessage(MESSAGE_LOOT, "You have left the Battle Royale queue.\nPlease re-enter the temple to join the queue!")
        creature:setStorageValue(br_game_entrance_storage, 0)
    end
    return true
end
leave:aid(7511)
leave:register()

local join = MoveEvent()
join:type("stepin")
function join.onStepIn(creature, item, fromPosition, toPosition)
    if creature:getStorageValue(br_game_entrance_storage) == 0 then
        creature:sendTextMessage(MESSAGE_LOOT, "You have joined the Battle Royale queue.")
        creature:setStorageValue(br_game_entrance_storage, 1)
    end
    return true
end
join:aid(7512)
join:register()

local login = CreatureEvent("loginSetStorage")
login:type("login")

function login.onLogin(player)
    player:setStorageValue(br_game_entrance_storage, 1)
    return true 
end
login:register()
