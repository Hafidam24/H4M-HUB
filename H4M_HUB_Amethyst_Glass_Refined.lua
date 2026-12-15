--[[
    H4M HUB - Amethyst Glass / Premium Sci-Fi Logo Edition
    Features:
      - Responsive frosted-glass UI (Icy Blue Light + Amethyst Purple Dark) + Notifications
      - Save / Load / Delete / List / Reset Config (JSON file persistence + Auto-Load)
      - Brutal Aimbot (Instant/Smooth Camera & Mouse Lock, Target Filters, Car & Wall Check) + Hitbox Expander + Triggerbot
      - Weapon Mods: No Recoil/Spread, Rapid Fire, Instant Reload
      - ESP: Players (Skeleton, Box, Name/Role/Party, Health, Tracers, Chams), Bag, Hide, Loot, Vaults, Crosshair, Fullbright
      - Anti-Ragdoll (Anti-Knock / Tumble / Fall / Physics) + Root-Bypass Noclip + No Fall Damage + Auto-Open Doors + Car Noclip + Car Fly + WalkSpeed / JumpPower / Infinite Jump
      - Instant Selling (Auto-Sell All on Fence Open / Remote Instant Sell without manual item moving) + Instant ProximityPrompt + Anti-AFK + Server Hop / Rejoin
      - Safe Teleport (Selling, Money Exchange, Cargo Van, Nearest Cargo, Nearest DeathBag, Nearest Loot, Nearest Vault)
      - Auto Rob: Pathfinding + Humanoid Walk (Anti-RRACGuard) + Auto Open Doors
]]

local env = (getgenv and getgenv()) or _G
if type(env.__PHKGlassCleanup) == "function" then
    pcall(env.__PHKGlassCleanup)
end
if type(env.__H4MHubCleanup) == "function" then
    pcall(env.__H4MHubCleanup)
end
local ScriptAlive = true

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local PathfindingService = game:GetService("PathfindingService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

--// Default Configuration State
local DefaultConfig = {
    MenuOpen = true,
    Minimized = false,
    AutoLoadConfig = false,
    ConfigName = "default",
    UiTheme = "Light", -- "Light" | "Dark"
    UiOpacity = 88, -- 35..100 percent

    -- Aimbot & Silent Aim & Spinbot
    AimbotEnabled = false,
    SilentAimEnabled = false,
    SilentAimHitChance = 100,
    SpinbotEnabled = false,
    SpinbotSpeed = 28,
    SpinbotSpinCamera = false,
    TriggerbotEnabled = false,
    NoRecoilSpread = false,
    NoCameraShake = false,
    ForceFullAuto = false,
    WeaponRangeEnabled = false,
    WeaponRangeValue = 1200,
    RapidFireEnabled = false,
    RapidFireMultiplier = 1.6,
    InstantReloadEnabled = false,
    HitboxExpander = false,
    HitboxSize = 6,
    AutoHealEnabled = false,
    AutoHealHp = 65,
    AutoArmorEnabled = false,
    AimPrediction = false,
    PredictionAmount = 0.00,
    CarAimPrediction = false,
    CarPredictionAmount = 0.00,
    CloseRangeLock = true,
    CloseRangeDist = 15,
    AimPart = "Head", -- "Head" | "Humanoid"
    AimMode = "Camera", -- "Camera" | "Mouse"
    AimHoldMode = "Hold", -- "Hold" | "Always"
    AimPolice = true,
    AimCriminal = true,
    AimCivilian = false,
    AimTeamCheck = false,
    AimPartyCheck = true,
    AimWallCheck = false,
    ShowFov = true,
    FovRadius = 200,
    Smoothness = 0.0, -- 0 = Brutal Instant Lock
    AimMaxDistance = 900,

    -- Player ESP
    EspEnabled = false,
    EspPolice = true,
    EspCriminal = true,
    EspCivilian = false,
    EspShowOwnRole = true,
    EspSkeleton = true,
    EspBox = true,
    EspName = true,
    EspShowWeapon = true,
    EspShowCash = false,
    EspHealth = true,
    EspTracer = false,
    EspChams = false,
    SkeletonThickness = 1.6,
    EspMaxDistance = 1200,

    -- World ESP & Visuals
    EspBag = false,
    EspHide = false,
    EspLoot = false,
    EspVault = false,
    EspPickup = false,
    EspSecurity = false,
    EspCars = false,
    EspWorldMaxDist = 350,
    Fullbright = false,
    AntiFlashbang = false,
    CustomCrosshair = false,
    CrosshairStyle = "Dot", -- "Dot" | "Cross" | "Both"
    CrosshairSize = 3,
    CrosshairGap = 5,
    CrosshairOpacity = 1.0,
    CrosshairOutline = true,
    CrosshairPreset = "Green", -- "Green" | "Cyan" | "Purple" | "Red" | "Amber" | "White" | "Custom"
    CrosshairR = 74,
    CrosshairG = 222,
    CrosshairB = 128,
    CustomFovEnabled = false,
    CustomFovValue = 75,
    UnlockCamZoom = false,
    FpsBoost = false,

    -- Movement / Noclip / Escape / Car
    AntiRagdoll = false,
    AutoEscapeEnabled = false,
    AutoEscapeHp = 25,
    EscapeMethod = "Nearest Hide", -- "Nearest Hide" | "Roof / Sky" | "Owned Car" | "Fence / Safe"

    NoclipEnabled = false,
    NoclipMode = "Smart Root", -- "Smart Root" | "Phase Step" | "Bypass"
    NoclipBypassSpeed = 22,
    AutoOpenDoors = false,
    NoFallDamage = false,
    HideACBanner = false,
    UnlockClimbing = false,
    PlayerFlyEnabled = false,
    PlayerFlySpeed = 55,
    GroundFollowEnabled = false,
    GroundFollowHeight = 3.5,
    GroundFollowShowPlatform = false,
    WalkSpeedEnabled = false,
    WalkSpeedValue = 22,
    JumpPowerEnabled = false,
    JumpPowerValue = 50,
    InfiniteJump = false,
    CarNoclipEnabled = false,
    CarFlyEnabled = false,
    CarFlyAutoNoclip = true,
    CarFlySpeed = 120,
    CarTuneBoostEnabled = false,
    CarTuneLevel = 10,

    -- Auto Rob & Teleport & Utility
    AutoRobEnabled = false,
    AutoSellLoot = false,
    InstantSellOnFence = true,
    SellMode = "Loot Only", -- "Loot Only" | "All Sellable"
    AutoCollectMoney = false,
    InstantPrompt = false,
    AutoDisableAlarms = false,
    AntiAfk = false,
    TravelMode = "Safe Path", -- "Safe Path" | "Safe Arc" | "Instant"
    TravelSpeed = 26,
    RobLootNodes = true,
    RobVaults = true,
    RobCargoBags = true,
    RobPickups = true,
    RobRewardChest = true,
    RobMoneyDesk = false,

    -- Customizable Hotkeys
    Hotkeys = {
        Menu = Enum.KeyCode.RightShift,
        AimbotEnabled = Enum.KeyCode.X,
        SilentAimEnabled = nil,
        SpinbotEnabled = Enum.KeyCode.Z,
        PanicEscape = nil,
        StopTeleport = nil,
        AimHold = Enum.UserInputType.MouseButton2,
        AimPart = Enum.KeyCode.H,
        AimPartyCheck = Enum.KeyCode.P,
        EspEnabled = Enum.KeyCode.B,
        EspSkeleton = Enum.KeyCode.J,
        EspChams = Enum.KeyCode.K,
        EspBag = Enum.KeyCode.U,
        EspHide = Enum.KeyCode.Y,
        AntiRagdoll = nil,
        NoclipEnabled = Enum.KeyCode.N,
        PlayerFlyEnabled = Enum.KeyCode.G,
        GroundFollowEnabled = nil,
        CarNoclipEnabled = Enum.KeyCode.M,
        CarFlyEnabled = Enum.KeyCode.V,
        AutoRobEnabled = Enum.KeyCode.F,
    },
}

local function deepCopy(tbl)
    local copy = {}
    for k, v in pairs(tbl) do
        if type(v) == "table" then
            copy[k] = deepCopy(v)
        else
            copy[k] = v
        end
    end
    return copy
end

local Config = deepCopy(DefaultConfig)

local RoleColors = {
    Police = Color3.fromRGB(62, 233, 253),
    Criminal = Color3.fromRGB(255, 77, 109),
    Civilian = Color3.fromRGB(160, 174, 192),
    Bag = Color3.fromRGB(251, 191, 36),
    Hide = Color3.fromRGB(192, 132, 252),
    Loot = Color3.fromRGB(74, 222, 128),
    Vault = Color3.fromRGB(251, 113, 133),
    Pickup = Color3.fromRGB(56, 189, 248),
    Security = Color3.fromRGB(244, 63, 94),
    Car = Color3.fromRGB(167, 139, 250),
}

local R15_BONES = {
    { "Head", "UpperTorso" },
    { "UpperTorso", "LowerTorso" },
    { "UpperTorso", "LeftUpperArm" },
    { "LeftUpperArm", "LeftLowerArm" },
    { "LeftLowerArm", "LeftHand" },
    { "UpperTorso", "RightUpperArm" },
    { "RightUpperArm", "RightLowerArm" },
    { "RightLowerArm", "RightHand" },
    { "LowerTorso", "LeftUpperLeg" },
    { "LeftUpperLeg", "LeftLowerLeg" },
    { "LeftLowerLeg", "LeftFoot" },
    { "LowerTorso", "RightUpperLeg" },
    { "RightUpperLeg", "RightLowerLeg" },
    { "RightLowerLeg", "RightFoot" },
}

local R6_BONES = {
    { "Head", "Torso" },
    { "Torso", "Left Arm" },
    { "Torso", "Right Arm" },
    { "Torso", "Left Leg" },
    { "Torso", "Right Leg" },
}

local Connections = {}
local EspCache = {}
local WorldEspPool = {}
local ToggleRefreshers = {}
local SegmentedRefreshers = {}
local SliderRefreshers = {}
local KeybindRefreshers = {}
local ColorPickerRefreshers = {}
local InputRefreshers = {}
local KeybindButtons = {}
local SavedCanCollide = setmetatable({}, { __mode = "k" })
local H4MExt = {
    LockedTargetPlayer = nil,
    lastEscapeAt = 0,
    TeleportSessionId = 0,
    IsTeleporting = false,
    SuppressFallUntil = 0,
    SavedWorldCanCollide = setmetatable({}, { __mode = "k" }),
    SavedAntiRagdollCarParts = setmetatable({}, { __mode = "k" }),
    GroundFollowPlatform = nil,
    GroundFollowLastY = nil,
}
local SavedPromptHold = setmetatable({}, { __mode = "k" })
local SavedHitboxes = setmetatable({}, { __mode = "k" })
local SavedRagdollHumanoids = setmetatable({}, { __mode = "k" })
local SavedGunStats = {}
local SavedLighting = nil
local SavedCamFov = nil
local SavedCamZoom = nil
local SavedCarUpgrades = setmetatable({}, { __mode = "k" })
local SavedFpsEffects = nil
local ActiveNoclipChar = nil
local ActiveNoclipCar = nil
local FlyState = {}
local PlayerFlyState = {}
local SpectatingPlayer = nil
local SelectedTargetPlayer = nil
local PlayerNameMap = {}
local RefreshPlayerListFn = nil
local SpectateStatusLabel = nil
local RoleStatusLabel = nil
local RayfieldLib = nil
local RayfieldWindow = nil
local ScreenGui
local ModalGui
local FovCircle
local TargetDot
local CrosshairDot
local CrosshairDotOutline
local CrosshairLines = {}
local CrosshairLineOutlines = {}
local IsDraggingUI = false
local CursorWasUnlocked = false
local ListeningBind = nil
local ToastFn = nil
local RobStatusLabel = nil
local ActiveTween = nil
local RefreshConfigListFn = nil
local ConfigNameBox = nil
local SuppressRayfieldCallbacks = false
local applyVisualSettings = nil

-- Hook restoration references
local OriginalComputeShot = nil
local OriginalRecoilStep = nil
local OriginalNamecall = nil
local GunFeelModule = nil
local WeaponsConfigModule = nil
local HooksInstalled = false

local CONFIG_FOLDER = "H4M_HubConfigs"

-- Replace with the uploaded Roblox image asset ID if local custom assets are unavailable.

local BIND_SHORT_NAMES = {
    RightShift = "RShift",
    LeftShift = "LShift",
    RightControl = "RCtrl",
    LeftControl = "LCtrl",
    RightAlt = "RAlt",
    LeftAlt = "LAlt",
    MouseButton2 = "RMB",
    MouseButton3 = "MMB",
}

local function formatBind(bind)
    if bind == nil then
        return "None"
    end
    return BIND_SHORT_NAMES[bind.Name] or bind.Name
end

local function serializeBind(bind)
    if bind == nil then
        return "None"
    end
    if typeof(bind) == "EnumItem" then
        return tostring(bind.EnumType) .. "." .. bind.Name
    end
    return "None"
end

local function deserializeBind(str)
    if type(str) ~= "string" or str == "None" or str == "" then
        return nil
    end
    local enumType, itemName = string.match(str, "^([^%.]+)%.([^%.]+)$")
    if enumType == "KeyCode" and Enum.KeyCode[itemName] then
        return Enum.KeyCode[itemName]
    elseif enumType == "UserInputType" and Enum.UserInputType[itemName] then
        return Enum.UserInputType[itemName]
    end
    return nil
end

local function isBindPressed(bind)
    if bind == nil then
        return false
    end
    if typeof(bind) == "EnumItem" then
        if bind.EnumType == Enum.UserInputType then
            return UserInputService:IsMouseButtonPressed(bind)
        elseif bind.EnumType == Enum.KeyCode then
            return UserInputService:IsKeyDown(bind)
        end
    end
    return false
end

local function doesInputMatchBind(input, bind)
    if bind == nil then
        return false
    end
    if typeof(bind) == "EnumItem" then
        if bind.EnumType == Enum.KeyCode then
            return input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == bind
        elseif bind.EnumType == Enum.UserInputType then
            return input.UserInputType == bind
        end
    end
    return false
end

local function track(conn)
    table.insert(Connections, conn)
    return conn
end

local function getUiParent()
    if typeof(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and typeof(hui) == "Instance" then
            return hui
        end
    end
    local okCore = pcall(function()
        return CoreGui:GetFullName()
    end)
    if okCore then
        return CoreGui
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

--// Config Save / Load / List / Delete / Refresh
local function getConfigPath(name)
    local safe = tostring(name or "default"):gsub("[^%w_%-]", "_")
    if safe == "" then
        safe = "default"
    end
    return CONFIG_FOLDER .. "/" .. safe .. ".json"
end

local function listSavedConfigs()
    local results = {}
    if typeof(isfolder) == "function" and not isfolder(CONFIG_FOLDER) then
        return results
    end
    if typeof(listfiles) ~= "function" then
        return results
    end
    local ok, files = pcall(listfiles, CONFIG_FOLDER)
    if not ok or type(files) ~= "table" then
        return results
    end
    for _, fullPath in ipairs(files) do
        local fileName = tostring(fullPath):match("([^/\\]+)%.json$")
        if fileName then
            table.insert(results, fileName)
        end
    end
    table.sort(results, function(a, b)
        return string.lower(a) < string.lower(b)
    end)
    return results
end

local function refreshAllUI()
    SuppressRayfieldCallbacks = true
    for _, fn in pairs(ToggleRefreshers) do
        pcall(fn)
    end
    for _, fn in pairs(SegmentedRefreshers) do
        pcall(fn)
    end
    for _, fn in pairs(SliderRefreshers) do
        pcall(fn)
    end
    for _, fn in pairs(KeybindRefreshers) do
        pcall(fn)
    end
    for _, fn in pairs(ColorPickerRefreshers) do
        pcall(fn)
    end
    for _, fn in pairs(InputRefreshers) do
        pcall(fn)
    end
    for bindKey, btn in pairs(KeybindButtons) do
        btn.Text = formatBind(Config.Hotkeys[bindKey])
    end
    if ConfigNameBox then
        ConfigNameBox.Text = Config.ConfigName
    end
    SuppressRayfieldCallbacks = false
end

local function saveConfig(name)
    if typeof(writefile) ~= "function" then
        return false, "Executor does not support writefile"
    end
    if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
        if not isfolder(CONFIG_FOLDER) then
            pcall(makefolder, CONFIG_FOLDER)
        end
    end
    local payload = {}
    for k, v in pairs(Config) do
        if k ~= "Hotkeys" and k ~= "MenuOpen" and k ~= "Minimized" then
            payload[k] = v
        end
    end
    payload.Hotkeys = {}
    for hk, bind in pairs(Config.Hotkeys) do
        payload.Hotkeys[hk] = serializeBind(bind)
    end
    local ok, encoded = pcall(HttpService.JSONEncode, HttpService, payload)
    if not ok then
        return false, "JSON encode failed"
    end
    local writeOk, err = pcall(writefile, getConfigPath(name), encoded)
    if not writeOk then
        return false, tostring(err)
    end
    if RefreshConfigListFn then
        RefreshConfigListFn()
    end
    return true, "Saved: " .. tostring(name)
end

local function loadConfig(name, silent)
    if typeof(readfile) ~= "function" or typeof(isfile) ~= "function" then
        return false, "Executor does not support readfile"
    end
    local path = getConfigPath(name)
    if not isfile(path) then
        return false, "Config not found: " .. tostring(name)
    end
    local okRead, raw = pcall(readfile, path)
    if not okRead or type(raw) ~= "string" then
        return false, "Failed to read config"
    end
    local okDec, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
    if not okDec or type(decoded) ~= "table" then
        return false, "Invalid JSON config"
    end
    for k, v in pairs(decoded) do
        if k == "Hotkeys" and type(v) == "table" then
            for hk, bindStr in pairs(v) do
                if hk == "Menu" then
                    Config.Hotkeys.Menu = deserializeBind(bindStr) or DefaultConfig.Hotkeys.Menu
                else
                    Config.Hotkeys[hk] = deserializeBind(bindStr)
                end
            end
        elseif DefaultConfig[k] ~= nil and k ~= "MenuOpen" and k ~= "Minimized" then
            Config[k] = v
        end
    end
    Config.ConfigName = tostring(name)
    refreshAllUI()
    if applyVisualSettings then
        applyVisualSettings()
    end
    if RefreshConfigListFn then
        RefreshConfigListFn()
    end
    if not silent and ToastFn then
        ToastFn("Loaded: " .. tostring(name), Color3.fromRGB(74, 222, 128))
    end
    return true, "Loaded: " .. tostring(name)
end

local function deleteConfig(name)
    if typeof(delfile) ~= "function" or typeof(isfile) ~= "function" then
        return false, "Executor does not support delfile"
    end
    local path = getConfigPath(name)
    if not isfile(path) then
        return false, "Config not found"
    end
    local ok, err = pcall(delfile, path)
    if not ok then
        return false, tostring(err)
    end
    if RefreshConfigListFn then
        RefreshConfigListFn()
    end
    return true, "Deleted: " .. tostring(name)
end

local function resetConfig()
    local keepMenuOpen = Config.MenuOpen
    local keepMinimized = Config.Minimized
    Config = deepCopy(DefaultConfig)
    Config.MenuOpen = keepMenuOpen
    Config.Minimized = keepMinimized
    refreshAllUI()
    if applyVisualSettings then
        applyVisualSettings()
    end
end

--// Cursor Unlock
local function updateCursorLock()
    local shouldUnlock = Config.MenuOpen and not Config.Minimized
    if ModalGui then
        ModalGui.Enabled = shouldUnlock
    end
    if shouldUnlock then
        CursorWasUnlocked = true
        if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
            UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        end
        if not UserInputService.MouseIconEnabled then
            UserInputService.MouseIconEnabled = true
        end
        if UserInputService.OverrideMouseIconBehavior ~= Enum.OverrideMouseIconBehavior.ForceShow then
            UserInputService.OverrideMouseIconBehavior = Enum.OverrideMouseIconBehavior.ForceShow
        end
    elseif CursorWasUnlocked then
        CursorWasUnlocked = false
        UserInputService.OverrideMouseIconBehavior = Enum.OverrideMouseIconBehavior.None
    end
end

--// Role & Party Helpers
local function getPlayerRole(player)
    if not player then
        return "Civilian"
    end
    local role = player:GetAttribute("RRRole")
    if type(role) == "string" and role ~= "" then
        return role
    end
    if player.Team then
        local t = string.lower(player.Team.Name)
        if string.find(t, "pol") then
            return "Police"
        elseif string.find(t, "crim") then
            return "Criminal"
        end
    end
    return "Civilian"
end

local function isSameParty(player)
    if not player or player == LocalPlayer then
        return false
    end
    local myParty = LocalPlayer:GetAttribute("RRParty")
    if type(myParty) == "string" and myParty ~= "" then
        local theirParty = player:GetAttribute("RRParty")
        if type(theirParty) == "string" and theirParty == myParty then
            return true
        end
    end
    local ps = LocalPlayer:FindFirstChild("PlayerScripts")
    local peers = ps and ps:FindFirstChild("RRPartyPeers")
    if peers then
        if peers:FindFirstChild(tostring(player.UserId)) or peers:FindFirstChild(player.Name) then
            return true
        end
    end
    return false
end

local function isRoleAllowedForAim(role)
    if role == "Police" then
        return Config.AimPolice
    elseif role == "Criminal" then
        return Config.AimCriminal
    end
    return Config.AimCivilian
end

local function isRoleAllowedForEsp(role)
    if role == "Police" then
        return Config.EspPolice
    elseif role == "Criminal" then
        return Config.EspCriminal
    end
    return Config.EspCivilian
end

local CarHitModule = nil
local function getCarHitModule()
    if CarHitModule then
        return CarHitModule
    end
    local charFolder = ReplicatedStorage:FindFirstChild("RobRushCharacter")
    local chInst = charFolder and charFolder:FindFirstChild("CarHit")
    if chInst then
        local ok, mod = pcall(require, chInst)
        if ok and type(mod) == "table" then
            CarHitModule = mod
        end
    end
    return CarHitModule
end

local function getCarFromSeat(seat)
    if not seat then
        return nil
    end
    local curr = seat.Parent
    for _ = 1, 5 do
        if not curr or curr == workspace or curr == game then
            break
        end
        if curr:IsA("Model") and (curr:FindFirstChild("Chassis") or curr:GetAttribute("CarKey")) then
            return curr
        end
        curr = curr.Parent
    end
    return nil
end

local function getShooterEyePos()
    local char = LocalPlayer.Character
    local head = char and char:FindFirstChild("Head")
    if head and head:IsA("BasePart") then
        return head.Position
    end
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if root and root:IsA("BasePart") then
        return root.Position + Vector3.new(0, 1.5, 0)
    end
    local cam = workspace.CurrentCamera
    return cam and cam.CFrame.Position or Vector3.zero
end

local function testCarHitOnPart(carModel, partPos, shotOrigin)
    local ch = getCarHitModule()
    local chassis = carModel and carModel:FindFirstChild("Chassis")
    if not (ch and chassis and type(ch.shapes) == "function" and type(ch.cast) == "function") then
        return "unknown"
    end
    local okShapes, shapes = pcall(ch.shapes, carModel)
    if not (okShapes and shapes) then
        return "unknown"
    end
    local diff = partPos - shotOrigin
    local dist = diff.Magnitude
    if dist < 0.05 then
        return "person"
    end
    local cf = chassis.CFrame
    local localOrigin = cf:PointToObjectSpace(shotOrigin)
    local localDir = cf:VectorToObjectSpace(diff.Unit)
    local okCast, kind = pcall(ch.cast, carModel, shapes, cf, localOrigin, localDir, dist + 2, LocalPlayer.Character)
    if okCast and type(kind) == "string" then
        return kind
    end
    return "unknown"
end

-- AIM: in-vehicle & on-foot selalu lock ke kepala jika Head dipilih / di kendaraan
function H4MExt.getHeadHitPart(character)
    local rrHead = character:FindFirstChild("RRHitHead")
    if rrHead and rrHead:IsA("BasePart") then
        return rrHead
    end
    local head = character:FindFirstChild("Head")
    if head and head:IsA("BasePart") then
        return head
    end
    return nil
end

local function getAimPart(character, hum, shotOrigin)
    if not character then
        return nil, nil
    end
    local seat = hum and hum.SeatPart
    if seat then
        local carModel = getCarFromSeat(seat)
        local headPart = H4MExt.getHeadHitPart(character)
        if headPart then
            if Config.AimWallCheck and carModel and shotOrigin then
                local hitKind = testCarHitOnPart(carModel, headPart.Position, shotOrigin)
                if hitKind == "body" then
                    return nil, carModel
                end
            end
            return headPart, carModel
        end

        for _, name in ipairs({ "Hitbox_Chest", "UpperTorso", "Torso", "HumanoidRootPart" }) do
            local p = character:FindFirstChild(name)
            if p and p:IsA("BasePart") then
                return p, carModel
            end
        end
        return nil, carModel
    end

    if Config.AimPart == "Head" then
        local headPart = H4MExt.getHeadHitPart(character)
        if headPart then
            return headPart, nil
        end
    end
    return character:FindFirstChild("Hitbox_Chest")
        or character:FindFirstChild("UpperTorso")
        or character:FindFirstChild("Torso")
        or character:FindFirstChild("HumanoidRootPart"), nil
end

local function getTargetVelocity(part, character, hum)
    local seat = hum and hum.SeatPart
    if seat then
        local carModel = getCarFromSeat(seat)
        local chassis = carModel and carModel:FindFirstChild("Chassis")
        if chassis and chassis:IsA("BasePart") then
            return chassis.AssemblyLinearVelocity
        end
        return seat.AssemblyLinearVelocity
    end
    local root = character and (character:FindFirstChild("HumanoidRootPart") or part)
    if root and root:IsA("BasePart") then
        return root.AssemblyLinearVelocity
    end
    return Vector3.zero
end

-- AIM: dead-center ke kepala secara default (0.00 = rewind hit), lead hanya jika prediction aktif
local function getPredictedPosition(part, character, hum)
    local pos = part.Position
    local targetHum = hum or (character and character:FindFirstChildOfClass("Humanoid"))
    local isDriving = targetHum and targetHum.SeatPart ~= nil

    local amount = 0
    if isDriving then
        if Config.CarAimPrediction and Config.CarPredictionAmount > 0 then
            amount = Config.CarPredictionAmount
        end
    else
        if Config.AimPrediction and Config.PredictionAmount > 0 then
            amount = Config.PredictionAmount
        end
    end

    if amount > 0 then
        local vel = getTargetVelocity(part, character, targetHum)
        pos = pos + (vel * amount)
    end

    return pos
end

local function isAimKeyDown()
    if Config.AimHoldMode == "Always" then
        return true
    end
    return isBindPressed(Config.Hotkeys.AimHold)
end

--// Drawing Helpers
local function newDrawing(kind, props)
    local obj = Drawing.new(kind)
    for k, v in pairs(props) do
        obj[k] = v
    end
    return obj
end

local function createEspEntry(player)
    if EspCache[player] then
        return EspCache[player]
    end
    local entry = {
        Skeleton = {},
        Box = newDrawing("Square", { Visible = false, Filled = false, Thickness = 1.4, Transparency = 1 }),
        BoxOutline = newDrawing("Square", { Visible = false, Filled = false, Thickness = 3, Color = Color3.new(0, 0, 0), Transparency = 0.65 }),
        HealthBg = newDrawing("Line", { Visible = false, Thickness = 4, Color = Color3.fromRGB(12, 14, 20), Transparency = 0.85 }),
        HealthBar = newDrawing("Line", { Visible = false, Thickness = 2, Transparency = 1 }),
        NameTag = newDrawing("Text", { Visible = false, Size = 14, Center = true, Outline = true, OutlineColor = Color3.new(0, 0, 0), Font = 2, Transparency = 1 }),
        Tracer = newDrawing("Line", { Visible = false, Thickness = 1.2, Transparency = 0.85 }),
        Highlight = nil,
    }
    for i = 1, 14 do
        entry.Skeleton[i] = newDrawing("Line", { Visible = false, Thickness = Config.SkeletonThickness, Transparency = 1 })
    end
    EspCache[player] = entry
    return entry
end

local function hideEspEntry(entry)
    entry.Box.Visible = false
    entry.BoxOutline.Visible = false
    entry.HealthBg.Visible = false
    entry.HealthBar.Visible = false
    entry.NameTag.Visible = false
    entry.Tracer.Visible = false
    for _, line in ipairs(entry.Skeleton) do
        line.Visible = false
    end
    if entry.Highlight then
        entry.Highlight.Enabled = false
    end
end

local function destroyEspEntry(player)
    local entry = EspCache[player]
    if not entry then
        return
    end
    pcall(function() entry.Box:Remove() end)
    pcall(function() entry.BoxOutline:Remove() end)
    pcall(function() entry.HealthBg:Remove() end)
    pcall(function() entry.HealthBar:Remove() end)
    pcall(function() entry.NameTag:Remove() end)
    pcall(function() entry.Tracer:Remove() end)
    for _, line in ipairs(entry.Skeleton) do
        pcall(function() line:Remove() end)
    end
    if entry.Highlight then
        pcall(function() entry.Highlight:Destroy() end)
    end
    EspCache[player] = nil
end

--// World ESP Pool
local function getWorldEspLabel(idx)
    local lbl = WorldEspPool[idx]
    if not lbl then
        lbl = newDrawing("Text", {
            Visible = false,
            Size = 13,
            Center = true,
            Outline = true,
            OutlineColor = Color3.new(0, 0, 0),
            Font = 2,
            Transparency = 1,
        })
        WorldEspPool[idx] = lbl
    end
    return lbl
end

local function getWorldPos(inst)
    if not inst or not inst.Parent then
        return nil
    end
    if inst:IsA("Attachment") then
        return inst.WorldPosition
    elseif inst:IsA("BasePart") then
        return inst.Position
    elseif inst:IsA("Model") then
        local ok, piv = pcall(inst.GetPivot, inst)
        if ok then
            return piv.Position
        end
        local p = inst:FindFirstChildWhichIsA("BasePart", true)
        return p and p.Position or nil
    elseif inst:IsA("ProximityPrompt") then
        return getWorldPos(inst.Parent)
    end
    return nil
end

--// Travel & Safe Teleport Helper (Anti-RRACGuard)
local function getSeatedCar(char)
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    if not seat then
        return nil, nil
    end
    local topModel = nil
    local curr = seat.Parent
    while curr and curr ~= workspace do
        if curr:IsA("Model") and curr ~= char and not curr:FindFirstChildOfClass("Humanoid") then
            topModel = curr
        end
        curr = curr.Parent
    end
    return topModel, seat
end

local lastDoorOpenAt = 0
local function openNearbyDoors(pos, radius)
    if (os.clock() - lastDoorOpenAt) < 0.25 then
        return
    end
    lastDoorOpenAt = os.clock()
    local maxR = radius or 14
    for _, door in ipairs(CollectionService:GetTagged("RRDoor")) do
        local dPos = getWorldPos(door)
        if dPos and (dPos - pos).Magnitude <= maxR then
            local pr = door:FindFirstChildWhichIsA("ProximityPrompt", true)
            if pr and pr.Enabled then
                if typeof(fireproximityprompt) == "function" then
                    pcall(fireproximityprompt, pr)
                end
            end
        end
    end
end

function H4MExt.stopTeleport(silent)
    H4MExt.TeleportSessionId += 1
    IsTeleporting = false
    if ActiveTween then
        pcall(function() ActiveTween:Cancel() end)
        ActiveTween = nil
    end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if hum and root then
        pcall(function() hum:MoveTo(root.Position) end)
        pcall(function()
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end)
    end
    if not silent and ToastFn then
        ToastFn("Teleport stopped!", Color3.fromRGB(251, 191, 36))
    end
end

function H4MExt.stopAutoRob(silent)
    Config.AutoRobEnabled = false
    if ToggleRefreshers.AutoRobEnabled then
        pcall(ToggleRefreshers.AutoRobEnabled)
    end
    if RobStatusLabel then
        RobStatusLabel.Text = "Status: Stopped"
    end
    H4MExt.stopTeleport(true)
    if not silent and ToastFn then
        ToastFn("Auto Rob & Teleport stopped!", Color3.fromRGB(251, 113, 133))
    end
end

function H4MExt.shouldAbortTravel(sessionId, isAutoRob)
    if not ScriptAlive or sessionId ~= H4MExt.TeleportSessionId then
        return true
    end
    if isAutoRob and not Config.AutoRobEnabled then
        return true
    end
    return false
end

local function tweenSingleLeg(root, goalCF, speed, isAutoRob, sessionId)
    if H4MExt.shouldAbortTravel(sessionId, isAutoRob) then
        return false
    end
    local dist = (root.Position - goalCF.Position).Magnitude
    if dist <= 3 then
        return true
    end
    local duration = math.clamp(dist / math.max(speed, 16), 0.12, 35)
    if ActiveTween then
        pcall(function() ActiveTween:Cancel() end)
    end
    local tw = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = goalCF })
    ActiveTween = tw
    tw:Play()
    local done = false
    tw.Completed:Connect(function()
        done = true
    end)
    while not done and root.Parent do
        if H4MExt.shouldAbortTravel(sessionId, isAutoRob) then
            pcall(function() tw:Cancel() end)
            if ActiveTween == tw then
                ActiveTween = nil
            end
            return false
        end
        task.wait(0.04)
    end
    if ActiveTween == tw then
        ActiveTween = nil
    end
    return not H4MExt.shouldAbortTravel(sessionId, isAutoRob)
