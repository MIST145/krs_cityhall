local shared = require 'shared.config'
local ESX = exports["es_extended"]:getSharedObject()

---@param coords vector3
---@return number
local function getClosestCenter(coords)
    local closest = 1
    local distance = #(coords - shared.cityhallpos[1].coords)

    for i = 2, #shared.cityhallpos do
        local center = shared.cityhallpos[i]
        local dist = #(coords - center.coords)

        if dist < distance then
            closest = i
            distance = dist
        end
    end

    return closest
end

---@param source number
---@param job string
---@return boolean
local function distanceCheck(source, job)
    local ped = GetPlayerPed(source)
    local coords = GetEntityCoords(ped)

    local closest = getClosestCenter(coords)
    local centerCoords = shared.cityhallpos[closest].coords

    if #(coords - centerCoords) > 20.0 then
        return false
    end

    if not shared.employment.jobs[job] then
        return false
    end

    return true
end

---@param source number
---@param item string
---@param hall number
---@return boolean
lib.callback.register('krs_cityhall:server:requestId', function(source, item, hall)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false end

    local center = shared.cityhallpos[hall]
    if not center then
        TriggerClientEvent('esx:showNotification', source, 'Cityhall not configured')
        return false
    end

    local license = center.licenses[item]
    if not license then
        TriggerClientEvent('esx:showNotification', source, 'License configuration missing')
        return false
    end

    local itemCount = exports.ox_inventory:Search(source, 'count', license.item)

    if itemCount and itemCount > 0 then
        TriggerClientEvent('esx:showNotification', source, 'You already own this license')
        return false
    end

    if xPlayer.getMoney() < license.cost then
        TriggerClientEvent('esx:showNotification', source, 'Not enough cash')
        return false
    end

    xPlayer.removeMoney(license.cost)
    exports.ox_inventory:AddItem(source, license.item, 1)
    TriggerClientEvent('esx:showNotification', source, ('You obtained: %s'):format(license.label))

    return true
end)

---@param source number
---@param job string
lib.callback.register('krs_cityhall:server:setJob', function(source, job)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    if not distanceCheck(source, job) then
        lib.print.warn(('Possible exploit attempt from %s'):format(source))
        return
    end

    xPlayer.setJob(job, 0)
    TriggerClientEvent('esx:showNotification', source, 'New job assigned!')
end)