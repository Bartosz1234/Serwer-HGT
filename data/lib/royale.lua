BRGame = {}
BRGame.__index = BRGame
BRGames = {} -- Global list of games currently running

-- Tick rate things
local monster_tick = 13
local circle_tick_rate = 2

local center_positions = {
    Position(1011, 1026, 7),
    Position(1052, 1026, 7),
    Position(1051, 989, 7),
    Position(1020, 1002, 7),
    Position(989, 1043, 7),
    Position(972, 1024, 7),
    Position(991, 1009, 7),
    Position(974, 987, 7),
    Position(996, 972, 7),
    Position(1006, 963, 7),
    Position(1033, 974, 7),
}
spawnpoints = {
    Position(1010, 1023, 7),
    Position(1012, 1023, 7),
    Position(1014, 1025, 7),
    Position(1014, 1027, 7),
    Position(1012, 1029, 7),
    Position(1010, 1029, 7),
    Position(1008, 1027, 7),
    Position(1008, 1025, 7)
}

function getBRGame(id)
    return BRGames[tonumber(id)]
end

function getBRGameWithPlayerName(playerName)
    for k, v in pairs(BRGames) do
        for _, gamePlayer in pairs(v:getPlayers()) do
            if gamePlayer:getName() == playerName then
                return v
            end
        end
    end
    return nil
end

function BRGame:create(gameId)
    local instance = {
        gameId = tonumber(gameId),
        players = {},
        tick = 0,
        running = 0,
        monsters = {},
        chests = {},
        center = Position(1011, 1026, 7), -- Set in startGame()
        radius = 300
    }
    setmetatable(instance, BRGame)
    table.insert(BRGames, gameId, instance)
    return instance
end

