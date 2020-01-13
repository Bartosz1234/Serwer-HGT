spawnpoints = {
    Position(1010, 1023, 7),
    Position(1012, 1023, 7),
    Position(1014, 1025, 7),
    Position(1014, 1027, 7),
    Position(1012, 1029, 7),
    Position(1010, 1029, 7),
    Position(1008, 1027, 7),
    Position(1008, 1025, 7)
}

action = TalkAction("/startbr")
function action.onSay(player, words, param)
    if player:getName() ~= "Bobby" and player:getName() ~= "Mark" then
        return
    end
    
    if param == '' then
        mprint(player, "You must enter an ID to start a Battle Royale Game!")
        return
    end
    if BRGames[tonumber(param)] ~= nil then
        mprint(player, "You cannot start a game with a Duplicate ID!")
        return
    end

    mprint(player, "Starting Battle Royale game with ID " .. param)
    local brGame = BRGame:create(param)
    brGame:startGame(brGame)

    sendText("Goodluck, challengers!", Position(1011, 1026, 7), 12)
end

action:separator(" ")
action:register()