end

function H4MExt.executeInstantSnap(char, hum, root, targetCF)
    SuppressFallUntil = os.clock() + 1.25
    local carModel, seat = getSeatedCar(char)
    if carModel and seat then
        local carRoot = carModel:FindFirstChild("Chassis") or carModel.PrimaryPart or seat
        pcall(function()
            carRoot.AssemblyLinearVelocity = Vector3.zero
            carRoot.AssemblyAngularVelocity = Vector3.zero
        end)
        pcall(function()
            carModel:PivotTo(targetCF + Vector3.new(0, 2, 0))
        end)
        RunService.Heartbeat:Wait()
        if carRoot and carRoot.Parent then
            pcall(function()
                carRoot.AssemblyLinearVelocity = Vector3.zero
                carRoot.AssemblyAngularVelocity = Vector3.zero
            end)
        end
        return true
    end

    pcall(hum.SetStateEnabled, hum, Enum.HumanoidStateType.FallingDown, false)
    pcall(hum.SetStateEnabled, hum, Enum.HumanoidStateType.Ragdoll, false)
    pcall(function()
        hum:MoveTo(targetCF.Position)
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        root.CFrame = targetCF
    end)
    RunService.Heartbeat:Wait()
    if root and root.Parent then
        pcall(function()
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            root.CFrame = targetCF
        end)
    end
    if not Config.AntiRagdoll and hum and hum.Parent then
        task.delay(0.6, function()
            if hum and hum.Parent and not Config.AntiRagdoll then
                pcall(hum.SetStateEnabled, hum, Enum.HumanoidStateType.FallingDown, true)
                pcall(hum.SetStateEnabled, hum, Enum.HumanoidStateType.Ragdoll, true)
            end
        end)
    end
    return true
end

local function travelToCFrame(targetCF, isAutoRob)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not (root and hum) then
        return false
    end

    H4MExt.TeleportSessionId += 1
    local mySession = H4MExt.TeleportSessionId
    IsTeleporting = true

    local function finish(ok)
        if mySession == H4MExt.TeleportSessionId then
            IsTeleporting = false
        end
        return ok
    end

    if Config.TravelMode == "Instant" then
        local ok = H4MExt.executeInstantSnap(char, hum, root, targetCF)
        return finish(ok and not H4MExt.shouldAbortTravel(mySession, isAutoRob))
    end

    local dist = (root.Position - targetCF.Position).Magnitude
    if dist <= 5 then
        return finish(true)
    end

    if Config.TravelMode == "Safe Path" then
        local path = PathfindingService:CreatePath({
            AgentRadius = 2,
            AgentHeight = 5,
            AgentCanJump = true,
            WaypointSpacing = 7,
        })
        local ok = pcall(function()
            path:ComputeAsync(root.Position, targetCF.Position)
        end)
        if ok and path.Status == Enum.PathStatus.Success then
            local waypoints = path:GetWaypoints()
            for _, wp in ipairs(waypoints) do
                if H4MExt.shouldAbortTravel(mySession, isAutoRob) then
                    pcall(function() hum:MoveTo(root.Position) end)
                    return finish(false)
                end
                if wp.Action == Enum.PathWaypointAction.Jump then
                    hum.Jump = true
                end
                openNearbyDoors(root.Position, 14)
                hum:MoveTo(wp.Position)
                local t0 = os.clock()
                while (os.clock() - t0) < 2.5 and root.Parent do
                    if H4MExt.shouldAbortTravel(mySession, isAutoRob) then
                        pcall(function() hum:MoveTo(root.Position) end)
                        return finish(false)
                    end
                    if (root.Position - wp.Position).Magnitude < 4.5 then
                        break
                    end
                    task.wait(0.05)
                end
            end
            return finish(true)
        else
            openNearbyDoors(root.Position, 14)
            hum:MoveTo(targetCF.Position)
            local t0 = os.clock()
            while (os.clock() - t0) < 5 and root.Parent do
                if H4MExt.shouldAbortTravel(mySession, isAutoRob) then
                    pcall(function() hum:MoveTo(root.Position) end)
                    return finish(false)
                end
                if (root.Position - targetCF.Position).Magnitude < 6 then
                    return finish(true)
                end
                task.wait(0.08)
            end
            return finish((root.Position - targetCF.Position).Magnitude < 8)
        end
    end

    local safeSpeed = math.max(Config.TravelSpeed, 16)
    if dist > 45 then
        local skyY = math.max(root.Position.Y, targetCF.Position.Y) + 45
        if not tweenSingleLeg(root, CFrame.new(root.Position.X, skyY, root.Position.Z), safeSpeed, isAutoRob, mySession) then
            return finish(false)
        end
        if not tweenSingleLeg(root, CFrame.new(targetCF.Position.X, skyY, targetCF.Position.Z), safeSpeed, isAutoRob, mySession) then
            return finish(false)
        end
    end
    return finish(tweenSingleLeg(root, targetCF, safeSpeed, isAutoRob, mySession))
end

local function getPlaceKind()
    local placeModInst = ReplicatedStorage:FindFirstChild("RobRushPlace")
    if placeModInst then
        local ok, placeMod = pcall(require, placeModInst)
        if ok and type(placeMod) == "table" and type(placeMod.kind) == "string" then
            return placeMod.kind
        end
    end
    if workspace:FindFirstChild("LootyMap") then
        return "city"
    end
    if workspace:FindFirstChild("LS_Homes") then
        return "sands"
    end
    return nil
end

local FALLBACK_FENCE_POSITIONS = {
    Vector3.new(755.268, -4.06, 44.871),    -- Harbor Money Exchanger
    Vector3.new(-1099.231, 18.981, 314.908), -- Southern Parking Lot Money Exchanger
}

local function getFenceWorldPositions()
    local positions = {}
    local ps = LocalPlayer:FindFirstChild("PlayerScripts")
    local cityMap = ps and ps:FindFirstChild("CityMapClient")
    local mapDataInst = cityMap and cityMap:FindFirstChild("MapData")
    if mapDataInst then
        local ok, mapData = pcall(require, mapDataInst)
        if ok and type(mapData) == "table" and type(mapData.places) == "table" then
            for _, entry in ipairs(mapData.places) do
                if type(entry) == "table" and entry[2] == "fence" and type(entry[3]) == "number" and type(entry[4]) == "number" then
                    table.insert(positions, Vector3.new(entry[3], tonumber(entry[7]) or 15, entry[4]))
                end
            end
        end
    end
    if #positions == 0 then
        for _, p in ipairs(FALLBACK_FENCE_POSITIONS) do
            table.insert(positions, p)
        end
    end
    return positions
end

local function getNearestCoord(coords)
    if #coords == 0 then
        return nil
    end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then
        return coords[1]
    end
    local best, bestDist = coords[1], math.huge
    for _, pos in ipairs(coords) do
        local d = (pos - root.Position).Magnitude
        if d < bestDist then
            bestDist, best = d, pos
        end
    end
    return best
end

local function teleportToMarker(markerNames, labelName)
    local looty = workspace:FindFirstChild("LootyMap")
    local markers = looty and looty:FindFirstChild("RRMarkers")
    local targetPos = nil
    if markers then
        for _, name in ipairs(markerNames) do
            local m = markers:FindFirstChild(name)
            if m then
                local pos = getWorldPos(m)
                if pos then
                    targetPos = pos
                    break
                end
            end
        end
    end
    if not targetPos and table.find(markerNames, "Fence") then
        if getPlaceKind() == "sands" then
            if ToastFn then
                ToastFn("Fence only available in Looty Bay (City)!", Color3.fromRGB(251, 113, 133))
            end
            return
        end
        targetPos = getNearestCoord(getFenceWorldPositions())
    end
    if not targetPos then
        if ToastFn then
            ToastFn(labelName .. " not found!", Color3.fromRGB(251, 113, 133))
        end
        return
    end
    if ToastFn then
        ToastFn("TP -> " .. labelName, Color3.fromRGB(168, 85, 247))
    end
    task.spawn(function()
        travelToCFrame(CFrame.new(targetPos + Vector3.new(0, 4, 0)), false)
    end)
end

local function teleportToCargoVan()
    local cargo = workspace:FindFirstChild("RRCargo")
    local van = cargo and (cargo:FindFirstChild("SmugglersVan") or cargo:FindFirstChild("VanUse"))
    local pos = van and getWorldPos(van)
    if not pos then
        if ToastFn then
            ToastFn("Cargo Van not found!", Color3.fromRGB(251, 113, 133))
        end
        return
    end
    if ToastFn then
        ToastFn("TP -> Cargo Van", Color3.fromRGB(74, 222, 128))
    end
    task.spawn(function()
        travelToCFrame(CFrame.new(pos + Vector3.new(0, 5, 0)), false)
    end)
end

local function teleportToNearestTagged(tagName, labelName)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then
        return
    end
    local bestPos, bestDist = nil, math.huge
    for _, item in ipairs(CollectionService:GetTagged(tagName)) do
        local pr = item:FindFirstChildWhichIsA("ProximityPrompt", true)
        if not pr or pr.Enabled then
            local pos = getWorldPos(item)
            if pos then
                local d = (pos - root.Position).Magnitude
                if d < bestDist then
                    bestDist, bestPos = d, pos
                end
            end
        end
    end
    if not bestPos then
        if ToastFn then
            ToastFn("No active " .. labelName .. " found!", Color3.fromRGB(251, 113, 133))
        end
        return
    end
    if ToastFn then
        ToastFn("TP -> " .. labelName, Color3.fromRGB(74, 222, 128))
    end
    task.spawn(function()
        travelToCFrame(CFrame.new(bestPos + Vector3.new(0, 3, 0)), false)
    end)
end

local function teleportToNearestCargo()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local cargo = workspace:FindFirstChild("RRCargo")
    if not (root and cargo) then
        if ToastFn then
            ToastFn("No Cargo found!", Color3.fromRGB(251, 113, 133))
        end
        return
    end
    local bestPos, bestName, bestDist = nil, nil, math.huge
    for _, item in ipairs(cargo:GetChildren()) do
        if item.Name ~= "SmugglersVan" and item.Name ~= "VanUse" then
            local pos = getWorldPos(item)
            if pos then
                local d = (pos - root.Position).Magnitude
                if d < bestDist then
                    bestDist, bestPos, bestName = d, pos, item.Name
                end
            end
        end
    end
    if not bestPos then
        if ToastFn then
            ToastFn("No active Cargo items!", Color3.fromRGB(251, 113, 133))
        end
        return
    end
    if ToastFn then
        ToastFn("TP -> " .. bestName, Color3.fromRGB(251, 191, 36))
    end
    task.spawn(function()
        travelToCFrame(CFrame.new(bestPos + Vector3.new(0, 4, 0)), false)
    end)
end

local function teleportToNearestDeathBag()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local bags = workspace:FindFirstChild("RRDeathBags")
    if not (root and bags) then
        if ToastFn then
            ToastFn("No DeathBags found!", Color3.fromRGB(251, 113, 133))
        end
        return
    end
    local bestPos, bestDist = nil, math.huge
    for _, item in ipairs(bags:GetChildren()) do
        local pos = getWorldPos(item)
        if pos then
            local d = (pos - root.Position).Magnitude
            if d < bestDist then
                bestDist, bestPos = d, pos
            end
        end
    end
    if not bestPos then
        if ToastFn then
            ToastFn("No DeathBags active!", Color3.fromRGB(251, 113, 133))
        end
        return
    end
    if ToastFn then
        ToastFn("TP -> DeathBag", Color3.fromRGB(251, 191, 36))
    end
    task.spawn(function()
        travelToCFrame(CFrame.new(bestPos + Vector3.new(0, 4, 0)), false)
    end)
end

local function findOwnedCar()
    local cars = workspace:FindFirstChild("Cars")
    if not cars then
        return nil
    end
    for _, car in ipairs(cars:GetChildren()) do
        local owner = car:GetAttribute("RROwner") or car:GetAttribute("RROwnerId") or car:GetAttribute("OwnerId")
        if owner == LocalPlayer.UserId or owner == LocalPlayer.Name then
            return car
        end
    end
    return nil
end

local function teleportToMyCar()
    local car = findOwnedCar()
    local pos = car and getWorldPos(car)
    if not pos then
        if ToastFn then
            ToastFn("Owned car not found in Workspace.Cars!", Color3.fromRGB(251, 113, 133))
        end
        return
    end
    if ToastFn then
        ToastFn("TP -> My Car (" .. tostring(car:GetAttribute("CarKey") or car.Name) .. ")", Color3.fromRGB(74, 222, 128))
    end
    task.spawn(function()
        travelToCFrame(CFrame.new(pos + Vector3.new(0, 5, 0)), false)
    end)
end

local function resolveGroundY(x, z, fallbackY)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local filter = {}
    if LocalPlayer.Character then
        table.insert(filter, LocalPlayer.Character)
    end
    params.FilterDescendantsInstances = filter
    local res = workspace:Raycast(Vector3.new(x, 260, z), Vector3.new(0, -450, 0), params)
    if res then
        return res.Position.Y + 4
    end
    return fallbackY or 20
end

local CITY_LANDMARKS = {
    { key = "bank", label = "Bank", coords = { Vector3.new(1309, 24, 20) } },
    { key = "gallery", label = "Art Museum", coords = { Vector3.new(-1071, 24, 1060) } },
    { key = "hotel", label = "Grand Hotel", coords = { Vector3.new(0, 24, -750) } },
    { key = "police", label = "Police Department", coords = { Vector3.new(-1107, 24, -936) } },
    { key = "jewelry", label = "Nearest Jewelry Store", coords = { Vector3.new(-854, 24, 570), Vector3.new(-1389, 24, 317) } },
    { key = "gun_shop", label = "Nearest Gun Shop", coords = { Vector3.new(-789, 24, -431), Vector3.new(-692, 24, -855) } },
    { key = "equipment", label = "Nearest Equipment Shop", coords = { Vector3.new(-1429, 24, 556), Vector3.new(-729, 24, 552) } },
    { key = "electronics", label = "Nearest Electronics", coords = { Vector3.new(-1512, 24, 341), Vector3.new(895, 24, 533) } },
}

local function teleportToLandmark(landmark)
    if getPlaceKind() == "sands" then
        if ToastFn then
            ToastFn("City landmarks only available in Looty Bay!", Color3.fromRGB(251, 113, 133))
        end
        return
    end
    local chosen = getNearestCoord(landmark.coords)
    if not chosen then
        return
    end
    local y = resolveGroundY(chosen.X, chosen.Z, chosen.Y)
    if ToastFn then
        ToastFn("TP -> " .. landmark.label, Color3.fromRGB(168, 85, 247))
    end
    task.spawn(function()
        travelToCFrame(CFrame.new(chosen.X, y, chosen.Z), false)
    end)
end

--// Escape & Quick Evade Helpers

function H4MExt.escapeToNearestHide(silent)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return false end

    local bestObj, bestPos, bestDist = nil, nil, math.huge
    for _, hideObj in ipairs(CollectionService:GetTagged("RRHideObject")) do
        local pos = getWorldPos(hideObj)
        if pos then
            local d = (pos - root.Position).Magnitude
            if d < bestDist then
                bestDist = d
                bestObj = hideObj
                bestPos = pos
            end
        end
    end

    if not bestPos then
        if not silent and ToastFn then
            ToastFn("No hide object found nearby!", Color3.fromRGB(251, 113, 133))
        end
        return false
    end

    if not silent and ToastFn then
        ToastFn(string.format("Escape -> Hide (%dm)", math.round(bestDist)), Color3.fromRGB(74, 222, 128))
    end
    task.spawn(function()
        local ok = travelToCFrame(CFrame.new(bestPos + Vector3.new(0, 2, 0)), false)
        if ok and bestObj and typeof(fireproximityprompt) == "function" then
            local pr = bestObj:FindFirstChildWhichIsA("ProximityPrompt", true)
            if pr and pr.Enabled then
                pcall(fireproximityprompt, pr)
            end
        end
    end)
    return true
end

function H4MExt.escapeUpwardSky(silent)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return false end
    local goalCF = CFrame.new(root.Position + Vector3.new(0, 55, 0))
    if not silent and ToastFn then
        ToastFn("Escape -> Sky (+55 st)", Color3.fromRGB(56, 189, 248))
    end
    task.spawn(function()
        travelToCFrame(goalCF, false)
    end)
    return true
end

function H4MExt.triggerPanicEscape(methodOverride, silent)
    local method = methodOverride or Config.EscapeMethod or "Nearest Hide"
    if method == "Nearest Hide" then
        if not H4MExt.escapeToNearestHide(silent) then
            return H4MExt.escapeUpwardSky(silent)
        end
        return true
    elseif method == "Roof / Sky" then
        return H4MExt.escapeUpwardSky(silent)
    elseif method == "Owned Car" then
        teleportToMyCar()
        return true
    elseif method == "Fence / Safe" then
        teleportToMarker({ "Fence", "FenceTruck", "CashPile" }, "Escape -> Fence")
        return true
    end
    return false
end

local function breakNearbyAlarms(radius, silent)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then
        return 0
    end
    local maxR = radius or 24
    local count = 0
    for _, box in ipairs(CollectionService:GetTagged("RRAlarmBox")) do
        local pr = box:FindFirstChildWhichIsA("ProximityPrompt", true)
            or (box.Parent and box.Parent:FindFirstChildWhichIsA("ProximityPrompt", true))
        if pr and pr.Enabled then
            local pos = getWorldPos(pr) or getWorldPos(box)
            if pos and (pos - root.Position).Magnitude <= maxR then
                if typeof(fireproximityprompt) == "function" then
                    local ok = pcall(fireproximityprompt, pr)
                    if ok then
                        count += 1
                    end
                end
            end
        end
    end
    if not silent and ToastFn then
        if count > 0 then
            ToastFn("Disabled " .. count .. " alarm box(es)!", Color3.fromRGB(74, 222, 128))
        else
            ToastFn("No active alarm boxes within " .. maxR .. " st!", Color3.fromRGB(251, 191, 36))
        end
    end
    return count
end

local function stopSpectate(silent)
    SpectatingPlayer = nil
    local cam = workspace.CurrentCamera
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if cam and hum then
        cam.CameraSubject = hum
    end
    if SpectateStatusLabel and SpectateStatusLabel.Parent then
        SpectateStatusLabel.Text = "Spectating: None"
    end
    if not silent and ToastFn then
        ToastFn("Spectate stopped", Color3.fromRGB(167, 155, 195))
    end
end

local function setSpectateTarget(player)
    if not player or not player.Parent then
        stopSpectate(true)
        return
    end
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local cam = workspace.CurrentCamera
    if not (cam and hum) then
        if ToastFn then
            ToastFn("Target has no active character!", Color3.fromRGB(251, 113, 133))
        end
        return
    end
    SpectatingPlayer = player
    cam.CameraSubject = hum
    if SpectateStatusLabel and SpectateStatusLabel.Parent then
        SpectateStatusLabel.Text = "Spectating: " .. player.Name
    end
    if ToastFn then
        ToastFn("Spectating " .. player.Name, Color3.fromRGB(168, 85, 247))
    end
end

local CAR_UPGRADE_KEYS = { "RRUp_ecu", "RRUp_turbo", "RRUp_cooling", "RRUp_suspension", "RRUp_steering" }

local function restoreCarUpgrades(car)
    local saved = SavedCarUpgrades[car]
    if not saved then
        return
    end
    if typeof(car) == "Instance" and car.Parent then
        for attr, orig in pairs(saved) do
            pcall(function()
                car:SetAttribute(attr, orig == false and nil or orig)
            end)
        end
    end
    SavedCarUpgrades[car] = nil
end

local function syncCarUpgrades(car)
    if not Config.CarTuneBoostEnabled or not car then
        for c in pairs(SavedCarUpgrades) do
            restoreCarUpgrades(c)
        end
        return
    end
    if not SavedCarUpgrades[car] then
        local snap = {}
        for _, attr in ipairs(CAR_UPGRADE_KEYS) do
            local cur = car:GetAttribute(attr)
            snap[attr] = (cur == nil) and false or cur
        end
        SavedCarUpgrades[car] = snap
    end
    local lvl = Config.CarTuneLevel
    for _, attr in ipairs(CAR_UPGRADE_KEYS) do
        if car:GetAttribute(attr) ~= lvl then
            pcall(function()
                car:SetAttribute(attr, lvl)
            end)
        end
    end
end

local function syncFpsBoost()
    if Config.FpsBoost then
        if not SavedFpsEffects then
            SavedFpsEffects = {
                GlobalShadows = Lighting.GlobalShadows,
                Effects = {},
                Particles = {},
            }
            for _, inst in ipairs(Lighting:GetChildren()) do
                if inst:IsA("PostEffect") then
                    SavedFpsEffects.Effects[inst] = inst.Enabled
                    inst.Enabled = false
                end
            end
            for _, desc in ipairs(workspace:GetDescendants()) do
                if desc:IsA("ParticleEmitter") or desc:IsA("Trail") or desc:IsA("Beam") then
                    SavedFpsEffects.Particles[desc] = desc.Enabled
                    desc.Enabled = false
                end
            end
        end
        if not Config.Fullbright then
            Lighting.GlobalShadows = false
        end
    elseif SavedFpsEffects then
        if not Config.Fullbright then
            pcall(function() Lighting.GlobalShadows = SavedFpsEffects.GlobalShadows end)
        end
        for inst, orig in pairs(SavedFpsEffects.Effects) do
            if typeof(inst) == "Instance" and inst.Parent then
                pcall(function() inst.Enabled = orig end)
            end
        end
        for inst, orig in pairs(SavedFpsEffects.Particles) do
            if typeof(inst) == "Instance" and inst.Parent then
                pcall(function() inst.Enabled = orig end)
            end
        end
        SavedFpsEffects = nil
    end
end

local CROSSHAIR_PRESETS = {
    Green = { 74, 222, 128 },
    Cyan = { 62, 233, 253 },
    Purple = { 192, 132, 252 },
    Red = { 251, 113, 133 },
    Amber = { 251, 191, 36 },
    White = { 255, 255, 255 },
}

local function applyCrosshairPreset(presetName)
    local rgb = CROSSHAIR_PRESETS[presetName]
    if not rgb then
        return
    end
    Config.CrosshairR = rgb[1]
    Config.CrosshairG = rgb[2]
    Config.CrosshairB = rgb[3]
    if SliderRefreshers.CrosshairR then SliderRefreshers.CrosshairR() end
    if SliderRefreshers.CrosshairG then SliderRefreshers.CrosshairG() end
    if SliderRefreshers.CrosshairB then SliderRefreshers.CrosshairB() end
    if ColorPickerRefreshers.CrosshairColor then ColorPickerRefreshers.CrosshairColor() end
end

local function flipCarUpright()
    local char = LocalPlayer.Character
    local car = getSeatedCar(char) or findOwnedCar()
    if not car then
        if ToastFn then ToastFn("No seated or owned car found!", Theme.AccentRed) end
        return
    end
    local chassis = car:FindFirstChild("Chassis") or car.PrimaryPart or car:FindFirstChildWhichIsA("BasePart")
    if not chassis then
        return
    end
    local _, yaw, _ = chassis.CFrame:ToEulerAnglesYXZ()
    pcall(function()
        car:PivotTo(CFrame.new(chassis.Position + Vector3.new(0, 4, 0)) * CFrame.Angles(0, yaw, 0))
        chassis.AssemblyLinearVelocity = Vector3.zero
        chassis.AssemblyAngularVelocity = Vector3.zero
    end)
    if ToastFn then
        ToastFn("Car flipped upright!", Theme.AccentGreen)
    end
end

--// Auto Sell (Fence) & Collect Money Helpers
local LootModule = nil
local function getLootModule()
    if LootModule then
        return LootModule
    end
    local charFolder = ReplicatedStorage:FindFirstChild("RobRushCharacter")
    local lootInst = charFolder and charFolder:FindFirstChild("Loot")
    if lootInst then
        local ok, mod = pcall(require, lootInst)
        if ok and type(mod) == "table" then
            LootModule = mod
        end
    end
    return LootModule
end

local function findAndUseGearKind(targetKind, silent)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not (char and hum and hum.Health > 0) or hum.SeatPart then
        return false
    end
    if LocalPlayer:GetAttribute("RRGearBusy") or char:GetAttribute("RRState") ~= nil then
        return false
    end
    local loot = getLootModule()
    local charFolder = ReplicatedStorage:FindFirstChild("RobRushCharacter")
    local invRemote = charFolder and charFolder:FindFirstChild("Inventory")
    if not (loot and type(loot.decode) == "function" and loot.ITEMS and invRemote and invRemote:IsA("RemoteEvent")) then
        return false
    end

    local function findInAttr(attrName, maxCount)
        local raw = LocalPlayer:GetAttribute(attrName)
        if type(raw) ~= "string" or raw == "" then
            return nil
        end
        local okDec, cells = pcall(loot.decode, raw)
        if not (okDec and type(cells) == "table") then
            return nil
        end
        local limit = maxCount or #cells
        for idx = 1, limit do
            local id = cells[idx]
            local info = id and loot.ITEMS[id]
            if info and info.kind == targetKind then
                return idx, info.name or id
            end
        end
        return nil
    end

    local pocketLimit = (type(loot.pockets) == "function") and loot.pockets(LocalPlayer) or 4
    local pocketIdx, itemName = findInAttr("RRPockets", pocketLimit)
    if pocketIdx then
        invRemote:FireServer("use", "pocket", pocketIdx)
        if not silent and ToastFn then
            ToastFn("Using " .. tostring(itemName) .. " (Pocket)", Theme.AccentGreen)
        end
        return true
    end

    local bagIdx, bagItemName = findInAttr("RRInv")
    if bagIdx then
        invRemote:FireServer("use", "bag", bagIdx)
        if not silent and ToastFn then
            ToastFn("Using " .. tostring(bagItemName) .. " (Bag)", Theme.AccentGreen)
        end
        return true
    end

    if not silent and ToastFn then
        ToastFn("No " .. targetKind .. " item in pockets or bag!", Theme.AccentAmber)
    end
    return false
end

local function activatePrompt(prompt)
    if not (prompt and prompt.Parent and prompt.Enabled) then
        return false
    end
    if typeof(fireproximityprompt) == "function" then
        local ok = pcall(fireproximityprompt, prompt)
        if ok then
            return true
        end
    end
    local okHold = pcall(function()
        prompt:InputHoldBegin()
        task.wait((prompt.HoldDuration or 0) + 0.12)
        prompt:InputHoldEnd()
    end)
    return okHold
end

local ActiveFenceNode = nil
local LastFenceEventAt = 0
local LastSoldAt = 0
local LastSoldCash = 0
local LastSoldMode = nil
local InvListenerConnected = false
local IsSellingLoot = false
local instantSellFromNode = nil

local function closeFenceUiIfOpen()
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local rrInvGui = pg and pg:FindFirstChild("RRInventory")
    if rrInvGui and rrInvGui:GetAttribute("FenceOpen") == true then
        local closeEv = rrInvGui:FindFirstChild("RRTutorialDismiss")
        if closeEv and closeEv:IsA("BindableEvent") then
            pcall(function() closeEv:Fire() end)
        end
    end
end

local function ensureInventoryListener(invRemote)
    if InvListenerConnected or not invRemote or not invRemote:IsA("RemoteEvent") then
        return
    end
    InvListenerConnected = true
    track(invRemote.OnClientEvent:Connect(function(action, arg1, arg2)
        if action == "fence" and typeof(arg1) == "Instance" then
            ActiveFenceNode = arg1
            LastFenceEventAt = os.clock()
            if ScriptAlive and Config.InstantSellOnFence and not IsSellingLoot and type(instantSellFromNode) == "function" then
                task.defer(function()
                    instantSellFromNode(arg1, false)
                end)
            end
        elseif action == "sold" then
            LastSoldAt = os.clock()
            LastSoldCash = tonumber(arg1) or 0
            LastSoldMode = arg2
        end
    end))
end

local function resolveFenceBasePart(inst)
    if not inst or not inst.Parent then
        return nil
    end
    if inst:IsA("BasePart") then
        return inst
    elseif inst:IsA("Attachment") and inst.Parent and inst.Parent:IsA("BasePart") then
        return inst.Parent
    elseif inst:IsA("Model") then
        return inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true)
    elseif inst:IsA("ProximityPrompt") then
        return resolveFenceBasePart(inst.Parent)
    end
    return nil
end

local function getNearestFencePart()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local looty = workspace:FindFirstChild("LootyMap")
    local markers = looty and looty:FindFirstChild("RRMarkers")
    local candidates = {}
    local seen = {}
    local function pushCandidate(inst)
        local part = resolveFenceBasePart(inst)
        if part and not seen[part] then
            seen[part] = true
            table.insert(candidates, part)
        end
    end

    if markers then
        pushCandidate(markers:FindFirstChild("Fence"))
        local p3 = markers:FindFirstChild("Parking3MoneyExchange")
        if p3 then
            pushCandidate(p3:FindFirstChild("Fence"))
        end
        for _, desc in ipairs(markers:GetDescendants()) do
            if desc.Name == "Fence" or desc.Name == "FencePrompt" then
                pushCandidate(desc)
            end
        end
    end

    if #candidates == 0 and looty then
        for _, desc in ipairs(looty:GetDescendants()) do
            if desc:IsA("ProximityPrompt") then
                local act = string.lower(desc.ActionText or "")
                local obj = string.lower(desc.ObjectText or "")
                if act == "trade" or string.find(obj, "money exchanger", 1, true) or string.find(obj, "fence", 1, true) then
                    pushCandidate(desc)
                end
            end
        end
    end

    if #candidates == 0 then
        return nil
    end
    if not root then
        return candidates[1]
    end
    local best, bestDist = candidates[1], math.huge
    for _, f in ipairs(candidates) do
        local d = (f.Position - root.Position).Magnitude
        if d < bestDist then
            bestDist, best = d, f
        end
    end
    return best
end

local function findFencePrompt(fencePart)
    if not fencePart then
        return nil
    end
    local direct = fencePart:FindFirstChildWhichIsA("ProximityPrompt", true)
    if direct and direct.Enabled then
        return direct
    end
    local searchRoot = fencePart.Parent
    if searchRoot then
        for _, desc in ipairs(searchRoot:GetDescendants()) do
            if desc:IsA("ProximityPrompt") and desc.Enabled then
                local act = string.lower(desc.ActionText or "")
                local obj = string.lower(desc.ObjectText or "")
                if act == "trade" or string.find(obj, "money exchanger", 1, true) or string.find(obj, "fence", 1, true) then
                    return desc
                end
            end
        end
    end
    local looty = workspace:FindFirstChild("LootyMap") or workspace
    local bestPrompt, bestDist = nil, 24
    for _, desc in ipairs(looty:GetDescendants()) do
        if desc:IsA("ProximityPrompt") and desc.Enabled then
            local pos = getWorldPos(desc)
            if pos then
                local d = (pos - fencePart.Position).Magnitude
                if d <= bestDist then
                    local act = string.lower(desc.ActionText or "")
                    local obj = string.lower(desc.ObjectText or "")
                    if act == "trade" or string.find(obj, "money exchanger", 1, true) or string.find(obj, "fence", 1, true) then
                        bestDist, bestPrompt = d, desc
                    end
                end
            end
        end
    end
    return bestPrompt
end

