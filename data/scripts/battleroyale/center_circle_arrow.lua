action = Action()

function action.onUse(player, item, fromPosition, itemEx, toPosition, isHotkey)
    local brGame = getBRGameWithPlayerName(player:getName())

    if brGame ~= nil then
        local center = brGame:getCenter()
        if center ~= nil then
            local ppos = player:getPosition()
            local dir = getDir(ppos, center)
            local dist = distance(ppos, center)

            for i = 0, dist do
                local pos = Position(ppos.x + (i * dir.x), ppos.y + (i * dir.y), ppos.z)
                addEvent(showEffect, i * 300, pos)
            end
        end
    end

    item:getPosition():sendMagicEffect(5)
    item:remove()
end

function showEffect(position)
    position:sendMagicEffect(56)
end

action:id(2352)
action:register()