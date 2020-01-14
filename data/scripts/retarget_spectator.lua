local event = CreatureEvent("MonsterRetargetEvent")

function event.onThink(creature, interval)    
    local target = creature:getTarget()
    if target ~= nil and target:isPlayer() then
        local player = Player(target:getName())
        if player ~= nil then
            if player:getStorageValue(spectate_storage_id) == 1 then
                local newTarget = spectating[player:getName()]
                if newTarget ~= nil and newTarget ~= '' then
                    local newTargetPlayer = Player(newTarget)
                    if newTargetPlayer ~= nil then
                        creature:addTarget(newTargetPlayer)
                        creature:setTarget(newTargetPlayer)
                    end
                end
            end
        end
    end
end

event:register()