local function getSellableSlots(mode)
    local rawInv = LocalPlayer:GetAttribute("RRInv")
    if type(rawInv) ~= "string" or rawInv == "" then
        return {}
    end
    local loot = getLootModule()
    local cells = {}
    local slotCount = 0

    if loot and type(loot.decode) == "function" then
        local ok, decCells, decCount = pcall(loot.decode, rawInv)
        if ok and type(decCells) == "table" then
            cells = decCells
            slotCount = tonumber(decCount) or #decCells
        end
    end
    if slotCount == 0 then
        for entry in string.gmatch(rawInv .. ",", "([^,]*),") do
            slotCount += 1
            if entry ~= "" then
                local idMatch = entry:match("^(.-)%*(%d+)$")
                cells[slotCount] = idMatch or entry:match("^([^%*#]+)") or entry
            end
        end
    end

    local slots = {}
    for slotIdx = 1, slotCount do
        local itemId = cells[slotIdx]
        if type(itemId) == "string" and itemId ~= "" and itemId ~= "cash_1" then
            local info = loot and loot.ITEMS and loot.ITEMS[itemId]
            if info then
                local price = (type(loot.sellPrice) == "function") and loot.sellPrice(itemId) or (tonumber(info.value) or 1)
                if price > 0 then
                    local kind = info.kind
                    if mode == "All Sellable" then
                        if kind ~= "weapon" then
                            table.insert(slots, slotIdx)
                        end
                    else
                        -- "Loot Only": pure stolen valuables (kind == nil) and police badges
                        if kind == nil or kind == "badge" then
                            table.insert(slots, slotIdx)
                        end
                    end
                end
            end
        end
    end
    return slots
end

local function collectNearbyFenceCash(fencePart)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not (root and fencePart and fencePart.Parent) then
        return false
    end
    local looty = workspace:FindFirstChild("LootyMap")
    local markers = looty and looty:FindFirstChild("RRMarkers")
    local searchRoots = {}
    if markers then
        if markers:FindFirstChild("CashPile") then
            table.insert(searchRoots, markers.CashPile)
        end
        if markers:FindFirstChild("Parking3MoneyExchange") then
            table.insert(searchRoots, markers.Parking3MoneyExchange)
        end
        if markers:FindFirstChild("Fence") then
            table.insert(searchRoots, markers.Fence)
        end
    end
    if #searchRoots == 0 and looty then
        table.insert(searchRoots, looty)
    end

    local collected = false
    local seen = {}
    for _, src in ipairs(searchRoots) do
        for _, desc in ipairs(src:GetDescendants()) do
            if desc:IsA("ProximityPrompt") and desc.Enabled and not seen[desc] then
                seen[desc] = true
                local act = string.lower(desc.ActionText or "")
                if desc.Name == "RRLootPrompt" or string.find(act, "cash", 1, true) or string.find(act, "take", 1, true) then
                    local pos = getWorldPos(desc)
                    if pos and (pos - fencePart.Position).Magnitude <= 28 then
                        if (root.Position - pos).Magnitude > 11 then
                            travelToCFrame(CFrame.new(pos + Vector3.new(0, 3, 0)), false)
                        end
                        if activatePrompt(desc) then
                            collected = true
                            task.wait(0.2)
                        end
                    end
                end
            end
        end
    end
    return collected
end

local function executeInstantSellBatches(invRemote, sellTarget, maxPerBatch)
    local totalSold = 0
    local totalCash = 0
    local spawnedTableCash = false

    while true do
        local currentSlots = getSellableSlots(Config.SellMode)
        if #currentSlots == 0 then
            break
        end

        local batch = {}
        for i = 1, math.min(#currentSlots, maxPerBatch) do
            table.insert(batch, currentSlots[i])
        end

        local beforeInv = LocalPlayer:GetAttribute("RRInv")
        local soldMark = LastSoldAt

        invRemote:FireServer("sell", sellTarget, batch)

        local confirmed = false
        local t0 = os.clock()
        while (os.clock() - t0) < 0.75 do
            if LastSoldAt > soldMark or LocalPlayer:GetAttribute("RRInv") ~= beforeInv then
                confirmed = true
                break
            end
            task.wait(0.03)
        end

        if not confirmed then
            break
        end

        local afterSlots = getSellableSlots(Config.SellMode)
        local soldNow = math.max(#currentSlots - #afterSlots, 0)
        if soldNow == 0 and LastSoldAt > soldMark then
            soldNow = #batch
        end
        totalSold += soldNow
        if LastSoldAt > soldMark then
            totalCash += LastSoldCash
            if LastSoldMode ~= -1 then
                spawnedTableCash = true
            end
        end
        if soldNow == 0 then
            break
        end
        task.wait(0.05)
    end

    return totalSold, totalCash, spawnedTableCash
end

instantSellFromNode = function(fenceNode, silent)
    if IsSellingLoot or not fenceNode or not fenceNode.Parent then
        return false
    end
    local slots = getSellableSlots(Config.SellMode)
    if #slots == 0 then
        return false
    end
    local charFolder = ReplicatedStorage:FindFirstChild("RobRushCharacter")
    local invRemote = charFolder and charFolder:FindFirstChild("Inventory")
    if not (invRemote and invRemote:IsA("RemoteEvent")) then
        return false
    end
    ensureInventoryListener(invRemote)

    IsSellingLoot = true
    local okRun, soldOk = pcall(function()
        local loot = getLootModule()
        local maxPerBatch = (loot and type(loot.COLUMNS) == "number" and (7 * loot.COLUMNS)) or 30
        local totalSold, totalCash, spawnedTableCash = executeInstantSellBatches(invRemote, fenceNode, maxPerBatch)
        closeFenceUiIfOpen()

        if totalSold > 0 then
            if spawnedTableCash and Config.AutoCollectMoney then
                task.wait(0.15)
                collectNearbyFenceCash(fenceNode)
            end
            if not silent and ToastFn then
                local cashSuffix = totalCash > 0 and (" (+$" .. tostring(totalCash) .. ")") or ""
                ToastFn("Instant Sold " .. totalSold .. " items!" .. cashSuffix, Theme.AccentGreen)
            end
            return true
        end
        return false
    end)
    IsSellingLoot = false
    return okRun and soldOk == true
end

local function sellAllLoot(silent)
    if IsSellingLoot then
        return false
    end
    IsSellingLoot = true
    local okRun, result = pcall(function()
        if getPlaceKind() == "sands" then
            if not silent and ToastFn then
                ToastFn("Fence only available in Looty Bay (City)!", Theme.AccentAmber)
            end
            return false
        end

        local slots = getSellableSlots(Config.SellMode)
        if #slots == 0 then
            if not silent and ToastFn then
                ToastFn("No loot items to sell!", Theme.AccentAmber)
            end
            return false
        end

        local charFolder = ReplicatedStorage:FindFirstChild("RobRushCharacter")
        local invRemote = charFolder and charFolder:FindFirstChild("Inventory")
        if not (invRemote and invRemote:IsA("RemoteEvent")) then
            return false
        end
        ensureInventoryListener(invRemote)

        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then
            return false
        end

        local loot = getLootModule()
        local maxPerBatch = (loot and type(loot.COLUMNS) == "number" and (7 * loot.COLUMNS)) or 30
        local totalSold = 0
        local totalCash = 0
        local spawnedTableCash = false

        -- 1. Try instant remote sell immediately (no manual item moving, no travel if server accepts)
        local directFence = (ActiveFenceNode and ActiveFenceNode.Parent and ActiveFenceNode) or getNearestFencePart()
        if directFence then
            local s, c, tbl = executeInstantSellBatches(invRemote, directFence, maxPerBatch)
            totalSold += s
            totalCash += c
            spawnedTableCash = spawnedTableCash or tbl
        end

        -- 2. If remaining items still need proximity/open session, travel to Fence and auto-sell via prompt
        if #getSellableSlots(Config.SellMode) > 0 then
            local fencePart = getNearestFencePart()
            if not fencePart then
                local fallbackPos = getNearestCoord(getFenceWorldPositions())
                if fallbackPos then
                    if not silent and ToastFn then
                        ToastFn("Traveling to Money Exchanger...", Theme.AccentPurple)
                    end
                    if not travelToCFrame(CFrame.new(fallbackPos + Vector3.new(0, 3, 0)), false) then
                        return totalSold > 0
                    end
                    local tStream = os.clock()
                    while (os.clock() - tStream) < 2.0 do
                        fencePart = getNearestFencePart()
                        if fencePart then
                            break
                        end
                        task.wait(0.1)
                    end
                end
            end

            if not fencePart then
                if totalSold == 0 and not silent and ToastFn then
                    ToastFn("Fence not found!", Theme.AccentRed)
                end
                return totalSold > 0
            end

            if (root.Position - fencePart.Position).Magnitude > 10 then
                if not silent and ToastFn then
                    ToastFn("Traveling to Fence for Instant Sell...", Theme.AccentPurple)
                end
                if not travelToCFrame(CFrame.new(fencePart.Position + Vector3.new(0, 3, 0)), false) then
                    return totalSold > 0
                end
                task.wait(0.12)
            end

            local function ensureFenceSession(forcePrompt)
                local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
                local rrInvGui = pg and pg:FindFirstChild("RRInventory")
                local isOpen = rrInvGui and rrInvGui:GetAttribute("FenceOpen") == true
                local validActive = ActiveFenceNode and ActiveFenceNode.Parent and ActiveFenceNode:IsA("BasePart")
                    and (root.Position - ActiveFenceNode.Position).Magnitude <= (12 + ActiveFenceNode.Size.Magnitude / 2)

                if not forcePrompt and isOpen and validActive then
                    return ActiveFenceNode
                end

                local prompt = findFencePrompt(fencePart)
                if prompt then
                    local markT = LastFenceEventAt
                    if activatePrompt(prompt) then
                        local t0 = os.clock()
                        while (os.clock() - t0) < 1.0 do
                            if LastFenceEventAt > markT and ActiveFenceNode and ActiveFenceNode.Parent then
                                return ActiveFenceNode
                            end
                            task.wait(0.04)
                        end
                    end
                end
                return (ActiveFenceNode and ActiveFenceNode.Parent) and ActiveFenceNode or fencePart
            end

            local sellTarget = ensureFenceSession(true)
            local s, c, tbl = executeInstantSellBatches(invRemote, sellTarget, maxPerBatch)
            totalSold += s
            totalCash += c
            spawnedTableCash = spawnedTableCash or tbl
            directFence = sellTarget
        end

        closeFenceUiIfOpen()

        if totalSold > 0 then
            if spawnedTableCash and Config.AutoCollectMoney and directFence then
                task.wait(0.18)
                collectNearbyFenceCash(directFence)
            end
            if not silent and ToastFn then
                local cashSuffix = totalCash > 0 and (" (+$" .. tostring(totalCash) .. ")") or ""
                ToastFn("Instant Sold " .. totalSold .. " loot items!" .. cashSuffix, Theme.AccentGreen)
            end
            return true
        end

        if not silent and ToastFn then
            ToastFn("Sell failed! Move closer to Fence.", Theme.AccentRed)
        end
        return false
    end)
    IsSellingLoot = false
    return okRun and result == true
end

local function collectAllMoney(silent)
    local collectedAny = false
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")

    -- 1. Home Money Desk (dirty cash cleaner)
    local lsHome = ReplicatedStorage:FindFirstChild("LS_Home")
    if lsHome and lsHome:IsA("RemoteEvent") then
        local deskRaw = LocalPlayer:GetAttribute("LSDesk")
        local okDec, deskData = pcall(HttpService.JSONDecode, HttpService, tostring(deskRaw or "{}"))
        if okDec and type(deskData) == "table" and (deskData.c or 0) > 0 then
            lsHome:FireServer("desk_take", deskData.c)
            collectedAny = true
            if not silent and ToastFn then
                ToastFn("Collected $" .. tostring(deskData.c) .. " from Desk!", Theme.AccentGreen)
            end
        end
    end

    -- 2. Free Reward Chest
    if LocalPlayer:GetAttribute("RRSocialReward") ~= 1 then
        local chest = workspace:FindFirstChild("RRRewardChest")
        local pr = chest and chest:FindFirstChildWhichIsA("ProximityPrompt", true)
        if pr and pr.Enabled then
            local pos = getWorldPos(chest)
            if pos and root and travelToCFrame(CFrame.new(pos + Vector3.new(0, 3, 0)), false) then
                if activatePrompt(pr) then
                    collectedAny = true
                end
            end
        end
    end

    -- 3. CashPile at Fence / Money Exchange
    local looty = workspace:FindFirstChild("LootyMap")
    local markers = looty and looty:FindFirstChild("RRMarkers")
    if markers and root then
        local cashSources = {
            markers:FindFirstChild("CashPile"),
            markers:FindFirstChild("Fence"),
            markers:FindFirstChild("Parking3MoneyExchange"),
        }
        local seenPrompts = {}
        for _, src in ipairs(cashSources) do
            if src then
                for _, desc in ipairs(src:GetDescendants()) do
                    if desc:IsA("ProximityPrompt") and not seenPrompts[desc] and desc.Enabled then
                        local act = string.lower(desc.ActionText or "")
                        if desc.Name == "RRLootPrompt" or string.find(act, "cash", 1, true) or string.find(act, "take", 1, true) then
                            seenPrompts[desc] = true
                            local pos = getWorldPos(desc) or getWorldPos(src)
                            if pos then
                                if (root.Position - pos).Magnitude > 11 then
                                    travelToCFrame(CFrame.new(pos + Vector3.new(0, 3, 0)), false)
                                end
                                if activatePrompt(desc) then
                                    collectedAny = true
                                    task.wait(0.2)
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    if not silent and ToastFn and not collectedAny then
        ToastFn("No active money piles found!", Theme.AccentAmber)
    elseif not silent and ToastFn and collectedAny then
        ToastFn("Money collected!", Theme.AccentGreen)
    end
    return collectedAny
end

--// Shared Aim Target Finder
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

local function getAimOrigin(cam)
    if Config.AimMode == "Camera" or UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
        return Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
    end
    return UserInputService:GetMouseLocation()
end

local function raycastIgnoreHRP(origin, direction, filterList)
    local currentFilter = {}
    for i, v in ipairs(filterList) do
        currentFilter[i] = v
    end
    for _ = 1, 8 do
        rayParams.FilterDescendantsInstances = currentFilter
        local result = workspace:Raycast(origin, direction, rayParams)
        if not result then
            return nil
        end
        if result.Instance and result.Instance.Name == "HumanoidRootPart" then
            table.insert(currentFilter, result.Instance)
        else
            return result
        end
    end
    return nil
end

local function hasLineOfSight(camPos, targetPart, targetChar, seatedCarModel, eyePos)
    if not Config.AimWallCheck then
        return true
    end
    local filterList = {}
    if LocalPlayer.Character then
        table.insert(filterList, LocalPlayer.Character)
    end
    local myCar = getSeatedCar(LocalPlayer.Character)
    if myCar then
        table.insert(filterList, myCar)
    end
    if seatedCarModel then
        table.insert(filterList, seatedCarModel)
    end

    local origin = eyePos or camPos
    if seatedCarModel then
        local hitKind = testCarHitOnPart(seatedCarModel, targetPart.Position, origin)
        if hitKind == "body" then
            return false
        end
    end

    local result = raycastIgnoreHRP(origin, targetPart.Position - origin, filterList)
    if not result then
        return true
    end
    return result.Instance and result.Instance:IsDescendantOf(targetChar)
end

local function isTargetDamageable(player, char, hum, localRole, role, nowServer)
    if not char or not hum or hum.Health <= 0 then
        return false
    end
    if char:GetAttribute("RRState") == "Dead" then
        return false
    end
    local immuneUntil = tonumber(char:GetAttribute("RRImmuneUntil")) or 0
    if immuneUntil > nowServer then
        return false
    end
    if localRole == "Police" and role == "Police" then
        return false
    end
    if Config.AimTeamCheck and role == localRole then
        return false
    end
    if Config.AimPartyCheck and isSameParty(player) then
        return false
    end
    return isRoleAllowedForAim(role)
end

function H4MExt.evaluateAimCandidate(player, cam, camPos, eyePos, mousePos, localRole, nowServer, stickyMode)
    if not player or player == LocalPlayer or player.Parent ~= Players then
        return nil
    end
    local role = getPlayerRole(player)
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not isTargetDamageable(player, char, hum, localRole, role, nowServer) then
        return nil
    end
    local part, seatedCar = getAimPart(char, hum, eyePos)
    if not part then
        return nil
    end
    local charDist = (part.Position - eyePos).Magnitude
    local worldDist = (part.Position - camPos).Magnitude
    if worldDist > Config.AimMaxDistance then
        return nil
    end
    local isCloseBypass = Config.CloseRangeLock and (charDist <= Config.CloseRangeDist)
    local screenPos, onScreen = cam:WorldToViewportPoint(part.Position)
    local inFront = onScreen and screenPos.Z > 0
    if not inFront and not isCloseBypass then
        return nil
    end
    local cursorDist = inFront
        and (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
        or Config.FovRadius
    if not stickyMode and cursorDist > Config.FovRadius and not isCloseBypass then
        return nil
    end
    if not hasLineOfSight(camPos, part, char, seatedCar, eyePos) then
        return nil
    end
    local score = isCloseBypass and (charDist * 0.5) or cursorDist
    return part, char, seatedCar, score
end

local function findBestAimTarget(mousePos, allowSticky)
    local cam = workspace.CurrentCamera
    if not cam then
        return nil, nil, nil
    end
    local localRole = getPlayerRole(LocalPlayer)
    local nowServer = workspace:GetServerTimeNow()
    local camPos = cam.CFrame.Position
    local eyePos = getShooterEyePos()

    if allowSticky and H4MExt.LockedTargetPlayer then
        local sPart, sChar, sCar = H4MExt.evaluateAimCandidate(H4MExt.LockedTargetPlayer, cam, camPos, eyePos, mousePos, localRole, nowServer, true)
        if sPart then
            return sPart, sChar, sCar
        end
        LockedTargetPlayer = nil
    end

    local bestPlayer, bestPart, bestChar, bestCar = nil, nil, nil, nil
    local bestScore = math.huge

    for _, player in ipairs(Players:GetPlayers()) do
        local part, char, seatedCar, score = H4MExt.evaluateAimCandidate(player, cam, camPos, eyePos, mousePos, localRole, nowServer, false)
        if part and score < bestScore then
            bestScore = score
            bestPlayer = player
            bestPart = part
            bestChar = char
            bestCar = seatedCar
        end
    end

    if allowSticky and bestPlayer then
        LockedTargetPlayer = bestPlayer
    end
    return bestPart, bestChar, bestCar
end

--// Spinbot (Anti-Aim with Snap-on-Shot so bullets & glass hits register)
local SpinbotState = { active = false, angle = 0, conn = nil, savedHum = nil, isFiringUntil = 0 }

function H4MExt.alignCharacterForShot(lookPosOrDir, isDir)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local flatDir
    if isDir then
        flatDir = Vector3.new(lookPosOrDir.X, 0, lookPosOrDir.Z)
    else
        local d = lookPosOrDir - root.Position
        flatDir = Vector3.new(d.X, 0, d.Z)
    end
    if flatDir.Magnitude > 0.01 then
        root.CFrame = CFrame.lookAt(root.Position, root.Position + flatDir.Unit)
    end
end

local function stopSpinbot()
    SpinbotState.active = false
    SpinbotState.isFiringUntil = 0
    if SpinbotState.savedHum and SpinbotState.savedHum.Parent then
        pcall(function() SpinbotState.savedHum.AutoRotate = true end)
    end
    SpinbotState.savedHum = nil
    if SpinbotState.conn then
        pcall(function() SpinbotState.conn:Disconnect() end)
        SpinbotState.conn = nil
    end
end

local function startSpinbot()
    if SpinbotState.active then return end
    SpinbotState.active = true
    SpinbotState.conn = RunService.RenderStepped:Connect(function(dt)
        if not ScriptAlive or not SpinbotState.active or not Config.SpinbotEnabled then
            stopSpinbot()
            return
        end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not (root and hum) or hum.Health <= 0 or hum.SeatPart then
            return
        end

        if hum.AutoRotate then
            hum.AutoRotate = false
            SpinbotState.savedHum = hum
        end

        local cam = workspace.CurrentCamera
        local shootingNow = os.clock() < SpinbotState.isFiringUntil
            or (not Config.MenuOpen and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1))

        if shootingNow then
            if cam then
                H4MExt.alignCharacterForShot(cam.CFrame.LookVector, true)
            end
            return
        end

        local spd = tonumber(Config.SpinbotSpeed) or 28
        SpinbotState.angle = (SpinbotState.angle + spd * (dt or 0.016)) % (math.pi * 2)
        root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, SpinbotState.angle, 0)

        if Config.SpinbotSpinCamera and cam then
            local look = cam.CFrame.LookVector
            local flat = Vector3.new(look.X, 0, look.Z)
            flat = (flat.Magnitude > 0.01) and flat.Unit or Vector3.new(0, 0, -1)
            local spun = (CFrame.Angles(0, spd * (dt or 0.016), 0) * CFrame.new(Vector3.zero, flat)).LookVector
            cam.CFrame = CFrame.lookAt(cam.CFrame.Position, cam.CFrame.Position + spun)
        end
    end)
    table.insert(Connections, SpinbotState.conn)
end

function H4MExt.syncSpinbot()
    if Config.SpinbotEnabled and ScriptAlive then
        startSpinbot()
    else
        stopSpinbot()
    end
end

--// Weapon Mods Sync (Rapid Fire & Instant Reload)
local function applyWeaponMods()
    if not WeaponsConfigModule then
        local weaponsFolder = ReplicatedStorage:FindFirstChild("RobRushWeapons")
        local cfgInst = weaponsFolder and weaponsFolder:FindFirstChild("Config")
        if cfgInst then
            local ok, mod = pcall(require, cfgInst)
            if ok and type(mod) == "table" then
                WeaponsConfigModule = mod
            end
        end
    end
    if type(WeaponsConfigModule) ~= "table" then
        return
    end
    for key, val in pairs(WeaponsConfigModule) do
        if type(val) == "table" and val.kind == "gun" then
            if not SavedGunStats[key] then
                local spreadSnap = nil
                if type(val.spread) == "table" then
                    spreadSnap = {
                        perShot = val.spread.perShot,
                        attack = val.spread.attack,
                        hip = val.spread.hip and { val.spread.hip[1], val.spread.hip[2] } or nil,
                        aim = val.spread.aim and { val.spread.aim[1], val.spread.aim[2] } or nil,
                        move = val.spread.move and { val.spread.move[1], val.spread.move[2] } or nil,
                        air = val.spread.air and { val.spread.air[1], val.spread.air[2] } or nil,
                    }
                end
                local camSnap = nil
                if type(val.cam) == "table" then
                    camSnap = {
                        roll = val.cam.roll,
                        rollDisp = val.cam.rollDisp,
                        fov = val.cam.fov,
                    }
                end
                local rrSnap = nil
                if type(val.rr) == "table" then
                    local rrSpreadSnap = nil
                    if type(val.rr.spread) == "table" then
                        rrSpreadSnap = {
                            inc = val.rr.spread.inc,
                            ss = val.rr.spread.ss and { val.rr.spread.ss[1], val.rr.spread.ss[2] } or nil,
                            sc = val.rr.spread.sc and { val.rr.spread.sc[1], val.rr.spread.sc[2] } or nil,
                            ms = val.rr.spread.ms and { val.rr.spread.ms[1], val.rr.spread.ms[2] } or nil,
                            mc = val.rr.spread.mc and { val.rr.spread.mc[1], val.rr.spread.mc[2] } or nil,
                            air = val.rr.spread.air and { val.rr.spread.air[1], val.rr.spread.air[2] } or nil,
                            aim = val.rr.spread.aim and { val.rr.spread.aim[1], val.rr.spread.aim[2] } or nil,
                        }
                    end
                    local rrRecoilSnap = nil
                    if type(val.rr.recoil) == "table" then
                        local offCopy = nil
                        if type(val.rr.recoil.off) == "table" then
                            offCopy = {}
                            for idx, vOff in ipairs(val.rr.recoil.off) do
                                offCopy[idx] = vOff
                            end
                        end
                        rrRecoilSnap = {
                            bullet = val.rr.recoil.bullet,
                            cum = val.rr.recoil.cum,
                            boundY = val.rr.recoil.boundY,
                            off = offCopy,
                        }
                    end
                    local rrCamSnap = nil
                    if type(val.rr.cam) == "table" then
                        rrCamSnap = {
                            roll = val.rr.cam.roll,
                            disp = val.rr.cam.disp,
                            fov = val.rr.cam.fov,
                        }
                    end
                    rrSnap = {
                        cd = val.rr.cd,
                        auto = val.rr.auto,
                        dmgRange = type(val.rr.dmg) == "table" and val.rr.dmg.range or nil,
                        spread = rrSpreadSnap,
                        recoil = rrRecoilSnap,
                        cam = rrCamSnap,
                    }
                end
                SavedGunStats[key] = {
                    rpm = val.rpm,
                    reloadTime = val.reloadTime,
                    recoil = val.recoil,
                    spreadHip = val.spreadHip,
                    spreadAim = val.spreadAim,
                    mode = val.mode,
                    range = val.range,
                    spread = spreadSnap,
                    cam = camSnap,
                    rr = rrSnap,
                }
            end
            local orig = SavedGunStats[key]
            val.rpm = Config.RapidFireEnabled and math.round((orig.rpm or 600) * Config.RapidFireMultiplier) or orig.rpm
            val.reloadTime = Config.InstantReloadEnabled and 0.05 or orig.reloadTime
            val.mode = Config.ForceFullAuto and "auto" or orig.mode
            val.range = Config.WeaponRangeEnabled and Config.WeaponRangeValue or orig.range

            if type(val.rr) == "table" and orig.rr then
                if orig.rr.cd then
                    val.rr.cd = Config.RapidFireEnabled and math.max(0.02, orig.rr.cd / Config.RapidFireMultiplier) or orig.rr.cd
                end
                val.rr.auto = Config.ForceFullAuto and true or orig.rr.auto
                if type(val.rr.dmg) == "table" and orig.rr.dmgRange then
                    val.rr.dmg.range = Config.WeaponRangeEnabled and Config.WeaponRangeValue or orig.rr.dmgRange
                end
                if type(val.rr.spread) == "table" and orig.rr.spread then
                    val.rr.spread.inc = Config.NoRecoilSpread and 0 or orig.rr.spread.inc
                    for _, sKey in ipairs({ "ss", "sc", "ms", "mc", "air", "aim" }) do
                        if type(val.rr.spread[sKey]) == "table" and orig.rr.spread[sKey] then
                            if Config.NoRecoilSpread then
                                val.rr.spread[sKey][1], val.rr.spread[sKey][2] = 0, 0
                            else
                                val.rr.spread[sKey][1], val.rr.spread[sKey][2] = orig.rr.spread[sKey][1], orig.rr.spread[sKey][2]
                            end
                        end
                    end
                end
                if type(val.rr.recoil) == "table" and orig.rr.recoil then
                    val.rr.recoil.bullet = Config.NoRecoilSpread and 0 or orig.rr.recoil.bullet
                    val.rr.recoil.cum = Config.NoRecoilSpread and 0 or orig.rr.recoil.cum
                    val.rr.recoil.boundY = Config.NoRecoilSpread and 0 or orig.rr.recoil.boundY
                    if type(val.rr.recoil.off) == "table" and orig.rr.recoil.off then
                        for idx, vOff in ipairs(orig.rr.recoil.off) do
                            val.rr.recoil.off[idx] = Config.NoRecoilSpread and 0 or vOff
                        end
                    end
                end
                if type(val.rr.cam) == "table" and orig.rr.cam then
                    if Config.NoCameraShake then
                        val.rr.cam.roll = 0
                        val.rr.cam.disp = 0
                        val.rr.cam.fov = 0
                    else
                        val.rr.cam.roll = orig.rr.cam.roll
                        val.rr.cam.disp = orig.rr.cam.disp
                        val.rr.cam.fov = orig.rr.cam.fov
                    end
                end
            end

            if Config.NoRecoilSpread then
                val.recoil = 0
                val.spreadHip = 0
                val.spreadAim = 0
                if type(val.spread) == "table" then
                    val.spread.perShot = 0
                    val.spread.attack = 0
                    if type(val.spread.hip) == "table" then val.spread.hip[1], val.spread.hip[2] = 0, 0 end
                    if type(val.spread.aim) == "table" then val.spread.aim[1], val.spread.aim[2] = 0, 0 end
                    if type(val.spread.move) == "table" then val.spread.move[1], val.spread.move[2] = 0, 0 end
                    if type(val.spread.air) == "table" then val.spread.air[1], val.spread.air[2] = 0, 0 end
                end
            else
                val.recoil = orig.recoil
                val.spreadHip = orig.spreadHip
                val.spreadAim = orig.spreadAim
                if type(val.spread) == "table" and orig.spread then
                    val.spread.perShot = orig.spread.perShot
                    val.spread.attack = orig.spread.attack
                    if type(val.spread.hip) == "table" and orig.spread.hip then
                        val.spread.hip[1], val.spread.hip[2] = orig.spread.hip[1], orig.spread.hip[2]
                    end
                    if type(val.spread.aim) == "table" and orig.spread.aim then
                        val.spread.aim[1], val.spread.aim[2] = orig.spread.aim[1], orig.spread.aim[2]
                    end
                    if type(val.spread.move) == "table" and orig.spread.move then
                        val.spread.move[1], val.spread.move[2] = orig.spread.move[1], orig.spread.move[2]
                    end
                    if type(val.spread.air) == "table" and orig.spread.air then
                        val.spread.air[1], val.spread.air[2] = orig.spread.air[1], orig.spread.air[2]
                    end
                end
            end

            if type(val.cam) == "table" and orig.cam then
                if Config.NoCameraShake then
                    val.cam.roll = 0
                    val.cam.rollDisp = 0
                    val.cam.fov = 0
                else
                    val.cam.roll = orig.cam.roll
                    val.cam.rollDisp = orig.cam.rollDisp
                    val.cam.fov = orig.cam.fov
                end
            end
        end
    end
end

--// Combat + FallEvent Root Hooks
local function installCombatHooks()
    if HooksInstalled then
        return
    end
    local weaponsFolder = ReplicatedStorage:FindFirstChild("RobRushWeapons")
    local charFolder = ReplicatedStorage:FindFirstChild("RobRushCharacter")
    local fallRemote = charFolder and charFolder:FindFirstChild("FallEvent")

    if weaponsFolder then
        local okReq, gf = pcall(require, weaponsFolder:WaitForChild("GunFeel", 5))
        if okReq and type(gf) == "table" then
            GunFeelModule = gf

            if type(gf.computeShot) == "function" then
                OriginalComputeShot = gf.computeShot
                gf.computeShot = function(gunCfg, origin, isAiming, camCF, aimFlag, filterList)
                    local bruteLock = ScriptAlive and Config.AimbotEnabled and isAimKeyDown()
                    local silentLock = ScriptAlive and Config.SilentAimEnabled
                    if silentLock and not bruteLock then
                        local chance = math.clamp(tonumber(Config.SilentAimHitChance) or 100, 1, 100)
                        if chance < 100 and math.random(1, 100) > chance then
                            silentLock = false
                        end
                    end
                    local aimbotLock = bruteLock or silentLock
                    local modifiedCF = camCF
                    local targetPos = nil
                    local targetChar = nil
                    local targetCar = nil

                    if aimbotLock and typeof(camCF) == "CFrame" then
                        local cam = workspace.CurrentCamera
                        local targetPart
                        targetPart, targetChar, targetCar = cam and findBestAimTarget(getAimOrigin(cam), true)
                        if targetPart then
                            targetPos = getPredictedPosition(targetPart, targetChar)
                            if (targetPos - camCF.Position).Magnitude > 0.25 then
                                modifiedCF = CFrame.lookAt(camCF.Position, targetPos)
                            end
                        end
                    end

                    if ScriptAlive and SpinbotState.active then
                        SpinbotState.isFiringUntil = os.clock() + 0.14
                        if targetPos then
                            H4MExt.alignCharacterForShot(targetPos, false)
                        elseif typeof(modifiedCF) == "CFrame" then
                            H4MExt.alignCharacterForShot(modifiedCF.LookVector, true)
                        end
                    end

                    local res = OriginalComputeShot(gunCfg, origin, isAiming, modifiedCF, aimFlag, filterList)

                    if aimbotLock and targetPos and type(res) == "table" and typeof(res.origin) == "Vector3" then
                        local camToTarget = targetPos - res.origin
                        local camDist = camToTarget.Magnitude
                        local resolvedDir = (camDist > 0.05) and camToTarget.Unit or res.inputDir
                        if typeof(resolvedDir) == "Vector3" then
                            local origStart = tonumber(res.start) or 0
                            local safeStart = math.min(origStart, math.max(0, camDist - 0.75))
                            res.start = safeStart
                            res.inputOrigin = res.origin + resolvedDir * safeStart
                            res.inputDir = resolvedDir
                            res.dir = resolvedDir
                            res.spreadX = 0
                            res.spreadY = 0
                            if type(res.pellets) == "table" then
                                for i = 1, #res.pellets do
                                    res.pellets[i] = resolvedDir
                                end
                            end
                        end
                    elseif ScriptAlive and Config.NoRecoilSpread and type(res) == "table" and typeof(res.inputDir) == "Vector3" then
                        res.dir = res.inputDir
                        res.spreadX = 0
                        res.spreadY = 0
                        if type(res.pellets) == "table" then
                            for i = 1, #res.pellets do
                                res.pellets[i] = res.inputDir
                            end
                        end
                    end
                    return res
                end
            end

            if type(gf.recoilStep) == "function" then
                OriginalRecoilStep = gf.recoilStep
                gf.recoilStep = function(...)
                    if ScriptAlive and (Config.NoRecoilSpread or (Config.AimbotEnabled and isAimKeyDown())) then
                        return Vector2.zero
                    end
                    return OriginalRecoilStep(...)
                end
            end
        end
    end

    if typeof(hookmetamethod) == "function" and typeof(getnamecallmethod) == "function" and typeof(checkcaller) == "function" then
        local okHook, old = pcall(function()
            return hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
                local method = getnamecallmethod()
                if ScriptAlive and not checkcaller() and method == "FireServer" then
                    if fallRemote and self == fallRemote and (H4MExt.IsTeleporting or os.clock() < H4MExt.SuppressFallUntil or Config.NoFallDamage or Config.AntiRagdoll or Config.NoclipEnabled or Config.CarFlyEnabled) then
                        return nil
                    end
                end
                return OriginalNamecall(self, ...)
            end))
        end)
        if okHook and old then
            OriginalNamecall = old
        end
    end

    HooksInstalled = true
