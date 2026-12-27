-- Based on the "Fast Load" WeakAura (https://wago.io/ZtSxpza28)
local VIEW, PRELOAD = "graphicsViewDistance", "worldPreloadNonCritical"
local LOWEST = "0" -- shown as 1 in the graphics options

local lowered, loadStart

local function ApplyPreload()
    SetCVar(PRELOAD, FastLoadDB.disabled and C_CVar.GetCVarDefault(PRELOAD) or "0")
end

local function Lower()
    if lowered or FastLoadDB.disabled then return end
    -- Saved to disk on logout and /reload, so the next login can restore it
    FastLoadDB.view = GetCVar(VIEW)
    lowered = true
    SetCVar(VIEW, LOWEST)
end

local function Restore()
    -- If it is no longer at the lowest, the player or another addon changed it: keep that
    if lowered and FastLoadDB.view and GetCVar(VIEW) == LOWEST then
        SetCVar(VIEW, FastLoadDB.view)
    end
    lowered = nil
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LEAVING_WORLD")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("LOADING_SCREEN_ENABLED")
frame:RegisterEvent("LOADING_SCREEN_DISABLED")
frame:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" then
        if name ~= "FastLoad" then return end
        self:UnregisterEvent(event)
        FastLoadDB = FastLoadDB or {}
        lowered = GetCVar(VIEW) == LOWEST
        ApplyPreload()
    elseif event == "PLAYER_LEAVING_WORLD" then
        Lower()
    elseif event == "PLAYER_ENTERING_WORLD" then
        Restore()
    elseif event == "LOADING_SCREEN_ENABLED" then
        loadStart = loadStart or GetTimePreciseSec()
    elseif loadStart then -- LOADING_SCREEN_DISABLED; login and /reload have no start time
        print(("|cff66ccffFastLoad|r (%s): %.1f s, %s"):format(
            FastLoadDB.disabled and "off" or "on", GetTimePreciseSec() - loadStart, (GetInstanceInfo())))
        loadStart = nil
    end
end)

SLASH_FASTLOAD1 = "/fastload"
SlashCmdList.FASTLOAD = function()
    FastLoadDB.disabled = not FastLoadDB.disabled or nil
    ApplyPreload()
    print("|cff66ccffFastLoad|r is now " .. (FastLoadDB.disabled and "off" or "on"))
end
