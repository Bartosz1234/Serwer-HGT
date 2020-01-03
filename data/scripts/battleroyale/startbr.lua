spawnpoints = {
    Position(1010, 1023, 7),
    Position(1012, 1023, 7),
    Position(1014, 1025, 7),
    Position(1014, 1027, 7),
    Position(1012, 1029, 7),
    Position(1010, 1029, 7),
    Position(1008, 1027, 7),
    Position(1008, 1025, 7)}

action = TalkAction("/startbr")

function setupPlayer(player, index)
    player:teleportTo(spawnpoints[index])
    removeEquipment(player)
    setupEquipment(player)
    setupSkills(player)
end

function setupEquipment(player)
    player:addItem(1988, true, CONST_SLOT_BACKPACK, 0)
end

function setupSkills(player)
    setExp(player, 1328800)
    player:setVocation(5)

    -- Just adding magic level to make sure we're at least at a base 50
    for i = 0, 20 do
        if (player:getMagicLevel() < 50) then
            player:addManaSpent(100000)
        end
    end
end

function removeEquipment(player)
    for i = CONST_SLOT_HEAD, CONST_SLOT_AMMO do
        local item = player:getSlotItem(i)
        if item ~= nil then
            item:remove()
        end
    end
end

function setupPlayers(brGame)
    local players = Game.getPlayers()
    
    -- Move connected players to the spawn points
    for i = 1, #players do
        if i > #spawnpoints then
            break
        end
        setupPlayer(players[i], i)
        brGame:addPlayer(players[i])
    end

    -- Spawn magic effects at each position
    for i = 1, #players do
        if i > #spawnpoints then
            break
        end
        doSendMagicEffect(spawnpoints[i], 50)
    end
end

function action.onSay(player, words, param)
    if player:getName() ~= "Bobby" then
        return
    end
    
    if param == '' then
        mprint(player, "You must enter an ID to start a Battle Royale Game!")
        return
    end
    if BRGames[tonumber(param)] ~= nil then
        mprint(player, "You cannot start a game with a Duplicate ID!")
        return
    end

    mprint(player, "Starting Battle Royale game with ID " .. param)
    local brGame = BRGame:create(param)
    setupPlayers(brGame)
    brGame:startGame(brGame)
end

action:separator(" ")
action:register()
