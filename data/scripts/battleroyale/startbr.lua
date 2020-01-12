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
    local indx = (index % (#spawnpoints + 1))
    if indx == 0 then
        indx = 1
    end
    player:teleportTo(spawnpoints[indx])
    removeEquipment(player)
    setupEquipment(player)
    setupSkills(player)
end

function setupEquipment(player)
    player:addItem(1988, true, CONST_SLOT_BACKPACK, 0)
end

function setupSkills(player)
    setExp(player, 1328800)
    player:setMaxHealth(370)
    player:setVocation(6)

    -- Just adding magic level to make sure we're at least at a base 50
    for i = 0, 20 do
        if (player:getMagicLevel() < 50) then
            player:addManaSpent(100000)
        end
    end
end

function setupPlayers(brGame)
    local players = Game.getPlayers()
    
    -- Move connected players to the spawn points
    for i = 1, #players do
        if players[i]:getName() ~= "Account Manager" and not players[i]:getGroup():getAccess() then
            setupPlayer(players[i], i)
            brGame:addPlayer(players[i])
        end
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
    if player:getName() ~= "Bobby" and player:getName() ~= "Mark" then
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
