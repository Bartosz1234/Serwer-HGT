talk = TalkAction("/gm")

function talk.onSay(player, words, param)
    if player:getName() == "Bobby" then
        if param == "on" then
            player:say("GM", TALKTYPE_MONSTER_SAY)
            player:setGroup(Group(3))
            player:getPosition():sendMagicEffect(14)
        elseif param == "off" then
            player:say("Player", TALKTYPE_MONSTER_SAY)
            player:setGroup(Group(1))
            player:getPosition():sendMagicEffect(14)
        end
    end
end

talk:separator(" ")
talk:register()