end

--// Winter Glass Theme & Modern UI Builder
local Theme = {}
local ThemePalettes = {
    Light = {
        -- Icy blue glass: visibly blue-tinted instead of near-white.
        GlassBg = Color3.fromRGB(178, 216, 236),
        SidebarBg = Color3.fromRGB(194, 226, 243),
        CategoryCard = Color3.fromRGB(211, 235, 248),
        ControlBg = Color3.fromRGB(195, 224, 242),
        ControlHover = Color3.fromRGB(169, 210, 234),
        Stroke = Color3.fromRGB(91, 169, 208),
        Accent = Color3.fromRGB(66, 153, 199),
        AccentDeep = Color3.fromRGB(42, 116, 164),
        AccentGreen = Color3.fromRGB(107, 190, 183),
        AccentAmber = Color3.fromRGB(218, 177, 112),
        AccentPurple = Color3.fromRGB(64, 137, 184),
        AccentRed = Color3.fromRGB(214, 132, 154),
        TextPrimary = Color3.fromRGB(21, 53, 76),
        TextMuted = Color3.fromRGB(62, 105, 134),
        SwitchOff = Color3.fromRGB(145, 190, 215),
    },
    Dark = {
        -- Amethyst glass: lifted plum surfaces, layered violet depth, and soft lavender accents.
        GlassBg = Color3.fromRGB(38, 27, 54),
        SidebarBg = Color3.fromRGB(33, 23, 48),
        CategoryCard = Color3.fromRGB(47, 33, 66),
        ControlBg = Color3.fromRGB(53, 38, 73),
        ControlHover = Color3.fromRGB(72, 51, 96),
        Stroke = Color3.fromRGB(127, 96, 158),
        Accent = Color3.fromRGB(169, 119, 224),
        AccentDeep = Color3.fromRGB(116, 76, 165),
        AccentGreen = Color3.fromRGB(105, 174, 158),
        AccentAmber = Color3.fromRGB(207, 165, 118),
        AccentPurple = Color3.fromRGB(200, 171, 235),
        AccentRed = Color3.fromRGB(198, 112, 148),
        TextPrimary = Color3.fromRGB(248, 243, 255),
        TextMuted = Color3.fromRGB(201, 185, 220),
        SwitchOff = Color3.fromRGB(75, 56, 96),
    },
}

local function setThemePalette(themeName)
    local palette = ThemePalettes[themeName] or ThemePalettes.Light
    for role, color in pairs(palette) do
        Theme[role] = color
    end
end

setThemePalette(Config.UiTheme)

local function findThemeRole(color)
    if typeof(color) ~= "Color3" then
        return nil
    end
    for role, paletteColor in pairs(Theme) do
        if typeof(paletteColor) == "Color3" and color == paletteColor then
            return role
        end
    end
    return nil
end

local function create(className, props, parent)
    local inst = Instance.new(className)
    for k, v in pairs(props) do
        inst[k] = v
    end

    local bgRole = findThemeRole(props.BackgroundColor3)
    local textRole = findThemeRole(props.TextColor3)
    local strokeRole = findThemeRole(props.Color)
    if bgRole then inst:SetAttribute("H4MBackgroundRole", bgRole) end
    if textRole then inst:SetAttribute("H4MTextRole", textRole) end
    if strokeRole then inst:SetAttribute("H4MColorRole", strokeRole) end
    if props.TextColor3 ~= nil and (inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox")) then
        inst:SetAttribute("H4MBaseTextColor", props.TextColor3)
    end
    if props.PlaceholderColor3 ~= nil and inst:IsA("TextBox") then
        inst:SetAttribute("H4MBasePlaceholderColor", props.PlaceholderColor3)
    end
    if Config.UiTheme == "Dark" then
        if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
            inst.TextColor3 = Color3.fromRGB(248, 252, 255)
        end
        if inst:IsA("TextBox") then
            inst.PlaceholderColor3 = Color3.fromRGB(218, 236, 247)
        end
    end
    if props.BackgroundColor3 ~= nil and inst:IsA("GuiObject") then
        local baseTransparency = props.BackgroundTransparency or 0
        local opacity = math.clamp((tonumber(Config.UiOpacity) or 88) / 100, 0.35, 1)
        inst:SetAttribute("H4MBaseTransparency", baseTransparency)
        inst.BackgroundTransparency = 1 - ((1 - baseTransparency) * opacity)
    end

    if parent then
        inst.Parent = parent
    end
    return inst
end

local function addCorner(inst, radius)
    return create("UICorner", { CornerRadius = UDim.new(0, radius) }, inst)
end

local function addGlassStroke(inst, transparency, thickness)
    local baseTransparency = transparency or 0.58
    local stroke = create("UIStroke", {
        Color = Theme.Stroke,
        Thickness = thickness or 1,
        Transparency = baseTransparency,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, inst)
    stroke:SetAttribute("H4MBaseStrokeTransparency", baseTransparency)
    create("UIGradient", {
        Name = "H4MStrokeGradient",
        Rotation = 35,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(126, 198, 229)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(216, 245, 255)),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.15),
            NumberSequenceKeypoint.new(0.5, 0.68),
            NumberSequenceKeypoint.new(1, 0.2),
        }),
    }, stroke)
    return stroke
end

applyVisualSettings = function()
    local isDark = Config.UiTheme == "Dark"
    setThemePalette(isDark and "Dark" or "Light")
    local opacity = math.clamp((tonumber(Config.UiOpacity) or 88) / 100, 0.35, 1)
    local darkText = Color3.fromRGB(247, 242, 252)
    local darkPlaceholder = Color3.fromRGB(190, 176, 207)

    if not ScreenGui or not ScreenGui.Parent then
        return
    end

    for _, inst in ipairs(ScreenGui:GetDescendants()) do
        local bgRole = inst:GetAttribute("H4MBackgroundRole")
        local textRole = inst:GetAttribute("H4MTextRole")
        local colorRole = inst:GetAttribute("H4MColorRole")
        local baseTransparency = inst:GetAttribute("H4MBaseTransparency")
        local baseStrokeTransparency = inst:GetAttribute("H4MBaseStrokeTransparency")
        local baseTextColor = inst:GetAttribute("H4MBaseTextColor")
        local basePlaceholderColor = inst:GetAttribute("H4MBasePlaceholderColor")

        if bgRole and Theme[bgRole] then
            pcall(function() inst.BackgroundColor3 = Theme[bgRole] end)
        end
        if textRole and Theme[textRole] then
            pcall(function() inst.TextColor3 = Theme[textRole] end)
        end
        if colorRole and Theme[colorRole] then
            pcall(function() inst.Color = Theme[colorRole] end)
        end
        if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
            if isDark then
                inst.TextColor3 = darkText
            elseif typeof(baseTextColor) == "Color3" then
                inst.TextColor3 = baseTextColor
            end
        end
        if inst:IsA("TextBox") and typeof(basePlaceholderColor) == "Color3" then
            inst.PlaceholderColor3 = isDark and darkPlaceholder or basePlaceholderColor
        end
        if type(baseTransparency) == "number" and inst:IsA("GuiObject") then
            inst.BackgroundTransparency = 1 - ((1 - baseTransparency) * opacity)
        end
        if inst:IsA("UIStroke") and type(baseStrokeTransparency) == "number" then
            -- Keep dark-mode outlines visible without the harsh white edge.
            inst.Transparency = isDark and math.max(baseStrokeTransparency, 0.48) or baseStrokeTransparency
        end
        if inst.Name == "H4MStrokeGradient" and inst:IsA("UIGradient") then
            if isDark then
                inst.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(148, 116, 181)),
                    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(112, 79, 151)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(173, 139, 204)),
                })
                inst.Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.40),
                    NumberSequenceKeypoint.new(0.5, 0.70),
                    NumberSequenceKeypoint.new(1, 0.48),
                })
            else
                inst.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(126, 198, 229)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(216, 245, 255)),
                })
                inst.Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.15),
                    NumberSequenceKeypoint.new(0.5, 0.68),
                    NumberSequenceKeypoint.new(1, 0.2),
                })
            end
        end

        -- The main dark shell uses the opacity control while retaining its deep-plum glass tint.
        if inst.Name == "GlassPanel" and inst:IsA("Frame") and isDark then
            inst.BackgroundTransparency = 1 - opacity
        end

        -- The shell stays deep plum; a faint sheen gives it a layered glass finish.
        if inst.Name == "OuterShadow" and inst:IsA("Frame") then
            inst.BackgroundColor3 = isDark and Color3.fromRGB(24, 15, 36) or Color3.fromRGB(74, 114, 137)
            inst.BackgroundTransparency = isDark and 0.24 or 0.80
        elseif inst.Name == "GlassSheen" and inst:IsA("Frame") then
            inst.BackgroundColor3 = isDark and Color3.fromRGB(116, 82, 151) or Color3.fromRGB(255, 255, 255)
            inst.BackgroundTransparency = isDark and 0.68 or 0
        elseif inst.Name == "H4MPanelSheenGradient" and inst:IsA("UIGradient") then
            if isDark then
                inst.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(139, 101, 177)),
                    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(76, 52, 107)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(48, 33, 68)),
                })
                inst.Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.62),
                    NumberSequenceKeypoint.new(0.48, 0.80),
                    NumberSequenceKeypoint.new(1, 0.68),
                })
            else
                inst.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(0.42, Color3.fromRGB(222, 244, 252)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(185, 222, 239)),
                })
                inst.Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.24),
                    NumberSequenceKeypoint.new(0.45, 0.48),
                    NumberSequenceKeypoint.new(1, 0.32),
                })
            end
        elseif inst.Name == "HeaderDivider" and inst:IsA("Frame") then
            inst.BackgroundTransparency = isDark and 0.62 or 0.78
        end
    end
end

--// H4M HUB premium sci-fi monogram
local function buildH4MLogo(parent)
    local badge = create("Frame", {
        Name = "H4MLogoBadge",
        Size = UDim2.fromOffset(40, 36),
        Position = UDim2.fromOffset(12, 9),
        BackgroundColor3 = Theme.AccentDeep,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        ZIndex = 5,
    }, parent)
    addCorner(badge, 10)
    addGlassStroke(badge, 0.24, 1.35)

    create("UIGradient", {
        Name = "H4MLogoGradient",
        Rotation = 135,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.Accent),
            ColorSequenceKeypoint.new(0.48, Theme.AccentDeep),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 12, 32)),
        }),
    }, badge)

    local outerCrystal = create("Frame", {
        Name = "H4MOuterCrystal",
        Size = UDim2.fromOffset(23, 23),
        Position = UDim2.fromOffset(8.5, 5),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Rotation = 45,
        ZIndex = 6,
    }, badge)
    addCorner(outerCrystal, 4)
    create("UIStroke", {
        Color = Theme.AccentPurple,
        Thickness = 1.15,
        Transparency = 0.30,
    }, outerCrystal)

    local innerCrystal = create("Frame", {
        Name = "H4MInnerCrystal",
        Size = UDim2.fromOffset(15, 15),
        Position = UDim2.fromOffset(12.5, 9),
        BackgroundColor3 = Theme.AccentDeep,
        BackgroundTransparency = 0.22,
        BorderSizePixel = 0,
        Rotation = 45,
        ZIndex = 7,
    }, badge)
    addCorner(innerCrystal, 3)
    create("UIStroke", {
        Color = Theme.Accent,
        Thickness = 0.8,
        Transparency = 0.24,
    }, innerCrystal)

    local wordmarkShadow = create("TextLabel", {
        Name = "H4MWordmarkShadow",
        Position = UDim2.fromOffset(2, 10),
        Size = UDim2.fromOffset(36, 16),
        BackgroundTransparency = 1,
        Text = "H4M",
        Font = Enum.Font.SciFi,
        TextSize = 13,
        TextColor3 = Color3.fromRGB(22, 12, 35),
        TextStrokeColor3 = Color3.fromRGB(22, 12, 35),
        TextStrokeTransparency = 0.18,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 8,
    }, badge)

    create("TextLabel", {
        Name = "H4MWordmark",
        Position = UDim2.fromOffset(1, 8),
        Size = UDim2.fromOffset(36, 16),
        BackgroundTransparency = 1,
        Text = "H4M",
        Font = Enum.Font.SciFi,
        TextSize = 13,
        TextColor3 = Color3.fromRGB(250, 246, 255),
        TextStrokeColor3 = Theme.AccentDeep,
        TextStrokeTransparency = 0.28,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 9,
    }, badge)

    local lowerRule = create("Frame", {
        Name = "H4MLogoUnderline",
        Size = UDim2.fromOffset(18, 1),
        Position = UDim2.fromOffset(11, 29),
        BackgroundColor3 = Theme.AccentPurple,
        BackgroundTransparency = 0.18,
        BorderSizePixel = 0,
        ZIndex = 8,
    }, badge)
    addCorner(lowerRule, 1)

    for _, spec in ipairs({
        { x = 31, y = 6, size = 4, alpha = 0.12 },
        { x = 5, y = 25, size = 3, alpha = 0.34 },
    }) do
        local shard = create("Frame", {
            Name = "H4MCrystalShard",
            Size = UDim2.fromOffset(spec.size, spec.size),
            Position = UDim2.fromOffset(spec.x, spec.y),
            BackgroundColor3 = Color3.fromRGB(232, 216, 255),
            BackgroundTransparency = spec.alpha,
            BorderSizePixel = 0,
            Rotation = 45,
            ZIndex = 8,
        }, badge)
        addCorner(shard, 1)
    end

    return badge
end

local function destroyOldGuis()
    local parent = getUiParent()
    for _, name in ipairs({ "H4M_HubMenu", "Rayfield" }) do
        local old = parent:FindFirstChild(name)
        if old then
            pcall(function() old:Destroy() end)
        end
        local cgOld = CoreGui:FindFirstChild(name)
        if cgOld then
            pcall(function() cgOld:Destroy() end)
        end
    end
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if pg then
        local oldModal = pg:FindFirstChild("H4M_ModalHelper")
        if oldModal then
            pcall(function() oldModal:Destroy() end)
        end
    end
end

