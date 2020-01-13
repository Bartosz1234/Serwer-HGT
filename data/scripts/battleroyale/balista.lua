lever = Action()

local left_lever = 1945
local right_lever = 1946

function lever.onUse(player, item, fromPosition, itemEx, toPosition, isHotkey)
    if player:getStorageValue(spectate_storage_id) == 1 then
        return false
    end
    if item:getId() == left_lever then
        shootBalista(fromPosition)
        item:transform(right_lever)
        addEvent(resetLever, 3000, fromPosition)
    end
end

function shootBalista(position)
    for i = 3, 17 do
        local pos = Position(position.x, position.y - i, position.z)
        addEvent(damageTile, (i - 3) * 50, pos)
    end
    print("shoot lever yay")
end

function damageTile(position)
    position:sendMagicEffect(7)

    for k, v in pairs(Tile(position):getCreatures()) do
        if v:isPlayer() and v:getStorageValue(spectate_storage_id) == 1 then
            return
        end
        v:addHealth(-10000)
    end
end
lever:aid(7503)
lever:register()