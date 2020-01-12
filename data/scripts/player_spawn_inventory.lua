local login = CreatureEvent("loginplayer")
login:type("login")

function login.onLogin(player)
    print("login")
    if player:getName() ~= "Account Manager" then
        setupSpawnInventory(player)
    end

    return true
end

login:register()