local function buildUI()
    destroyOldGuis()

    local initialCamera = workspace.CurrentCamera
    local initialViewport = initialCamera and initialCamera.ViewportSize or Vector2.new(1280, 720)
    local isMobileUI = UserInputService.TouchEnabled or initialViewport.X < 720

    ScreenGui = create("ScreenGui", {
        Name = "H4M_HubMenu",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
    }, getUiParent())

    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if playerGui then
        ModalGui = create("ScreenGui", {
            Name = "H4M_ModalHelper",
            ResetOnSpawn = false,
            Enabled = Config.MenuOpen and not Config.Minimized,
            IgnoreGuiInset = true,
            DisplayOrder = -1,
        }, playerGui)
        create("TextButton", {
            Name = "ModalPin",
            Size = UDim2.fromOffset(0, 0),
            BackgroundTransparency = 1,
            Text = "",
            Modal = true,
            Active = false,
        }, ModalGui)
    end

    -- Modern Glass Toast Notification
    local ToastFrame = create("Frame", {
        Name = "GlassToast",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -24, 1, -20),
        Size = UDim2.fromOffset(300, 40),
        BackgroundColor3 = Theme.GlassBg,
        BackgroundTransparency = 1,
        Visible = false,
        ZIndex = 40,
    }, ScreenGui)
    addCorner(ToastFrame, 11)
    local ToastStroke = addGlassStroke(ToastFrame, 1, 1.2)
    local ToastAccentBar = create("Frame", {
        Size = UDim2.fromOffset(4, 22),
        Position = UDim2.new(0, 8, 0.5, -11),
        BackgroundColor3 = Theme.Accent,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 41,
    }, ToastFrame)
    addCorner(ToastAccentBar, 2)
    local ToastLabel = create("TextLabel", {
        Position = UDim2.fromOffset(20, 0),
        Size = UDim2.new(1, -28, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = Theme.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextTransparency = 1,
        ZIndex = 41,
    }, ToastFrame)

    local toastSeq = 0
    ToastFn = function(msg, color)
        toastSeq += 1
        local mySeq = toastSeq
        local accentCol = color or Theme.AccentPurple
        ToastLabel.Text = tostring(msg)
        ToastLabel.TextColor3 = Theme.TextPrimary
        ToastAccentBar.BackgroundColor3 = accentCol
        ToastFrame.Position = UDim2.new(1, -24, 1, -10)
        ToastFrame.Visible = true
        TweenService:Create(ToastFrame, TweenInfo.new(0.18, Enum.EasingStyle.Quint), {
            BackgroundTransparency = 0.14,
            Position = UDim2.new(1, -24, 1, -24),
        }):Play()
        TweenService:Create(ToastStroke, TweenInfo.new(0.18), { Transparency = 0.3 }):Play()
        TweenService:Create(ToastAccentBar, TweenInfo.new(0.18), { BackgroundTransparency = 0 }):Play()
        TweenService:Create(ToastLabel, TweenInfo.new(0.18), { TextTransparency = 0 }):Play()
        task.delay(2.0, function()
            if toastSeq ~= mySeq or not ToastFrame.Parent then
                return
            end
            local t1 = TweenService:Create(ToastFrame, TweenInfo.new(0.24, Enum.EasingStyle.Quad), {
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -24, 1, -12),
            })
            TweenService:Create(ToastStroke, TweenInfo.new(0.24), { Transparency = 1 }):Play()
            TweenService:Create(ToastAccentBar, TweenInfo.new(0.24), { BackgroundTransparency = 1 }):Play()
            TweenService:Create(ToastLabel, TweenInfo.new(0.24), { TextTransparency = 1 }):Play()
            t1:Play()
            t1.Completed:Connect(function()
                if toastSeq == mySeq and ToastFrame.Parent then
                    ToastFrame.Visible = false
                end
            end)
        end)
    end

    -- Bright frosted-glass winter panel
    local PANEL_W, PANEL_H = 660, 500
    local MainFrame = create("Frame", {
        Name = "GlassPanel",
        Size = isMobileUI and UDim2.new(1, -16, 1, -48) or UDim2.fromOffset(PANEL_W, PANEL_H),
        Position = isMobileUI and UDim2.fromOffset(8, 24) or UDim2.new(0, 36, 0.5, -PANEL_H / 2),
        BackgroundColor3 = Theme.GlassBg,
        BackgroundTransparency = 0.16,
        BorderSizePixel = 0,
        Active = true,
    }, ScreenGui)
    addCorner(MainFrame, 16)
    addGlassStroke(MainFrame, 0.25, 1.4)

    local Shadow = create("Frame", {
        Name = "OuterShadow",
        Size = UDim2.new(1, 20, 1, 20),
        Position = UDim2.fromOffset(-10, -8),
        BackgroundColor3 = Color3.fromRGB(74, 114, 137),
        BackgroundTransparency = 0.80,
        ZIndex = 0,
    }, MainFrame)
    addCorner(Shadow, 22)

    local Sheen = create("Frame", {
        Name = "GlassSheen",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0,
        ZIndex = 1,
    }, MainFrame)
    addCorner(Sheen, 16)
    create("UIGradient", {
        Name = "H4MPanelSheenGradient",
        Rotation = 132,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(0.42, Color3.fromRGB(222, 244, 252)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(185, 222, 239)),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.24),
            NumberSequenceKeypoint.new(0.45, 0.48),
            NumberSequenceKeypoint.new(1, 0.32),
        }),
    }, Sheen)

    -- Layered snowfall across the glass panel; decorative labels never capture input.
    local SnowLayer = create("Frame", {
        Name = "SnowfallLayer",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Active = false,
        Selectable = false,
        ZIndex = 2,
    }, MainFrame)

    local Snowflakes = {}
    for i = 1, 30 do
        local size = math.random(7, 14)
        local glyph = (i % 5 == 0) and "✦" or ((i % 3 == 0) and "✧" or "❄")
        local startPosition = UDim2.fromScale(math.random(), math.random())
        local glow = nil

        -- A soft second layer gives selected flakes a subtle snowy halo.
        if i % 2 == 0 then
            glow = create("TextLabel", {
                Name = "SnowflakeGlow" .. i,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = startPosition,
                Size = UDim2.fromOffset(size + 7, size + 7),
                BackgroundTransparency = 1,
                Text = glyph,
                Font = Enum.Font.GothamBold,
                TextSize = size + 5,
                TextColor3 = Color3.fromRGB(255, 255, 255),
                TextStrokeColor3 = Color3.fromRGB(255, 255, 255),
                TextStrokeTransparency = 0.28,
                TextTransparency = 0.70,
                Rotation = 0,
                Active = false,
                Selectable = false,
                ZIndex = 2,
            }, SnowLayer)
        end

        local flake = create("TextLabel", {
            Name = "Snowflake" .. i,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = startPosition,
            Size = UDim2.fromOffset(size, size),
            BackgroundTransparency = 1,
            Text = glyph,
            Font = Enum.Font.GothamBold,
            TextSize = size,
            TextColor3 = Color3.fromRGB(255, 255, 255),
            TextStrokeColor3 = Color3.fromRGB(255, 255, 255),
            TextStrokeTransparency = 0.34,
            TextTransparency = math.random(8, 22) / 100,
            Rotation = math.random(0, 360),
            Active = false,
            Selectable = false,
            ZIndex = 2,
        }, SnowLayer)
        table.insert(Snowflakes, {
            Label = flake,
            Glow = glow,
            FallSpeed = math.random(9, 22),
            Drift = math.random(-10, 10),
            Spin = math.random(-18, 18),
        })
    end

    track(RunService.RenderStepped:Connect(function(dt)
        if not SnowLayer.Parent or not SnowLayer.Visible then
            return
        end
        for _, particle in ipairs(Snowflakes) do
            local label = particle.Label
            if label.Parent then
                local pulse = (math.sin(os.clock() * 1.7 + particle.FallSpeed) + 1) * 0.5
                label.TextTransparency = 0.08 + ((1 - pulse) * 0.16)
                local pos = label.Position
                local x = pos.X.Scale + (particle.Drift * dt / math.max(MainFrame.AbsoluteSize.X, 1))
                local y = pos.Y.Scale + (particle.FallSpeed * dt / math.max(MainFrame.AbsoluteSize.Y, 1))
                if y > 1.04 then
                    y = -0.04
                    x = math.random()
                end
                if x < -0.04 then x = 1.04 elseif x > 1.04 then x = -0.04 end
                label.Position = UDim2.fromScale(x, y)
                label.Rotation = (label.Rotation + particle.Spin * dt) % 360

                if particle.Glow and particle.Glow.Parent then
                    particle.Glow.Position = label.Position
                    particle.Glow.Rotation = label.Rotation
                    particle.Glow.TextTransparency = 0.58 + ((1 - pulse) * 0.16)
                end
            end
        end
    end))

    local ModalAnchor = create("TextButton", {
        Name = "ModalUnlock",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        Modal = true,
        AutoButtonColor = false,
        ZIndex = 1,
    }, MainFrame)

    -- Modern Top Header
    local Header = create("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, 54),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Active = true,
        ZIndex = 4,
    }, MainFrame)

    buildH4MLogo(Header)

    create("TextLabel", {
        Position = UDim2.fromOffset(62, 9),
        Size = UDim2.fromOffset(82, 18),
        BackgroundTransparency = 1,
        Text = "H4M HUB",
        Font = Enum.Font.SciFi,
        TextSize = 14,
        TextColor3 = Theme.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5,
    }, Header)

    local VipBadge = create("TextLabel", {
        Position = UDim2.fromOffset(148, 10),
        Size = UDim2.fromOffset(78, 16),
        BackgroundColor3 = Theme.Accent,
        BackgroundTransparency = 0.08,
        Text = "FROST EDITION",
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        TextColor3 = Theme.TextPrimary,
        ZIndex = 5,
    }, Header)
    addCorner(VipBadge, 5)
    addGlassStroke(VipBadge, 0.45, 1)

    local RoleSubtitle = create("TextLabel", {
        Position = UDim2.fromOffset(62, 29),
        Size = UDim2.fromOffset(180, 14),
        BackgroundTransparency = 1,
        Text = "Role: ... • Party: ...",
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = Theme.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5,
    }, Header)

    local PageTitleLabel = create("TextLabel", {
        Position = UDim2.fromOffset(232, 0),
        Size = UDim2.new(1, -430, 1, 0),
        BackgroundTransparency = 1,
        Text = "COMBAT & WEAPON MODS",
        Font = Enum.Font.GothamBold,
        TextSize = 11.5,
        TextColor3 = Theme.AccentPurple,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 5,
    }, Header)

    -- Compact Search Filter Box inside Header
    local SearchBox = create("TextBox", {
        Size = isMobileUI and UDim2.fromOffset(84, 26) or UDim2.fromOffset(122, 26),
        Position = isMobileUI and UDim2.new(1, -158, 0, 14) or UDim2.new(1, -198, 0, 14),
        BackgroundColor3 = Theme.ControlBg,
        BackgroundTransparency = 0.25,
        Text = "",
        PlaceholderText = "Search...",
        PlaceholderColor3 = Theme.TextMuted,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = Theme.TextPrimary,
        ClearTextOnFocus = false,
        ZIndex = 6,
    }, Header)
    addCorner(SearchBox, 8)
    addGlassStroke(SearchBox, 0.6, 1)
    create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, SearchBox)

    local function makeHeaderBtn(text, offsetX, hoverColor)
        local btn = create("TextButton", {
            Size = UDim2.fromOffset(28, 28),
            Position = UDim2.new(1, offsetX, 0, 13),
            BackgroundColor3 = Theme.ControlBg,
            BackgroundTransparency = 0.3,
            Text = text,
            Font = Enum.Font.GothamBold,
            TextSize = 13,
            TextColor3 = Theme.TextPrimary,
            AutoButtonColor = false,
            ZIndex = 6,
        }, Header)
        addCorner(btn, 8)
        addGlassStroke(btn, 0.55, 1)
        track(btn.MouseEnter:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = hoverColor, BackgroundTransparency = 0.12 }):Play()
        end))
        track(btn.MouseLeave:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = Theme.ControlBg, BackgroundTransparency = 0.3 }):Play()
        end))
        return btn
    end

    local MinBtn = makeHeaderBtn("—", -68, Theme.ControlHover)
    local CloseBtn = makeHeaderBtn("×", -34, Color3.fromRGB(190, 48, 76))

    create("Frame", {
        Name = "HeaderDivider",
        Size = UDim2.new(1, -24, 0, 1),
        Position = UDim2.fromOffset(12, 54),
        BackgroundColor3 = Theme.Stroke,
        BackgroundTransparency = 0.78,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, MainFrame)

    local Body = create("Frame", {
        Name = "Body",
        Position = UDim2.fromOffset(0, 58),
        Size = UDim2.new(1, 0, 1, -62),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 3,
    }, MainFrame)

    local Sidebar = create("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(12, 4),
        Size = UDim2.new(0, 174, 1, -14),
        BackgroundColor3 = Theme.SidebarBg,
        BackgroundTransparency = 0.30,
        Visible = not isMobileUI,
        ZIndex = 4,
    }, Body)
    addCorner(Sidebar, 12)
    addGlassStroke(Sidebar, 0.62, 1)

    local SideList = create("Frame", {
        Position = UDim2.fromOffset(8, 10),
        Size = UDim2.new(1, -16, 1, -42),
        BackgroundTransparency = 1,
        ZIndex = 5,
    }, Sidebar)
    create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, SideList)

    create("TextLabel", {
        Position = UDim2.new(0, 10, 1, -26),
        Size = UDim2.new(1, -20, 0, 18),
        BackgroundTransparency = 1,
        Text = "Click [KEY] to rebind",
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextColor3 = Theme.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5,
    }, Sidebar)

    local ContentHolder = create("Frame", {
        Position = isMobileUI and UDim2.fromOffset(8, 42) or UDim2.fromOffset(194, 4),
        Size = isMobileUI and UDim2.new(1, -16, 1, -50) or UDim2.new(1, -206, 1, -14),
        BackgroundTransparency = 1,
        ZIndex = 4,
    }, Body)

    local Pages = {}
    local NavButtons = {}
    local SearchEntries = {}
    local ActiveCatId = "Aim"
    local Categories = {
        { id = "Aim", title = "COMBAT & WEAPON MODS", label = "Combat & Gun Mods", mobile = "Combat" },
        { id = "Esp", title = "VISUALS & WORLD ESP", label = "ESP & Visuals", mobile = "ESP" },
        { id = "Move", title = "ANTI-RAGDOLL, FLY & CAR", label = "Movement & Anti-Ragdoll", mobile = "Movement" },
        { id = "Rob", title = "AUTO ROB & INSTANT SELL", label = "Auto Rob & Instant Sell", mobile = "Rob" },
        { id = "Players", title = "PLAYERS & CITY MAP", label = "Players & Landmarks", mobile = "Players" },
        { id = "Config", title = "CONFIGS, KEYS & UTIL", label = "Configs & Utility", mobile = "Config" },
    }

    local MobileNavButtons = {}
    local MobileNav = create("ScrollingFrame", {
        Name = "MobileCategoryNav",
        Position = UDim2.fromOffset(8, 4),
        Size = UDim2.new(1, -16, 0, 34),
        BackgroundColor3 = Theme.SidebarBg,
        BackgroundTransparency = 0.22,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.X,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.X,
        Visible = isMobileUI,
        ZIndex = 5,
    }, Body)
    addCorner(MobileNav, 9)
    addGlassStroke(MobileNav, 0.60, 1)
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 5),
        VerticalAlignment = Enum.VerticalAlignment.Center,
    }, MobileNav)
    create("UIPadding", {
        PaddingLeft = UDim.new(0, 5),
        PaddingRight = UDim.new(0, 5),
    }, MobileNav)

    local function makePageScroll(visible)
        local sf = create("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Theme.Accent,
            ScrollBarImageTransparency = 0.35,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = visible,
            ZIndex = 4,
        }, ContentHolder)
        create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, sf)
        create("UIPadding", { PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 8) }, sf)
        return sf
    end

    local function applySearchFilter()
        local q = string.lower((SearchBox and SearchBox.Text) or "")
        for _, entry in ipairs(SearchEntries) do
            if entry.catId == ActiveCatId and entry.inst and entry.inst.Parent then
                if q == "" then
                    entry.inst.Visible = true
                else
                    entry.inst.Visible = string.find(entry.text, q, 1, true) ~= nil
                end
            end
        end
    end

    local function setCategory(catId)
        ActiveCatId = catId
        for _, cat in ipairs(Categories) do
            local active = (cat.id == catId)
            Pages[cat.id].Visible = active
            local btn = NavButtons[cat.id]
            TweenService:Create(btn.Frame, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
                BackgroundTransparency = active and 0.5 or 1,
            }):Play()
            btn.Stroke.Transparency = active and 0.35 or 1
            btn.Indicator.Visible = active
            btn.Label.TextColor3 = active and Theme.TextPrimary or Theme.TextMuted
            local mobileBtn = MobileNavButtons[cat.id]
            if mobileBtn then
                mobileBtn.BackgroundTransparency = active and 0.12 or 0.48
                mobileBtn.TextColor3 = active and Theme.TextPrimary or Theme.TextMuted
            end
            if active then
                PageTitleLabel.Text = cat.title
            end
        end
        applySearchFilter()
    end

    for idx, cat in ipairs(Categories) do
        Pages[cat.id] = makePageScroll(idx == 1)
        local navFrame = create("TextButton", {
            Size = UDim2.new(1, 0, 0, 36),
            BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = (idx == 1) and 0.5 or 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 6,
        }, SideList)
        addCorner(navFrame, 9)
        local navStroke = addGlassStroke(navFrame, (idx == 1) and 0.35 or 1, 1)

        local indicator = create("Frame", {
            Size = UDim2.fromOffset(3, 18),
            Position = UDim2.new(0, 5, 0.5, -9),
            BackgroundColor3 = Theme.AccentPurple,
            BorderSizePixel = 0,
            Visible = (idx == 1),
            ZIndex = 7,
        }, navFrame)
        addCorner(indicator, 2)

        local lbl = create("TextLabel", {
            Position = UDim2.fromOffset(14, 0),
            Size = UDim2.new(1, -18, 1, 0),
            BackgroundTransparency = 1,
            Text = cat.label,
            Font = Enum.Font.GothamBold,
            TextSize = 10.5,
            TextColor3 = (idx == 1) and Theme.TextPrimary or Theme.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 7,
        }, navFrame)

        NavButtons[cat.id] = { Frame = navFrame, Indicator = indicator, Label = lbl, Stroke = navStroke }
        track(navFrame.MouseEnter:Connect(function()
            if ActiveCatId ~= cat.id then
                TweenService:Create(navFrame, TweenInfo.new(0.12), { BackgroundTransparency = 0.82 }):Play()
            end
        end))
        track(navFrame.MouseLeave:Connect(function()
            if ActiveCatId ~= cat.id then
                TweenService:Create(navFrame, TweenInfo.new(0.12), { BackgroundTransparency = 1 }):Play()
            end
        end))
        track(navFrame.MouseButton1Click:Connect(function()
            setCategory(cat.id)
        end))
    end

    for idx, cat in ipairs(Categories) do
        local mobileBtn = create("TextButton", {
            Name = "MobileTab_" .. cat.id,
            Size = UDim2.fromOffset(104, 27),
            BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = idx == 1 and 0.12 or 0.48,
            Text = cat.mobile,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextColor3 = idx == 1 and Theme.TextPrimary or Theme.TextMuted,
            AutoButtonColor = false,
            LayoutOrder = idx,
            ZIndex = 6,
        }, MobileNav)
        addCorner(mobileBtn, 7)
        addGlassStroke(mobileBtn, idx == 1 and 0.34 or 0.76, 1)
        MobileNavButtons[cat.id] = mobileBtn
        track(mobileBtn.MouseButton1Click:Connect(function()
            setCategory(cat.id)
        end))
    end

    track(SearchBox:GetPropertyChangedSignal("Text"):Connect(applySearchFilter))

    local function registerSearch(catId, inst, labelText)
        table.insert(SearchEntries, {
            catId = catId,
            inst = inst,
            text = string.lower(tostring(labelText or "")),
        })
    end

    --// Per-Category Glass Card Container Builder
    local function addGlassCategory(catId, title)
        local card = create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.CategoryCard,
            BackgroundTransparency = 0.26,
            ZIndex = 5,
        }, Pages[catId])
        addCorner(card, 12)
        addGlassStroke(card, 0.62, 1)

        create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, card)
        create("UIPadding", {
            PaddingLeft = UDim.new(0, 10),
            PaddingRight = UDim.new(0, 10),
            PaddingTop = UDim.new(0, 9),
            PaddingBottom = UDim.new(0, 10),
        }, card)

        create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 18),
            BackgroundTransparency = 1,
            Text = string.upper(title),
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextColor3 = Theme.AccentPurple,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
        }, card)

        return card, catId
    end

    local function createKeybindPill(parent, bindKey, pos)
        local pill = create("TextButton", {
            Size = UDim2.fromOffset(52, 22),
            Position = pos,
            BackgroundColor3 = Theme.ControlBg,
            BackgroundTransparency = 0.2,
            Text = formatBind(Config.Hotkeys[bindKey]),
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextColor3 = Theme.AccentPurple,
            AutoButtonColor = false,
            ZIndex = 8,
        }, parent)
        addCorner(pill, 6)
        addGlassStroke(pill, 0.58, 1)
        KeybindButtons[bindKey] = pill

        track(pill.MouseButton1Click:Connect(function()
            if ListeningBind and KeybindButtons[ListeningBind] then
                KeybindButtons[ListeningBind].Text = formatBind(Config.Hotkeys[ListeningBind])
                KeybindButtons[ListeningBind].TextColor3 = Theme.AccentPurple
            end
            ListeningBind = bindKey
            pill.Text = "..."
            pill.TextColor3 = Theme.AccentGreen
        end))
        return pill
    end

    local function addToggle(card, catId, label, key, accentColor, bindKey, onChange)
        local accent = accentColor or Theme.Accent
        local row = create("TextButton", {
            Size = UDim2.new(1, 0, 0, isMobileUI and 42 or 34),
            BackgroundColor3 = Theme.ControlBg,
            BackgroundTransparency = 0.36,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 6,
        }, card)
        addCorner(row, 8)
        addGlassStroke(row, 0.72, 1)
        registerSearch(catId, row, label)

        create("TextLabel", {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, bindKey and -118 or -62, 1, 0),
            BackgroundTransparency = 1,
            Text = label,
            Font = Enum.Font.GothamMedium,
            TextSize = 12,
            TextColor3 = Theme.TextPrimary,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 7,
        }, row)

        if bindKey then
            createKeybindPill(row, bindKey, UDim2.new(1, -106, 0.5, -11))
        end

        local trackFrame = create("Frame", {
            Size = UDim2.fromOffset(38, 19),
            Position = UDim2.new(1, -48, 0.5, -9),
            BackgroundColor3 = Config[key] and accent or Theme.SwitchOff,
            BackgroundTransparency = Config[key] and 0.1 or 0.3,
            ZIndex = 7,
        }, row)
        addCorner(trackFrame, 10)
        local trackStroke = addGlassStroke(trackFrame, Config[key] and 0.25 or 0.75, 1)

        local knob = create("Frame", {
            Size = UDim2.fromOffset(13, 13),
            Position = Config[key] and UDim2.fromOffset(22, 3) or UDim2.fromOffset(3, 3),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            ZIndex = 8,
        }, trackFrame)
        addCorner(knob, 7)

        local function refresh()
            local on = Config[key]
            TweenService:Create(trackFrame, TweenInfo.new(0.16, Enum.EasingStyle.Quad), {
                BackgroundColor3 = on and accent or Theme.SwitchOff,
                BackgroundTransparency = on and 0.1 or 0.3,
            }):Play()
            TweenService:Create(trackStroke, TweenInfo.new(0.16), {
                Transparency = on and 0.25 or 0.75,
            }):Play()
            TweenService:Create(knob, TweenInfo.new(0.16, Enum.EasingStyle.Quad), {
                Position = on and UDim2.fromOffset(22, 3) or UDim2.fromOffset(3, 3),
            }):Play()
            if onChange then
                pcall(onChange, on)
            end
        end
        ToggleRefreshers[key] = refresh

        track(row.MouseButton1Click:Connect(function()
            Config[key] = not Config[key]
            refresh()
        end))
        track(row.MouseEnter:Connect(function()
            TweenService:Create(row, TweenInfo.new(0.12), { BackgroundTransparency = 0.2 }):Play()
        end))
        track(row.MouseLeave:Connect(function()
            TweenService:Create(row, TweenInfo.new(0.12), { BackgroundTransparency = 0.36 }):Play()
        end))
    end

    local function addKeybindRow(card, catId, label, bindKey)
        local row = create("Frame", {
            Size = UDim2.new(1, 0, 0, isMobileUI and 42 or 34),
            BackgroundColor3 = Theme.ControlBg,
            BackgroundTransparency = 0.36,
            ZIndex = 6,
        }, card)
        addCorner(row, 8)
        addGlassStroke(row, 0.72, 1)
        registerSearch(catId, row, label)

        create("TextLabel", {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -76, 1, 0),
            BackgroundTransparency = 1,
            Text = label,
            Font = Enum.Font.GothamMedium,
            TextSize = 12,
            TextColor3 = Theme.TextPrimary,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 7,
        }, row)

        createKeybindPill(row, bindKey, UDim2.new(1, -62, 0.5, -11))
    end

    local function addSegmented(card, catId, label, key, options, bindKey, onChange)
        local rowCard = create("Frame", {
            Size = UDim2.new(1, 0, 0, isMobileUI and 64 or 56),
            BackgroundColor3 = Theme.ControlBg,
            BackgroundTransparency = 0.36,
            ZIndex = 6,
        }, card)
        addCorner(rowCard, 8)
        addGlassStroke(rowCard, 0.72, 1)
        registerSearch(catId, rowCard, label)

        create("TextLabel", {
            Position = UDim2.fromOffset(10, 5),
            Size = UDim2.new(1, bindKey and -76 or -20, 0, 16),
            BackgroundTransparency = 1,
            Text = label,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextColor3 = Theme.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 7,
        }, rowCard)

        if bindKey then
            local pill = createKeybindPill(rowCard, bindKey, UDim2.new(1, -60, 0, 3))
            pill.Size = UDim2.fromOffset(50, 18)
        end

        local segRow = create("Frame", {
            Position = UDim2.fromOffset(8, 25),
            Size = UDim2.new(1, -16, 0, 24),
            BackgroundColor3 = Theme.SidebarBg,
            BackgroundTransparency = 0.25,
            ZIndex = 7,
        }, rowCard)
        addCorner(segRow, 7)

        create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 3),
        }, segRow)

        local buttons = {}
        local widthScale = 1 / #options

        local function refresh()
            for opt, btn in pairs(buttons) do
                local active = (Config[key] == opt)
                TweenService:Create(btn, TweenInfo.new(0.14), {
                    BackgroundTransparency = active and 0.42 or 1,
                    TextColor3 = active and Theme.TextPrimary or Theme.TextMuted,
                }):Play()
            end
            if onChange then
                pcall(onChange, Config[key])
            end
        end
        SegmentedRefreshers[key] = refresh

        for _, opt in ipairs(options) do
            local btn = create("TextButton", {
                Size = UDim2.new(widthScale, -3, 1, -4),
                BackgroundColor3 = Theme.Accent,
                BackgroundTransparency = (Config[key] == opt) and 0.42 or 1,
                Text = opt,
                Font = Enum.Font.GothamBold,
                TextSize = 10.5,
                TextColor3 = (Config[key] == opt) and Theme.TextPrimary or Theme.TextMuted,
                AutoButtonColor = false,
                ZIndex = 8,
            }, segRow)
            addCorner(btn, 6)
            buttons[opt] = btn
            track(btn.MouseButton1Click:Connect(function()
                Config[key] = opt
                refresh()
            end))
        end
    end

    local function addSlider(card, catId, label, key, minVal, maxVal, decimals, suffix, onChange)
        local rowCard = create("Frame", {
            Size = UDim2.new(1, 0, 0, isMobileUI and 56 or 48),
            BackgroundColor3 = Theme.ControlBg,
            BackgroundTransparency = 0.36,
            ZIndex = 6,
        }, card)
        addCorner(rowCard, 8)
        addGlassStroke(rowCard, 0.72, 1)
        registerSearch(catId, rowCard, label)

        local function formatVal(v)
            if decimals == 0 then
                return tostring(math.round(v)) .. (suffix or "")
            end
            return string.format("%." .. decimals .. "f", v) .. (suffix or "")
        end

        create("TextLabel", {
            Position = UDim2.fromOffset(10, 5),
            Size = UDim2.new(0.65, 0, 0, 16),
            BackgroundTransparency = 1,
            Text = label,
            Font = Enum.Font.GothamMedium,
            TextSize = 12,
            TextColor3 = Theme.TextPrimary,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 7,
        }, rowCard)

        local valLabel = create("TextLabel", {
            Position = UDim2.new(0.65, 0, 0, 5),
            Size = UDim2.new(0.35, -10, 0, 16),
            BackgroundTransparency = 1,
            Text = formatVal(Config[key]),
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            TextColor3 = Theme.AccentPurple,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 7,
        }, rowCard)

        local bar = create("TextButton", {
            Position = UDim2.fromOffset(10, isMobileUI and 35 or 29),
            Size = UDim2.new(1, -20, 0, isMobileUI and 10 or 8),
            BackgroundColor3 = Theme.SwitchOff,
            BackgroundTransparency = 0.25,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 7,
        }, rowCard)
        addCorner(bar, 4)

        local initAlpha = math.clamp((Config[key] - minVal) / (maxVal - minVal), 0, 1)
        local fill = create("Frame", {
            Size = UDim2.new(initAlpha, 0, 1, 0),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 0.08,
            ZIndex = 8,
        }, bar)
        addCorner(fill, 4)
        create("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Theme.AccentDeep),
                ColorSequenceKeypoint.new(1, Theme.AccentPurple),
            }),
        }, fill)

        local thumb = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(initAlpha, 0, 0.5, 0),
            Size = UDim2.fromOffset(12, 12),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            ZIndex = 9,
        }, bar)
        addCorner(thumb, 6)
        addGlassStroke(thumb, 0.1, 1.2)

        SliderRefreshers[key] = function()
            local a = math.clamp((Config[key] - minVal) / (maxVal - minVal), 0, 1)
            fill.Size = UDim2.new(a, 0, 1, 0)
            thumb.Position = UDim2.new(a, 0, 0.5, 0)
            valLabel.Text = formatVal(Config[key])
            if onChange then
                pcall(onChange, Config[key])
            end
        end

        local dragging = false
        local dragInput = nil
        local function updateFromX(inputX)
            local absPos = bar.AbsolutePosition.X
            local absSize = math.max(bar.AbsoluteSize.X, 1)
            local alpha = math.clamp((inputX - absPos) / absSize, 0, 1)
            local raw = minVal + (maxVal - minVal) * alpha
            local mult = 10 ^ decimals
            local rounded = math.round(raw * mult) / mult
            Config[key] = rounded
            fill.Size = UDim2.new(alpha, 0, 1, 0)
            thumb.Position = UDim2.new(alpha, 0, 0.5, 0)
            valLabel.Text = formatVal(rounded)
            if onChange then
                pcall(onChange, rounded)
            end
        end

        track(bar.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragInput = input.UserInputType == Enum.UserInputType.Touch and input or nil
                IsDraggingUI = true
                updateFromX(input.Position.X)
            end
        end))
        track(UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input == dragInput) then
                updateFromX(input.Position.X)
            end
        end))
        track(UserInputService.InputEnded:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input == dragInput) then
                dragging = false
                dragInput = nil
                IsDraggingUI = false
            end
        end))
    end

    local function addActionButton(card, catId, text, color, callback)
        local btn = create("TextButton", {
            Size = UDim2.new(1, 0, 0, isMobileUI and 42 or 34),
            BackgroundColor3 = color or Theme.Accent,
            BackgroundTransparency = 0.55,
            Text = text,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            TextColor3 = Theme.TextPrimary,
            AutoButtonColor = false,
            ZIndex = 6,
        }, card)
        addCorner(btn, 8)
        addGlassStroke(btn, 0.45, 1)
        registerSearch(catId, btn, text)
        track(btn.MouseEnter:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundTransparency = 0.34 }):Play()
        end))
        track(btn.MouseLeave:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundTransparency = 0.55 }):Play()
        end))
        track(btn.MouseButton1Click:Connect(callback))
        return btn
    end

    --// 1. COMBAT & WEAPON MODS TAB
    local aimMainCard = addGlassCategory("Aim", "Aimbot & Silent Aim")
    addToggle(aimMainCard, "Aim", "Enable Brutal Aimbot", "AimbotEnabled", Theme.Accent, "AimbotEnabled")
    addToggle(aimMainCard, "Aim", "Enable Silent Aim (No Camera Snap)", "SilentAimEnabled", Theme.AccentPurple, "SilentAimEnabled")
    addSlider(aimMainCard, "Aim", "Silent Aim Hit Chance", "SilentAimHitChance", 10, 100, 0, "%")
    addToggle(aimMainCard, "Aim", "Triggerbot (Auto-Shoot on Target)", "TriggerbotEnabled", Theme.AccentAmber)
    addToggle(aimMainCard, "Aim", "Close-Range Auto Lock (Bypass FOV)", "CloseRangeLock", Theme.AccentPurple)
    addSegmented(aimMainCard, "Aim", "Target Lock Part", "AimPart", { "Head", "Humanoid" }, "AimPart")
    addSegmented(aimMainCard, "Aim", "Aimbot Trigger Mode", "AimHoldMode", { "Hold", "Always" })
    addKeybindRow(aimMainCard, "Aim", "Aimbot Hold / Lock Key", "AimHold")
    addSegmented(aimMainCard, "Aim", "Aimbot Method", "AimMode", { "Camera", "Mouse" })

    local aimFilterCard = addGlassCategory("Aim", "Prediction & Target Filters")
    addToggle(aimFilterCard, "Aim", "Velocity Prediction (On-Foot)", "AimPrediction", Theme.Accent)
    addSlider(aimFilterCard, "Aim", "On-Foot Prediction Lead", "PredictionAmount", 0.00, 0.30, 2, " s")
    addToggle(aimFilterCard, "Aim", "Car Driving Prediction", "CarAimPrediction", Theme.AccentGreen)
    addSlider(aimFilterCard, "Aim", "Car Lead Time (0.00 = Rewind Hit)", "CarPredictionAmount", 0.00, 0.20, 2, " s")
    addToggle(aimFilterCard, "Aim", "Party Check (Skip Same Party)", "AimPartyCheck", Theme.AccentGreen, "AimPartyCheck")
    addToggle(aimFilterCard, "Aim", "Team Check (Skip Own Role)", "AimTeamCheck", Theme.Accent)
    addToggle(aimFilterCard, "Aim", "Wall Check (Visibility & Car Steel)", "AimWallCheck", Theme.Accent)
    addToggle(aimFilterCard, "Aim", "Lock Police", "AimPolice", RoleColors.Police)
    addToggle(aimFilterCard, "Aim", "Lock Criminal", "AimCriminal", RoleColors.Criminal)
    addToggle(aimFilterCard, "Aim", "Lock Civilian", "AimCivilian", RoleColors.Civilian)

    local aimFovCard = addGlassCategory("Aim", "FOV & Smoothing")
    addToggle(aimFovCard, "Aim", "Show FOV Circle", "ShowFov", Theme.Accent)
    addSlider(aimFovCard, "Aim", "FOV Radius", "FovRadius", 40, 450, 0, " px")
    addSlider(aimFovCard, "Aim", "Smoothness (0 = Brutal Instant)", "Smoothness", 0, 0.92, 2, "")
    addSlider(aimFovCard, "Aim", "Max Lock Distance", "AimMaxDistance", 100, 2000, 0, " m")

    local weaponModsCard = addGlassCategory("Aim", "Weapon Mods & Hitbox")
    addToggle(weaponModsCard, "Aim", "No Recoil & Zero Spread", "NoRecoilSpread", Theme.AccentPurple, nil, applyWeaponMods)
    addToggle(weaponModsCard, "Aim", "No Camera Gun Shake", "NoCameraShake", Theme.AccentPurple, nil, applyWeaponMods)
    addToggle(weaponModsCard, "Aim", "Force Full-Auto (All Guns)", "ForceFullAuto", Theme.AccentGreen, nil, applyWeaponMods)
    addToggle(weaponModsCard, "Aim", "Extended Gun Range", "WeaponRangeEnabled", Theme.Accent, nil, applyWeaponMods)
    addSlider(weaponModsCard, "Aim", "Gun Range Distance", "WeaponRangeValue", 300, 2500, 0, " st", applyWeaponMods)
    addToggle(weaponModsCard, "Aim", "Rapid Fire (RPM Multiplier)", "RapidFireEnabled", Theme.AccentAmber, nil, applyWeaponMods)
    addSlider(weaponModsCard, "Aim", "Rapid Fire Speed", "RapidFireMultiplier", 1.1, 3.5, 1, "x", applyWeaponMods)
    addToggle(weaponModsCard, "Aim", "Instant Reload", "InstantReloadEnabled", Theme.AccentGreen, nil, applyWeaponMods)
    addToggle(weaponModsCard, "Aim", "Hitbox Expander (Enemy Root)", "HitboxExpander", Theme.AccentRed)
    addSlider(weaponModsCard, "Aim", "Hitbox Expand Size", "HitboxSize", 2, 16, 0, " st")

    local spinbotCard = addGlassCategory("Aim", "Spinbot (Anti-Aim)")
    addToggle(spinbotCard, "Aim", "Enable Spinbot", "SpinbotEnabled", Theme.AccentRed, "SpinbotEnabled", H4MExt.syncSpinbot)
    addSlider(spinbotCard, "Aim", "Spinbot Speed", "SpinbotSpeed", 5, 60, 0, " rad/s")
    addToggle(spinbotCard, "Aim", "Spin Camera With Body", "SpinbotSpinCamera", Theme.AccentAmber)

    local survivalCard = addGlassCategory("Aim", "Survival & Auto-Gear")
    addToggle(survivalCard, "Aim", "Auto Heal (Use Medkit Below HP)", "AutoHealEnabled", Theme.AccentGreen)
    addSlider(survivalCard, "Aim", "Auto Heal HP Threshold", "AutoHealHp", 15, 95, 0, " HP")
    addToggle(survivalCard, "Aim", "Auto Armor Plate (Refill Armor)", "AutoArmorEnabled", Theme.AccentPurple)
    addActionButton(survivalCard, "Aim", "Use Medkit / Bandage Now", Theme.AccentGreen, function()
        findAndUseGearKind("medicine", false)
    end)
    addActionButton(survivalCard, "Aim", "Equip Armor Plate Now", Theme.AccentPurple, function()
        findAndUseGearKind("plate", false)
    end)

    --// 2. VISUALS & WORLD ESP TAB
    local espFilterCard = addGlassCategory("Esp", "Player ESP & Role Filters")
    addToggle(espFilterCard, "Esp", "Enable Player ESP", "EspEnabled", Theme.Accent, "EspEnabled")
    addToggle(espFilterCard, "Esp", "Police ESP", "EspPolice", RoleColors.Police)
    addToggle(espFilterCard, "Esp", "Criminal ESP", "EspCriminal", RoleColors.Criminal)
    addToggle(espFilterCard, "Esp", "Civilian ESP", "EspCivilian", RoleColors.Civilian)
    addToggle(espFilterCard, "Esp", "Show Own Role Players", "EspShowOwnRole", Theme.Accent)

    local espLayerCard = addGlassCategory("Esp", "Player ESP Layers & Info")
    addToggle(espLayerCard, "Esp", "Skeleton ESP (R15 / R6)", "EspSkeleton", Theme.Accent, "EspSkeleton")
    addToggle(espLayerCard, "Esp", "2D Box ESP", "EspBox", Theme.Accent)
    addToggle(espLayerCard, "Esp", "Name, Role & Distance", "EspName", Theme.Accent)
    addToggle(espLayerCard, "Esp", "Show Equipped Weapon", "EspShowWeapon", Theme.AccentPurple)
    addToggle(espLayerCard, "Esp", "Show Player Cash & Notoriety", "EspShowCash", Theme.AccentAmber)
    addToggle(espLayerCard, "Esp", "Health Bar", "EspHealth", Theme.AccentGreen)
    addToggle(espLayerCard, "Esp", "Tracers", "EspTracer", Theme.Accent)
    addToggle(espLayerCard, "Esp", "Glass Chams (Highlight)", "EspChams", Theme.Accent, "EspChams")
    addSlider(espLayerCard, "Esp", "Skeleton Thickness", "SkeletonThickness", 1.0, 3.5, 1, " px")
    addSlider(espLayerCard, "Esp", "Player ESP Max Distance", "EspMaxDistance", 100, 2500, 0, " m")

    local espWorldCard = addGlassCategory("Esp", "World ESP (Loot, Security & Cars)")
    addToggle(espWorldCard, "Esp", "ESP Bag (DeathBags & Cargo)", "EspBag", Theme.AccentAmber, "EspBag")
    addToggle(espWorldCard, "Esp", "ESP Hide (Wardrobes & Hiding)", "EspHide", Theme.AccentPurple, "EspHide")
    addToggle(espWorldCard, "Esp", "ESP Loot Nodes (Active Loot)", "EspLoot", Theme.AccentGreen)
    addToggle(espWorldCard, "Esp", "ESP Vaults & Breakables", "EspVault", Theme.AccentRed)
    addToggle(espWorldCard, "Esp", "ESP Pickups (Placed Items)", "EspPickup", RoleColors.Pickup)
    addToggle(espWorldCard, "Esp", "ESP Security (Alarms & Cams)", "EspSecurity", RoleColors.Security)
    addToggle(espWorldCard, "Esp", "ESP Cars (Owned Highlight)", "EspCars", RoleColors.Car)
    addSlider(espWorldCard, "Esp", "World ESP Max Distance", "EspWorldMaxDist", 100, 1500, 0, " m")

    local crosshairCard = addGlassCategory("Esp", "Custom Crosshair (Dot & Cross)")
    addToggle(crosshairCard, "Esp", "Enable Custom Crosshair", "CustomCrosshair", Theme.AccentGreen)
    addSegmented(crosshairCard, "Esp", "Crosshair Style", "CrosshairStyle", { "Dot", "Cross", "Both" })
    addToggle(crosshairCard, "Esp", "Crosshair Black Outline", "CrosshairOutline", Theme.AccentPurple)
    addSlider(crosshairCard, "Esp", "Dot Radius / Cross Length", "CrosshairSize", 1, 14, 1, " px")
    addSlider(crosshairCard, "Esp", "Cross Line Gap", "CrosshairGap", 2, 16, 0, " px")
    addSlider(crosshairCard, "Esp", "Crosshair Opacity", "CrosshairOpacity", 0.1, 1.0, 2, "")
    addSegmented(crosshairCard, "Esp", "Color Preset", "CrosshairPreset", { "Green", "Cyan", "Purple", "Red", "Amber", "White" }, nil, applyCrosshairPreset)
    addSlider(crosshairCard, "Esp", "Custom Color Red (R)", "CrosshairR", 0, 255, 0, "")
    addSlider(crosshairCard, "Esp", "Custom Color Green (G)", "CrosshairG", 0, 255, 0, "")
    addSlider(crosshairCard, "Esp", "Custom Color Blue (B)", "CrosshairB", 0, 255, 0, "")

    local espMiscCard = addGlassCategory("Esp", "Camera, Lighting & FX")
    addToggle(espMiscCard, "Esp", "Fullbright & No Fog", "Fullbright", Theme.AccentAmber)
    addToggle(espMiscCard, "Esp", "Anti-Flashbang & Death Blur", "AntiFlashbang", Theme.AccentGreen)
    addToggle(espMiscCard, "Esp", "Custom Camera FOV", "CustomFovEnabled", Theme.Accent)
    addSlider(espMiscCard, "Esp", "Camera FOV Value", "CustomFovValue", 50, 120, 0, "°")
    addToggle(espMiscCard, "Esp", "Unlock Max Camera Zoom", "UnlockCamZoom", Theme.AccentGreen)
    addToggle(espMiscCard, "Esp", "FPS Boost (Low Particles & FX)", "FpsBoost", Theme.AccentAmber, nil, syncFpsBoost)

    --// 3. MOVEMENT, ANTI-RAGDOLL, ROOT BYPASS NOCLIP & CAR TAB
    local antiRagdollCard = addGlassCategory("Move", "Anti-Ragdoll & Protection")
    addToggle(antiRagdollCard, "Move", "Anti-Ragdoll (Anti-Knock / Tumble / Fall)", "AntiRagdoll", Theme.AccentPurple, "AntiRagdoll")
    addToggle(antiRagdollCard, "Move", "No Fall Damage (Hook FallEvent)", "NoFallDamage", Theme.AccentPurple)
    addToggle(antiRagdollCard, "Move", "Suppress RRACGuard Banner", "HideACBanner", Theme.AccentAmber)

    local noclipCard = addGlassCategory("Move", "Root-Bypass Noclip (Anti-RRACGuard)")
    addToggle(noclipCard, "Move", "Enable Walk Noclip", "NoclipEnabled", Theme.Accent, "NoclipEnabled")
    addSegmented(noclipCard, "Move", "Noclip Bypass Mode", "NoclipMode", { "Smart Root", "Phase Step", "Bypass" })
    addSlider(noclipCard, "Move", "Phase / Bypass Speed (<= 22 Safe)", "NoclipBypassSpeed", 14, 80, 0, " st/s")
    addToggle(noclipCard, "Move", "Auto-Open Doors While Noclipping", "AutoOpenDoors", Theme.AccentGreen)
    addToggle(noclipCard, "Move", "Enable Car Noclip", "CarNoclipEnabled", Theme.AccentGreen, "CarNoclipEnabled")

    local playerMoveCard = addGlassCategory("Move", "Character Movement & Flight")
    addToggle(playerMoveCard, "Move", "Platform / Ground Follow (Float Walk)", "GroundFollowEnabled", Theme.AccentGreen, "GroundFollowEnabled")
    addSlider(playerMoveCard, "Move", "Ground Follow Float Height", "GroundFollowHeight", 1, 25, 1, " st")
    addToggle(playerMoveCard, "Move", "Show Glass Platform Under Feet", "GroundFollowShowPlatform", Theme.AccentPurple)
    addToggle(playerMoveCard, "Move", "On-Foot Player Fly", "PlayerFlyEnabled", Theme.AccentPurple, "PlayerFlyEnabled")
    addSlider(playerMoveCard, "Move", "Player Fly Speed", "PlayerFlySpeed", 20, 150, 0, " st/s")
    addToggle(playerMoveCard, "Move", "Unlock Climbing Anywhere", "UnlockClimbing", Theme.AccentGreen)
    addToggle(playerMoveCard, "Move", "Custom WalkSpeed", "WalkSpeedEnabled", Theme.Accent)
    addSlider(playerMoveCard, "Move", "WalkSpeed (<= 24 Safe)", "WalkSpeedValue", 16, 65, 0, " st/s")
    addToggle(playerMoveCard, "Move", "Custom JumpPower", "JumpPowerEnabled", Theme.Accent)
    addSlider(playerMoveCard, "Move", "JumpPower", "JumpPowerValue", 50, 130, 0, "")
    addToggle(playerMoveCard, "Move", "Infinite Jump", "InfiniteJump", Theme.AccentPurple)

    local escapeCard = addGlassCategory("Move", "Escape & Quick Evade")
    addToggle(escapeCard, "Move", "Auto-Escape on Low HP", "AutoEscapeEnabled", Theme.AccentRed)
    addSlider(escapeCard, "Move", "Auto-Escape HP Threshold", "AutoEscapeHp", 10, 80, 0, " HP")
    addSegmented(escapeCard, "Move", "Escape Destination", "EscapeMethod", { "Nearest Hide", "Roof / Sky", "Owned Car", "Fence / Safe" })
    addKeybindRow(escapeCard, "Move", "Panic Escape Hotkey", "PanicEscape")
    addActionButton(escapeCard, "Move", "Panic Escape Now", Theme.AccentRed, function()
        H4MExt.triggerPanicEscape(nil, false)
    end)
    addActionButton(escapeCard, "Move", "Escape -> Nearest Hide Spot", Theme.AccentGreen, function()
        H4MExt.escapeToNearestHide(false)
    end)
    addActionButton(escapeCard, "Move", "Escape -> Sky (+55 st)", Theme.Accent, function()
        H4MExt.escapeUpwardSky(false)
    end)
    addActionButton(escapeCard, "Move", "Stop Escape / Teleport", Theme.AccentRed, function()
        H4MExt.stopTeleport(false)
    end)

    local carFlyCard = addGlassCategory("Move", "Car Fly & Vehicle Tune")
    addToggle(carFlyCard, "Move", "Enable Car Fly", "CarFlyEnabled", Theme.AccentGreen, "CarFlyEnabled")
    addToggle(carFlyCard, "Move", "Auto Noclip While Car Flying", "CarFlyAutoNoclip", Theme.Accent)
    addSlider(carFlyCard, "Move", "Car Fly Speed", "CarFlySpeed", 40, 350, 0, " st/s")
    addToggle(carFlyCard, "Move", "Car Upgrade Boost (ECU/Turbo/Grip)", "CarTuneBoostEnabled", Theme.AccentAmber)
    addSlider(carFlyCard, "Move", "Car Upgrade Level (Client)", "CarTuneLevel", 1, 25, 0, " lv")
    addActionButton(carFlyCard, "Move", "Flip / Unstuck Current Car", Theme.AccentGreen, flipCarUpright)
    addActionButton(carFlyCard, "Move", "Teleport to My Owned Car", Theme.AccentPurple, teleportToMyCar)
    addActionButton(carFlyCard, "Move", "Stop Teleport", Theme.AccentRed, function()
        H4MExt.stopTeleport(false)
    end)

    local helpCard = addGlassCategory("Move", "RRACGuard & Anti-Ragdoll Notes")
    create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 62),
        BackgroundTransparency = 1,
        TextWrapped = true,
        Text = "Anti-Ragdoll menonaktifkan state Ragdoll/FallingDown/Physics, membersihkan BallSocketConstraint & animasi knock/tumble, dan mengirim sinyal bangun otomatis. Smart Root menjaga CanTouch & CollisionGroup asli agar portal/pintu tidak rusak.",
        Font = Enum.Font.Gotham,
        TextSize = 10.5,
        TextColor3 = Theme.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
    }, helpCard)

    --// 4. AUTO ROB & INSTANT SELLING TAB
    local sellCollectCard = addGlassCategory("Rob", "Instant Selling (No Manual Item Move)")
    addToggle(sellCollectCard, "Rob", "Instant Sell on Fence Open (Auto No-Drag)", "InstantSellOnFence", Theme.AccentPurple)
    addToggle(sellCollectCard, "Rob", "Auto Instant Sell Loop (Fence)", "AutoSellLoot", Theme.AccentGreen)
    addSegmented(sellCollectCard, "Rob", "Sell Filter", "SellMode", { "Loot Only", "All Sellable" })
    addActionButton(sellCollectCard, "Rob", "Instant Sell All Loot Now", Theme.AccentGreen, function()
        task.spawn(function()
            sellAllLoot(false)
        end)
    end)
    addToggle(sellCollectCard, "Rob", "Auto Collect Money (CashPile & Desk)", "AutoCollectMoney", Theme.AccentAmber)
    addActionButton(sellCollectCard, "Rob", "Collect Money Now", Theme.AccentAmber, function()
        task.spawn(function()
            collectAllMoney(false)
        end)
    end)

    local robMainCard = addGlassCategory("Rob", "Auto Rob & Alarms")
    addToggle(robMainCard, "Rob", "Enable Auto Rob", "AutoRobEnabled", Theme.AccentGreen, "AutoRobEnabled", function(val)
        if not val then
            H4MExt.stopTeleport(true)
        end
    end)
    addActionButton(robMainCard, "Rob", "Stop Auto Rob & Teleport", Theme.AccentRed, function()
        H4MExt.stopAutoRob(false)
    end)
    addToggle(robMainCard, "Rob", "Instant ProximityPrompt (0s Hold)", "InstantPrompt", Theme.AccentAmber)
    addToggle(robMainCard, "Rob", "Auto Disable Nearby Alarm Boxes", "AutoDisableAlarms", Theme.AccentRed)
    addActionButton(robMainCard, "Rob", "Break Nearby Alarms Now (24 st)", Theme.AccentRed, function()
        breakNearbyAlarms(24, false)
    end)
    RobStatusLabel = create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 24),
        BackgroundColor3 = Theme.ControlBg,
        BackgroundTransparency = 0.25,
        Text = "Status: Idle",
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = Theme.AccentPurple,
        ZIndex = 6,
    }, robMainCard)
    addCorner(RobStatusLabel, 7)
    addGlassStroke(RobStatusLabel, 0.72, 1)

    local robTargetCard = addGlassCategory("Rob", "Auto Rob Targets")
    addToggle(robTargetCard, "Rob", "Rob Loot Nodes (Registers / Jewels / Safes)", "RobLootNodes", Theme.Accent)
    addToggle(robTargetCard, "Rob", "Rob Vaults & Breakables", "RobVaults", Theme.Accent)
    addToggle(robTargetCard, "Rob", "Collect Cargo & DeathBags", "RobCargoBags", Theme.AccentAmber)
    addToggle(robTargetCard, "Rob", "Collect Placed Pickups (Phones/Loot)", "RobPickups", RoleColors.Pickup)
    addToggle(robTargetCard, "Rob", "Claim Free Reward Chest", "RobRewardChest", Theme.Accent)
    addToggle(robTargetCard, "Rob", "Auto Clean Dirty Cash (Home Desk)", "RobMoneyDesk", Theme.AccentGreen)

    local tpCard = addGlassCategory("Rob", "Quick Travel & Loot Teleport")
    addSegmented(tpCard, "Rob", "Travel Method (Safe Path = Anti-Lock)", "TravelMode", { "Safe Path", "Safe Arc", "Instant" })
    addSlider(tpCard, "Rob", "Safe Arc Speed (<= 28 Safe)", "TravelSpeed", 16, 200, 0, " st/s")
    addKeybindRow(tpCard, "Rob", "Stop Teleport / Auto Rob Hotkey", "StopTeleport")
    addActionButton(tpCard, "Rob", "Stop Active Teleport", Theme.AccentRed, function()
        H4MExt.stopTeleport(false)
    end)
    addActionButton(tpCard, "Rob", "Teleport to Selling (Fence / Exchanger)", Theme.AccentGreen, function()
        teleportToMarker({ "Fence", "FenceTruck", "CashPile" }, "Selling (Fence)")
    end)
    addActionButton(tpCard, "Rob", "Teleport to Money Exchange (Parking 3)", Theme.Accent, function()
        teleportToMarker({ "Parking3MoneyExchange" }, "Money Exchange")
    end)
    addActionButton(tpCard, "Rob", "Teleport to Cargo Van (Sell Cargo)", Theme.AccentAmber, teleportToCargoVan)
    addActionButton(tpCard, "Rob", "Teleport to Nearest Active Loot", Theme.AccentGreen, function()
        teleportToNearestTagged("RRLootNode", "Active Loot")
    end)
    addActionButton(tpCard, "Rob", "Teleport to Nearest Vault", Theme.AccentRed, function()
        teleportToNearestTagged("RRVault", "Vault")
    end)
    addActionButton(tpCard, "Rob", "Teleport to Nearest Cargo", Theme.AccentAmber, teleportToNearestCargo)
    addActionButton(tpCard, "Rob", "Teleport to Nearest DeathBag", Theme.AccentPurple, teleportToNearestDeathBag)
    addActionButton(tpCard, "Rob", "Teleport to Nearest Pickup", RoleColors.Pickup, function()
        teleportToNearestTagged("RRPickup", "Pickup")
    end)
    addActionButton(tpCard, "Rob", "Teleport to Nearest Alarm Box", RoleColors.Security, function()
        teleportToNearestTagged("RRAlarmBox", "Alarm Box")
    end)

    --// 5. PLAYERS & CITY LANDMARKS TAB
    local playersCard = addGlassCategory("Players", "Server Players (Teleport & Spectate)")
    SpectateStatusLabel = create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 24),
        BackgroundColor3 = Theme.ControlBg,
        BackgroundTransparency = 0.25,
        Text = "Spectating: None",
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = Theme.AccentPurple,
        ZIndex = 6,
    }, playersCard)
    addCorner(SpectateStatusLabel, 7)
    addGlassStroke(SpectateStatusLabel, 0.72, 1)

    local playerListScroll = create("ScrollingFrame", {
        Size = UDim2.new(1, 0, 0, 152),
        BackgroundColor3 = Theme.SidebarBg,
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 6,
    }, playersCard)
    addCorner(playerListScroll, 9)
    addGlassStroke(playerListScroll, 0.68, 1)
    create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, playerListScroll)
    create("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, playerListScroll)

    RefreshPlayerListFn = function()
        for _, child in ipairs(playerListScroll:GetChildren()) do
            if child:IsA("TextButton") or child:IsA("TextLabel") then
                child:Destroy()
            end
        end
        local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local others = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                table.insert(others, plr)
            end
        end
        table.sort(others, function(a, b)
            return string.lower(a.Name) < string.lower(b.Name)
        end)
        if #others == 0 then
            create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 26),
                BackgroundTransparency = 1,
                Text = "No other players in server",
                Font = Enum.Font.Gotham,
                TextSize = 11,
                TextColor3 = Theme.TextMuted,
                ZIndex = 7,
            }, playerListScroll)
            return
        end
        for _, plr in ipairs(others) do
            local isSel = (SelectedTargetPlayer == plr)
            local role = getPlayerRole(plr)
            local cash = tonumber(plr:GetAttribute("RRCash")) or 0
            local pRoot = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
            local distStr = (myRoot and pRoot) and (tostring(math.round((pRoot.Position - myRoot.Position).Magnitude)) .. "m") or "N/A"
            local rowBtn = create("TextButton", {
                Size = UDim2.new(1, 0, 0, 28),
                BackgroundColor3 = isSel and Theme.Accent or Theme.ControlBg,
                BackgroundTransparency = isSel and 0.45 or 0.36,
                Text = string.format("  %s [%s] • $%d • %s", plr.Name, role, cash, distStr),
                Font = Enum.Font.GothamMedium,
                TextSize = 11,
                TextColor3 = RoleColors[role] or Theme.TextPrimary,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                AutoButtonColor = false,
                ZIndex = 7,
            }, playerListScroll)
            addCorner(rowBtn, 6)
            rowBtn.MouseButton1Click:Connect(function()
                SelectedTargetPlayer = plr
                RefreshPlayerListFn()
            end)
        end
    end

    addActionButton(playersCard, "Players", "Refresh Player List", Theme.ControlHover, RefreshPlayerListFn)
    addActionButton(playersCard, "Players", "Teleport to Selected Player", Theme.AccentGreen, function()
        if not SelectedTargetPlayer or not SelectedTargetPlayer.Parent then
            if ToastFn then ToastFn("Select a player first!", Theme.AccentAmber) end
            return
        end
        local root = SelectedTargetPlayer.Character and SelectedTargetPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not root then
            if ToastFn then ToastFn("Target has no active character!", Theme.AccentRed) end
            return
        end
        if ToastFn then ToastFn("TP -> " .. SelectedTargetPlayer.Name, Theme.AccentGreen) end
        task.spawn(function()
            travelToCFrame(root.CFrame * CFrame.new(0, 3, 4), false)
        end)
    end)
    addActionButton(playersCard, "Players", "Stop Teleport", Theme.AccentRed, function()
        H4MExt.stopTeleport(false)
    end)
    addActionButton(playersCard, "Players", "Spectate Selected / Stop Spectate", Theme.Accent, function()
        if SpectatingPlayer and (not SelectedTargetPlayer or SpectatingPlayer == SelectedTargetPlayer) then
            stopSpectate(false)
            return
        end
        if not SelectedTargetPlayer then
            if ToastFn then ToastFn("Select a player first!", Theme.AccentAmber) end
            return
        end
        setSpectateTarget(SelectedTargetPlayer)
    end)
    RefreshPlayerListFn()

    local landmarksCard = addGlassCategory("Players", "City Landmarks & Traders Teleport")
    for _, lm in ipairs(CITY_LANDMARKS) do
        addActionButton(landmarksCard, "Players", "TP: " .. lm.label, Theme.ControlHover, function()
            teleportToLandmark(lm)
        end)
    end
    addActionButton(landmarksCard, "Players", "TP: Weapons Trader", Theme.AccentRed, function()
        teleportToMarker({ "Trader_weapons" }, "Weapons Trader")
    end)
    addActionButton(landmarksCard, "Players", "TP: Equipment Trader", Theme.AccentPurple, function()
        teleportToMarker({ "Trader_equipment" }, "Equipment Trader")
    end)
    addActionButton(landmarksCard, "Players", "TP: Auto Parts Trader", Theme.AccentAmber, function()
        teleportToMarker({ "Trader_parts" }, "Auto Parts Trader")
    end)
    addActionButton(landmarksCard, "Players", "TP: Duty Officer (Police)", RoleColors.Police, function()
        teleportToMarker({ "DutyOfficer" }, "Duty Officer")
    end)
    addActionButton(landmarksCard, "Players", "Stop Landmark Teleport", Theme.AccentRed, function()
        H4MExt.stopTeleport(false)
    end)

    --// 6. CONFIGS, KEYS & UTILITY TAB
    local appearanceCard = addGlassCategory("Config", "Winter Interface Appearance")
    addSegmented(appearanceCard, "Config", "Interface Theme", "UiTheme", { "Light", "Dark" }, nil, function()
        if applyVisualSettings then applyVisualSettings() end
    end)
    addSlider(appearanceCard, "Config", "Panel & Control Opacity", "UiOpacity", 35, 100, 0, "%", function()
        if applyVisualSettings then applyVisualSettings() end
    end)

    local cfgCard = addGlassCategory("Config", "Save & Load Configuration (JSON)")
    ConfigNameBox = create("TextBox", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Theme.ControlBg,
        BackgroundTransparency = 0.22,
        Text = Config.ConfigName,
        PlaceholderText = "Config profile name...",
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = Theme.TextPrimary,
        ClearTextOnFocus = false,
        ZIndex = 6,
    }, cfgCard)
    addCorner(ConfigNameBox, 8)
    addGlassStroke(ConfigNameBox, 0.68, 1)
    track(ConfigNameBox.FocusLost:Connect(function()
        Config.ConfigName = (ConfigNameBox.Text ~= "" and ConfigNameBox.Text) or "default"
    end))

    addToggle(cfgCard, "Config", "Auto-Load Default Config on Start", "AutoLoadConfig", Theme.Accent)
    addActionButton(cfgCard, "Config", "Save Config", Theme.AccentGreen, function()
        local name = (ConfigNameBox.Text ~= "" and ConfigNameBox.Text) or "default"
        Config.ConfigName = name
        local ok, msg = saveConfig(name)
        if ToastFn then
            ToastFn(msg, ok and Theme.AccentGreen or Theme.AccentRed)
        end
    end)
    addActionButton(cfgCard, "Config", "Load Config", Theme.Accent, function()
        local name = (ConfigNameBox.Text ~= "" and ConfigNameBox.Text) or "default"
        Config.ConfigName = name
        local ok, msg = loadConfig(name, false)
        if not ok and ToastFn then
            ToastFn(msg, Theme.AccentRed)
        end
    end)
    addActionButton(cfgCard, "Config", "Reset to Defaults", Theme.AccentRed, function()
        resetConfig()
        if ToastFn then
            ToastFn("Config reset to defaults", Theme.AccentPurple)
        end
    end)

    local configEditorBox = nil
    local selectedEditorConfig = nil

    local function prettyJson(raw)
        local output = {}
        local indent = 0
        local inString = false
        local escaped = false
        local function pad()
            return string.rep("    ", math.max(indent, 0))
        end

        for i = 1, #raw do
            local ch = raw:sub(i, i)
            if inString then
                table.insert(output, ch)
                if escaped then
                    escaped = false
                elseif ch == "\\" then
                    escaped = true
                elseif ch == '"' then
                    inString = false
                end
            elseif ch == '"' then
                inString = true
                table.insert(output, ch)
            elseif ch == "{" or ch == "[" then
                table.insert(output, ch)
                indent += 1
                table.insert(output, "\n" .. pad())
            elseif ch == "}" or ch == "]" then
                indent -= 1
                table.insert(output, "\n" .. pad() .. ch)
            elseif ch == "," then
                table.insert(output, ",\n" .. pad())
            elseif ch == ":" then
                table.insert(output, ": ")
            elseif not string.match(ch, "%s") then
                table.insert(output, ch)
            end
        end
        return table.concat(output)
    end

    local function loadConfigIntoEditor(cfgName)
        if typeof(readfile) ~= "function" or typeof(isfile) ~= "function" then
            if ToastFn then ToastFn("Executor does not support readfile", Theme.AccentRed) end
            return
        end
        local path = getConfigPath(cfgName)
        if not isfile(path) then
            if ToastFn then ToastFn("Config not found: " .. tostring(cfgName), Theme.AccentRed) end
            return
        end
        local ok, raw = pcall(readfile, path)
        if not ok or type(raw) ~= "string" then
            if ToastFn then ToastFn("Failed to read config", Theme.AccentRed) end
            return
        end
        selectedEditorConfig = cfgName
        Config.ConfigName = cfgName
        if ConfigNameBox then ConfigNameBox.Text = cfgName end
        if configEditorBox then configEditorBox.Text = prettyJson(raw) end
        if RefreshConfigListFn then RefreshConfigListFn() end
        if ToastFn then ToastFn("Loaded " .. cfgName .. " into JSON editor", Theme.AccentGreen) end
    end

    local function applyConfigEditor()
        local cfgName = selectedEditorConfig or (ConfigNameBox and ConfigNameBox.Text) or Config.ConfigName
        cfgName = tostring(cfgName):gsub("[^%w_%-]", "_")
        if cfgName == "" then cfgName = "default" end
        if not configEditorBox then return end

        local okDecode, decoded = pcall(HttpService.JSONDecode, HttpService, configEditorBox.Text)
        if not okDecode or type(decoded) ~= "table" then
            if ToastFn then ToastFn("Invalid JSON. Edits were not saved.", Theme.AccentRed) end
            return
        end

        local candidate = deepCopy(Config)
        for key, value in pairs(decoded) do
            if key == "Hotkeys" then
                if type(value) ~= "table" then
                    if ToastFn then ToastFn("Hotkeys must be a JSON object", Theme.AccentRed) end
                    return
                end
                for bindKey, bindValue in pairs(value) do
                    if type(bindValue) ~= "string" then
                        if ToastFn then ToastFn("Hotkey values must be strings", Theme.AccentRed) end
                        return
                    end
                    if bindKey == "Menu" then
                        candidate.Hotkeys.Menu = deserializeBind(bindValue) or DefaultConfig.Hotkeys.Menu
                    elseif candidate.Hotkeys[bindKey] ~= nil or bindKey == "AntiRagdoll" then
                        candidate.Hotkeys[bindKey] = deserializeBind(bindValue)
                    end
                end
            elseif DefaultConfig[key] ~= nil and key ~= "MenuOpen" and key ~= "Minimized" then
                if type(value) ~= type(DefaultConfig[key]) then
                    if ToastFn then ToastFn("Invalid value type for " .. tostring(key), Theme.AccentRed) end
                    return
                end
                candidate[key] = value
            end
        end

        candidate.ConfigName = cfgName
        candidate.UiTheme = candidate.UiTheme == "Dark" and "Dark" or "Light"
        candidate.UiOpacity = math.clamp(tonumber(candidate.UiOpacity) or 88, 35, 100)
        Config = candidate
        refreshAllUI()
        if applyVisualSettings then applyVisualSettings() end

        local okSave, message = saveConfig(cfgName)
        if ToastFn then
            ToastFn(okSave and ("Edited & saved: " .. cfgName) or message, okSave and Theme.AccentGreen or Theme.AccentRed)
        end
        if ConfigNameBox then ConfigNameBox.Text = cfgName end
        if RefreshConfigListFn then RefreshConfigListFn() end
    end

    local cfgListCard = addGlassCategory("Config", "Saved Configs List")
    local cfgListScroll = create("ScrollingFrame", {
        Size = UDim2.new(1, 0, 0, 132),
        BackgroundColor3 = Theme.SidebarBg,
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 6,
    }, cfgListCard)
    addCorner(cfgListScroll, 9)
    addGlassStroke(cfgListScroll, 0.68, 1)
    create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, cfgListScroll)
    create("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, cfgListScroll)

    RefreshConfigListFn = function()
        for _, child in ipairs(cfgListScroll:GetChildren()) do
            if child:IsA("Frame") or child:IsA("TextLabel") then
                child:Destroy()
            end
        end
        local configs = listSavedConfigs()
        if #configs == 0 then
            create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 28),
                BackgroundTransparency = 1,
                Text = "No saved configs found in " .. CONFIG_FOLDER,
                Font = Enum.Font.Gotham,
                TextSize = 11,
                TextColor3 = Theme.TextMuted,
                ZIndex = 7,
            }, cfgListScroll)
            return
        end
        for _, cfgName in ipairs(configs) do
            local isSelected = (Config.ConfigName == cfgName)
            local itemRow = create("Frame", {
                Size = UDim2.new(1, 0, 0, 32),
                BackgroundColor3 = isSelected and Theme.Accent or Theme.ControlBg,
                BackgroundTransparency = isSelected and 0.55 or 0.36,
                ZIndex = 7,
            }, cfgListScroll)
            addCorner(itemRow, 6)

            local selectBtn = create("TextButton", {
                Position = UDim2.fromOffset(8, 0),
                Size = UDim2.new(1, -156, 1, 0),
                BackgroundTransparency = 1,
                Text = cfgName .. ".json",
                Font = Enum.Font.GothamMedium,
                TextSize = 11.5,
                TextColor3 = Theme.TextPrimary,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 8,
            }, itemRow)
            selectBtn.MouseButton1Click:Connect(function()
                Config.ConfigName = cfgName
                if ConfigNameBox then
                    ConfigNameBox.Text = cfgName
                end
                RefreshConfigListFn()
            end)

            local loadBtn = create("TextButton", {
                Size = UDim2.fromOffset(46, 22),
                Position = UDim2.new(1, -96, 0.5, -11),
                BackgroundColor3 = Theme.AccentGreen,
                BackgroundTransparency = 0.4,
                Text = "Load",
                Font = Enum.Font.GothamBold,
                TextSize = 10,
                TextColor3 = Theme.TextPrimary,
                AutoButtonColor = false,
                ZIndex = 8,
            }, itemRow)
            addCorner(loadBtn, 5)
            loadBtn.MouseButton1Click:Connect(function()
                local ok, msg = loadConfig(cfgName, false)
                if not ok and ToastFn then
                    ToastFn(msg, Theme.AccentRed)
                end
            end)

            local editBtn = create("TextButton", {
                Size = UDim2.fromOffset(42, 22),
                Position = UDim2.new(1, -144, 0.5, -11),
                BackgroundColor3 = Theme.AccentPurple,
                BackgroundTransparency = 0.38,
                Text = "Edit",
                Font = Enum.Font.GothamBold,
                TextSize = 10,
                TextColor3 = Theme.TextPrimary,
                AutoButtonColor = false,
                ZIndex = 8,
            }, itemRow)
            addCorner(editBtn, 5)
            editBtn.MouseButton1Click:Connect(function()
                loadConfigIntoEditor(cfgName)
            end)

            local delBtn = create("TextButton", {
                Size = UDim2.fromOffset(42, 22),
                Position = UDim2.new(1, -46, 0.5, -11),
                BackgroundColor3 = Theme.AccentRed,
                BackgroundTransparency = 0.4,
                Text = "Del",
                Font = Enum.Font.GothamBold,
                TextSize = 10,
                TextColor3 = Theme.TextPrimary,
                AutoButtonColor = false,
                ZIndex = 8,
            }, itemRow)
            addCorner(delBtn, 5)
            delBtn.MouseButton1Click:Connect(function()
                local ok, msg = deleteConfig(cfgName)
                if ToastFn then
                    ToastFn(msg, ok and Theme.AccentAmber or Theme.AccentRed)
                end
            end)
        end
    end

    addActionButton(cfgListCard, "Config", "Refresh Saved Configs", Theme.ControlHover, function()
        RefreshConfigListFn()
        if ToastFn then
            ToastFn("Config list refreshed", Theme.AccentPurple)
        end
    end)
    RefreshConfigListFn()

    local configEditorCard = addGlassCategory("Config", "Edit Saved Config (JSON)")
    create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundTransparency = 1,
        Text = "Select Edit on a saved profile, modify its JSON, then apply the changes.",
        Font = Enum.Font.Gotham,
        TextSize = 10.5,
        TextColor3 = Theme.TextMuted,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 7,
    }, configEditorCard)
    configEditorBox = create("TextBox", {
        Size = UDim2.new(1, 0, 0, 190),
        BackgroundColor3 = Theme.SidebarBg,
        BackgroundTransparency = 0.12,
        Text = "",
        PlaceholderText = "Choose a saved config and press Edit...",
        PlaceholderColor3 = Theme.TextMuted,
        Font = Enum.Font.Code,
        TextSize = 11,
        TextColor3 = Theme.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = false,
        MultiLine = true,
        ClearTextOnFocus = false,
        ZIndex = 7,
    }, configEditorCard)
    addCorner(configEditorBox, 8)
    addGlassStroke(configEditorBox, 0.55, 1)
    create("UIPadding", {
        PaddingTop = UDim.new(0, 8),
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
    }, configEditorBox)
    addActionButton(configEditorCard, "Config", "Apply & Save JSON Edits", Theme.AccentGreen, applyConfigEditor)
    addActionButton(configEditorCard, "Config", "Reload Selected Config into Editor", Theme.Accent, function()
        local name = selectedEditorConfig or Config.ConfigName
        loadConfigIntoEditor(name)
    end)

    local utilCard = addGlassCategory("Config", "Utility & Server")
    addToggle(utilCard, "Config", "Anti-AFK (Prevent Idle Kick)", "AntiAfk", Theme.AccentGreen)
    addActionButton(utilCard, "Config", "Rejoin Current Server", Theme.Accent, function()
        pcall(function()
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
        end)
    end)
    addActionButton(utilCard, "Config", "Server Hop (New Server)", Theme.AccentAmber, function()
        pcall(function()
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end)
    end)

    local menuKeyCard = addGlassCategory("Config", "Menu Hotkey")
    addKeybindRow(menuKeyCard, "Config", "Menu Hide / Show Hotkey", "Menu")

    local function applyResponsiveLayout()
        local camera = workspace.CurrentCamera
        local viewport = camera and camera.ViewportSize or Vector2.new(PANEL_W, PANEL_H)
        isMobileUI = UserInputService.TouchEnabled or viewport.X < 720

        if isMobileUI then
            MainFrame.Position = UDim2.fromOffset(8, 24)
            Sidebar.Visible = false
            MobileNav.Visible = not Config.Minimized
            ContentHolder.Position = UDim2.fromOffset(8, 42)
            ContentHolder.Size = UDim2.new(1, -16, 1, -50)
            SearchBox.Size = UDim2.fromOffset(84, 26)
            SearchBox.Position = UDim2.new(1, -158, 0, 14)
            PageTitleLabel.Visible = false
            if Config.Minimized then
                MainFrame.Size = UDim2.fromOffset(math.max(250, math.min(320, viewport.X - 16)), 54)
            else
                MainFrame.Size = UDim2.new(1, -16, 1, -48)
            end
        else
            MainFrame.Position = UDim2.new(0, 36, 0.5, -PANEL_H / 2)
            Sidebar.Visible = true
            MobileNav.Visible = false
            ContentHolder.Position = UDim2.fromOffset(194, 4)
            ContentHolder.Size = UDim2.new(1, -206, 1, -14)
            SearchBox.Size = UDim2.fromOffset(122, 26)
            SearchBox.Position = UDim2.new(1, -198, 0, 14)
            PageTitleLabel.Visible = not Config.Minimized
            MainFrame.Size = Config.Minimized and UDim2.fromOffset(330, 54) or UDim2.fromOffset(PANEL_W, PANEL_H)
        end
    end

    applyResponsiveLayout()
    local function bindViewportListener()
        local camera = workspace.CurrentCamera
        if camera then
            track(camera:GetPropertyChangedSignal("ViewportSize"):Connect(applyResponsiveLayout))
        end
    end
    bindViewportListener()
    track(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindViewportListener))

    --// Header Dragging
    local dragStart, startPos, headerDragging, headerDragInput
    track(Header.InputBegan:Connect(function(input)
        if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch)
            and not UserInputService:GetFocusedTextBox() then
            headerDragging = true
            headerDragInput = input.UserInputType == Enum.UserInputType.Touch and input or nil
            IsDraggingUI = true
            dragStart = input.Position
            startPos = MainFrame.Position
        end
    end))
    track(UserInputService.InputChanged:Connect(function(input)
        if headerDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input == headerDragInput) then
            local delta = input.Position - dragStart
            MainFrame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        if headerDragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input == headerDragInput) then
            headerDragging = false
            headerDragInput = nil
            IsDraggingUI = false
        end
    end))

    --// Minimize & Close
    local function setMinimized(state)
        Config.Minimized = state
        Body.Visible = not state
        MobileNav.Visible = isMobileUI and not state
        ModalAnchor.Visible = not state
        SearchBox.Visible = not state
        updateCursorLock()
        local camera = workspace.CurrentCamera
        local viewport = camera and camera.ViewportSize or Vector2.new(PANEL_W, PANEL_H)
        local restoreSize = isMobileUI and UDim2.new(1, -16, 1, -48) or UDim2.fromOffset(PANEL_W, PANEL_H)
        local collapsedWidth = isMobileUI and math.max(250, math.min(320, viewport.X - 16)) or 330
        TweenService:Create(MainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
            Size = state and UDim2.fromOffset(collapsedWidth, 54) or restoreSize,
        }):Play()
        PageTitleLabel.Visible = not state and not isMobileUI
        MinBtn.Text = state and "+" or "—"
    end

    track(MinBtn.MouseButton1Click:Connect(function()
        setMinimized(not Config.Minimized)
    end))

    track(CloseBtn.MouseButton1Click:Connect(function()
        if type(env.__H4MHubCleanup) == "function" then
            env.__H4MHubCleanup()
        end
    end))

    --// Global Hotkey & Rebind Listener
    local function toggleConfigWithToast(key, label)
        Config[key] = not Config[key]
        if ToggleRefreshers[key] then
            ToggleRefreshers[key]()
        end
        if ToastFn then
            local on = Config[key]
            ToastFn(label .. ": " .. (on and "ON" or "OFF"), on and Theme.AccentGreen or Theme.TextMuted)
        end
    end

    track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if ListeningBind then
            if input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Focus
                or input.UserInputType == Enum.UserInputType.MouseButton1 then
                return
            end
            local targetBind = ListeningBind
            local pill = KeybindButtons[targetBind]
            if input.UserInputType == Enum.UserInputType.Keyboard then
                if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
                    if targetBind ~= "Menu" then
                        Config.Hotkeys[targetBind] = nil
                    end
                elseif input.KeyCode ~= Enum.KeyCode.Unknown then
                    Config.Hotkeys[targetBind] = input.KeyCode
                end
            elseif input.UserInputType == Enum.UserInputType.MouseButton2
                or input.UserInputType == Enum.UserInputType.MouseButton3 then
                Config.Hotkeys[targetBind] = input.UserInputType
            else
                return
            end
            ListeningBind = nil
            if pill then
                pill.Text = formatBind(Config.Hotkeys[targetBind])
                pill.TextColor3 = Theme.AccentPurple
            end
            return
        end

        if gameProcessed or UserInputService:GetFocusedTextBox() then
            return
        end

        local hk = Config.Hotkeys
        if doesInputMatchBind(input, hk.Menu) then
            Config.MenuOpen = not Config.MenuOpen
            MainFrame.Visible = Config.MenuOpen
            ModalAnchor.Visible = Config.MenuOpen and not Config.Minimized
            updateCursorLock()
        elseif doesInputMatchBind(input, hk.AimbotEnabled) then
            toggleConfigWithToast("AimbotEnabled", "Brutal Aimbot")
        elseif doesInputMatchBind(input, hk.SilentAimEnabled) then
            toggleConfigWithToast("SilentAimEnabled", "Silent Aim")
        elseif doesInputMatchBind(input, hk.SpinbotEnabled) then
            toggleConfigWithToast("SpinbotEnabled", "Spinbot")
            H4MExt.syncSpinbot()
        elseif doesInputMatchBind(input, hk.PanicEscape) then
            H4MExt.triggerPanicEscape(nil, false)
        elseif doesInputMatchBind(input, hk.AimPart) then
            Config.AimPart = (Config.AimPart == "Head") and "Humanoid" or "Head"
            if SegmentedRefreshers.AimPart then
                SegmentedRefreshers.AimPart()
            end
            if ToastFn then
                ToastFn("Target Part: " .. Config.AimPart, Theme.AccentPurple)
            end
        elseif doesInputMatchBind(input, hk.AimPartyCheck) then
            toggleConfigWithToast("AimPartyCheck", "Party Check")
        elseif doesInputMatchBind(input, hk.EspEnabled) then
            toggleConfigWithToast("EspEnabled", "Player ESP")
        elseif doesInputMatchBind(input, hk.EspSkeleton) then
            toggleConfigWithToast("EspSkeleton", "Skeleton ESP")
        elseif doesInputMatchBind(input, hk.EspChams) then
            toggleConfigWithToast("EspChams", "Glass Chams")
        elseif doesInputMatchBind(input, hk.EspBag) then
            toggleConfigWithToast("EspBag", "ESP Bag")
        elseif doesInputMatchBind(input, hk.EspHide) then
            toggleConfigWithToast("EspHide", "ESP Hide")
        elseif doesInputMatchBind(input, hk.AntiRagdoll) then
            toggleConfigWithToast("AntiRagdoll", "Anti-Ragdoll")
        elseif doesInputMatchBind(input, hk.NoclipEnabled) then
            toggleConfigWithToast("NoclipEnabled", "Noclip")
        elseif doesInputMatchBind(input, hk.PlayerFlyEnabled) then
            toggleConfigWithToast("PlayerFlyEnabled", "Player Fly")
        elseif doesInputMatchBind(input, hk.GroundFollowEnabled) then
            toggleConfigWithToast("GroundFollowEnabled", "Ground Follow")
        elseif doesInputMatchBind(input, hk.CarNoclipEnabled) then
            toggleConfigWithToast("CarNoclipEnabled", "Car Noclip")
        elseif doesInputMatchBind(input, hk.CarFlyEnabled) then
            toggleConfigWithToast("CarFlyEnabled", "Car Fly")
        elseif doesInputMatchBind(input, hk.AutoRobEnabled) then
            toggleConfigWithToast("AutoRobEnabled", "Auto Rob")
            if not Config.AutoRobEnabled then
                H4MExt.stopTeleport(true)
            end
        elseif doesInputMatchBind(input, hk.StopTeleport) then
            if Config.AutoRobEnabled then
                H4MExt.stopAutoRob(false)
            else
                H4MExt.stopTeleport(false)
            end
        end
    end))

    local function refreshSubtitle()
        local role = getPlayerRole(LocalPlayer)
        local party = LocalPlayer:GetAttribute("RRParty")
        local inParty = type(party) == "string" and party ~= ""
        RoleSubtitle.Text = string.format("Role: %s • Party: %s", role, inParty and "Active" or "None")
    end
    refreshSubtitle()
    track(LocalPlayer:GetAttributeChangedSignal("RRRole"):Connect(refreshSubtitle))
    track(LocalPlayer:GetAttributeChangedSignal("RRParty"):Connect(refreshSubtitle))
