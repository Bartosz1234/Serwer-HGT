BRGame = {}
BRGame.__index = BRGame

function BRGame:create()
    local instance = {
        players = {},
        tick = 0
    }
    setmetatable(instance, BRGame)
    return instance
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