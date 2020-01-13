lever = Action()

local left_lever = 1945
local right_lever = 1946

local start_pos = Position(1020, 1009, 7)
local end_pos = Position(1020, 1020, 7)

function lever.onUse(player, item, fromPosition, itemEx, toPosition, isHotkey)
    if player:getStorageValue(spectate_storage_id) == 1 then
        return false
    end
    if item:getId() == left_lever then
        shoot()
        item:transform(right_lever)
        addEvent(resetLever, 3000, fromPosition)
    end
end

function shoot()
    local yIndex = 0

    for x = start_pos.x, end_pos.x do
        for y = start_pos.y, end_pos.y do
            for z = start_pos.z, end_pos.z do
                addEvent(damageTile, yIndex * 50, Position(x, y, z))
            end
            yIndex = yIndex + 1
        end
    end

    addEvent(damageRange, yIndex * 50, end_pos, 4)
end

function damageRange(position, rad)
    for x = end_pos.x - rad, end_pos.x + rad do
        for y = end_pos.y - rad, end_pos.y + rad do
           for z = end_pos.z, end_pos.z do
                if distance(Position(x, y, z), end_pos) < rad then
                    damageTile(Position(x, y, z))
                end
           end
        end
    end
end

function damageTile(position)
    print("Damage tile at " .. position.x .. ", " .. position.y .. ", " .. position.z)
    position:sendMagicEffect(7)
    local tile = Tile(position)
    if tile ~= nil then
        local creatures = tile:getCreatures()
        if creatures ~= nil then
            for k, v in pairs(creatures) do
                if v:isPlayer() and v:getStorageValue(spectate_storage_id) == 1 then
                    return
                end
                v:addHealth(-10000)
            end
        end
    end
end

lever:aid(7504)
lever:register()