end

--// Runtime Loops
local function startLoops()
    FovCircle = newDrawing("Circle", {
        Visible = false,
        Radius = Config.FovRadius,
        Thickness = 1.4,
        NumSides = 64,
        Filled = false,
        Color = Theme.AccentPurple,
        Transparency = 0.75,
    })

    TargetDot = newDrawing("Circle", {
        Visible = false,
        Radius = 4,
        NumSides = 16,
        Filled = true,
        Color = Theme.AccentGreen,
        Transparency = 0.95,
    })

    CrosshairDotOutline = newDrawing("Circle", {
        Visible = false,
        Radius = Config.CrosshairSize + 1.5,
        NumSides = 24,
        Filled = true,
        Color = Color3.new(0, 0, 0),
        Transparency = 0.85,
    })

    CrosshairDot = newDrawing("Circle", {
        Visible = false,
        Radius = Config.CrosshairSize,
        NumSides = 24,
        Filled = true,
        Color = Color3.fromRGB(Config.CrosshairR, Config.CrosshairG, Config.CrosshairB),
        Transparency = Config.CrosshairOpacity,
    })

    for i = 1, 4 do
        CrosshairLineOutlines[i] = newDrawing("Line", {
            Visible = false,
            Thickness = 3.4,
            Color = Color3.new(0, 0, 0),
            Transparency = 0.85,
        })
        CrosshairLines[i] = newDrawing("Line", {
            Visible = false,
            Thickness = 1.6,
            Color = Color3.fromRGB(Config.CrosshairR, Config.CrosshairG, Config.CrosshairB),
            Transparency = Config.CrosshairOpacity,
        })
    end

    -- Anti-AFK
    track(LocalPlayer.Idled:Connect(function()
        if Config.AntiAfk then
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new())
            end)
        end
    end))

    -- Infinite Jump
    track(UserInputService.JumpRequest:Connect(function()
        if Config.InfiniteJump then
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
    end))

    local function updatePlayerEsp(player, cam, localRole)
        local entry = createEspEntry(player)
        if not Config.EspEnabled or player == LocalPlayer then
            hideEspEntry(entry)
            return
        end

        local role = getPlayerRole(player)
        if not isRoleAllowedForEsp(role) then
            hideEspEntry(entry)
            return
        end
        if not Config.EspShowOwnRole and role == localRole then
            hideEspEntry(entry)
            return
        end

        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
        local head = char and char:FindFirstChild("Head")
        if not (char and hum and hum.Health > 0 and root and head) then
            hideEspEntry(entry)
            return
        end

        local camPos = cam.CFrame.Position
        local distance = (root.Position - camPos).Magnitude
        if distance > Config.EspMaxDistance then
            hideEspEntry(entry)
            return
        end

        local partyMate = isSameParty(player)
        local color = partyMate and Theme.AccentGreen or (RoleColors[role] or RoleColors.Civilian)

        if Config.EspChams then
            if not entry.Highlight or entry.Highlight.Parent ~= char then
                if entry.Highlight then
                    pcall(function() entry.Highlight:Destroy() end)
                end
                entry.Highlight = create("Highlight", {
                    Name = "H4M_GlassCham",
                    Adornee = char,
                    FillColor = color,
                    OutlineColor = Color3.new(1, 1, 1),
                    FillTransparency = 0.65,
                    OutlineTransparency = 0.2,
                    DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
                }, char)
            end
            entry.Highlight.FillColor = color
            entry.Highlight.Enabled = true
        elseif entry.Highlight then
            entry.Highlight.Enabled = false
        end

        local rootScreen, rootOnScreen = cam:WorldToViewportPoint(root.Position)
        if not rootOnScreen or rootScreen.Z <= 0 then
            entry.Box.Visible = false
            entry.BoxOutline.Visible = false
            entry.HealthBg.Visible = false
            entry.HealthBar.Visible = false
            entry.NameTag.Visible = false
            entry.Tracer.Visible = false
            for _, line in ipairs(entry.Skeleton) do
                line.Visible = false
            end
            return
        end

        local topScreen = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.9, 0))
        local botScreen = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 3.1, 0))
        local boxHeight = math.max(math.abs(botScreen.Y - topScreen.Y), 10)
        local boxWidth = boxHeight * 0.58
        local boxX = rootScreen.X - boxWidth * 0.5
        local boxY = math.min(topScreen.Y, botScreen.Y)
        local validBox = (topScreen.Z > 0 and botScreen.Z > 0)

        if Config.EspBox and validBox then
            entry.BoxOutline.Position = Vector2.new(boxX, boxY)
            entry.BoxOutline.Size = Vector2.new(boxWidth, boxHeight)
            entry.BoxOutline.Visible = true
            entry.Box.Position = Vector2.new(boxX, boxY)
            entry.Box.Size = Vector2.new(boxWidth, boxHeight)
            entry.Box.Color = color
            entry.Box.Visible = true
        else
            entry.Box.Visible = false
            entry.BoxOutline.Visible = false
        end

        if Config.EspHealth and validBox then
            local hpRatio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
            local barX = boxX - 6
            entry.HealthBg.From = Vector2.new(barX, boxY + boxHeight)
            entry.HealthBg.To = Vector2.new(barX, boxY)
            entry.HealthBg.Visible = true
            entry.HealthBar.From = Vector2.new(barX, boxY + boxHeight)
            entry.HealthBar.To = Vector2.new(barX, boxY + boxHeight - (boxHeight * hpRatio))
            entry.HealthBar.Color = Color3.fromRGB(math.floor(255 * (1 - hpRatio)), math.floor(255 * hpRatio), 90)
            entry.HealthBar.Visible = true
        else
            entry.HealthBg.Visible = false
            entry.HealthBar.Visible = false
        end

        if Config.EspName and validBox then
            local tagRole = partyMate and (role .. " • PARTY") or role
            local infoExtra = ""
            if Config.EspShowWeapon then
                local wep = char:GetAttribute("Weapon")
                if type(wep) == "string" and wep ~= "" then
                    infoExtra = infoExtra .. string.format(" (%s)", wep)
                end
            end
            if Config.EspShowCash then
                local cash = tonumber(player:GetAttribute("RRCash"))
                local noto = tonumber(player:GetAttribute("RRNoto"))
                if cash then
                    infoExtra = infoExtra .. string.format(" $%d", cash)
                end
                if noto and noto > 0 then
                    infoExtra = infoExtra .. string.format(" N%d", noto)
                end
            end
            entry.NameTag.Text = string.format("%s [%s]%s %dm", player.Name, tagRole, infoExtra, math.round(distance))
            entry.NameTag.Position = Vector2.new(rootScreen.X, boxY - 17)
            entry.NameTag.Color = color
            entry.NameTag.Visible = true
        else
            entry.NameTag.Visible = false
        end

        if Config.EspTracer and validBox then
            local vp = cam.ViewportSize
            entry.Tracer.From = Vector2.new(vp.X * 0.5, vp.Y - 8)
            entry.Tracer.To = Vector2.new(rootScreen.X, boxY + boxHeight)
            entry.Tracer.Color = color
            entry.Tracer.Visible = true
        else
            entry.Tracer.Visible = false
        end

        if Config.EspSkeleton then
            local bones = (hum.RigType == Enum.HumanoidRigType.R6) and R6_BONES or R15_BONES
            for i = 1, 14 do
                local line = entry.Skeleton[i]
                local pair = bones[i]
                if pair then
                    local p1 = char:FindFirstChild(pair[1])
                    local p2 = char:FindFirstChild(pair[2])
                    if p1 and p2 then
                        local v1 = cam:WorldToViewportPoint(p1.Position)
                        local v2 = cam:WorldToViewportPoint(p2.Position)
                        if v1.Z > 0 and v2.Z > 0 then
                            line.From = Vector2.new(v1.X, v1.Y)
                            line.To = Vector2.new(v2.X, v2.Y)
                            line.Color = color
                            line.Thickness = Config.SkeletonThickness
                            line.Visible = true
                        else
                            line.Visible = false
                        end
                    else
                        line.Visible = false
                    end
                else
                    line.Visible = false
                end
            end
        else
            for _, line in ipairs(entry.Skeleton) do
                line.Visible = false
            end
        end
    end

    -- ESP, FOV, Crosshair, Fullbright & World ESP Loop
    local lastTriggerAt = 0
    track(RunService.RenderStepped:Connect(function()
        local cam = workspace.CurrentCamera
        if not cam then
            return
        end

        -- Fullbright sync
        if Config.Fullbright then
            if not SavedLighting then
                SavedLighting = {
                    Brightness = Lighting.Brightness,
                    ClockTime = Lighting.ClockTime,
                    FogEnd = Lighting.FogEnd,
                    GlobalShadows = Lighting.GlobalShadows,
                    Ambient = Lighting.Ambient,
                }
            end
            Lighting.Brightness = 2
            Lighting.ClockTime = 14
            Lighting.FogEnd = 100000
            Lighting.GlobalShadows = false
            Lighting.Ambient = Color3.fromRGB(165, 165, 180)
        elseif SavedLighting then
            for prop, val in pairs(SavedLighting) do
                pcall(function() Lighting[prop] = val end)
            end
            SavedLighting = nil
        end

        -- Custom FOV sync
        if Config.CustomFovEnabled then
            if SavedCamFov == nil then
                SavedCamFov = cam.FieldOfView
            end
            cam.FieldOfView = Config.CustomFovValue
        elseif SavedCamFov ~= nil then
            cam.FieldOfView = SavedCamFov
            SavedCamFov = nil
        end

        -- Camera Zoom Unlock sync
        if Config.UnlockCamZoom then
            if SavedCamZoom == nil then
                SavedCamZoom = LocalPlayer.CameraMaxZoomDistance
            end
            if LocalPlayer.CameraMaxZoomDistance < 400 then
                LocalPlayer.CameraMaxZoomDistance = 400
            end
        elseif SavedCamZoom ~= nil then
            LocalPlayer.CameraMaxZoomDistance = SavedCamZoom
            SavedCamZoom = nil
        end

        -- Spectate target maintenance
        if SpectatingPlayer then
            local targetChar = SpectatingPlayer.Parent and SpectatingPlayer.Character
            local targetHum = targetChar and targetChar:FindFirstChildOfClass("Humanoid")
            if targetHum and cam.CameraSubject ~= targetHum then
                cam.CameraSubject = targetHum
            elseif not SpectatingPlayer.Parent then
                stopSpectate(true)
            end
        end

        -- Crosshair sync (Customizable Dot / Cross / Both)
        local vp = cam.ViewportSize
        local cx, cy = vp.X * 0.5, vp.Y * 0.5
        if Config.CustomCrosshair then
            local col = Color3.fromRGB(
                math.clamp(math.round(Config.CrosshairR or 74), 0, 255),
                math.clamp(math.round(Config.CrosshairG or 222), 0, 255),
                math.clamp(math.round(Config.CrosshairB or 128), 0, 255)
            )
            local alpha = math.clamp(Config.CrosshairOpacity or 1, 0.1, 1)
            local sz = math.max(Config.CrosshairSize or 3, 1)
            local showDot = (Config.CrosshairStyle == "Dot" or Config.CrosshairStyle == "Both")
            local showCross = (Config.CrosshairStyle == "Cross" or Config.CrosshairStyle == "Both")

            if CrosshairDotOutline then
                CrosshairDotOutline.Position = Vector2.new(cx, cy)
                CrosshairDotOutline.Radius = sz + 1.4
                CrosshairDotOutline.Transparency = alpha * 0.85
                CrosshairDotOutline.Visible = showDot and Config.CrosshairOutline
            end
            if CrosshairDot then
                CrosshairDot.Position = Vector2.new(cx, cy)
                CrosshairDot.Radius = sz
                CrosshairDot.Color = col
                CrosshairDot.Transparency = alpha
                CrosshairDot.Visible = showDot
            end

            if showCross then
                local gap = Config.CrosshairGap or 5
                local len = math.max(sz * 2.5, 4)
                local p1a, p1b = Vector2.new(cx - gap - len, cy), Vector2.new(cx - gap, cy)
                local p2a, p2b = Vector2.new(cx + gap, cy), Vector2.new(cx + gap + len, cy)
                local p3a, p3b = Vector2.new(cx, cy - gap - len), Vector2.new(cx, cy - gap)
                local p4a, p4b = Vector2.new(cx, cy + gap), Vector2.new(cx, cy + gap + len)
                local pts = { { p1a, p1b }, { p2a, p2b }, { p3a, p3b }, { p4a, p4b } }
                for i = 1, 4 do
                    CrosshairLines[i].From, CrosshairLines[i].To = pts[i][1], pts[i][2]
                    CrosshairLines[i].Color = col
                    CrosshairLines[i].Transparency = alpha
                    CrosshairLines[i].Visible = true
                    if CrosshairLineOutlines[i] then
                        CrosshairLineOutlines[i].From, CrosshairLineOutlines[i].To = pts[i][1], pts[i][2]
                        CrosshairLineOutlines[i].Transparency = alpha * 0.85
                        CrosshairLineOutlines[i].Visible = Config.CrosshairOutline
                    end
                end
            else
                for i = 1, 4 do
                    CrosshairLines[i].Visible = false
                    if CrosshairLineOutlines[i] then
                        CrosshairLineOutlines[i].Visible = false
                    end
                end
            end
        else
            if CrosshairDot then CrosshairDot.Visible = false end
            if CrosshairDotOutline then CrosshairDotOutline.Visible = false end
            for i = 1, 4 do
                CrosshairLines[i].Visible = false
                if CrosshairLineOutlines[i] then
                    CrosshairLineOutlines[i].Visible = false
                end
            end
        end

        local aimActive = Config.AimbotEnabled or Config.SilentAimEnabled or Config.TriggerbotEnabled
        local aimOrigin = getAimOrigin(cam)
        local previewTarget, previewChar = aimActive and findBestAimTarget(aimOrigin)

        -- Triggerbot
        if Config.TriggerbotEnabled and previewTarget and not Config.MenuOpen and (os.clock() - lastTriggerAt) >= 0.08 then
            if typeof(mouse1press) == "function" and typeof(mouse1release) == "function" then
                lastTriggerAt = os.clock()
                task.spawn(function()
                    pcall(mouse1press)
                    task.wait(0.02)
                    pcall(mouse1release)
                end)
            end
        end

        if FovCircle then
            FovCircle.Position = aimOrigin
            FovCircle.Radius = Config.FovRadius
            FovCircle.Color = previewTarget and Theme.AccentGreen or Theme.AccentPurple
            FovCircle.Visible = aimActive and Config.ShowFov
        end
        if TargetDot then
            if previewTarget then
                local predPos = getPredictedPosition(previewTarget, previewChar)
                local sp, onScr = cam:WorldToViewportPoint(predPos)
                if onScr and sp.Z > 0 then
                    TargetDot.Position = Vector2.new(sp.X, sp.Y)
                    TargetDot.Visible = true
                else
                    TargetDot.Visible = false
                end
            else
                TargetDot.Visible = false
            end
        end

        local localRole = getPlayerRole(LocalPlayer)
        for _, player in ipairs(Players:GetPlayers()) do
            updatePlayerEsp(player, cam, localRole)
        end

        -- World ESP: Bag, Hide, Loot, Vault
        local poolIdx = 0
        local camPos = cam.CFrame.Position
        local maxDist = Config.EspWorldMaxDist

        local function pushWorldLabel(pos, text, color)
            if not pos then
                return
            end
            local d = (pos - camPos).Magnitude
            if d <= maxDist then
                local sp, onScr = cam:WorldToViewportPoint(pos)
                if onScr and sp.Z > 0 then
                    poolIdx += 1
                    local lbl = getWorldEspLabel(poolIdx)
                    lbl.Text = string.format("%s %dm", text, math.round(d))
                    lbl.Position = Vector2.new(sp.X, sp.Y)
                    lbl.Color = color
                    lbl.Visible = true
                end
            end
        end

        if Config.EspBag then
            local deathBags = workspace:FindFirstChild("RRDeathBags")
            if deathBags then
                for _, item in ipairs(deathBags:GetChildren()) do
                    pushWorldLabel(getWorldPos(item), "[DEATH BAG]", RoleColors.Bag)
                end
            end
            local cargo = workspace:FindFirstChild("RRCargo")
            if cargo then
                for _, item in ipairs(cargo:GetChildren()) do
                    if item.Name ~= "SmugglersVan" and item.Name ~= "VanUse" then
                        pushWorldLabel(getWorldPos(item), "[BAG: " .. item.Name:gsub("^Cargo_", "") .. "]", RoleColors.Bag)
                    end
                end
            end
        end

        if Config.EspHide then
            for _, hideObj in ipairs(CollectionService:GetTagged("RRHideObject")) do
                pushWorldLabel(getWorldPos(hideObj), "[HIDE: " .. hideObj.Name .. "]", RoleColors.Hide)
            end
        end

        if Config.EspLoot then
            for _, node in ipairs(CollectionService:GetTagged("RRLootNode")) do
                local pr = node:FindFirstChildWhichIsA("ProximityPrompt", true)
                if not pr or pr.Enabled then
                    pushWorldLabel(getWorldPos(node), "[LOOT]", RoleColors.Loot)
                end
            end
        end

        if Config.EspVault then
            for _, v in ipairs(CollectionService:GetTagged("RRVault")) do
                local pr = v:FindFirstChildWhichIsA("ProximityPrompt", true)
                if not pr or pr.Enabled then
                    pushWorldLabel(getWorldPos(v), "[VAULT]", RoleColors.Vault)
                end
            end
        end

        if Config.EspPickup then
            for _, p in ipairs(CollectionService:GetTagged("RRPickup")) do
                local pr = p:FindFirstChildWhichIsA("ProximityPrompt", true)
                    or (p.Parent and p.Parent:FindFirstChildWhichIsA("ProximityPrompt", true))
                if not pr or pr.Enabled then
                    local itemAttr = p:GetAttribute("Item")
                    local tagText = itemAttr and ("[PICKUP: " .. tostring(itemAttr) .. "]") or "[PICKUP]"
                    pushWorldLabel(getWorldPos(p), tagText, RoleColors.Pickup)
                end
            end
        end

        if Config.EspSecurity then
            for _, box in ipairs(CollectionService:GetTagged("RRAlarmBox")) do
                local pr = box:FindFirstChildWhichIsA("ProximityPrompt", true)
                    or (box.Parent and box.Parent:FindFirstChildWhichIsA("ProximityPrompt", true))
                if not pr or pr.Enabled then
                    pushWorldLabel(getWorldPos(box), "[ALARM BOX]", RoleColors.Security)
                end
            end
            for _, bell in ipairs(CollectionService:GetTagged("RRAlarmBell")) do
                pushWorldLabel(getWorldPos(bell), "[ALARM BELL]", RoleColors.Security)
            end
            for _, secCam in ipairs(CollectionService:GetTagged("RRCamera")) do
                pushWorldLabel(getWorldPos(secCam), "[CAM]", RoleColors.Security)
            end
        end

        if Config.EspCars then
            local cars = workspace:FindFirstChild("Cars")
            if cars then
                for _, car in ipairs(cars:GetChildren()) do
                    local owner = car:GetAttribute("RROwner") or car:GetAttribute("RROwnerId") or car:GetAttribute("OwnerId")
                    local isMine = (owner == LocalPlayer.UserId or owner == LocalPlayer.Name)
                    local key = tostring(car:GetAttribute("CarKey") or car.Name)
                    local lblText = isMine and ("[MY CAR: " .. key .. "]") or ("[CAR: " .. key .. "]")
                    pushWorldLabel(getWorldPos(car), lblText, isMine and Theme.AccentGreen or RoleColors.Car)
                end
            end
        end

        for i = poolIdx + 1, #WorldEspPool do
            WorldEspPool[i].Visible = false
        end
    end))

    -- Brutal Aimbot Camera/Mouse Loop (runs after CameraModule, before RRCombat)
    local function runBrutalAimbot(dt, isPostCombat)
        if not Config.AimbotEnabled or IsDraggingUI or UserInputService:GetFocusedTextBox() then
            LockedTargetPlayer = nil
            return
        end
        if not isAimKeyDown() then
            LockedTargetPlayer = nil
            return
        end
        if Config.AimMode == "Mouse" and (isPostCombat or (Config.MenuOpen and not Config.Minimized)) then
            return
        end
        if isPostCombat and Config.Smoothness > 0.01 then
            return
        end
        local cam = workspace.CurrentCamera
        if not cam then
            return
        end
        local aimOrigin = getAimOrigin(cam)
        local targetPart, targetChar = findBestAimTarget(aimOrigin, true)
        if not targetPart then
            return
        end
        local targetPos = getPredictedPosition(targetPart, targetChar)

        if Config.AimMode == "Mouse" and typeof(mousemoverel) == "function" then
            local screenPos, onScreen = cam:WorldToViewportPoint(targetPos)
            if onScreen and screenPos.Z > 0 then
                local speed = math.clamp(1 - Config.Smoothness, 0.12, 1)
                local dx = (screenPos.X - aimOrigin.X) * speed
                local dy = (screenPos.Y - aimOrigin.Y) * speed
                mousemoverel(dx, dy)
            end
        else
            if (targetPos - cam.CFrame.Position).Magnitude > 0.25 then
                local goal = CFrame.lookAt(cam.CFrame.Position, targetPos)
                if Config.Smoothness <= 0.01 then
                    cam.CFrame = goal
                else
                    local alpha = math.clamp(1 - (Config.Smoothness ^ ((dt or 0.016) * 60)), 0.08, 1)
                    cam.CFrame = cam.CFrame:Lerp(goal, alpha)
                end
            end
        end
    end

    RunService:BindToRenderStep("H4MHubAimbotCam", Enum.RenderPriority.Camera.Value + 1, function(dt)
        runBrutalAimbot(dt, false)
    end)
    RunService:BindToRenderStep("H4MHubAimbot", Enum.RenderPriority.Last.Value + 50, function(dt)
        runBrutalAimbot(dt, true)
    end)

    --// Instant Inventory Listener (active immediately on startup for Instant Sell on Fence)
    do
        local charFolder = ReplicatedStorage:FindFirstChild("RobRushCharacter")
        local invRemote = charFolder and charFolder:FindFirstChild("Inventory")
        if invRemote then
            ensureInventoryListener(invRemote)
        end
    end

    --// Anti-Ragdoll (Anti-Knock / Tumble / Physics / Fall / BallSocket)
    local lastUpSignalAt = 0
    local function restoreAntiRagdollCarParts()
        for part, orig in pairs(H4MExt.SavedAntiRagdollCarParts) do
            if typeof(part) == "Instance" and part.Parent then
                pcall(function()
                    part.CanCollide = orig.CanCollide
                    part.CanTouch = orig.CanTouch
                end)
            end
            H4MExt.SavedAntiRagdollCarParts[part] = nil
        end
    end

    local function syncAntiCarHitCollision(char, hum, root)
        if not (Config.AntiRagdoll and char and hum and root and not hum.SeatPart) then
            if next(H4MExt.SavedAntiRagdollCarParts) ~= nil then
                restoreAntiRagdollCarParts()
            end
            return
        end

        local carsFolder = workspace:FindFirstChild("Cars")
        local activeCarParts = {}
        if carsFolder then
            local myPos = root.Position
            for _, car in ipairs(carsFolder:GetChildren()) do
                local ref = car:FindFirstChild("Chassis") or car.PrimaryPart or car:FindFirstChildWhichIsA("BasePart")
                if ref and (ref.Position - myPos).Magnitude <= 35 then
                    for _, desc in ipairs(car:GetDescendants()) do
                        if desc:IsA("BasePart") and (desc.CanCollide or desc.CanTouch) then
                            if H4MExt.SavedAntiRagdollCarParts[desc] == nil then
                                H4MExt.SavedAntiRagdollCarParts[desc] = {
                                    CanCollide = desc.CanCollide,
                                    CanTouch = desc.CanTouch,
                                }
                            end
                            activeCarParts[desc] = true
                            if desc.CanCollide then desc.CanCollide = false end
                            if desc.CanTouch then desc.CanTouch = false end
                        elseif H4MExt.SavedAntiRagdollCarParts[desc] ~= nil then
                            activeCarParts[desc] = true
                        end
                    end
                end
            end
        end

        for part, orig in pairs(H4MExt.SavedAntiRagdollCarParts) do
            if not activeCarParts[part] then
                if typeof(part) == "Instance" and part.Parent then
                    pcall(function()
                        part.CanCollide = orig.CanCollide
                        part.CanTouch = orig.CanTouch
                    end)
                end
                H4MExt.SavedAntiRagdollCarParts[part] = nil
            end
        end
    end

    local function restoreAntiRagdoll()
        for hum in pairs(SavedRagdollHumanoids) do
            if typeof(hum) == "Instance" and hum.Parent then
                pcall(hum.SetStateEnabled, hum, Enum.HumanoidStateType.Ragdoll, true)
                pcall(hum.SetStateEnabled, hum, Enum.HumanoidStateType.FallingDown, true)
                pcall(hum.SetStateEnabled, hum, Enum.HumanoidStateType.Physics, true)
                pcall(hum.SetStateEnabled, hum, Enum.HumanoidStateType.Jumping, true)
            end
            SavedRagdollHumanoids[hum] = nil
        end
        restoreAntiRagdollCarParts()
    end

    local function applyAntiRagdollStep(char, hum, root)
        if not Config.AntiRagdoll then
            if next(SavedRagdollHumanoids) ~= nil or next(H4MExt.SavedAntiRagdollCarParts) ~= nil then
                restoreAntiRagdoll()
            end
            return
        end
        if not (char and hum and hum.Health > 0) then
            return
        end

        SavedRagdollHumanoids[hum] = true
        pcall(hum.SetStateEnabled, hum, Enum.HumanoidStateType.Ragdoll, false)
        pcall(hum.SetStateEnabled, hum, Enum.HumanoidStateType.FallingDown, false)
        pcall(hum.SetStateEnabled, hum, Enum.HumanoidStateType.Physics, false)
        pcall(hum.SetStateEnabled, hum, Enum.HumanoidStateType.GettingUp, true)
        pcall(hum.SetStateEnabled, hum, Enum.HumanoidStateType.Jumping, true)

        syncAntiCarHitCollision(char, hum, root)

        if not hum.SeatPart and not Config.PlayerFlyEnabled and hum.PlatformStand then
            hum.PlatformStand = false
        end

        local rrState = char:GetAttribute("RRState")
        if not hum.SeatPart and rrState ~= "Arrested" and rrState ~= "Dead" then
            local st = hum:GetState()
            if st == Enum.HumanoidStateType.Ragdoll
                or st == Enum.HumanoidStateType.FallingDown
                or st == Enum.HumanoidStateType.Physics
                or st == Enum.HumanoidStateType.PlatformStanding then
                pcall(hum.ChangeState, hum, Enum.HumanoidStateType.Running)
            end
            if not Config.SpinbotEnabled and not hum.AutoRotate then
                hum.AutoRotate = true
            end

            for _, desc in ipairs(char:GetDescendants()) do
                if desc:IsA("Motor6D") and not desc.Enabled then
                    desc.Enabled = true
                elseif desc:IsA("BallSocketConstraint") then
                    pcall(function() desc:Destroy() end)
                elseif (desc:IsA("BodyVelocity") or desc:IsA("BodyForce") or desc:IsA("BodyAngularVelocity")
                    or desc:IsA("LinearVelocity") or desc:IsA("AngularVelocity"))
                    and string.sub(desc.Name, 1, 4) ~= "H4M_" then
                    pcall(function() desc:Destroy() end)
                end
            end

            local animator = hum:FindFirstChildOfClass("Animator") or hum
            if animator then
                for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                    local animName = string.lower(tr.Name or "")
                    if string.find(animName, "knock", 1, true)
                        or string.find(animName, "tumble", 1, true)
                        or string.find(animName, "ragdoll", 1, true)
                        or string.find(animName, "fall", 1, true) then
                        pcall(function() tr:Stop(0) end)
                    end
                end
            end

            if root and root:IsA("BasePart") then
                if root.CFrame.UpVector.Y < 0.75 then
                    local _, yaw, _ = root.CFrame:ToEulerAnglesYXZ()
                    root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, yaw, 0)
                    root.AssemblyAngularVelocity = Vector3.zero
                elseif root.AssemblyAngularVelocity.Magnitude > 4 then
                    root.AssemblyAngularVelocity = Vector3.zero
                end
                if (rrState == "Tumble" or rrState == "Knocked") and not Config.PlayerFlyEnabled then
                    local v = root.AssemblyLinearVelocity
                    if Vector3.new(v.X, 0, v.Z).Magnitude > (hum.WalkSpeed + 12) then
                        root.AssemblyLinearVelocity = Vector3.new(0, math.min(v.Y, 0), 0)
                    end
                end
            end

            if (rrState == "Tumble" or rrState == "Knocked") and (os.clock() - lastUpSignalAt) >= 0.08 then
                lastUpSignalAt = os.clock()
                local charFolder = ReplicatedStorage:FindFirstChild("RobRushCharacter")
                local charEv = charFolder and charFolder:FindFirstChild("CharacterEvent")
                if charEv and charEv:IsA("RemoteEvent") then
                    pcall(charEv.FireServer, charEv, "up")
                end
            end
        end
    end

    --// Anti-AC World-Obstacle Noclip (never mutates character CanCollide, keeps floor solid)
    local function applyNoclipToModel(model)
        for _, desc in ipairs(model:GetDescendants()) do
            if desc:IsA("BasePart") then
                if SavedCanCollide[desc] == nil then
                    SavedCanCollide[desc] = desc.CanCollide
                end
                if desc.CanCollide then
                    desc.CanCollide = false
                end
            end
        end
    end

    local function restoreNoclipForModel(model)
        if not model then
            return
        end
        for _, desc in ipairs(model:GetDescendants()) do
            if desc:IsA("BasePart") and SavedCanCollide[desc] ~= nil then
                pcall(function() desc.CanCollide = SavedCanCollide[desc] end)
                SavedCanCollide[desc] = nil
            end
        end
    end

    local function restoreAllWorldNoclip()
        for part, orig in pairs(H4MExt.SavedWorldCanCollide) do
            if typeof(part) == "Instance" and part.Parent then
                pcall(function() part.CanCollide = orig end)
            end
            H4MExt.SavedWorldCanCollide[part] = nil
        end
    end

    local noclipOverlapParams = OverlapParams.new()
    noclipOverlapParams.FilterType = Enum.RaycastFilterType.Exclude
    noclipOverlapParams.MaxParts = 64

    local function applyWorldObstacleNoclip(char, root, carModel)
        local filter = { char }
        if carModel then
            table.insert(filter, carModel)
        end
        noclipOverlapParams.FilterDescendantsInstances = filter

        local boxCF = CFrame.new(root.Position + Vector3.new(0, 0.9, 0))
        local boxSize = Vector3.new(5.5, 4.6, 5.5)
        local nearby = workspace:GetPartBoundsInBox(boxCF, boxSize, noclipOverlapParams)
        local activeSet = {}
        local floorCutoffY = root.Position.Y - 2.35

        for _, part in ipairs(nearby) do
            if part:IsA("BasePart") and not part:IsA("Terrain") then
                local topY = part.Position.Y + (part.Size.Y * 0.5)
                -- Keep floor/ground beneath feet solid unless player is actively moving down or flying
                if topY > floorCutoffY or Config.PlayerFlyEnabled then
                    if H4MExt.SavedWorldCanCollide[part] ~= nil or part.CanCollide then
                        activeSet[part] = true
                        if H4MExt.SavedWorldCanCollide[part] == nil then
                            H4MExt.SavedWorldCanCollide[part] = part.CanCollide
                        end
                        if part.CanCollide then
                            part.CanCollide = false
                        end
                    end
                end
            end
        end

        for part, orig in pairs(H4MExt.SavedWorldCanCollide) do
            if not activeSet[part] then
                if typeof(part) == "Instance" and part.Parent then
                    pcall(function() part.CanCollide = orig end)
                end
                H4MExt.SavedWorldCanCollide[part] = nil
            end
        end
    end

    local function enforceNoclipStep()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        applyAntiRagdollStep(char, hum, root)

        local carModel = getSeatedCar(char)
        local shouldNoclipChar = Config.NoclipEnabled or (Config.AutoRobEnabled and Config.TravelMode ~= "Safe Path")
        local shouldNoclipCar = Config.CarNoclipEnabled
            or (Config.CarFlyEnabled and Config.CarFlyAutoNoclip)

        if ActiveNoclipChar then
            restoreNoclipForModel(ActiveNoclipChar)
            ActiveNoclipChar = nil
        end
        if ActiveNoclipCar and (ActiveNoclipCar ~= carModel or not shouldNoclipCar) then
            restoreNoclipForModel(ActiveNoclipCar)
            ActiveNoclipCar = nil
        end

        if shouldNoclipChar and char and root then
            applyWorldObstacleNoclip(char, root, carModel)
        elseif next(H4MExt.SavedWorldCanCollide) ~= nil then
            restoreAllWorldNoclip()
        end

        if shouldNoclipCar and carModel then
            ActiveNoclipCar = carModel
            applyNoclipToModel(carModel)
        end
    end

    track(RunService.Stepped:Connect(enforceNoclipStep))
    if RunService.PreSimulation then
        track(RunService.PreSimulation:Connect(enforceNoclipStep))
    end

    --// Car Fly + Walk Noclip Bypass + Hitbox Expander + Movement + Prompt/Banner Sync
    local function stopCarFly()
        if FlyState.bv then pcall(function() FlyState.bv:Destroy() end) end
        if FlyState.bg then pcall(function() FlyState.bg:Destroy() end) end
        if FlyState.vectorForce and FlyState.savedForceEnabled ~= nil then
            pcall(function() FlyState.vectorForce.Enabled = FlyState.savedForceEnabled end)
        end
        if FlyState.root then
            pcall(function() FlyState.root.AssemblyAngularVelocity = Vector3.zero end)
        end
        FlyState = {}
    end

    local function stopPlayerFly()
        if PlayerFlyState.bv then pcall(function() PlayerFlyState.bv:Destroy() end) end
        if PlayerFlyState.bg then pcall(function() PlayerFlyState.bg:Destroy() end) end
        if PlayerFlyState.hum and PlayerFlyState.hum.Parent then
            pcall(function() PlayerFlyState.hum.PlatformStand = false end)
        end
        PlayerFlyState = {}
    end

    local function destroyH4MExt.GroundFollowPlatform()
        if H4MExt.GroundFollowPlatform then
            pcall(function() H4MExt.GroundFollowPlatform:Destroy() end)
            GroundFollowPlatform = nil
        end
        GroundFollowLastY = nil
    end

    local groundFollowRayParams = RaycastParams.new()
    groundFollowRayParams.FilterType = Enum.RaycastFilterType.Exclude
    groundFollowRayParams.IgnoreWater = false

    local function updateH4MExt.GroundFollowPlatform(char, hum, root, dt)
        if not Config.GroundFollowEnabled or not (char and hum and root) or hum.Health <= 0 or hum.SeatPart or Config.PlayerFlyEnabled then
            if H4MExt.GroundFollowPlatform then
                destroyH4MExt.GroundFollowPlatform()
            end
            return
        end

        local justCreated = false
        if not (H4MExt.GroundFollowPlatform and H4MExt.GroundFollowPlatform.Parent) then
            GroundFollowPlatform = Instance.new("Part")
            H4MExt.GroundFollowPlatform.Name = "H4M_H4MExt.GroundFollowPlatform"
            H4MExt.GroundFollowPlatform.Anchored = true
            H4MExt.GroundFollowPlatform.CanCollide = true
            H4MExt.GroundFollowPlatform.CanTouch = false
            H4MExt.GroundFollowPlatform.CanQuery = false
            H4MExt.GroundFollowPlatform.Size = Vector3.new(10, 1, 10)
            H4MExt.GroundFollowPlatform.Material = Enum.Material.ForceField
            H4MExt.GroundFollowPlatform.Color = Theme.AccentPurple
            H4MExt.GroundFollowPlatform.CastShadow = false
            H4MExt.GroundFollowPlatform.Parent = workspace
            justCreated = true
        end

        H4MExt.GroundFollowPlatform.Transparency = Config.GroundFollowShowPlatform and 0.62 or 1

        local filter = { char, H4MExt.GroundFollowPlatform }
        groundFollowRayParams.FilterDescendantsInstances = filter
        local rayOrigin = root.Position + Vector3.new(0, 2.5, 0)
        local result = workspace:Raycast(rayOrigin, Vector3.new(0, -180, 0), groundFollowRayParams)

        local groundY
        if result then
            groundY = result.Position.Y
        else
            groundY = root.Position.Y - 3 - Config.GroundFollowHeight
        end

        local floatHeight = math.clamp(tonumber(Config.GroundFollowHeight) or 3.5, 0.5, 30)
        local desiredTopY = groundY + floatHeight

        if justCreated or not H4MExt.GroundFollowLastY then
            GroundFollowLastY = desiredTopY
            if root.Position.Y < desiredTopY + 2.8 then
                root.CFrame = CFrame.new(root.Position.X, desiredTopY + 3.2, root.Position.Z) * (root.CFrame - root.CFrame.Position)
            end
        else
            local alpha = math.clamp((dt or 0.016) * 14, 0.12, 1)
            if desiredTopY > H4MExt.GroundFollowLastY then
                GroundFollowLastY = H4MExt.GroundFollowLastY + (desiredTopY - H4MExt.GroundFollowLastY) * math.clamp(alpha * 1.4, 0.2, 1)
            else
                GroundFollowLastY = H4MExt.GroundFollowLastY + (desiredTopY - H4MExt.GroundFollowLastY) * alpha
            end
        end

        H4MExt.GroundFollowPlatform.CFrame = CFrame.new(root.Position.X, H4MExt.GroundFollowLastY - 0.5, root.Position.Z)
    end

    local function getCameraMoveVector()
        local cam = workspace.CurrentCamera
        if not cam or UserInputService:GetFocusedTextBox() then
            return Vector3.zero, cam
        end
        local camCF = cam.CFrame
        local move = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.C) then
            move -= Vector3.new(0, 1, 0)
        end
        return move, cam
    end

    local lastAutoAlarmAt = 0
    local lastAutoGearAt = 0
    track(RunService.Heartbeat:Connect(function(dt)
        updateCursorLock()

        local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        -- Suppress RRACGuardBanner if enabled
        if Config.HideACBanner and pg then
            local banner = pg:FindFirstChild("RRACGuardBanner")
            if banner and banner.Enabled then
                banner.Enabled = false
            end
        end

        -- Anti-Flashbang & Death Blur
        if Config.AntiFlashbang then
            if pg then
                local flash = pg:FindFirstChild("RRFlash")
                if flash and flash.Enabled then
                    flash.Enabled = false
                end
            end
            local dBlur = Lighting:FindFirstChild("RRDeathBlur")
            if dBlur and dBlur:IsA("BlurEffect") and dBlur.Enabled then
                dBlur.Enabled = false
            end
            local dGrey = Lighting:FindFirstChild("RRDeathGrey")
            if dGrey and dGrey:IsA("ColorCorrectionEffect") and dGrey.Enabled then
                dGrey.Enabled = false
            end
        elseif pg then
            local flash = pg:FindFirstChild("RRFlash")
            if flash and not flash.Enabled then
                flash.Enabled = true
            end
        end

        -- Auto-Escape on Low HP
        if Config.AutoEscapeEnabled and (os.clock() - H4MExt.lastEscapeAt) >= 4.0 then
            local ch = LocalPlayer.Character
            local hm = ch and ch:FindFirstChildOfClass("Humanoid")
            if hm and hm.Health > 0 and hm.Health <= Config.AutoEscapeHp then
                lastEscapeAt = os.clock()
                H4MExt.triggerPanicEscape(nil, false)
            end
        end

        -- Auto Heal & Auto Armor Plate
        if (Config.AutoHealEnabled or Config.AutoArmorEnabled) and (os.clock() - lastAutoGearAt) >= 3.5 then
            local ch = LocalPlayer.Character
            local hm = ch and ch:FindFirstChildOfClass("Humanoid")
            if hm and hm.Health > 0 and not hm.SeatPart then
                if Config.AutoHealEnabled and hm.Health <= Config.AutoHealHp then
                    if findAndUseGearKind("medicine", true) then
                        lastAutoGearAt = os.clock()
                    end
                elseif Config.AutoArmorEnabled then
                    local curArmor = tonumber(LocalPlayer:GetAttribute("RRArmor")) or 0
                    local maxArmor = tonumber(LocalPlayer:GetAttribute("RRArmorMax")) or 0
                    if maxArmor > 0 and curArmor < maxArmor then
                        if findAndUseGearKind("plate", true) then
                            lastAutoGearAt = os.clock()
                        end
                    end
                end
            end
        end

        -- Hitbox Expander
        local localRole = getPlayerRole(LocalPlayer)
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local role = getPlayerRole(player)
                local validTarget = not (Config.AimPartyCheck and isSameParty(player))
                    and isRoleAllowedForAim(role)
                    and (not Config.AimTeamCheck or role ~= localRole)
                local part = player.Character:FindFirstChild("HumanoidRootPart")
                if part and part:IsA("BasePart") then
                    if Config.HitboxExpander and validTarget then
                        if not SavedHitboxes[part] then
                            SavedHitboxes[part] = { Size = part.Size, Transparency = part.Transparency }
                        end
                        part.Size = Vector3.new(Config.HitboxSize, Config.HitboxSize, Config.HitboxSize)
                        part.Transparency = 0.7
                        part.CanCollide = false
                    elseif SavedHitboxes[part] then
                        part.Size = SavedHitboxes[part].Size
                        part.Transparency = SavedHitboxes[part].Transparency
                        SavedHitboxes[part] = nil
                    end
                end
            end
        end

        -- Instant ProximityPrompt
        if Config.InstantPrompt then
            for _, desc in ipairs(workspace:GetDescendants()) do
                if desc:IsA("ProximityPrompt") and desc.HoldDuration > 0 then
                    if SavedPromptHold[desc] == nil then
                        SavedPromptHold[desc] = desc.HoldDuration
                    end
                    desc.HoldDuration = 0
                end
            end
        else
            for pr, orig in pairs(SavedPromptHold) do
                if typeof(pr) == "Instance" and pr.Parent then
                    pcall(function() pr.HoldDuration = orig end)
                end
                SavedPromptHold[pr] = nil
            end
        end

        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")

        applyAntiRagdollStep(char, hum, root)

        if hum then
            if Config.WalkSpeedEnabled then
                hum.WalkSpeed = Config.WalkSpeedValue
            end
            if Config.JumpPowerEnabled then
                hum.UseJumpPower = true
                hum.JumpPower = Config.JumpPowerValue
            end
            if Config.UnlockClimbing then
                pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Climbing, true) end)
            end
        end

        -- Auto-disable nearby alarm boxes
        if Config.AutoDisableAlarms and root and (os.clock() - lastAutoAlarmAt) >= 0.4 then
            lastAutoAlarmAt = os.clock()
            breakNearbyAlarms(16, true)
        end

        -- Auto-open nearby doors when noclipping
        if Config.NoclipEnabled and Config.AutoOpenDoors and root then
            openNearbyDoors(root.Position, 12)
        end

        -- Platform / Ground Follow (Float Walk)
        updateH4MExt.GroundFollowPlatform(char, hum, root, dt)

        -- On-Foot Player Fly
        if Config.PlayerFlyEnabled and root and hum and not hum.SeatPart and not Config.AutoRobEnabled then
            if PlayerFlyState.root ~= root then
                stopPlayerFly()
                local bv = create("BodyVelocity", {
                    Name = "H4M_PlayerFlyVel",
                    MaxForce = Vector3.new(1e6, 1e6, 1e6),
                    P = 12000,
                    Velocity = Vector3.zero,
                }, root)
                local bg = create("BodyGyro", {
                    Name = "H4M_PlayerFlyGyro",
                    MaxTorque = Vector3.new(1e6, 1e6, 1e6),
                    P = 15000,
                    D = 500,
                    CFrame = root.CFrame,
                }, root)
                hum.PlatformStand = true
                PlayerFlyState = { root = root, hum = hum, bv = bv, bg = bg }
            end
            local move, cam = getCameraMoveVector()
            local speed = Config.PlayerFlySpeed
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                speed = speed * 1.6
            end
            PlayerFlyState.bv.Velocity = (move.Magnitude > 0.01) and (move.Unit * speed) or Vector3.new(0, 0.2, 0)
            if cam then
                local flatLook = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
                if flatLook.Magnitude > 0.01 then
                    PlayerFlyState.bg.CFrame = CFrame.lookAt(Vector3.zero, flatLook.Unit)
                end
            end
        elseif PlayerFlyState.root then
            stopPlayerFly()
        end

        -- Phase Step / Bypass Movement (AC-safe velocity without CFrame teleport stacking)
        if Config.NoclipEnabled and (Config.NoclipMode == "Phase Step" or Config.NoclipMode == "Bypass") and root and hum and not hum.SeatPart and not Config.AutoRobEnabled and not Config.PlayerFlyEnabled then
            local move, cam = getCameraMoveVector()
            if cam then
                if move.Magnitude > 0.01 then
                    local maxSafe = Config.NoclipMode == "Phase Step" and 22 or 26
                    local speed = math.min(Config.NoclipBypassSpeed, maxSafe)
                    local flatMove = Vector3.new(move.X, 0, move.Z)
                    local dir = (flatMove.Magnitude > 0.01) and flatMove.Unit or move.Unit
                    local curY = root.AssemblyLinearVelocity.Y
                    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                        curY = math.max(curY, 18)
                    end
                    root.AssemblyLinearVelocity = Vector3.new(dir.X * speed, curY, dir.Z * speed)
                end
            end
        end

        local carModel, seat = getSeatedCar(char)
        syncCarUpgrades(carModel or findOwnedCar())

        if not Config.CarFlyEnabled then
            if FlyState.root then
                stopCarFly()
            end
            return
        end

        if not (carModel and seat) then
            if FlyState.root then
                stopCarFly()
            end
            return
        end

        local carRoot = carModel:FindFirstChild("Chassis") or carModel.PrimaryPart or seat
        if not carRoot then
            return
        end

        if FlyState.root ~= carRoot then
            stopCarFly()
            local vf = carRoot:FindFirstChild("Force")
            local savedForce = nil
            if vf and vf:IsA("VectorForce") then
                savedForce = vf.Enabled
                vf.Enabled = false
            end

            local bv = create("BodyVelocity", {
                Name = "H4M_CarFlyVel",
                MaxForce = Vector3.new(1e7, 1e7, 1e7),
                P = 15000,
                Velocity = Vector3.zero,
            }, carRoot)

            local bg = create("BodyGyro", {
                Name = "H4M_CarFlyGyro",
                MaxTorque = Vector3.new(1e7, 1e7, 1e7),
                P = 18000,
                D = 600,
                CFrame = carRoot.CFrame,
            }, carRoot)

            FlyState = {
                carModel = carModel,
                root = carRoot,
                bv = bv,
                bg = bg,
                vectorForce = vf,
                savedForceEnabled = savedForce,
            }
        end

        local move, cam = getCameraMoveVector()
        if not cam then
            return
        end
        local camCF = cam.CFrame

        local speed = Config.CarFlySpeed
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
            speed = speed * 1.8
        end
        FlyState.bv.Velocity = (move.Magnitude > 0) and (move.Unit * speed) or Vector3.zero

        local flatLook = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
        if flatLook.Magnitude > 0.01 then
            FlyState.bg.CFrame = CFrame.lookAt(Vector3.zero, flatLook.Unit)
        end
    end))

    --// Auto Rob Worker Thread
    local function setRobStatus(msg)
        if RobStatusLabel and RobStatusLabel.Parent then
            RobStatusLabel.Text = "Status: " .. msg
        end
    end

    local function triggerPrompt(prompt)
        if not (prompt and prompt.Parent and prompt.Enabled) then
            return
        end
        if typeof(fireproximityprompt) == "function" then
            pcall(fireproximityprompt, prompt)
        else
            pcall(function()
                prompt:InputHoldBegin()
                task.wait((prompt.HoldDuration or 0) + 0.12)
                prompt:InputHoldEnd()
            end)
        end
    end

    local function findNearestRobTarget()
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then
            return nil, nil, nil
        end

        local bestPrompt, bestPos, bestLabel, bestDist = nil, nil, nil, math.huge

        local function considerPrompt(prompt, labelPrefix)
            if prompt and prompt:IsA("ProximityPrompt") and prompt.Enabled and prompt.Parent then
                local pos = nil
                if prompt.Parent:IsA("Attachment") then
                    pos = prompt.Parent.WorldPosition
                elseif prompt.Parent:IsA("BasePart") then
                    pos = prompt.Parent.Position
                else
                    pos = getWorldPos(prompt.Parent)
                end
                if pos then
                    local d = (pos - root.Position).Magnitude
                    if d < bestDist then
                        bestDist = d
                        bestPrompt = prompt
                        bestPos = pos
                        bestLabel = labelPrefix .. ": " .. (prompt.ActionText ~= "" and prompt.ActionText or prompt.Parent.Name)
                    end
                end
            end
        end

        if Config.RobRewardChest and LocalPlayer:GetAttribute("RRSocialReward") ~= 1 then
            local chest = workspace:FindFirstChild("RRRewardChest")
            if chest then
                considerPrompt(chest:FindFirstChildWhichIsA("ProximityPrompt", true), "Chest")
            end
        end

        if Config.RobLootNodes then
            for _, node in ipairs(CollectionService:GetTagged("RRLootNode")) do
                considerPrompt(node:FindFirstChildWhichIsA("ProximityPrompt", true), "Loot")
            end
        end

        if Config.RobVaults then
            for _, v in ipairs(CollectionService:GetTagged("RRVault")) do
                considerPrompt(v:FindFirstChildWhichIsA("ProximityPrompt", true), "Vault")
            end
            for _, b in ipairs(CollectionService:GetTagged("RRBreakable")) do
                considerPrompt(b:FindFirstChildWhichIsA("ProximityPrompt", true), "Break")
            end
        end

        if Config.RobCargoBags then
            local deathBags = workspace:FindFirstChild("RRDeathBags")
            if deathBags then
                for _, bag in ipairs(deathBags:GetChildren()) do
                    considerPrompt(bag:FindFirstChildWhichIsA("ProximityPrompt", true), "DeathBag")
                end
            end
            local cargo = workspace:FindFirstChild("RRCargo")
            if cargo then
                for _, item in ipairs(cargo:GetChildren()) do
                    if item.Name ~= "SmugglersVan" and item.Name ~= "VanUse" then
                        considerPrompt(item:FindFirstChildWhichIsA("ProximityPrompt", true), "Cargo")
                    end
                end
            end
        end

        if Config.RobPickups then
            for _, p in ipairs(CollectionService:GetTagged("RRPickup")) do
                local pr = p:FindFirstChildWhichIsA("ProximityPrompt", true)
                    or (p.Parent and p.Parent:FindFirstChildWhichIsA("ProximityPrompt", true))
                considerPrompt(pr, "Pickup")
            end
        end

        return bestPrompt, bestPos, bestLabel
    end

    task.spawn(function()
        local lastAutoSellFailAt = 0
        while ScriptAlive do
            if Config.AutoSellLoot and (os.clock() - lastAutoSellFailAt) >= 3 then
                local slots = getSellableSlots(Config.SellMode)
                if #slots > 0 then
                    setRobStatus("Auto Selling " .. #slots .. " loot items...")
                    if not sellAllLoot(true) then
                        lastAutoSellFailAt = os.clock()
                    end
                end
            end

            if Config.AutoCollectMoney then
                collectAllMoney(true)
            end

            if Config.AutoRobEnabled then
                if Config.RobMoneyDesk then
                    local lsHome = ReplicatedStorage:FindFirstChild("LS_Home")
                    local dirty = tonumber(LocalPlayer:GetAttribute("RRDirtyCash")) or 0
                    if lsHome and lsHome:IsA("RemoteEvent") then
                        local deskRaw = LocalPlayer:GetAttribute("LSDesk")
                        local okDec, deskData = pcall(HttpService.JSONDecode, HttpService, tostring(deskRaw or "{}"))
                        if okDec and type(deskData) == "table" then
                            if (deskData.c or 0) > 0 then
                                setRobStatus("Cleaning cash ($" .. tostring(deskData.c) .. ")")
                                lsHome:FireServer("desk_take", deskData.c)
                            elseif dirty > 0 and not deskData.on then
                                lsHome:FireServer("desk_load")
                                task.wait(0.2)
                                lsHome:FireServer("desk_start", true)
                            end
                        end
                    end
                end

                local prompt, pos, label = findNearestRobTarget()
                if prompt and pos then
                    setRobStatus(label or "Walking to target")
                    if travelToCFrame(CFrame.new(pos + Vector3.new(0, 2.5, 0)), true) then
                        setRobStatus("Robbing...")
                        triggerPrompt(prompt)
                        task.wait(0.35)
                    end
                else
                    setRobStatus("Scanning for active loot...")
                    task.wait(0.75)
                end
            else
                setRobStatus("Idle")
                task.wait(0.35)
            end
        end
    end)

    RunService:BindToRenderStep("H4MHubCursor", Enum.RenderPriority.Last.Value + 100, updateCursorLock)
    updateCursorLock()

    track(Players.PlayerAdded:Connect(function()
        if RefreshPlayerListFn then
            task.defer(RefreshPlayerListFn)
        end
    end))

    track(Players.PlayerRemoving:Connect(function(player)
        destroyEspEntry(player)
        if SpectatingPlayer == player then
            stopSpectate(true)
        end
        if SelectedTargetPlayer == player then
            SelectedTargetPlayer = nil
        end
        if H4MExt.LockedTargetPlayer == player then
            LockedTargetPlayer = nil
        end
        if RefreshPlayerListFn then
            task.defer(RefreshPlayerListFn)
        end
    end))
end

--// Cleanup Registrar
env.__H4MHubCleanup = function()
    ScriptAlive = false
    LockedTargetPlayer = nil
    pcall(stopSpinbot)
    pcall(function() RunService:UnbindFromRenderStep("H4MHubAimbotCam") end)
    pcall(function() RunService:UnbindFromRenderStep("H4MHubAimbot") end)
    pcall(function() RunService:UnbindFromRenderStep("H4MHubCursor") end)
    pcall(function() UserInputService.OverrideMouseIconBehavior = Enum.OverrideMouseIconBehavior.None end)
    if OriginalNamecall and typeof(hookmetamethod) == "function" then
        pcall(hookmetamethod, game, "__namecall", OriginalNamecall)
        OriginalNamecall = nil
    end
    if GunFeelModule then
        if OriginalComputeShot then
            pcall(function() GunFeelModule.computeShot = OriginalComputeShot end)
        end
        if OriginalRecoilStep then
            pcall(function() GunFeelModule.recoilStep = OriginalRecoilStep end)
        end
    end
    if WeaponsConfigModule then
        for key, orig in pairs(SavedGunStats) do
            local val = WeaponsConfigModule[key]
            if type(val) == "table" then
                val.rpm = orig.rpm
                val.reloadTime = orig.reloadTime
                val.recoil = orig.recoil
                val.spreadHip = orig.spreadHip
                val.spreadAim = orig.spreadAim
                val.mode = orig.mode
                val.range = orig.range
                if type(val.spread) == "table" and orig.spread then
                    val.spread.perShot = orig.spread.perShot
                    val.spread.attack = orig.spread.attack
                    if type(val.spread.hip) == "table" and orig.spread.hip then
                        val.spread.hip[1], val.spread.hip[2] = orig.spread.hip[1], orig.spread.hip[2]
                    end
                    if type(val.spread.aim) == "table" and orig.spread.aim then
                        val.spread.aim[1], val.spread.aim[2] = orig.spread.aim[1], orig.spread.aim[2]
                    end
                    if type(val.spread.move) == "table" and orig.spread.move then
                        val.spread.move[1], val.spread.move[2] = orig.spread.move[1], orig.spread.move[2]
                    end
                    if type(val.spread.air) == "table" and orig.spread.air then
                        val.spread.air[1], val.spread.air[2] = orig.spread.air[1], orig.spread.air[2]
                    end
                end
                if type(val.cam) == "table" and orig.cam then
                    val.cam.roll = orig.cam.roll
                    val.cam.rollDisp = orig.cam.rollDisp
                    val.cam.fov = orig.cam.fov
                end
                if type(val.rr) == "table" and orig.rr then
                    val.rr.cd = orig.rr.cd
                    val.rr.auto = orig.rr.auto
                    if type(val.rr.dmg) == "table" and orig.rr.dmgRange then
                        val.rr.dmg.range = orig.rr.dmgRange
                    end
                    if type(val.rr.spread) == "table" and orig.rr.spread then
                        val.rr.spread.inc = orig.rr.spread.inc
                        for _, sKey in ipairs({ "ss", "sc", "ms", "mc", "air", "aim" }) do
                            if type(val.rr.spread[sKey]) == "table" and orig.rr.spread[sKey] then
                                val.rr.spread[sKey][1], val.rr.spread[sKey][2] = orig.rr.spread[sKey][1], orig.rr.spread[sKey][2]
                            end
                        end
                    end
                    if type(val.rr.recoil) == "table" and orig.rr.recoil then
                        val.rr.recoil.bullet = orig.rr.recoil.bullet
                        val.rr.recoil.cum = orig.rr.recoil.cum
                        val.rr.recoil.boundY = orig.rr.recoil.boundY
                        if type(val.rr.recoil.off) == "table" and orig.rr.recoil.off then
                            for idx, vOff in ipairs(orig.rr.recoil.off) do
                                val.rr.recoil.off[idx] = vOff
                            end
                        end
                    end
                    if type(val.rr.cam) == "table" and orig.rr.cam then
                        val.rr.cam.roll = orig.rr.cam.roll
                        val.rr.cam.disp = orig.rr.cam.disp
                        val.rr.cam.fov = orig.rr.cam.fov
                    end
                end
            end
        end
    end
    if SavedLighting then
        for prop, val in pairs(SavedLighting) do
            pcall(function() Lighting[prop] = val end)
        end
        SavedLighting = nil
    end
    if SavedCamFov ~= nil and workspace.CurrentCamera then
        pcall(function() workspace.CurrentCamera.FieldOfView = SavedCamFov end)
        SavedCamFov = nil
    end
    if SavedCamZoom ~= nil then
        pcall(function() LocalPlayer.CameraMaxZoomDistance = SavedCamZoom end)
        SavedCamZoom = nil
    end
    Config.FpsBoost = false
    syncFpsBoost()
    stopSpectate(true)
    for car in pairs(SavedCarUpgrades) do
        restoreCarUpgrades(car)
    end
    if ActiveTween then
        pcall(function() ActiveTween:Cancel() end)
        ActiveTween = nil
    end
    for _, conn in ipairs(Connections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(Connections)

    if FlyState.bv then pcall(function() FlyState.bv:Destroy() end) end
    if FlyState.bg then pcall(function() FlyState.bg:Destroy() end) end
    if FlyState.vectorForce and FlyState.savedForceEnabled ~= nil then
        pcall(function() FlyState.vectorForce.Enabled = FlyState.savedForceEnabled end)
    end
    FlyState = {}
    if PlayerFlyState.bv then pcall(function() PlayerFlyState.bv:Destroy() end) end
    if PlayerFlyState.bg then pcall(function() PlayerFlyState.bg:Destroy() end) end
    if PlayerFlyState.hum and PlayerFlyState.hum.Parent then
        pcall(function() PlayerFlyState.hum.PlatformStand = false end)
    end
    PlayerFlyState = {}

    for part, orig in pairs(SavedCanCollide) do
        if typeof(part) == "Instance" and part.Parent then
            pcall(function() part.CanCollide = orig end)
        end
    end
    for part, orig in pairs(H4MExt.SavedWorldCanCollide) do
        if typeof(part) == "Instance" and part.Parent then
            pcall(function() part.CanCollide = orig end)
        end
    end
    table.clear(H4MExt.SavedWorldCanCollide)
    for pr, orig in pairs(SavedPromptHold) do
        if typeof(pr) == "Instance" and pr.Parent then
            pcall(function() pr.HoldDuration = orig end)
        end
    end
    for part, orig in pairs(SavedHitboxes) do
        if typeof(part) == "Instance" and part.Parent then
            pcall(function()
                part.Size = orig.Size
                part.Transparency = orig.Transparency
            end)
        end
    end
    table.clear(SavedCanCollide)
    table.clear(SavedPromptHold)
    table.clear(SavedHitboxes)
    ActiveNoclipChar = nil
    ActiveNoclipCar = nil

    for player in pairs(EspCache) do
        destroyEspEntry(player)
    end
    for _, lbl in ipairs(WorldEspPool) do
        pcall(function() lbl:Remove() end)
    end
    table.clear(WorldEspPool)
    for _, line in ipairs(CrosshairLines) do
        pcall(function() line:Remove() end)
    end
    table.clear(CrosshairLines)
    for _, line in ipairs(CrosshairLineOutlines) do
        pcall(function() line:Remove() end)
    end
    table.clear(CrosshairLineOutlines)

    for hum in pairs(SavedRagdollHumanoids) do
        if typeof(hum) == "Instance" and hum.Parent then
            pcall(hum.SetStateEnabled, hum, Enum.HumanoidStateType.Ragdoll, true)
            pcall(hum.SetStateEnabled, hum, Enum.HumanoidStateType.FallingDown, true)
            pcall(hum.SetStateEnabled, hum, Enum.HumanoidStateType.Physics, true)
            pcall(hum.SetStateEnabled, hum, Enum.HumanoidStateType.Jumping, true)
        end
    end
    table.clear(SavedRagdollHumanoids)
    for part, orig in pairs(H4MExt.SavedAntiRagdollCarParts) do
        if typeof(part) == "Instance" and part.Parent then
            pcall(function() part.CanCollide = orig.CanCollide part.CanTouch = orig.CanTouch end)
        end
    end
    table.clear(H4MExt.SavedAntiRagdollCarParts)
    if H4MExt.GroundFollowPlatform then
        pcall(function() H4MExt.GroundFollowPlatform:Destroy() end)
        GroundFollowPlatform = nil
    end
    if CrosshairDot then pcall(function() CrosshairDot:Remove() end) CrosshairDot = nil end
    if CrosshairDotOutline then pcall(function() CrosshairDotOutline:Remove() end) CrosshairDotOutline = nil end
    if FovCircle then pcall(function() FovCircle:Remove() end) FovCircle = nil end
    if TargetDot then pcall(function() TargetDot:Remove() end) TargetDot = nil end
    if ModalGui then pcall(function() ModalGui:Destroy() end) ModalGui = nil end
    if ScreenGui then pcall(function() ScreenGui:Destroy() end) ScreenGui = nil end
    if RayfieldLib and type(RayfieldLib.Destroy) == "function" then
        pcall(RayfieldLib.Destroy, RayfieldLib)
    end
    RayfieldLib = nil
    RayfieldWindow = nil
    env.__H4MHubCleanup = nil
end



buildUI()
if applyVisualSettings then applyVisualSettings() end
installCombatHooks()
if Config.AutoLoadConfig then
    loadConfig(Config.ConfigName, true)
end
applyWeaponMods()
H4MExt.syncSpinbot()
startLoops()
