talk = TalkAction("/gm")

function talk.onSay(player, words, param)
    if player:getName() == "Bobby" or player:getName() == "Mark" then
        local params = split(param)
        local getPlayer = Player(params[1])
        if params[2] == "on" then
            getPlayer:say("GM", TALKTYPE_MONSTER_SAY)
            getPlayer:setGroup(Group(3))
            getPlayer:getPosition():sendMagicEffect(14)
        elseif params[2] == "off" then
            getPlayer:say("Player", TALKTYPE_MONSTER_SAY)
            getPlayer:setGroup(Group(1))
            getPlayer:getPosition():sendMagicEffect(14)
        end
    end
end

talk:separator(" ")
talk:register()