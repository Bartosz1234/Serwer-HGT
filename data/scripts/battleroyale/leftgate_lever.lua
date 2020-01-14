lever = Action()
local left_lever = 1945
local right_lever = 1946

local start_position = Position(969, 1032, 7)
local end_position = Position(976, 1032, 7)


function lever.onUse(player, item, fromPosition, itemEx, toPosition, isHotkey)
    if player:getStorageValue(spectate_storage_id) == 1 then
        return false
    end
    if item:getId() == left_lever then
        item:transform(right_lever)
        addGates(start_position, end_position)
    elseif item:getId() == right_lever then
        item:transform(left_lever)
        removeGates(start_position, end_position)
    end
end

function addGates(startPos, endPos)
    local gate_id = 9486
    for x = startPos.x, endPos.x do
        for y = startPos.y, endPos.y do
            for z = startPos.z, endPos.z do
                local item = Tile(Position(x, y, z)):getItemById(gate_id)
                if item == nil then
                    Game.createItem(gate_id, 1, Position(x, y, z))
                    Position(x, y, z):sendMagicEffect(11)
                end
            end
        end
    end
end

function removeGates(startPos, endPos)
    local gate_id = 9486
    for x = startPos.x, endPos.x do
        for y = startPos.y, endPos.y do
            for z = startPos.z, endPos.z do
                local item = Tile(Position(x, y, z)):getItemById(gate_id)
                if item ~= nil then
                    item:remove()
                    Position(x, y, z):sendMagicEffect(3)
                end
            end
        end
    end
end

lever:aid(7505)
lever:register()