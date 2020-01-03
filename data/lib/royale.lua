BRGame = {}
BRGame.__index = BRGame
BRGames = {} -- Global list of games currently running

function getBRGame(id)
    return BRGames[tonumber(id)]
end


function BRGame:create(gameId)
    local instance = {
        gameId = tonumber(id),
        players = {},
        tick = 0,
        running = 0
    }
    setmetatable(instance, BRGame)
    table.insert(BRGames, gameId, instance)
    return instance
end

function BRGame:startGame(gameInstance)
    self.running = 1
    addEvent(gameInstance.doTick, 1000, self)
end

function BRGame:stopGame()
    self.running = 0
end

function BRGame:addPlayer(player)
    table.insert(self.players, player)
    player:setStorageValue(BRGAME_PLAYER_STORAGE, BRGAME_PLAYER_ACTIVE)
end

function BRGame:getPlayersString()
    local val = ""
    for i = 1, #self.players do
        val = val .. self.players[i]:getName() .. ": " .. self.players[i]:getHealth() .. ", "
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
        mprint(self.players[i], "Game tick: " .. self.tick)
    end
end
