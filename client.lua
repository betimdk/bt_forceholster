local hasHolsterWeapon = false
local currentState = 'none'

local function SetHolsterDrawable(drawableId, textureId)
    local ped = PlayerPedId()
    if GetPedDrawableVariation(ped, Config.ComponentId) ~= drawableId then
        SetPedComponentVariation(ped, Config.ComponentId, drawableId, textureId or 0, 0)
    end
end

local function CheckPlayerWeapons()
    local playerData = ESX.GetPlayerData()
    if not playerData or not playerData.inventory then return false end

    for _, item in pairs(playerData.inventory) do
        if item.count and item.count > 0 then
            local weaponHash = GetHashKey(string.upper(item.name))
            if Config.Weapons[weaponHash] then
                return true
            end
        end
    end

    if playerData.loadout then
        for _, weapon in pairs(playerData.loadout) do
            local weaponHash = GetHashKey(string.upper(weapon.name))
            if Config.Weapons[weaponHash] then
                return true
            end
        end
    end

    return false
end

local function RefreshInventoryState()
    local found = CheckPlayerWeapons()
    hasHolsterWeapon = found

    if not found and currentState ~= 'none' then
        currentState = 'none'
        SetHolsterDrawable(Config.NoHolster, 0)
    end
end

RegisterNetEvent('esx:playerLoaded', function(xPlayer)
    ESX.PlayerData = xPlayer
    Wait(500)
    RefreshInventoryState()
end)

RegisterNetEvent('esx:addInventoryItem', function()
    RefreshInventoryState()
end)

RegisterNetEvent('esx:removeInventoryItem', function()
    RefreshInventoryState()
end)

AddEventHandler('ox_inventory:updateInventory', function()
    RefreshInventoryState()
end)

AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        Wait(500)
        if ESX.IsPlayerLoaded() then
            RefreshInventoryState()
        end
    end
end)

CreateThread(function()
    while true do
        local sleep = 1000

        if hasHolsterWeapon then
            sleep = 150 
            local ped = PlayerPedId()
            local selectedWeapon = GetSelectedPedWeapon(ped)

            if Config.Weapons[selectedWeapon] then
                if currentState ~= 'empty' then
                    currentState = 'empty'
                    SetHolsterDrawable(Config.HolsterEmpty, Config.HolsterTexture)
                end
            else
                if currentState ~= 'full' then
                    currentState = 'full'
                    SetHolsterDrawable(Config.HolsterFull, Config.HolsterTexture)
                end
            end
        end

        Wait(sleep)
    end
end)