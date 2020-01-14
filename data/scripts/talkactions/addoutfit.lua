
action = TalkAction("/addoutfit")
function action.onSay(player, words, param)
    if player:getName() ~= "Bobby" and not player:getGroup():getAccess() then
        return
    end

    local params = split(param)
    local player = Player(params[1])
    player:addOutfit(tonumber(params[2]))
    if #params >= 3 then
        player:addOutfitAddon(tonumber(params[2]), tonumber(params[3]))
    end

    mprint(player, "Adding (" .. tonumber(params[2]) .. ", " .. tonumber(params[3]) .. ") to " .. params[1])
end

action:separator(" ")
action:register()
