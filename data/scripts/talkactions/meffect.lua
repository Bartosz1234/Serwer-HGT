meffect = TalkAction("/meffect")

function meffect.onSay(player, words, param)
    if not player:getGroup():getAccess() then
        return true
    end

    if param ~= '' then
        local position = player:getPosition()
        position:sendMagicEffect(param)
    end
end

meffect:separator(" ")
meffect:register()