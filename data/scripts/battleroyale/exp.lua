addexp = TalkAction("/addexp")
function addexp.onSay(player, words, param)
    if player:getGroup():getAccess() then
        local params = split(param)
        local expPlayer = Player(params[1])
        local expAmount = tonumber(params[2])
        expPlayer:addExperience(expAmount)
    end
end
addexp:separator(" ")
addexp:register()

removeexp = TalkAction("/removeexp")
function removeexp.onSay(player, words, param)
    if player:getGroup():getAccess() then
        local params = split(param)
        local expPlayer = Player(params[1])
        local expAmount = tonumber(params[2])
        expPlayer:removeExperience(expAmount)
    end
end
removeexp:separator(" ")
removeexp:register()

setexp = TalkAction("/setexp")
function setexp.onSay(player, words, param)
    if player:getGroup():getAccess() then
        local params = split(param)
        local expPlayer = Player(params[1])
        local expAmount = tonumber(params[2])

        setExp(expPlayer, expAmount)
    end
end
setexp:separator(" ")
setexp:register()