registered_ids = {}
function register_item(id)
    if registered_ids[id] then
        return
    end
    registered_ids[id] = true

    -- Check to see if its registered somehow before attempting?--
    local equipAbility = MoveEvent("equipAbility")
    equipAbility:type("equip")
    equipAbility:id(id)
    equipAbility:register()
    
    local deEquipAbility = MoveEvent("deEquipAbility")
    deEquipAbility:type("deequip")
    deEquipAbility:id(id)
    deEquipAbility:register()

    local equipWeapon = Weapon(WEAPON_WAND)
    equipWeapon:id(id)
    equipWeapon:register()

    local deEquipWeapon = Weapon(WEAPON_WAND)
    deEquipWeapon:id(id)
    deEquipWeapon:register()


end

function imbue_item(player, item, ability, value, additive)
    additive = additive or false
    local doEquipSlot = nil
    
    for i = CONST_SLOT_HEAD, CONST_SLOT_AMMO do
        local equip = player:getSlotItem(i)
        if equip ~= nil then
            if equip:getUniqueId() == item:getUniqueId() then
                item:moveTo(Tile(player:getPosition()))
                doEquipSlot = i
                break
            end
        end
    end

    if additive then
        item:setAbility(ability, (item:getAbility(ability) or 0) + value)
    else
        item:setAbility(ability, value)
    end

    if doEquipSlot ~= nil then
        item:moveTo(player)
    end
    register_item(item:getId())
end

function remove_imbue(item, ability)
    item:removeAbility(ability)
end