action = TalkAction("/test")

function action.onSay(player, words, param)
    if player:getName() == "Bobby" then
        player:say("Hello World!", TALKTYPE_SAY)
    end
end

action:separator(" ")
action:register()

mh = TalkAction("/maxhealth")

function mh.onSay(player, words, param)
    if param == '' then
        return
    end
    player:setMaxHealth(tonumber(param))
end

mh:separator(" ")
mh:register()