function BRGame:print()
    print("**Battle Royale**")
    print("\tID: " .. self.gameId)
    print("\tPlayers: " .. #self.players)
    print("\tTick: " .. self.tick)
    print("\tRunning: " .. self.running)
    print("\tMonsters: " .. #self.monsters)
    print("\tChests: " .. #self.chests)
    print("\tCenter: " .. posstr(self.center))
    print("\tRadius: " .. self.radius)
    print("\tCurrent Radius: " .. self:getCircleRadius())
end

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
    player:addItem(2323, true, CONST_SLOT_HEAD, 0)
    player:addItem(8871, true, CONST_SLOT_ARMOR, 0)
    player:addItem(7730, true, CONST_SLOT_LEGS, 0)
    player:addItem(2183, true, CONST_SLOT_LEFT, 0)
    player:addItem(2520, true, CONST_SLOT_RIGHT, 0)
    player:addItem(2643, true, CONST_SLOT_FEET, 0)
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

function BRGame:setupPlayers()
    local players = Game.getPlayers()
    
    --TODO: Make it so its only players in a certain area
    -- Move connected players to the spawn points
    for i = 1, #players do
        if players[i]:getName() ~= "Account Manager" and not players[i]:getGroup():getAccess() and players[i]:getStorageValue(br_game_entrance_storage) == 1 then
            setupPlayer(players[i], i)
            self:addPlayer(players[i])
            doSendMagicEffect(players[i]:getPosition(), 50)
        end
    end

    -- Spawn magic effects at each position
    for i = 1, #players do
        if i > #spawnpoints then
            break
        end
    end
end

function BRGame:startGame(gameInstance)
    self:setupPlayers()
    resetLevers()

    self.center = center_positions[math.random(1, #center_positions)]
    print ("Starting game with ID " .. self.gameId .. " at center position (" .. self.center.x ..", " .. self.center.y .. ", " .. self.center.z .. ")")

    self.running = 1
    addEvent(gameInstance.doTick, 1000, self)
    addEvent(gameInstance.doCircleTick, 1000, self)
    addEvent(gameInstance.doTextTick, 1000, self, 0)
    cleanMap()

    for k, v in pairs(self.players) do
        v:addHealth(v:getMaxHealth() - v:getHealth())
        v:addMana(v:getMaxMana() - v:getMana())
        removeAllConditions(v)
    end
    self:setupChests()
end

function BRGame:stopGame()
    self.running = 0
    for k, v in pairs(self.players) do
        self:playerWin(v)
    end

    --print("Monsters count: " .. #self.monsters)
    --for k, v in pairs(self.monsters) do
    --    if v ~= nil then
    --        print("Removing monster " .. v:getName())
    --        v:addHealth(-9999999999)
    --    end
    --end
    destroyAllMonsters()

    BRGames[self.gameId] = nil
    setmetatable(self, nil)
end

function BRGame:addPlayer(player)
    table.insert(self.players, player)
    player:setStorageValue(BRGAME_PLAYER_STORAGE, BRGAME_PLAYER_ACTIVE)
end

function BRGame:getPlayersString()
    local val = ""
    for i = 1, #self.players do
        val = val .. self.players[i]:getName() .. ", "
    end
    return val
end

function BRGame.doTick(self)
    if self.running == 1 then
        self.tick = self.tick + 1
        self:tickEvent(self)
        addEvent(self.doTick, 1000, self)
    end
end

function BRGame.doTextTick(self, tickCount)
    if self.running == 0 then
        return
    end

    if tickCount >= 2 then
        tickCount = 0
    end

    local players = self.players
    local textPos = Position(1090, 1088, 7)
    local brTextPos = Position(1011, 1026, 7)
    if tickCount == 0 then
        sendText(#players .. " player(s) remaining:", textPos, 14)
        sendText(#players .. " player(s) remaining:", brTextPos, 14)
        for i = 1, #players do
            addEvent(sendText, 300 + (200 * i), "   " .. players[i]:getName(), textPos)
            addEvent(sendText, 300 + (200 * i), "   " .. players[i]:getName(), brTextPos)
        end
    
        addEvent(self.doTextTick, 2300 + (200 * #players), self, tickCount + 1)
    elseif tickCount == 1 then
        sendText("Circle Radius: " .. self:getCircleRadius(), textPos, 14)
        sendText("Circle Radius: " .. self:getCircleRadius(), brTextPos, 14)
        addEvent(self.doTextTick, 2000, self, tickCount + 1)
    end
end

function BRGame.doCircleTick(self)
    if self.running == 0 then
        return
    end

    self:renderCircle()
    addEvent(self.doCircleTick, 850, self)
end

function BRGame.tickEvent(self)
    for i = 1, #self.players do
        local mon = spawnRandomMonsterNearPlayer(self.players[i], self.tick)
        if mon ~= nil then
            for _, m in pairs(mon) do
                print("Spawning: " .. m:getName())
                m:registerEvent("MonsterRetargetEvent")
                table.insert(self.monsters, m)
            end
        end
    end
end

function BRGame:getPlayers()
    return self.players
end

function BRGame:getGameId()
    return self.gameId
end

function BRGame:removePlayer(player)
    for k, v in pairs(self.players) do
        if v == player then
            table.remove(self.players, k)
            self:resetPlayer(player)
            break
        end
    end
    if #self.players == 1 then
        for k, v in pairs(self.players) do
            self:stopGame()
            for i = 1, 5 do
                addEvent(sendText, (i * 200), v:getName() .. " won the battle royale!", Position(1090, 1088, 7), 15)
            end
            BRGames[self.gameId] = nil
            break
        end
    elseif #self.players == 0 then
        print("Ending game "  .. self.gameId .. " as there are no players left.")
        self:stopGame()
        BRGames[self.gameId] = nil
    end
end

function BRGame:playerWin(player)
    local townPos = player:getTown():getTemplePosition()
    local newPos = Position(townPos.x - 4, townPos.y + 4, townPos.z)
    player:teleportTo(newPos)
    for i = 0, 10 do
        addEvent(winnerMagicEffectRunner, i * 500, player:getPosition())
    end
    self:resetPlayerNoTeleport(player)

    player:setStorageValue(storage_battle_token, player:getStorageValue(storage_battle_token) + 5)
    sendBroadcastMessage(player, "You won 5 battle tokens for winning the battle royale!")
end

function winnerMagicEffectRunner(position)
    for i = 0, 8 do
        addEvent(winnerMagicEffect, i * 200, Position(position.x + i, position.y, position.z), 50)
    end
end
function winnerMagicEffect(position, effect)
    position:sendMagicEffect(effect)
end

function BRGame:resetPlayer(player)
    setExp(player, 100)
    for k, v in pairs(player:getSummons()) do
        v:remove()
    end

    -- Remove spectators
    for k, v in pairs(spectating) do
        print(k .. " is spectating " .. v)
        if v == player:getName() then
            stopSpectate(Player(k), true)
        end
    end

    player:teleportTo(player:getTown():getTemplePosition())
    player:getPosition():sendMagicEffect(50)
    player:changeSpeed(-1 * player:getStorageValue(HASTE_STORAGE))
    player:setStorageValue(HASTE_STORAGE, 0)
    player:setStorageValue(3001, 10)
    removeAllConditions(player)
    removeEquipment(player)
    setupSpawnInventory(player)
end

function BRGame:resetPlayerNoTeleport(player)
    for k, v in pairs(player:getSummons()) do
        v:remove()
    end

    -- Remove spectators
    for k, v in pairs(spectating) do
        print(k .. " is spectating " .. v)
        if v == player:getName() then
            stopSpectate(Player(k), true)
        end
    end
    player:getPosition():sendMagicEffect(50)
    player:addHealth(player:getMaxHealth() - player:getHealth())
    player:addMana(player:getMaxMana() - player:getMana())
    player:changeSpeed(-1 * player:getStorageValue(HASTE_STORAGE))
    player:setStorageValue(HASTE_STORAGE, 0)
    player:setStorageValue(3001, 10)
    removeAllConditions(player)
    removeEquipment(player)
    setupSpawnInventory(player)
end

function BRGame:tryRemoveMonster(monster)
    local index = self:containsMonster(monster)
    if index ~= -1 then
        table.remove(self.monsters, index)
        return true
    end
    return false
end

function BRGame:containsMonster(monster)
    for i = 1, #self.monsters do
        if monster == self.monsters[i] then
            return i
        end
    end
    return -1
end

function BRGame:setupChests()
    for k, v in pairs(getChestSpawnPoints()) do
        local val = math.random(1, 2)
        if (val == 1) then
            self:spawnChest(v)
        else
            self:doSpawnChest(v)
        end
    end
end

function BRGame.spawnChestEvent(self, position)
    if self.running == 0 then
        return
    end

    local curChest = Tile(position):getItemById(1746)
    if curChest == nil then
        self:spawnChest(position)
    end
end

-- Actual API call for spawning a chest
function BRGame:doSpawnChest(position)
    addEvent(self.spawnChestEvent, math.random(120000, 180000), self, position)
end

function BRGame:spawnChest(position)
    local item = Game.createItem(1746, 1, position)
    item:setAttribute(ITEM_ATTRIBUTE_ACTIONID, 7500)
    table.insert(self.chests, item)
end

function BRGame:getChestsList()
    return self.chests
end

function getBRGameWithChest(chest)
for _, game in pairs(BRGames) do    
        for _, gameChest in pairs(game:getChestsList()) do
            if chest.getUniqueId() == gameChest.getUniqueId() then
                return game
            end
        end
    end
    return nil
end

function BRGame:renderCircle()
    if self.running == 0 then
        return
    end
    print("circle radius: " .. self:getCircleRadius())
      
    for x = startPos.x, endPos.x do
        for y = startPos.y, endPos.y do
            for z = 4, 7 do
                local pos = Position(x, y, z)
                addEvent(self.circleTick, z * 300, self, pos)
            end
        end
    end
end

function BRGame:getCircleRadius()
    return math.floor(self.radius - (self.tick / circle_tick_rate))
end

function BRGame:getCenter()
    return self.center
end

function BRGame.circleTick(self, pos)
    if self.running == 0 then
        return
    end
    local tile = Tile(pos)

    if tile ~= nil then
        if distance(pos, self.center) > self:getCircleRadius() then
            if tile:hasFlag(TILESTATE_PROTECTIONZONE) then
                return
            end

            if (pos.x + pos.y) % 2 == self.tick % 2 then
                pos:sendMagicEffect(38)
            end

            local creatures = tile:getCreatures()

            if creatures ~= nil then
                for _, creature in pairs(creatures) do
                    creature:addHealth(-(creature:getMaxHealth() / 2))
                end
            end
        end
    end

end