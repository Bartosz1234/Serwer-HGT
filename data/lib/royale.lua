BRGame = {}
BRGame.__index = BRGame
BRGames = {} -- Global list of games currently running

-- Tick rate things
local monster_tick = 13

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
        chests = {}
    }
    setmetatable(instance, BRGame)
    table.insert(BRGames, gameId, instance)
    return instance
end


function BRGame:startGame(gameInstance)
    self.running = 1
    addEvent(gameInstance.doTick, 1000, self)
    cleanMap()

    for k, v in pairs(self.players) do
        v:addHealth(v:getMaxHealth() - v:getHealth())
        v:addMana(v:getMaxMana() - v:getMana())
        removeAllConditions(v)
    end

    self.setupChests(self)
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

function BRGame.tickEvent(self)
    for i = 1, #self.players do
        if self.tick % monster_tick == 0 then
            local mon = spawnRandomMonsterNearPlayer(self.players[i])
            table.insert(self.monsters, mon)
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
            self:playerWin(v)
            self:stopGame()
            mprint(v, "You win the Battle Royale!")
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

    player:teleportTo(player:getTown():getTemplePosition())
    player:getPosition():sendMagicEffect(50)
    player:changeSpeed(-1 * player:getStorageValue(HASTE_STORAGE))
    player:setStorageValue(HASTE_STORAGE, 0)
    player:setStorageValue(3001, 10)
    removeAllConditions(player)
    removeEquipment(player)
end

function BRGame:resetPlayerNoTeleport(player)
    for k, v in pairs(player:getSummons()) do
        v:remove()
    end

    player:getPosition():sendMagicEffect(50)
    player:addHealth(player:getMaxHealth() - player:getHealth())
    player:addMana(player:getMaxMana() - player:getMana())
    player:changeSpeed(-1 * player:getStorageValue(HASTE_STORAGE))
    player:setStorageValue(HASTE_STORAGE, 0)
    player:setStorageValue(3001, 10)
    removeAllConditions(player)
    removeEquipment(player)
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

function BRGame.setupChests(self)
    for k, v in pairs(getChestSpawnPoints()) do
        local val = math.random(1, 2)
        if (val == 1) then
            spawnChest(v)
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
    addEvent(self.spawnChestEvent, math.random(60000, 180000), self, position)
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
