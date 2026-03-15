local friendlyFireEnabled = false
local fireRateEnabled     = false
local fireRateValue       = 0.1
local infiniteAmmoEnabled = false
local ammoCount           = 999
local reloadTimeEnabled   = false

local gunCache     = {}
local ammoAddr1    = 0
local ammoAddr2    = 0


UI.RegisterTab("Arsenal", "Col_Exploits", "Col_Misc", "Col_Info")

Events.Register("Col_Exploits", function()
    UI.Text("Friendly Fire", false)
    UI.Checkbox("Enable Friendly Fire", false, function(state)
        friendlyFireEnabled = state
        print("[Arsenal] Friendly Fire: " .. tostring(state))
    end)

    UI.Text("Infinite Ammo", false)
    UI.Checkbox("Enable Infinite Ammo", false, function(state)
        infiniteAmmoEnabled = state
        if state then rebuildAmmoCache() end
    end)
    UI.Slider("Ammo Count", false, 1, 999, function(val)
        ammoCount = val
    end)
end)

Events.Register("Col_Misc", function()
    UI.Text("Fire Rate", false)
    UI.Checkbox("Enable Fire Rate Modifier", false, function(state)
        fireRateEnabled = state
        if state then rebuildGunCache() end
    end)
    UI.Slider("Fire Rate Value", false, 1, 100, function(val)
        fireRateValue = val / 100.0
    end)

    UI.Text("Reload Time", false)
    UI.Checkbox("Enable Fast Reload", false, function(state)
        reloadTimeEnabled = state
        if state then rebuildGunCache() end
    end)
end)

Events.Register("Col_Info", function()
    UI.Text("Made by global", false)

end)


local function runFriendlyFire()
    local ok, err = pcall(function()
        local dm = Globals.FetchDatamodel()
        if not dm or dm.Address == 0 then return end

        local playersService = dm:FindFirstChild("Players")
        if not playersService or playersService.Address == 0 then return end

        local lp = Globals.FetchLocalPlayer()
        if not lp or lp.Address == 0 then return end

        local lpInst = playersService:FindFirstChild(lp:Name())
        if not lpInst or lpInst.Address == 0 then return end

        local ffValue = lpInst:FindFirstChild("FriendlyFire")
        if not ffValue or ffValue.Address == 0 then return end

        Memory.Write("bool", ffValue.Address + 0xd0, true)
    end)
    if not ok then print("[Arsenal] FriendlyFire error: " .. tostring(err)) end
end


function rebuildGunCache()
    local ok, err = pcall(function()
        gunCache = {}

        local dm = Globals.FetchDatamodel()
        if not dm or dm.Address == 0 then return end

        local rs = dm:FindFirstChild("ReplicatedStorage")
        if not rs or rs.Address == 0 then return end

        local weapons = rs:FindFirstChild("Weapons")
        if not weapons or weapons.Address == 0 then return end

        local children = Instance.Children(weapons)
        if not children then return end

        for i = 1, #children do
            local gun = children[i]
            if gun and gun.Address ~= 0 then
                local entry = {}

                local fr = gun:FindFirstChild("FireRate")
                if fr and fr.Address ~= 0 then
                    entry.fireRate = fr.Address + 0xd0
                end

                local rt = gun:FindFirstChild("ReloadTime")
                if rt and rt.Address ~= 0 then
                    entry.reloadTime = rt.Address + 0xd0
                end

                if entry.fireRate or entry.reloadTime then
                    gunCache[#gunCache + 1] = entry
                end
            end
        end

    end)
end

function rebuildAmmoCache()
    local ok, err = pcall(function()
        gunCache = {}

        local dm = Globals.FetchDatamodel()
        if not dm or dm.Address == 0 then return end

        local rs = dm:FindFirstChild("ReplicatedStorage")
        if not rs or rs.Address == 0 then return end

        local weapons = rs:FindFirstChild("Weapons")
        if not weapons or weapons.Address == 0 then return end

        local children = Instance.Children(weapons)
        if not children then return end

        for i = 1, #children do
            local gun = children[i]
            if gun and gun.Address ~= 0 then
                local entry = {}

                local ammo = gun:FindFirstChild("Ammo")
                if ammo and ammo.Address ~= 0 then
                    entry.ammo = ammo.Address + 0xd0
                end

                local storedAmmo = gun:FindFirstChild("StoredAmmo")
                if storedAmmo and storedAmmo.Address ~= 0 then
                    entry.storedAmmo = storedAmmo.Address + 0xd0
                end

                if entry.ammo or entry.storedAmmo then
                    gunCache[#gunCache + 1] = entry
                end
            end
        end
    end)

    if not ok then
        print("[Arsenal] Ammo cache error: " .. tostring(err))
    end
end


local function applyGunMods()
    for i = 1, #gunCache do
        local entry = gunCache[i]
        if fireRateEnabled and entry.fireRate then
            Memory.Write("double", entry.fireRate, fireRateValue)
        end
        if reloadTimeEnabled and entry.reloadTime then
            Memory.Write("double", entry.reloadTime, 0.025)
        end
    end
end


local function applyAmmo()
    for i = 1, #gunCache do
        local entry = gunCache[i]

        if entry.ammo then
            Memory.Write("int", entry.ammo, 100)
        end

        if entry.storedAmmo then
            Memory.Write("int", entry.storedAmmo, 100)
        end
    end
end


Events.Register("SlowUpdate", function()
    if fireRateEnabled or reloadTimeEnabled then
        rebuildGunCache()
    end
    if infiniteAmmoEnabled then
        rebuildAmmoCache()
    end
end)


Events.Register("Update", function()
    if friendlyFireEnabled then
        runFriendlyFire()
    end
    if fireRateEnabled or reloadTimeEnabled then
        applyGunMods()
    end
    if infiniteAmmoEnabled then
        applyAmmo()
    end
end)

print("[Arsenal] Loaded.")
