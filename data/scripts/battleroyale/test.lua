action = TalkAction("/test")

function action.onSay(player, words, param)
    if player:getName() == "Bobby" then
        player:say("Hello World!", TALKTYPE_SAY)
    end
end

action:separator(" ")
action:register()