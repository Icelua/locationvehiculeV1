-- client.lua
ESX = nil
local isNuiOpen = false
local spawnCoords = vector3(215.76, -791.12, 30.91) -- Position du spawn du véhicule

-- Récupérer l'objet ESX
Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(100)
    end
end)

-- Ouvrir l'interface utilisateur
RegisterCommand('rentalui', function()
    if ESX == nil then return end
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open' })
    isNuiOpen = true
end)

-- Fermer l'interface
local function closeUI()
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    isNuiOpen = false
end

-- Callback NUI pour louer un véhicule
RegisterNUICallback('rentVehicle', function(data, cb)
    if ESX == nil then
        cb({ ok = false, reason = "ESX non initialisé" })
        return
    end

    local vehicleModel = tostring(data.model)
    local price = tonumber(data.price) or 0

    -- Vérifier si le joueur a assez d'argent
    ESX.TriggerServerCallback('vehicle_rental:server:checkAndCharge', function(success, reason)
        if success then
            -- Si le joueur a l'argent, on fait spawn le véhicule
            ESX.Game.SpawnVehicle(vehicleModel, spawnCoords, 0.0, function(veh)
                if veh and veh ~= 0 then
                    local playerPed = PlayerPedId()
                    local plate = "RENT" .. math.random(1000, 9999)
                    
                    -- Configurer le véhicule
                    SetVehicleNumberPlateText(veh, plate)
                    
                    -- Pour le BMX (vélo), on ne met pas le moteur en marche
                    if vehicleModel ~= "bmx" then
                        SetVehicleEngineOn(veh, true, true, false)
                    end
                    
                    -- Mettre le joueur dedans
                    TaskWarpPedIntoVehicle(playerPed, veh, -1)
                    
                    -- Rendre le véhicule non persistant
                    SetEntityAsMissionEntity(veh, true, true)
                    
                    -- Log la location sur le serveur
                    TriggerServerEvent('vehicle_rental:server:logRental', vehicleModel, plate)
                    ESX.ShowNotification("Véhicule loué : " .. vehicleModel .. " - " .. price .. "$")
                else
                    ESX.ShowNotification("Erreur lors du spawn du véhicule")
                end
            end)
            cb({ ok = true })
            closeUI()
        else
            ESX.ShowNotification("Vous n'avez pas assez d'argent.")
            cb({ ok = false, reason = reason })
        end
    end, vehicleModel, price)
end)

-- Callback pour fermer l'UI
RegisterNUICallback('close', function(data, cb)
    closeUI()
    cb('ok')
end)

-- Gestion des touches ESC pour fermer l'UI
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if IsControlJustReleased(0, 322) or IsControlJustReleased(0, 177) then -- ESC ou BACKSPACE
            if isNuiOpen then
                closeUI()
            end
        end
    end
end)

-- Affichage d'un marker et ouverture de l'UI
Citizen.CreateThread(function()
    local markerPos = vector3(215.76, -791.12, 29.91)
    
    while true do
        Citizen.Wait(0)
        if ESX ~= nil then
            local playerPed = PlayerPedId()
            
            -- Récupération SÉCURISÉE des coordonnées pour éviter l'erreur
            local playerX, playerY, playerZ = table.unpack(GetEntityCoords(playerPed))
            local pos = vector3(playerX, playerY, playerZ)
            
            local distance = #(pos - markerPos)
            
            if distance < 10.0 then
                DrawMarker(2, markerPos.x, markerPos.y, markerPos.z + 0.2, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.3, 0.3, 0.2, 255, 255, 0, 150, false, false, 2, false, nil, nil, false)
                
                if distance < 1.5 then
                    ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour louer un véhicule")
                    if IsControlJustReleased(0, 38) then -- touche E
                        SetNuiFocus(true, true)
                        SendNUIMessage({ action = 'open' })
                        isNuiOpen = true
                    end
                end
            end
        end
    end
end)