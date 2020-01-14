lever = Action()
local left_lever = 1945
local right_lever = 1946

local start_position = Position(1031, 976, 7)
local end_position = Position(1036, 976, 7)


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


lever:aid(7506)
lever:register()