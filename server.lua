-- server.lua
ESX = nil

TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

-- Callback pour vérifier si le joueur a assez d'argent et le retirer
ESX.RegisterServerCallback('vehicle_rental:server:checkAndCharge', function(source, cb, vehicleModel, price)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if xPlayer then
        if xPlayer.getMoney() >= price then
            -- Retirer l'argent du joueur
            xPlayer.removeMoney(price)
            cb(true)
        else
            -- Si pas assez d'argent
            cb(false, "not_enough_money")
        end
    else
        cb(false, "player_not_found")
    end
end)

-- Événement pour enregistrer la location (facultatif pour logs)
RegisterNetEvent('vehicle_rental:server:logRental')
AddEventHandler('vehicle_rental:server:logRental', function(model, plate)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if xPlayer then
        print(("[vehicle_rental] %s (%s) a loué %s avec plaque %s"):format(xPlayer.getName(), xPlayer.identifier, model, plate))
    end
end)