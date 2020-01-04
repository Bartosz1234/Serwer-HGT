turtle1 = MoveEvent()

function turtle1.onStepIn(creature, item, position, fromPosition)
    local pos = creature:getPosition()
    pos:sendMagicEffect(2)
    pos = Position(pos.x - 21, pos.y - 5, pos.z)
    creature:teleportTo(pos)
    pos:sendMagicEffect(2)
end

turtle1:aid(7501)
turtle1:register()

turtle2 = MoveEvent()

function turtle2.onStepIn(creature, item, position, fromPosition)
    local pos = creature:getPosition()
    pos:sendMagicEffect(2)
    pos = Position(pos.x + 21, pos.y + 7, pos.z)
    creature:teleportTo(pos)
    pos:sendMagicEffect(2)
end

turtle2:aid(7502)
turtle2:register()
