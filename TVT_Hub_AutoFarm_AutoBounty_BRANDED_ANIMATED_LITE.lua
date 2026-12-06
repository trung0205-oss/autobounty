-- TVT | Auto Farm + Auto Bounty + Water Walk | TVT Edition
---open source
-- TVT Hub Server Control: manual and AutoBounty automatic hops share filters from TVT Hub > Máy chủ.
RunService = game:GetService("RunService")
HttpService = game:GetService("HttpService")
Players = game:GetService("Players")
ReplicatedStorage = game:GetService("ReplicatedStorage")
Workspace = game:GetService("Workspace")
UIS = game:GetService("UserInputService")
LocalPlayer = Players.LocalPlayer
-- Reset transient hop guards when Auto Execute starts this script in a different JobId.
local TVTSessionEnv = (type(getgenv) == "function" and getgenv()) or _G
local TVTCurrentJobId = tostring(game.JobId)
if TVTSessionEnv.TVTHubJobId ~= TVTCurrentJobId then
    TVTSessionEnv.TVTHubJobId = TVTCurrentJobId
    TVTSessionEnv.IsServerHopping = false
    TVTSessionEnv.ShuttingDown = false
    TVTSessionEnv.TVTAutoBountyHubHopPending = nil
end
CONFIG_FILE = "TVT_CONFIG.json"

local World1 = game.PlaceId == 2753915549 or game.PlaceId == 85211729168715
local World2 = game.PlaceId == 4442272183 or game.PlaceId == 79091703265657
local World3 = game.PlaceId == 7449423635 or game.PlaceId == 100117331123089


local ConfigTransient = {
    SelectPly    = true,
    TeleportPly  = true,
    SpectatePlys = true,
}

local Defaults = {
    FastAttackMode          = "Chế độ 2 (dùng khi chế độ 1 không hoạt động)",
    FastAttackMobs          = true,
    FastAttackPlayers       = false,
    GunM1Mobs               = false,
    GunM1Players            = false,
    M1FireInterval          = 0.2,
    FruitM1                 = false,
    VoidFruitM1             = false,
    AutoHaki                = false,
    AutoKen                 = false,
    AutoV3                  = false,
    AutoV4                  = false,
    AutoKillChat             = true,
    AutoFlee                = false,
    AutoFleeHP              = 30,
    RaidChip                = "Flame",
    AutoSoru                = false,
    AutoSoruInterval        = 0.75,

    translateSpeed          = 50,
    translateAccel          = false,
    jumpHeight              = 50,
    jumpEnabled             = false,
    InfiniteJump            = false,
    Fly                     = false,
    FlySpeed                = 50,
    Noclip                  = false,
    BoatNoclip              = false,
    DashLengthEnabled       = false,
    DashLength              = 5,
    DodgeNoCooldown         = false,
    WalkOnWater             = false,
    RemoveWater             = false,

    ESPEnabled              = true,
    ESP_Name                = true,
    ESP_Level               = true,
    ESP_Bounty              = true,
    ESP_Fruit               = true,
    ESP_Distance            = true,
    ESP_HP                  = true,
    ESP_TextSize            = 14,
    ESP_Highlight           = false,
    ESP_HighlightColor      = "FF0000",
    ESP_Layout              = "Cổ điển",
    ESP_Avatar              = false,
    ESP_AvatarSide          = "Bên phải",
    ESP_NameColor           = "FFFF00",
    ESP_LevelColor          = "00FF00",
    ESP_BountyColor         = "FFD700",
    ESP_FruitColor          = "FF69B4",
    ESP_DistanceColor       = "00FFFF",
    ESP_HPColor             = "FF5555",

    currentZoom             = 0,
    RemoveLava              = false,
    RemoveFog               = false,
    ClickJump               = false,
    BringMobs               = false,

    TeleportOffsetX         = 0,
    TeleportOffsetY         = 0,
    TeleportOffsetZ         = 0,
    SelectPly               = "",
    TeleportPly             = false,
    SpectatePlys            = false,
    Lock2                   = false,
    TweenNearest            = false,
    TweenSpeed              = 180,
    LockHotkey              = false,
    LockHotkeyKey           = "H",

    SilentAimM1R            = false,
    SilentAimSkill          = false,
    SilentAimSkills         = {"Z", "X", "C", "V", "F"},
    SilentAimShowFOV        = false,
    SilentAimFOV            = 100,
    SilentAimPart           = "Head",
    SilentAimFOVThickness   = 2,
    SilentAimFOVTransparency = 1,
    SilentAimTargetPlayers  = false,
    SilentAimTargetMobs     = false,
    SilentAimShowLine       = false,
    SilentAimFOVMode        = "Theo con trỏ chuột",
    SilentAimTeamCheck      = false,
    SilentAimExcludePVP     = false,
    SilentAimExcludeSafeZone = false,
    SilentAimMethod         = "Người chơi gần con trỏ chuột nhất",
    SilentAim360            = false,

    ServerRegion            = "Singapore",
    HopPlayerRange          = "1-12",
    HopBountyRange          = "Trên 3 triệu",
    HopMinPlayers           = 1,
    HopMaxPlayers           = 12,
    HopMinBounty            = 3000001,
    HopMaxBounty            = 999999999,
    AutoBountyMaxStaySeconds = 360,
    Theme                   = "Dark",
    TVTAutoFarmMode     = "Theo nhiệm vụ đang nhận",
    TVTAutoFarmHeight   = 22,
    TVTAutoFarmHaki     = true,
}

for key, defaultValue in pairs(Defaults) do
    if _G[key] == nil then
        _G[key] = defaultValue
    end
end

-- TVT | Thông báo chat khi bounty tăng (mỗi lần hạ người chơi được ghi nhận)
do
    local Env = (type(getgenv) == "function" and getgenv()) or _G
    local jobId = tostring(game.JobId)
    if Env.TVTKillChatJobId ~= jobId then
        Env.TVTKillChatJobId = jobId
        Env.TVTKillChatWatcher = nil
    end

    -- Local-only TVT notice when Bounty/Honor increases.
    -- This deliberately does not send public chat messages or work around Roblox chat filters.
    local function ShowTVTKillNotice()
        local message = "buy auto ib tt tatrung25011"
        local ok = pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "TVT | Có kill",
                Text = message,
                Duration = 5
            })
        end)
        if not ok then
            pcall(function()
                warn("[TVT] " .. message)
            end)
        end
        return ok
    end

    if not Env.TVTKillChatWatcher then
        Env.TVTKillChatWatcher = true
        task.spawn(function()
            local leaderstats = LocalPlayer:WaitForChild("leaderstats", 45)
            local bounty = leaderstats and leaderstats:WaitForChild("Bounty/Honor", 20)
            if not bounty then
                Env.TVTKillChatWatcher = nil
                return
            end

            local current = tonumber(bounty.Value)
            if current == nil then
                Env.TVTKillChatWatcher = nil
                return
            end
            -- Keep last observed bounty across server hops; do not announce on initial load.
            Env.TVTLastBountySeen = current

            local pendingNotices = 0
            local sending = false
            local function QueueKillNotice()
                pendingNotices = pendingNotices + 1
                if sending then return end
                sending = true
                task.spawn(function()
                    while pendingNotices > 0 do
                        pendingNotices -= 1
                        if _G.AutoKillChat == true then
                            ShowTVTKillNotice()
                        end
                        -- Space messages apart to avoid flooding the public chat.
                        task.wait(5)
                    end
                    sending = false
                end)
            end

            bounty:GetPropertyChangedSignal("Value"):Connect(function()
                local latest = tonumber(bounty.Value)
                local previous = tonumber(Env.TVTLastBountySeen)
                if latest == nil then return end
                Env.TVTLastBountySeen = latest
                if previous ~= nil and latest > previous then
                    QueueKillNotice()
                end
            end)
        end)
    end
end

local ConfigKeys = {}
for key in pairs(Defaults) do
    if not ConfigTransient[key] then
        ConfigKeys[#ConfigKeys + 1] = key
    end
end
table.sort(ConfigKeys)

local ConfigDirty = false
local ConfigSaving = false
local ConfigReady = false
local ConfigLoadedData = {}

local function EnsureConfigFolder()
    if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
        local dir = CONFIG_FILE:match("^(.-)/[^/]+$")
        if dir and not isfolder(dir) then
            makefolder(dir)
        end
        return true
    end
    return false
end

local function DeepCopy(value)
    if type(value) ~= "table" then
        return value
    end
    local copy = {}
    for k, v in pairs(value) do
        copy[k] = DeepCopy(v)
    end
    return copy
end

local function CollectConfig()
    local data = {}
    for _, key in ipairs(ConfigKeys) do
        local value = _G[key]
        if value ~= nil then
            data[key] = DeepCopy(value)
        end
    end
    return data
end

local LegacyConfigValues = {
    ["\230\168\161\229\188\1431"] = "Chế độ 1",
    ["\230\168\161\229\188\1432(\233\131\168\229\136\134\232\180\166\229\143\183\229\164\177\230\149\136\231\148\168)"] = "Chế độ 2 (dùng khi chế độ 1 không hoạt động)",
    ["\231\187\143\229\133\184"] = "Cổ điển",
    ["\232\161\128\230\157\161\230\160\183\229\188\143"] = "Kiểu thanh máu",
    ["\232\161\128\230\157\161"] = "Thanh máu",
    ["\229\164\154\232\161\140"] = "Nhiều dòng",
    ["\229\141\149\232\161\140"] = "Một dòng",
    ["\229\143\140\232\161\140"] = "Hai dòng",
    ["\230\150\185\230\161\134"] = "Khung vuông",
    ["\229\183\166\232\190\185"] = "Bên trái",
    ["\229\143\179\232\190\185"] = "Bên phải",
    ["\232\183\159\233\154\143\233\188\160\230\160\135"] = "Theo con trỏ chuột",
    ["\229\177\143\229\185\149\228\184\173\229\191\131"] = "Giữa màn hình",
    ["\233\188\160\230\160\135\230\156\128\232\191\145\231\154\132\231\142\169\229\174\182"] = "Người chơi gần con trỏ chuột nhất",
    ["\230\156\128\232\191\145\231\154\132\231\142\169\229\174\182"] = "Người chơi gần nhất",
    ["\233\128\137\230\139\169\231\142\169\229\174\182"] = "Người chơi đã chọn",
    ["\229\164\167\228\186\1423m"] = "Trên 3 triệu",
    ["\229\164\167\228\186\1425m"] = "Trên 5 triệu",
    ["\229\164\167\228\186\14210m"] = "Trên 10 triệu",
    ["\229\164\167\228\186\14215m"] = "Trên 15 triệu",
    ["\229\164\167\228\186\14225m"] = "Trên 25 triệu",
    ["\229\164\167\228\186\14235m"] = "Trên 35 triệu",
    ["\229\164\167\228\186\14250m"] = "Trên 50 triệu",
}

local function NormalizeLegacyConfigValue(value)
    if type(value) == "string" then
        return LegacyConfigValues[value] or value
    elseif type(value) == "table" then
        local result = {}
        for k, v in pairs(value) do
            result[k] = NormalizeLegacyConfigValue(v)
        end
        return result
    end
    return value
end

local function ApplyConfigData(data)
    if type(data) ~= "table" then
        return
    end
    for _, key in ipairs(ConfigKeys) do
        if data[key] ~= nil then
            _G[key] = NormalizeLegacyConfigValue(DeepCopy(data[key]))
        end
    end
end

local function SaveConfig(force)
    if ConfigSaving then
        return false
    end
    if not force and not ConfigDirty then
        return false
    end
    if typeof(writefile) ~= "function" then
        return false
    end
    ConfigSaving = true
    local ok = pcall(function()
        EnsureConfigFolder()
        local payload = CollectConfig()
        writefile(CONFIG_FILE, HttpService:JSONEncode(payload))
    end)
    if ok then
        ConfigDirty = false
    end
    ConfigSaving = false
    return ok
end

local function QueueSaveConfig()
    if not ConfigReady then
        return
    end
    ConfigDirty = true
end

local function SaveConfiguration()
    QueueSaveConfig()
end

local function MigrateLegacyKeys(data)
    local migrated = false
    for _, key in ipairs(ConfigKeys) do
        if data[key] == nil then
            local legacy = data["G_" .. key]
            if legacy ~= nil then
                data[key] = legacy
                migrated = true
            end
        end
    end
    if migrated then
        for _, key in ipairs(ConfigKeys) do
            data["G_" .. key] = nil
        end
    end
    return migrated
end

local function MigrateAuraKeys(data)
    local migrated = false
    local function ReadOld(name)
        local v = data[name]
        if v == nil then v = data["G_" .. name] end
        return v
    end
    local function Seed(newKey, value)
        if data[newKey] == nil and value ~= nil then
            data[newKey] = value
            migrated = true
        end
    end

    local oldMobs = ReadOld("AttackMobs")
    local oldPlayers = ReadOld("AttackPlayers")
    local fastMobs, fastPlayers = oldMobs, oldPlayers
    if ReadOld("FastAttack") == false then
        fastMobs, fastPlayers = false, false
    end
    local gunMobs, gunPlayers = oldMobs, oldPlayers
    if ReadOld("DragonGunM1") == false then
        gunMobs, gunPlayers = false, false
    end

    Seed("FastAttackMobs", fastMobs)
    Seed("FastAttackPlayers", fastPlayers)
    Seed("GunM1Mobs", gunMobs)
    Seed("GunM1Players", gunPlayers)
    for _, name in ipairs({ "FastAttack", "AttackMobs", "AttackPlayers", "DragonGunM1" }) do
        if data[name] ~= nil then data[name] = nil migrated = true end
        if data["G_" .. name] ~= nil then data["G_" .. name] = nil migrated = true end
    end
    return migrated
end

local function LoadConfig()
    if typeof(readfile) ~= "function" or typeof(isfile) ~= "function" then
        return false
    end
    local configPath = CONFIG_FILE
    if not isfile(configPath) then
        for _, legacyPath in ipairs({"RJR_NEW_C.json", "TaTrung_NEW_C.json"}) do
            if isfile(legacyPath) then
                configPath = legacyPath
                break
            end
        end
    end
    if not isfile(configPath) then
        return false
    end
    local ok, data = pcall(function()
        return HttpService:JSONDecode(readfile(configPath))
    end)
    if not ok or type(data) ~= "table" then
        return false
    end
    local migrated = false
    -- Migrate the previous TaTrung-prefixed settings into the new TVT namespace.
    for _, key in ipairs(ConfigKeys) do
        if string.sub(key, 1, 3) == "TVT" then
            local oldKey = "TaTrung" .. string.sub(key, 4)
            if data[key] == nil then
                if data[oldKey] ~= nil then
                    data[key] = data[oldKey]
                    data[oldKey] = nil
                    migrated = true
                elseif data["G_" .. oldKey] ~= nil then
                    data["G_" .. key] = data["G_" .. oldKey]
                    data["G_" .. oldKey] = nil
                    migrated = true
                end
            end
        end
    end
    if MigrateLegacyKeys(data) then migrated = true end
    if MigrateAuraKeys(data) then migrated = true end
    if migrated then
        ConfigDirty = true
    end
    ConfigLoadedData = data
    ApplyConfigData(data)
    return true
end

LoadConfig()
-- Safe startup: never attack every nearby player just because an old config had this enabled.
-- AutoBounty's own combat loop remains available and selects its current target.
_G.FastAttackPlayers = false
ConfigDirty = true -- persist the safe default; users may manually enable the toggle later.
-- Restore the original Hub movement baseline; the in-game slider can still adjust it later.
_G.TweenSpeed = 180
_G.AutoSoruInterval = math.clamp(tonumber(_G.AutoSoruInterval) or 0.75, 0.5, 2.5)
ConfigReady = true

task.spawn(function()
    local lastRaw = nil
    while task.wait(1) do
        if not ConfigReady then
            continue
        end
        local ok, raw = pcall(function()
            return HttpService:JSONEncode(CollectConfig())
        end)
        if ok and raw then
            if raw ~= lastRaw then
                lastRaw = raw
                ConfigDirty = true
            end
        end
        if ConfigDirty then
            SaveConfig(true)
        end
    end
end)

-- Toàn bộ nhãn giao diện đã được Việt hóa trực tiếp.
local function L(text)
    return text
end

-- Các giá trị trong danh sách cũng đã được Việt hóa; giữ nguyên giá trị callback.
local function LDropdown(opts)
    return opts
end

_G.FOVMode = _G.SilentAimFOVMode or "Theo con trỏ chuột"
local WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/realkismile/RJRHub/refs/heads/main/UI"))()
local availableThemesCheck = WindUI:GetThemes()
if not availableThemesCheck[_G.Theme] then
    _G.Theme = "Dark"
end
WindUI:SetTheme(_G.Theme)
local Window = WindUI:CreateWindow({
    Title = "TVT Hub | Auto Farm + Auto Bounty",
    Author = "TVT",
    Folder = "TVT_Hub",
    Size = UDim2.fromOffset(640, 520),
    Theme = _G.Theme,
    Font = "ComicNeueAngular",
    HideSearchBar = true,
    OpenButton = {
        Title = "TVT Hub",
        CornerRadius = UDim.new(1, 0),
        StrokeThickness = 3,
        Enabled = true,
        OnlyMobile = false,
        Draggable = true,
        OnlyIcon = false,
        Color = ColorSequence.new(
            Color3.fromHex("#626A78"),
            Color3.fromHex("#E6E8ED")
        ),
    },
    ToggleKey = Enum.KeyCode.G,
})
local TVT = {
    [L("Cộng đồng")]     = Window:Tab({ Title = "Discord" }),
    [L("Tính năng chính")] = Window:Tab({ Title = L("Tính năng chính") }),
    ["TVT | Auto Farm"] = Window:Tab({ Title = "TVT | Auto Farm" }),
    ["TVT | Săn thưởng"] = Window:Tab({ Title = "TVT | Săn thưởng" }),
    [L("Tự động tấn công")] = Window:Tab({ Title = L("Tự động tấn công") }),
    ["ESP"]     = Window:Tab({ Title = "ESP" }),
    [L("Tâm ngắm")]     = Window:Tab({ Title = L("FOV") }),
    [L("Dịch chuyển")]     = Window:Tab({ Title = L("Dịch chuyển") }),
    [L("Khác")]     = Window:Tab({ Title = L("Khác") }),
    [L("Tiện ích")]     = Window:Tab({ Title = L("Tiện ích") }),
    [L("Máy chủ")]   = Window:Tab({ Title = L("Máy chủ") }),
    [L("Cài đặt")]     = Window:Tab({ Title = L("Cài đặt") }),
}
local function ConfigGet(key)
    return _G[key]
end

local function Bind(key, hook)
    return function(value)
        _G[key] = value
        if type(hook) == "function" then
            hook(value)
        elseif type(hook) == "table" then
            if value then
                if hook.Start then hook.Start() end
            else
                if hook.Stop then hook.Stop() end
            end
        end
        SaveConfiguration()
    end
end

local M1_RANGE = 500
local Net = ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Net")
local RegisterAttack = Net:WaitForChild("RE/RegisterAttack")
local RegisterHit = Net:WaitForChild("RE/RegisterHit")
local RemoteSeed = Net:FindFirstChild("seed")
local State = { FoundRemote = nil, FoundRemoteId = nil, LastAttack = 0 }
task.spawn(function()
    local folders = { ReplicatedStorage:FindFirstChild("Util"), ReplicatedStorage:FindFirstChild("Common"), ReplicatedStorage:FindFirstChild("Remotes"), ReplicatedStorage:FindFirstChild("Assets"), ReplicatedStorage:FindFirstChild("FX") }
    local function checkChild(child)
        if child:IsA("RemoteEvent") and child:GetAttribute("Id") then
            State.FoundRemoteId = child:GetAttribute("Id")
            State.FoundRemote = child
        end
    end
    for _, folder in ipairs(folders) do
        if folder then
            for _, child in ipairs(folder:GetChildren()) do checkChild(child) end
            folder.ChildAdded:Connect(checkChild)
        end
    end
end)

local function GetTargets()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return {} end
    local targets = {}
    local myPos = root.Position
    local function collect(container, include)
        if not container or not include then return end
        for _, model in ipairs(container:GetChildren()) do
            if model == char then continue end
            local tRoot = model:FindFirstChild("HumanoidRootPart")
            local tHum = model:FindFirstChildOfClass("Humanoid")
            if tRoot and tHum and tHum.Health > 0 then
                if (tRoot.Position - myPos).Magnitude < M1_RANGE then
                    table.insert(targets, { Model = model, Root = tRoot, Head = model:FindFirstChild("Head") or tRoot })
                end
            end
        end
    end
    collect(workspace:FindFirstChild("Enemies"), _G.FastAttackMobs)
    collect(workspace:FindFirstChild("Characters"), _G.FastAttackPlayers)
    return targets
end
local function PerformAttack(useEncryptedChannel)
    local char = LocalPlayer.Character
    if not char then return end
    local hasTool = char:FindFirstChildOfClass("Tool") or char:FindFirstChild("EquippedWeapon")
    if not hasTool then return end
    local targets = GetTargets()
    if #targets == 0 then return end
    local mainTarget = targets[1]
    local hitList = {}
    for i, target in ipairs(targets) do table.insert(hitList, {target.Model, target.Root}) end
    pcall(function()
        RegisterAttack:FireServer(0)
        RegisterHit:FireServer(mainTarget.Head, hitList)
    end)
    if useEncryptedChannel and State.FoundRemote and State.FoundRemoteId then
        pcall(function()
            local seedValue = RemoteSeed and RemoteSeed:InvokeServer() or 1
            local encryptedId = bit32.bxor(State.FoundRemoteId + 909090, seedValue * 2)
            local rawName = "RE/RegisterHit"
            local timestamp = math.floor(workspace:GetServerTimeNow() / 10 % 10) + 1
            local encryptedName = string.gsub(rawName, ".", function(c) return string.char(bit32.bxor(string.byte(c), timestamp)) end)
            State.FoundRemote:FireServer(encryptedName, encryptedId, mainTarget.Head, hitList)
        end)
    end
end
task.spawn(function()
    while true do
        if not (_G.FastAttackMobs or _G.FastAttackPlayers) then
            task.wait(0.3)
            continue
        end
        local startTime = tick()
        pcall(PerformAttack, _G.FastAttackMode ~= "Chế độ 1")
        local elapsed = tick() - startTime
        task.wait(math.max(0.05 - elapsed, 0.001))
    end
end)
TVT[L("Tự động tấn công")]:Dropdown(LDropdown({
    Title = L("Chế độ đánh nhanh"),
    Values = {"Chế độ 1", "Chế độ 2 (dùng khi chế độ 1 không hoạt động)"},
    Value = ConfigGet("FastAttackMode"),
    Callback = Bind("FastAttackMode")
}))
TVT[L("Tự động tấn công")]:Toggle({
    Title = L("Đánh quái nhanh"),
    Value = ConfigGet("FastAttackMobs"),
    Callback = Bind("FastAttackMobs")
})
TVT[L("Tự động tấn công")]:Toggle({
    Title = L("Đánh người chơi nhanh"),
    Desc = "Mặc định tắt để tránh tự đánh người gần bạn khi vừa vào server. Chỉ bật khi bạn chủ động muốn dùng.",
    Value = ConfigGet("FastAttackPlayers"),
    Callback = Bind("FastAttackPlayers")
})
task.spawn(function()
    local Players = game:GetService("Players")
    local RepStorage = game:GetService("ReplicatedStorage")
    local WS = workspace
    local player = Players.LocalPlayer

    local Net = RepStorage:WaitForChild("Modules"):WaitForChild("Net")
    local ShootGunEvent = Net:WaitForChild("RE/ShootGunEvent")
    local Validator2 = RepStorage:WaitForChild("Remotes"):WaitForChild("Validator2")

    local shootFunc, idx, dragonReady = nil, {}, false
    local LIMB_PARTS = {
        "Head", "UpperTorso", "LowerTorso",
        "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm",
        "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg",
        "HumanoidRootPart"
    }

    local VALID_SEA_ENEMIES = {
        "Terrorshark", "Shark", "Piranha",
        "Fish Crew Member", "Haunted Crew Member",
        "FishBoat", "PirateBrigade", "PirateGrandBrigade"
    }

    local function getRandomLimb(character)
        if not character then return nil end
        local available = {}
        for _, name in ipairs(LIMB_PARTS) do
            local part = character:FindFirstChild(name)
            if part and part:IsA("BasePart") then
                available[#available + 1] = part
            end
        end
        if #available == 0 then return character:FindFirstChild("HumanoidRootPart") end
        return available[math.random(1, #available)]
    end

    local function initDragon()
        if dragonReady then return end
        local success = pcall(function()
            local cc = require(RepStorage:WaitForChild("Controllers"):WaitForChild("CombatController"))
            for _, v in ipairs(debug.getupvalues(cc.Attack)) do
                if type(v) == "function" then
                    for i, uv in ipairs(debug.getupvalues(v)) do
                        if uv == 727595 then
                            shootFunc = v
                            idx = { u25 = i-3, u21 = i-2, u24 = i-1, u20 = i, u22 = i+1, u23 = i+2, u26 = i+3 }
                            break
                        end
                    end
                    if shootFunc then break end
                end
            end
        end)
        if success and shootFunc then dragonReady = true end
    end

    local function fireShot(pos, hit)
        if not shootFunc then return end
        local u20 = debug.getupvalue(shootFunc, idx.u20)
        local u21 = debug.getupvalue(shootFunc, idx.u21)
        local u22 = debug.getupvalue(shootFunc, idx.u22)
        local u23 = debug.getupvalue(shootFunc, idx.u23)
        local u24 = debug.getupvalue(shootFunc, idx.u24)
        local u25 = debug.getupvalue(shootFunc, idx.u25)
        local u26 = debug.getupvalue(shootFunc, idx.u26)
        local u79 = u25 * u21
        local u80 = (u24 * u21 + u25 * u20) % u22
        u80 = (u80 * u22 + u79) % u23
        u24 = math.floor(u80 / u22)
        u25 = u80 - u24 * u22
        u26 = u26 + 1
        debug.setupvalue(shootFunc, idx.u24, u24)
        debug.setupvalue(shootFunc, idx.u25, u25)
        debug.setupvalue(shootFunc, idx.u26, u26)
        Validator2:FireServer(math.floor(u80 / u23 * 16777215), u26)
        ShootGunEvent:FireServer(pos, { hit })
    end

    local function getAllPlayerBoatModels()
        local models = {}
        local boats = WS:FindFirstChild("Boats")
        if boats then
            for _, v in ipairs(boats:GetChildren()) do
                local owner = v:FindFirstChild("Owner")
                if owner and owner.Value and tostring(owner.Value) ~= "" then
                    models[v.Name] = true
                end
            end
        end
        return models
    end

    local function IsSilentAimEnemy(target)
        if not target or target == player then return false end
        local main = player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("Main")
        local frame = main and main:FindFirstChild("Allies")
            and main.Allies:FindFirstChild("Container")
            and main.Allies.Container:FindFirstChild("Allies")
            and main.Allies.Container.Allies:FindFirstChild("ScrollingFrame")
            and main.Allies.Container.Allies.ScrollingFrame:FindFirstChild("Frame")
        if frame and frame:FindFirstChild(target.Name) then return false end
        local myTeam = player.Team
        local targetTeam = target.Team
        if myTeam and targetTeam and myTeam.Name == "Marines" and targetTeam.Name == "Marines" then return false end
        return true
    end

    local function IsRubberTarget(target)
        local isRubber = false
        pcall(function()
            local fruit = target.Data.DevilFruit.Value
            if typeof(fruit) == "string" and fruit:find("Rubber") then
                isRubber = true
            end
        end)
        return isRubber
    end

    local AttackRange = 450

    local function getClosestSeaTarget()
        local char = player.Character
        if not char then return nil end
        local myHRP = char:FindFirstChild("HumanoidRootPart")
        if not myHRP then return nil end

        local best, bestDist = nil, AttackRange
        local playerBoats = getAllPlayerBoatModels()

        if _G.GunM1Mobs then
            local seaBeasts = WS:FindFirstChild("SeaBeasts")
            if seaBeasts then
                for _, e in ipairs(seaBeasts:GetChildren()) do
                    local hrp = e:FindFirstChild("HumanoidRootPart")
                    local hp = e:FindFirstChild("Health")
                    if hrp and hp and hp:IsA("ValueBase") and hp.Value > 0 then
                        local segment = e:FindFirstChild("Leviathan Segment")
                        if segment then
                            local dist = (segment.Position - myHRP.Position).Magnitude
                            if dist < bestDist then
                                bestDist = dist
                                best = segment
                            end
                        end
                        local dist = (hrp.Position - myHRP.Position).Magnitude
                        if dist < bestDist then
                            bestDist = dist
                            best = getRandomLimb(e) or hrp
                        end
                    end
                end
            end

            local enemies = WS:FindFirstChild("Enemies")
            if enemies then
                for _, e in ipairs(enemies:GetChildren()) do
                    if not table.find(VALID_SEA_ENEMIES, e.Name) then continue end
                    if playerBoats[e.Name] then continue end

                    local engine = e:FindFirstChild("Engine")
                    local isBoat = engine and e:FindFirstChild("VehicleSeat")
                    if isBoat then
                        local hp = e:FindFirstChild("Health")
                        if hp and hp:IsA("ValueBase") and hp.Value > 0 then
                            local dist = (engine.Position - myHRP.Position).Magnitude
                            if dist < bestDist then
                                bestDist = dist
                                best = engine
                            end
                        end
                    else
                        local hrp = e:FindFirstChild("HumanoidRootPart")
                        local hum = e:FindFirstChildOfClass("Humanoid")
                        if hrp and hum and hum.Health > 0 then
                            local dist = (hrp.Position - myHRP.Position).Magnitude
                            if dist < bestDist then
                                bestDist = dist
                                best = getRandomLimb(e) or hrp
                            end
                        end
                    end
                end
            end

            local function scanNPC(node, depth)
                if not node then return end
                for _, enemy in node:GetChildren() do
                    local eHum = enemy:FindFirstChildOfClass("Humanoid")
                    local eRoot = enemy:FindFirstChild("HumanoidRootPart")
                    if eRoot and eHum and eHum.Health > 0 then
                        local dist = (eRoot.Position - myHRP.Position).Magnitude
                        if dist < bestDist then
                            bestDist = dist
                            best = getRandomLimb(enemy) or eRoot
                        end
                    elseif depth < 3 and not enemy:IsA("BasePart") then
                        scanNPC(enemy, depth + 1)
                    end
                end
            end
            scanNPC(WS:FindFirstChild("Enemies"), 0)
            scanNPC(WS:FindFirstChild("SeaEvents"), 0)
        end

        if _G.GunM1Players then
            for _, p in ipairs(Players:GetPlayers()) do
                if p == player then continue end
                if p:GetAttribute("PvpDisabled") == true then continue end
                if IsRubberTarget(p) then continue end
                if not IsSilentAimEnemy(p) then continue end
                local pChar = p.Character
                local pHRP = pChar and pChar:FindFirstChild("HumanoidRootPart")
                local pHum = pChar and pChar:FindFirstChildOfClass("Humanoid")
                if pHRP and pHum and pHum.Health > 0 then
                    local dist = (pHRP.Position - myHRP.Position).Magnitude
                    if dist < bestDist then
                        bestDist = dist
                        best = pHRP
                    end
                end
            end
        end

        return best
    end

    task.spawn(function()
        while not dragonReady do initDragon() task.wait(1) end
        print("[Sea Events] Dragonstorm ready")
        while true do
            if not (_G.GunM1Mobs or _G.GunM1Players) then task.wait(0.3) continue end
            task.wait()
            local char = player.Character
            if not char then continue end
            local tool = char:FindFirstChildOfClass("Tool")
            if not tool or tool.Name ~= "Dragonstorm" then continue end
            local target = getClosestSeaTarget()
            if target then
                fireShot(target.Position, target)
            end
        end
    end)
end)
TVT[L("Tự động tấn công")]:Toggle({
    Title = L("Dùng súng đánh quái"),
    Value = ConfigGet("GunM1Mobs"),
    Callback = Bind("GunM1Mobs")
})
TVT[L("Tự động tấn công")]:Toggle({
    Title = L("Dùng súng đánh người chơi"),
    Value = ConfigGet("GunM1Players"),
    Callback = Bind("GunM1Players")
})
do
    local FruitAttackConnection = nil
    local FruitAttack = false

    local function GetPlayerFruit()
        local char = LocalPlayer.Character
        if not char then return nil end
        for _, tool in pairs(char:GetChildren()) do
            if tool:IsA("Tool") and tool.ToolTip == "Blox Fruit" then
                return tool
            end
        end
        local backpack = LocalPlayer:FindFirstChild("Backpack")
        if backpack then
            for _, tool in pairs(backpack:GetChildren()) do
                if tool:IsA("Tool") and tool.ToolTip == "Blox Fruit" then
                    return tool
                end
            end
        end
        return nil
    end

    local function GetMaxCombo(tool)
        if not tool then return 5 end
        local n = tool.Name
        if n == "T-Rex-T-Rex" then return 4 end
        if n == "Blade-Blade" then return 2 end
        if n == "Pain-Pain" then return 4 end
        if n == "Control-Control" then return 4 end
        if n == "Gas-Gas" then return 5 end
        if n == "Dragon-Dragon" then
            local char = LocalPlayer.Character
            return (char and char:FindFirstChild("DragonHybrid")) and 5 or 3
        end
        return 5
    end

    local function SetFruitM1Enabled(enabled)
        FruitAttack = enabled
        if enabled then
            if FruitAttackConnection then
                task.cancel(FruitAttackConnection)
            end
            FruitAttackConnection = task.spawn(function()
                while FruitAttack do
                    task.wait(0.1)
                    local fruit = GetPlayerFruit()
                    if not fruit then continue end
                    local remote = fruit:FindFirstChild("LeftClickRemote")
                    if not remote then continue end
                    local char = LocalPlayer.Character
                    local myHRP = char and char:FindFirstChild("HumanoidRootPart")
                    if not myHRP then continue end
                    for _, player in pairs(Players:GetPlayers()) do
                        if player ~= LocalPlayer and player.Character then
                            local targetHRP = player.Character:FindFirstChild("HumanoidRootPart")
                            local hum       = player.Character:FindFirstChild("Humanoid")
                            if targetHRP and hum and hum.Health > 0
                                and (targetHRP.Position - myHRP.Position).Magnitude < 500 then
                                local dir = (targetHRP.Position - myHRP.Position).Unit
                                pcall(function() remote:FireServer(Vector3.new(dir.X, dir.Y, dir.Z), 1, true) end)
                            end
                        end
                    end
                    local enemiesFolder = Workspace:FindFirstChild("Enemies")
                    if enemiesFolder then
                        for _, npc in pairs(enemiesFolder:GetChildren()) do
                            local targetHRP = npc:FindFirstChild("HumanoidRootPart")
                            local hum       = npc:FindFirstChild("Humanoid")
                            if targetHRP and hum and hum.Health > 0
                                and (targetHRP.Position - myHRP.Position).Magnitude < 500 then
                                local dir = (targetHRP.Position - myHRP.Position).Unit
                                pcall(function() remote:FireServer(Vector3.new(dir.X, dir.Y, dir.Z), 1, true) end)
                            end
                        end
                    end
                end
            end)
        else
            if FruitAttackConnection then
                task.cancel(FruitAttackConnection)
                FruitAttackConnection = nil
            end
        end
    end

    if _G.FruitM1 then
        SetFruitM1Enabled(true)
    end
    TVT[L("Tự động tấn công")]:Toggle({
        Title = L("Đánh thường trái ác quỷ"),
        Value = _G.FruitM1,
        Callback = function(vatt)
            _G.FruitM1 = vatt
            SetFruitM1Enabled(vatt)
            SaveConfiguration()
        end
    })

    local VoidFruitM1Thread = nil
    local voidVec = Vector3.new(9e30, 9e30, 9e30)

    local function SetVoidFruitM1Enabled(enabled)
        if VoidFruitM1Thread then
            task.cancel(VoidFruitM1Thread)
            VoidFruitM1Thread = nil
        end
        if not enabled then return end
        VoidFruitM1Thread = task.spawn(function()
            while _G.VoidFruitM1 do
                task.wait(0.3)
                local fruit = GetPlayerFruit()
                local remote = fruit and fruit:FindFirstChild("LeftClickRemote")
                if not remote then continue end
                local maxCombo = GetMaxCombo(fruit)
                pcall(function() remote:FireServer(voidVec, maxCombo, true) end)
            end
        end)
    end

    if _G.VoidFruitM1 then
        SetVoidFruitM1Enabled(true)
    end
    TVT[L("Tự động tấn công")]:Toggle({
        Title = L("Đánh thường trái ác quỷ ở khoảng không"),
        Value = _G.VoidFruitM1,
        Callback = function(vatt)
            _G.VoidFruitM1 = vatt
            SetVoidFruitM1Enabled(vatt)
            SaveConfiguration()
        end
    })
end
local function startAutoHakiLoop()
    task.spawn(function()
        local ReplicatedStorage = game:GetService("ReplicatedStorage")
        local remotes = ReplicatedStorage:WaitForChild("Remotes", 5)
        local commF = remotes and remotes:WaitForChild("CommF_", 5)
        while true do
            task.wait(2)
            if _G.AutoHaki and commF then
                local Character = LocalPlayer.Character
                if Character and not Character:FindFirstChild("HasBuso") then
                    pcall(function()
                        commF:InvokeServer("Buso")
                    end)
                end
            end
        end
    end)
end
do
local nextV4Attempt = 0
local function TurnOnV4()
    if _G.AutoV4 ~= true or tick() < nextV4Attempt then return end
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end
    local energy = char:FindFirstChild("RaceEnergy")
    local transformed = char:FindFirstChild("RaceTransformed")
    if not energy or energy.Value < 1 or not transformed or transformed.Value then
        return
    end
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    local awakening = (backpack and backpack:FindFirstChild("Awakening"))
        or char:FindFirstChild("Awakening")
    local remote = awakening and awakening:FindFirstChild("RemoteFunction")
    if remote and remote:IsA("RemoteFunction") then
        nextV4Attempt = tick() + 3
        pcall(function() remote:InvokeServer(true) end)
    end
end

local function TurnOnV3()
    local CommE = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("CommE")
    if CommE then
        pcall(function() CommE:FireServer("ActivateAbility") end)
    end
end

local function handleAbility(abilityType)
    task.spawn(function()
        while true do
            if _G["Auto"..abilityType] then
                if abilityType == "V4" then
                    pcall(TurnOnV4)
                    task.wait(1)
                elseif abilityType == "V3" then
                    pcall(TurnOnV3)
                    task.wait(2)
                else
                    task.wait(1)
                end
            else
                task.wait(1)
            end
        end
    end)
end
handleAbility("V3")
handleAbility("V4")
end

startAutoHakiLoop()

do
    local CollectionService = game:GetService("CollectionService")
    local Lighting = game:GetService("Lighting")

    local function kenAttr(name)
        local value = LocalPlayer:GetAttribute(name)
        if value ~= nil then return value end
        local char = LocalPlayer.Character
        if char then return char:GetAttribute(name) end
        return nil
    end

    local function isKenActive()
        local active = kenAttr("KenActive")
        if active ~= nil then return active == true end
        local blur = Lighting:FindFirstChild("Blur")
        return blur ~= nil and blur.Enabled == true
    end

    local lastKenAt = 0
    task.spawn(function()
        while true do
            task.wait(1)
            if _G.AutoKen and tick() - lastKenAt >= 2 then
                pcall(function()
                    local char = LocalPlayer.Character
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    if not (char and hum and hum.Health > 0) then return end
                    if char:FindFirstChild("KenDisabled") then return end
                    if not CollectionService:HasTag(char, "Ken") then return end
                    if isKenActive() then return end
                    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
                    local CommE = remotes and remotes:FindFirstChild("CommE")
                    if not (CommE and CommE:IsA("RemoteEvent")) then return end
                    lastKenAt = tick()
                    CommE:FireServer("Ken", true)
                end)
            end
        end
    end)
end

local RAID_FRUIT_MAX_PRICE = 1000000

local function GetCommF()
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    return remotes and remotes:FindFirstChild("CommF_")
end

local function IsRaidChip(tool)
    if not tool or not tool:IsA("Tool") then return false end
    local n = string.lower(tool.Name)
    return string.find(n, "chip", 1, true) ~= nil
        or string.find(n, "micro", 1, true) ~= nil
end

local function HasRaidChip()
    local containers = { LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack") }
    for _, cont in ipairs(containers) do
        if cont then
            for _, t in ipairs(cont:GetChildren()) do
                if IsRaidChip(t) then return true end
            end
        end
    end
    return false
end

local function LoadCheapestRaidFruit()
    local commF = GetCommF()
    if not commF then return false end

    local ok, list = pcall(function() return commF:InvokeServer("GetFruits") end)
    if not ok or type(list) ~= "table" then return false end

    local candidates = {}
    for _, v in ipairs(list) do
        if type(v) == "table" and type(v.Name) == "string"
            and type(v.Price) == "number" and v.Price < RAID_FRUIT_MAX_PRICE then
            candidates[#candidates + 1] = { Name = v.Name, Price = v.Price }
        end
    end
    table.sort(candidates, function(a, b) return a.Price < b.Price end)
    if #candidates == 0 then return false end

    for _, cand in ipairs(candidates) do
        local okLoad, loaded = pcall(function()
            return commF:InvokeServer("LoadFruit", cand.Name)
        end)
        if okLoad and loaded == true then
            task.wait(0.4)
            WindUI:Notify({
                Title = L("Tự động chạy trốn / đột kích"),
                Content = L("Lấy trái: Đã lấy được ") .. cand.Name,
                Duration = 3
            })
            return true
        end
    end

    WindUI:Notify({ Title = L("Tự động chạy trốn / đột kích"), Content = L("Lấy trái: Không thể lấy trái"), Duration = 3 })
    return false
end

local function EnsureRaidChip()
    if HasRaidChip() then return true end

    local commF = GetCommF()
    if not commF then return false end

    if not LoadCheapestRaidFruit() then
        return false
    end

    task.wait(0.3)
    pcall(function() commF:InvokeServer("RaidsNpc", "Select", _G.RaidChip) end)
    return HasRaidChip()
end

local function TriggerRaid()
    local map = Workspace:FindFirstChild("Map")
    if not map then return "nobutton" end

    local holder, btn
    if World3 then
        holder = map:FindFirstChild("Boat Castle")
        btn = holder and holder:FindFirstChild("RaidSummon2")
    elseif World2 then
        holder = map:FindFirstChild("CircleIsland")
        btn = holder and holder:FindFirstChild("RaidSummon2")
    end
    if not btn then return "nobutton" end

    btn = btn:FindFirstChild("Button") or btn
    btn = btn:FindFirstChild("Main") or btn

    local detector = btn:FindFirstChild("ClickDetector")
    if detector and fireclickdetector then
        pcall(fireclickdetector, detector)
        return true
    end

    local prompt = btn:FindFirstChild("ProximityPrompt")
    if prompt and fireproximityprompt then
        pcall(fireproximityprompt, prompt)
        return true
    end

    return false
end

local fleeConnection = nil
local fleeTriggered = false

local function AutoFleeLoopAlive()
    if not fleeConnection then return false end
    local ok, status = pcall(coroutine.status, fleeConnection)
    if not ok then return false end
    return status ~= "dead"
end

local function StartAutoFlee()
    if AutoFleeLoopAlive() then return end

    fleeConnection = task.spawn(function()
        pcall(EnsureRaidChip)

        while _G.AutoFlee do
            task.wait(0.2)
            pcall(function()
                if not _G.AutoFlee then return end
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not hum or hum.Health <= 0 then return end

                local hpPercent = (hum.Health / hum.MaxHealth) * 100

                if hpPercent <= _G.AutoFleeHP then
                    if not fleeTriggered then
                        fleeTriggered = true
                        local hasChip = HasRaidChip()
                        if not hasChip then
                            hasChip = EnsureRaidChip()
                        end
                        local result = "nochip"
                        if hasChip then
                            result = TriggerRaid()
                        end
                        if result == true then
                            WindUI:Notify({ Title = L("Tự động chạy trốn / đột kích"), Content = L("Đột kích: Đang gọi cuộc đột kích"), Duration = 3 })
                            task.spawn(function()
                                task.wait(8)
                                if _G.AutoFlee then
                                    pcall(EnsureRaidChip)
                                end
                            end)
                        elseif result == "nobutton" then
                            WindUI:Notify({ Title = L("Tự động chạy trốn / đột kích"), Content = L("Đột kích: Không tìm thấy nút gọi"), Duration = 3 })
                        elseif result == "nochip" then
                            WindUI:Notify({ Title = L("Tự động chạy trốn / đột kích"), Content = L("Đột kích: Không có chip đột kích"), Duration = 3 })
                        else
                            WindUI:Notify({ Title = L("Tự động chạy trốn / đột kích"), Content = L("Đột kích: Gọi thất bại"), Duration = 3 })
                        end
                    end
                else
                    fleeTriggered = false
                end
            end)
        end
        fleeConnection = nil
        fleeTriggered = false
    end)
end

local function StopAutoFlee()
    if fleeConnection then
        pcall(task.cancel, fleeConnection)
        fleeConnection = nil
    end
    fleeTriggered = false
end

LocalPlayer.CharacterAdded:Connect(function()
    if _G.AutoFlee then
        task.wait(0.5)
        pcall(StartAutoFlee)
    end
end)

if _G.AutoFlee then StartAutoFlee() end
TVT[L("Tính năng chính")]:Toggle({
    Title = L("Tự động bật Haki vũ trang"),
    Value = ConfigGet("AutoHaki"),
    Callback = Bind("AutoHaki")
})
TVT[L("Tính năng chính")]:Toggle({
    Title = L("Tự động bật Ken (Quan sát) im lặng"),
    Value = ConfigGet("AutoKen"),
    Callback = Bind("AutoKen")
})
TVT[L("Tính năng chính")]:Toggle({
    Title = L("Tự động bật V3"),
    Value = ConfigGet("AutoV3"),
    Callback = Bind("AutoV3")
})
TVT[L("Tính năng chính")]:Toggle({
    Title = L("Tự động bật V4"),
    Value = ConfigGet("AutoV4"),
    Callback = Bind("AutoV4")
})
TVT[L("Tính năng chính")]:Toggle({
    Title = L("Tự động chạy trốn / đột kích"),
    Value = ConfigGet("AutoFlee"),
    Callback = Bind("AutoFlee", { Start = StartAutoFlee, Stop = StopAutoFlee })
})
TVT[L("Tính năng chính")]:Slider({
    Title = L("Ngưỡng máu để chạy trốn (%)"),
    Value = {
        Min = 1,
        Max = 100,
        Default = ConfigGet("AutoFleeHP") or 30
    },
    Callback = Bind("AutoFleeHP")
})
local LastSkillPressed = "Z"
UIS.InputBegan:Connect(function(input)
    if UIS:GetFocusedTextBox() then return end
    if input.KeyCode == Enum.KeyCode.Z then
        LastSkillPressed = "Z"
    elseif input.KeyCode == Enum.KeyCode.X then
        LastSkillPressed = "X"
    elseif input.KeyCode == Enum.KeyCode.C then
        LastSkillPressed = "C"
    elseif input.KeyCode == Enum.KeyCode.V then
        LastSkillPressed = "V"
    elseif input.KeyCode == Enum.KeyCode.F then
        LastSkillPressed = "F"
    end
end)
local function IsSkillSelected(skillName)
    local skills = _G.SilentAimSkills
    if not skills then return true end
    if type(skills) == "table" then
        if next(skills) == nil then return false end
        if skills[skillName] ~= nil then
            return skills[skillName] == true
        end
        for _, v in pairs(skills) do
            if v == skillName then return true end
        end
        return false
    end
    return true
end
local function IsCurrentSkillEnabled()
    return IsSkillSelected(LastSkillPressed)
end
local mt = getrawmetatable(game)
local oldNamecall = mt.__namecall
setreadonly(mt, false)
local _FIRESERVER = "FireServer"
local _INVOKESERVER = "InvokeServer"
SkillAimHookActive = false
mt.__namecall = newcclosure(function(self, ...)
    if not SkillAimHookActive then
        return oldNamecall(self, ...)
    end
    local method = getnamecallmethod()
    if method ~= _FIRESERVER and method ~= _INVOKESERVER then
        return oldNamecall(self, ...)
    end
    if not IsCurrentSkillEnabled() or not _G.SilentAimTargetPos then
        return oldNamecall(self, ...)
    end
    local sName = tostring(self)
    if sName ~= "RemoteEvent" and sName ~= "CommE" and sName ~= "RemoteFunction" then
        return oldNamecall(self, ...)
    end
    local args = {...}
    for i, v in pairs(args) do
        if typeof(v) == "Vector3" then
            args[i] = _G.SilentAimTargetPos
        end
    end
    return oldNamecall(self, unpack(args))
end)
setreadonly(mt, true)
local translateConnection
local translateWalkSpeedConn = nil
local function ApplyTranslateWalkSpeed(humanoid)
    if not humanoid then return end
    if _G.translateAccel then
        humanoid.WalkSpeed = math.clamp(_G.translateSpeed, 1, 2000)
    end
end
local function StartTranslateAccel()
    if translateConnection then return end
    local function bind(char)
        local humanoid = char:WaitForChild("Humanoid", 5)
        if not humanoid then return end
        ApplyTranslateWalkSpeed(humanoid)
        if translateWalkSpeedConn then
            translateWalkSpeedConn:Disconnect()
            translateWalkSpeedConn = nil
        end
        translateWalkSpeedConn = humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
            if _G.translateAccel and humanoid.Health > 0 then
                humanoid.WalkSpeed = math.clamp(_G.translateSpeed, 1, 2000)
            end
        end)
    end
    translateConnection = LocalPlayer.CharacterAdded:Connect(bind)
    if LocalPlayer.Character then
        bind(LocalPlayer.Character)
    end
end
local function StopTranslateAccel()
    if translateConnection then
        translateConnection:Disconnect()
        translateConnection = nil
    end
    if translateWalkSpeedConn then
        translateWalkSpeedConn:Disconnect()
        translateWalkSpeedConn = nil
    end
    local char = LocalPlayer.Character
    local humanoid = char and char:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = 16
    end
end
local stateConn
local function updateJumpPower(humanoid)
    if not humanoid then return end
    if humanoid.UseJumpPower then
        humanoid.JumpPower = _G.jumpEnabled and _G.jumpHeight or 50
    else
        humanoid.JumpHeight = _G.jumpEnabled and _G.jumpHeight or 7.2
    end
end
local function bindHumanoid(humanoid)
    if stateConn then
        stateConn:Disconnect()
        stateConn = nil
    end
    local prop = humanoid.UseJumpPower and "JumpPower" or "JumpHeight"
    stateConn = humanoid:GetPropertyChangedSignal(prop):Connect(function()
        if _G.jumpEnabled then
            updateJumpPower(humanoid)
        end
    end)
    updateJumpPower(humanoid)
end
LocalPlayer.CharacterAdded:Connect(function(character)
    local humanoid = character:WaitForChild("Humanoid", 5)
    if humanoid then
        bindHumanoid(humanoid)
    end
end)
if LocalPlayer.Character then
    local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
    if humanoid then
        bindHumanoid(humanoid)
    end
end
if _G.translateAccel then
    StartTranslateAccel()
end
local ESPRunning = false
local espObjects = {}
local espUpdateConnection = nil
local function getTeamInfo(player)
    if not player.Team then
        return "Unknown", Color3.fromRGB(255,255,255)
    end
    if player.Team.Name == "Marines" then
        return L("Hải quân"), Color3.fromRGB(0,170,255)
    else
        return L("Hải tặc"), Color3.fromRGB(255,70,70)
    end
end
local function hexToColor3(hex)
    local r = tonumber(hex:sub(1,2), 16) / 255 or 0
    local g = tonumber(hex:sub(3,4), 16) / 255 or 1
    local b = tonumber(hex:sub(5,6), 16) / 255 or 0
    return Color3.new(r, g, b)
end
local function color3ToRGBString(color3)
    return string.format("rgb(%d,%d,%d)",
        math.floor(color3.R * 255 + 0.5),
        math.floor(color3.G * 255 + 0.5),
        math.floor(color3.B * 255 + 0.5))
end
local function NormalizeLayout(l)
    l = l or "Cổ điển"
    if l == "Thanh máu" then return "Kiểu thanh máu" end
    if l == "Nhiều dòng" or l == "Một dòng" or l == "Hai dòng" or l == "Khung vuông" then return "Cổ điển" end
    return l
end
local function FormatBounty(amount)
    if amount >= 1000000 then
        return string.format("%.1f", amount / 1000000) .. "M"
    else
        return string.format("%.1f", amount / 1000) .. "K"
    end
end
local function removeESP(player)
    if espObjects[player] then
        pcall(function()
            espObjects[player].gui:Destroy()
            if espObjects[player].highlight then
                espObjects[player].highlight:Destroy()
            end
        end)
        espObjects[player] = nil
    end
end
local function createESP(player)
    if player:GetAttribute("IsAuthor") or
       player.Name == "Mas_Yes" or
       player.Name == "sjqgduf" or
       player.Name == "huha123444" or
       player.Name == "ksxrcm111" or
       player.Name == "Dddyy5" then
        return
    end
    if player == LocalPlayer then return end
    local char = player.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    if not head then return end
    local team, color = getTeamInfo(player)
    local billboard = Instance.new("BillboardGui")
    billboard.Adornee = head
    billboard.Size = UDim2.new(0,220,0,150)
    billboard.StudsOffset = Vector3.new(0,3,0)
    billboard.AlwaysOnTop = true
    local text = Instance.new("TextLabel")
    text.Size = UDim2.new(1,0,1,0)
    text.BackgroundTransparency = 1
    text.TextScaled = false
    text.TextSize = _G.ESP_TextSize
    text.RichText = true
    text.Font = Enum.Font.SourceSansBold
    text.TextStrokeTransparency = 0
    text.TextColor3 = color
    text.Parent = billboard
    local hpBar = Instance.new("Frame")
    hpBar.Name = "ESP_HPBar"
    hpBar.Size = UDim2.new(1, -60, 0, 6)
    hpBar.Position = UDim2.new(0.5, 0, 1, -8)
    hpBar.AnchorPoint = Vector2.new(0.5, 1)
    hpBar.BackgroundColor3 = Color3.fromRGB(25,25,25)
    hpBar.BorderSizePixel = 1
    hpBar.BorderColor3 = Color3.fromRGB(0,0,0)
    hpBar.Visible = false
    local hpFill = Instance.new("Frame")
    hpFill.Size = UDim2.new(1, 0, 1, 0)
    hpFill.Position = UDim2.new(0, 0, 0.5, 0)
    hpFill.AnchorPoint = Vector2.new(0, 0.5)
    hpFill.BackgroundColor3 = Color3.fromRGB(0,255,0)
    hpFill.BorderSizePixel = 0
    hpFill.Parent = hpBar
    hpBar.Parent = billboard
    local avatar = Instance.new("ImageLabel")
    avatar.Name = "ESP_Avatar"
    avatar.Size = UDim2.new(0, 42, 0, 42)
    avatar.AnchorPoint = Vector2.new(0, 0.5)
    avatar.Position = UDim2.new(0, 4, 0.5, 0)
    avatar.BackgroundColor3 = Color3.fromRGB(0,0,0)
    avatar.BackgroundTransparency = 0.2
    avatar.BorderSizePixel = 1
    avatar.BorderColor3 = color
    avatar.Image = ""
    avatar.ScaleType = Enum.ScaleType.Crop
    avatar.Visible = false
    avatar.Parent = billboard
    task.spawn(function()
        pcall(function()
            local url = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. player.UserId .. "&width=420&height=420&format=png"
            pcall(function()
                game:GetService("ContentProvider"):Preload(url)
            end)
            avatar.Image = url
        end)
    end)
    billboard.Parent = head
    local highlight = nil
    if _G.ESP_Highlight then
        local hlColor = hexToColor3(_G.ESP_HighlightColor)
        highlight = Instance.new("Highlight")
        highlight.Name = "ESP_PlayerHighlight"
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.FillColor = hlColor
        highlight.FillTransparency = 0.5
        highlight.OutlineColor = hlColor
        highlight.OutlineTransparency = 0
        highlight.Parent = char
    end
    espObjects[player] = {
        gui = billboard,
        label = text,
        hpBar = hpBar,
        hpFill = hpFill,
        avatar = avatar,
        char = char,
        highlight = highlight
    }
end
local lastESPUpdate = 0
local ESP_UPDATE_INTERVAL = 0.1
local playerCache = {}
local function getPlayerData(player)
    if not playerCache[player] then
        playerCache[player] = {
            level = "?",
            fruit = "None",
            bounty = 0,
            team = "Unknown",
            color = Color3.fromRGB(255, 255, 255),
            lastUpdate = 0
        }
    end
    local data = playerCache[player]
    local now = tick()
    if now - data.lastUpdate > 5 then
        pcall(function() data.level = player.Data.Level.Value end)
        pcall(function() data.fruit = player.Data.DevilFruit.Value end)
        pcall(function() data.bounty = player.leaderstats["Bounty/Honor"].Value end)
        data.team, data.color = getTeamInfo(player)
        data.lastUpdate = now
    end
    return data
end
local function updateESP()
    local now = tick()
    if now - lastESPUpdate < ESP_UPDATE_INTERVAL then return end
    lastESPUpdate = now
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end
    local myPos = myRoot.Position
    for _,player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            if player:GetAttribute("IsAuthor") or
               player.Name == "Mas_Yes" or
               player.Name == "sjqgdu6" or
               player.Name == "huha124444" or
               player.Name == "ksxrcn111" or
               player.Name == "Dddyy5" then
                if espObjects[player] then
                    removeESP(player)
                end
                continue
            end
            local char = player.Character
            local head = char and char:FindFirstChild("Head")
            local data = espObjects[player]
            if char and head then
                if not data or data.char ~= char or not data.gui.Parent then
                    removeESP(player)
                    createESP(player)
                    data = espObjects[player]
                end
            else
                if data then
                    removeESP(player)
                end
                continue
            end
            if not data then continue end
            if char then
                local hum = char:FindFirstChild("Humanoid")
                local root = char:FindFirstChild("HumanoidRootPart")
                if hum and root then
                    local distance = math.floor((root.Position - myPos).Magnitude)
                    local hp = math.floor((hum.Health/hum.MaxHealth)*100)
                    local pData = getPlayerData(player)
                    local level = pData.level
                    local fruit = pData.fruit
                    local bounty = pData.bounty
                    local team = pData.team
                    local color = pData.color
                    local warnTag = ""
                    if bounty > 10000000 then
                        warnTag = "⚠ "
                    end
                    local pvpState = L("⚔ PvP đã bật ")
                    local pvpIcon = "🔴 "
                    local isPvpDisabled = false
                    if player:GetAttribute("PvpDisabled") == true then
                        pvpState = L("PvP đã tắt ")
                        pvpIcon = "🟢 "
                        isPvpDisabled = true
                    end
                    if data.label.TextColor3 ~= color then
                        data.label.TextColor3 = color
                    end
                    local layout = NormalizeLayout(_G.ESP_Layout)
                    local ts = _G.ESP_TextSize
                    if data.label.TextSize ~= ts then
                        data.label.TextSize = ts
                    end
                    local showAvatar = _G.ESP_Avatar and data.avatar.Image ~= ""
                    local avatarLeft = _G.ESP_AvatarSide == "Bên trái"
                    local layoutKey = showAvatar and (avatarLeft and 1 or 2) or 0
                    if data.layoutKey == layoutKey then
                    elseif showAvatar then
                        data.layoutKey = layoutKey
                        data.avatar.Visible = true
                        pcall(function()
                            if avatarLeft then
                                data.avatar.AnchorPoint = Vector2.new(0, 0.5)
                                data.avatar.Position = UDim2.new(0, 4, 0.5, 0)
                                data.label.AnchorPoint = Vector2.new(0.5, 0.5)
                                data.label.Position = UDim2.new(0.5, 18, 0.5, 0)
                                data.label.Size = UDim2.new(1, -56, 1, 0)
                            else
                                data.avatar.AnchorPoint = Vector2.new(1, 0.5)
                                data.avatar.Position = UDim2.new(1, -4, 0.5, 0)
                                data.label.AnchorPoint = Vector2.new(0.5, 0.5)
                                data.label.Position = UDim2.new(0.5, -18, 0.5, 0)
                                data.label.Size = UDim2.new(1, -56, 1, 0)
                            end
                        end)
                    else
                        data.layoutKey = layoutKey
                        data.avatar.Visible = false
                        pcall(function()
                            data.label.AnchorPoint = Vector2.new(0, 0)
                            data.label.Position = UDim2.new(0, 0, 0, 0)
                            data.label.Size = UDim2.new(1, 0, 1, 0)
                        end)
                    end
                    local namePart, levelPart, fruitPart, bountyPart, distPart, hpPart
                    if _G.ESP_Name then
                        namePart = warnTag .. "[" .. team .. "] <font color=\"" .. color3ToRGBString(hexToColor3(_G.ESP_NameColor)) .. "\">" .. player.Name .. "</font>"
                    end
                    if _G.ESP_Level then
                        levelPart = "<font color=\"" .. color3ToRGBString(hexToColor3(_G.ESP_LevelColor)) .. "\">Lv." .. level .. "</font>"
                    end
                    local pvpPart
                    if isPvpDisabled then
                        pvpPart = "<font color=\"rgb(0,255,0)\">" .. pvpIcon .. pvpState .. "</font>"
                    else
                        pvpPart = pvpIcon .. pvpState
                    end
                    if _G.ESP_Fruit then
                        fruitPart = "<font color=\"" .. color3ToRGBString(hexToColor3(_G.ESP_FruitColor)) .. "\">" .. L("Trái: ") .. fruit .. "</font>"
                    end
                    if _G.ESP_Bounty then
                        bountyPart = "<font color=\"" .. color3ToRGBString(hexToColor3(_G.ESP_BountyColor)) .. "\">" .. L("Tiền thưởng: ") .. FormatBounty(bounty) .. "</font>"
                    end
                    if _G.ESP_Distance then
                        distPart = "<font color=\"" .. color3ToRGBString(hexToColor3(_G.ESP_DistanceColor)) .. "\">" .. distance .. L("m") .. "</font>"
                    end
                    if _G.ESP_HP and layout ~= "Kiểu thanh máu" then
                        hpPart = "<font color=\"" .. color3ToRGBString(hexToColor3(_G.ESP_HPColor)) .. "\">" .. L("Máu ") .. hp .. "%</font>"
                    end
                    local hpBarVisible = layout == "Kiểu thanh máu"
                    if data.hpBar.Visible ~= hpBarVisible then
                        data.hpBar.Visible = hpBarVisible
                    end
                    if hpBarVisible then
                        pcall(function()
                            data.hpFill.Size = UDim2.new(math.clamp(hp / 100, 0, 1), 0, 1, 0)
                            if hp > 50 then
                                data.hpFill.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
                            elseif hp > 25 then
                                data.hpFill.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
                            else
                                data.hpFill.BackgroundColor3 = Color3.fromRGB(255, 40, 40)
                            end
                        end)
                    end
                    data.label.Visible = true
                    local parts = {}
                    if namePart then parts[#parts+1] = namePart end
                    if levelPart then parts[#parts+1] = levelPart end
                    if pvpPart then parts[#parts+1] = pvpPart end
                    if fruitPart then parts[#parts+1] = fruitPart end
                    if bountyPart then parts[#parts+1] = bountyPart end
                    if distPart then parts[#parts+1] = distPart end
                    if hpPart then parts[#parts+1] = hpPart end
                    local newText = table.concat(parts, "\n")
                    if data.lastText ~= newText then
                        data.lastText = newText
                        data.label.Text = newText
                    end

                    if _G.ESP_Highlight then
                        local hlColor = hexToColor3(_G.ESP_HighlightColor)
                        pcall(function()
                            for _, child in ipairs(char:GetChildren()) do
                                if child:IsA("Highlight") and child.Name ~= "ESP_PlayerHighlight" then
                                    child.FillColor = hlColor
                                    child.OutlineColor = hlColor
                                    child.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                                end
                            end
                        end)
                        if not data.highlight or not data.highlight.Parent then
                            local hl = Instance.new("Highlight")
                            hl.Name = "ESP_PlayerHighlight"
                            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                            hl.FillColor = hlColor
                            hl.FillTransparency = 0.5
                            hl.OutlineColor = hlColor
                            hl.OutlineTransparency = 0
                            hl.Parent = char
                            data.highlight = hl
                        else
                            data.highlight.FillColor = hlColor
                            data.highlight.OutlineColor = hlColor
                            data.highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        end
                    else
                        if data.highlight then
                            data.highlight:Destroy()
                            data.highlight = nil
                        end
                    end
                end
            end
        end
    end
end
function EnableESP()
    if ESPRunning then return end
    ESPRunning = true
    for _, player in ipairs(Players:GetPlayers()) do
        createESP(player)
    end
    espUpdateConnection = task.spawn(function()
        while ESPRunning do
            pcall(updateESP)
            task.wait(ESP_UPDATE_INTERVAL)
        end
    end)
end
function DisableESP()
    ESPRunning = false
    espUpdateConnection = nil
    for player, _ in pairs(espObjects) do
        removeESP(player)
    end
    espObjects = {}
end
if not _G.ESP_Initialized then
    _G.ESP_Initialized = true
    Players.PlayerRemoving:Connect(function(player)
        removeESP(player)
        playerCache[player] = nil
    end)
end
task.spawn(function()
    task.wait(1)
    if _G.ESPEnabled then
        EnableESP()
    end
end)

TVT[L("Tính năng chính")]:Input({
    Title = L("Tốc độ di chuyển"),
    Value = tostring(_G.translateSpeed),
    Placeholder = "1 - 2000",
    Callback = function(text)
        local v = tonumber(text)
        if v then
            _G.translateSpeed = math.clamp(v, 1, 2000)
            if _G.translateAccel and LocalPlayer.Character then
                local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
                if humanoid then
                    humanoid.WalkSpeed = _G.translateSpeed
                end
            end
            SaveConfiguration()
        end
    end
})

TVT[L("Tính năng chính")]:Toggle({
    Title = L("Bật tăng tốc"),
    Value = _G.translateAccel,
    Callback = function(state)
        _G.translateAccel = state
        if state then
            StartTranslateAccel()
        else
            StopTranslateAccel()
        end
        SaveConfiguration()
    end
})

TVT[L("Tính năng chính")]:Input({
    Title = L("Độ cao nhảy"),
    Value = tostring(_G.jumpHeight),
    Placeholder = "50 - 500",
    Callback = function(text)
        local v = tonumber(text)
        if v then
            _G.jumpHeight = math.clamp(v, 50, 500)
            if _G.jumpEnabled and LocalPlayer.Character then
                updateJumpPower(LocalPlayer.Character:FindFirstChild("Humanoid"))
            end
            SaveConfiguration()
        end
    end
})

TVT[L("Tính năng chính")]:Toggle({
    Title = L("Bật nhảy cao"),
    Value = _G.jumpEnabled,
    Callback = function(state)
        _G.jumpEnabled = state
        if LocalPlayer.Character then
            local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
            if humanoid then
                if state then
                    bindHumanoid(humanoid)
                else
                    if humanoid.UseJumpPower then
                        humanoid.JumpPower = 50
                    else
                        humanoid.JumpHeight = 7.2
                    end
                    if stateConn then
                        stateConn:Disconnect()
                        stateConn = nil
                    end
                end
            end
        end
        SaveConfiguration()
    end
})
local Skyjump = { running = false, last = 0 }
function Skyjump.Reset(char)
    if not (char and getgc and getupvalues and setupvalue) then return end
    local sky = char:FindFirstChild("Skyjump")
    if not sky then return end
    if Skyjump.fnsSky ~= sky or #Skyjump.fns == 0 then
        Skyjump.fnsSky = sky
        Skyjump.fns = {}
        Skyjump.jumped = nil
        Skyjump.lastUseTbl = nil
        for _, fn in next, getgc() do
            if typeof(fn) == "function" then
                local ok, env = pcall(getfenv, fn)
                if ok and env and env.script == sky then
                    table.insert(Skyjump.fns, fn)
                end
            end
        end
    end
    for _, fn in ipairs(Skyjump.fns) do
        local hasLastUse = false
        for i, uv in next, getupvalues(fn) do
            if type(uv) == "table" and uv.LastUse ~= nil then
                uv.LastUse = 0
                Skyjump.lastUseTbl = uv
                hasLastUse = true
            elseif type(uv) == "number" and uv >= 5 and uv <= 100 then
                pcall(setupvalue, fn, i, 0)
            end
        end
        if hasLastUse and not Skyjump.jumped then
            Skyjump.jumped = fn
        end
    end
end
function Skyjump.DoJump()
    if not _G.InfiniteJump then return end
    local now = tick()
    if now - Skyjump.last < 0.05 then return end
    Skyjump.last = now
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp or hum.Health <= 0 or hum.Sit then return end
    Skyjump.Reset(char)
    pcall(function()
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end)
    if Skyjump.jumped then
        local before = Skyjump.lastUseTbl and Skyjump.lastUseTbl.LastUse
        pcall(Skyjump.jumped, { UserInputState = Enum.UserInputState.Begin })
        if Skyjump.lastUseTbl and before ~= Skyjump.lastUseTbl.LastUse then
            return
        end
    end
    local mult = 1.5
    pcall(function()
        local race = LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Race")
        if race and race.Value == "Skypiea" then mult = 1.4 end
    end)
    local jp = 50
    if hum.UseJumpPower then
        jp = hum.JumpPower
    else
        jp = math.sqrt(math.max(hum.JumpHeight or 7.2, 0) * 2 * workspace.Gravity)
    end
    local vel = hrp.AssemblyLinearVelocity
    hrp.AssemblyLinearVelocity = Vector3.new(vel.X, math.max(jp * mult, 50), vel.Z)
    pcall(function()
        local energy = char:FindFirstChild("Energy")
        local cost = 15
        if energy and energy.Value >= cost then
            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            local commE = remotes and remotes:FindFirstChild("CommE")
            if commE then
                commE:FireServer("Dodge", "Geppo", cost, nil, workspace:GetServerTimeNow())
            end
            local skyEv = ReplicatedStorage:FindFirstChild("PlayerSkyJumped")
            if skyEv then skyEv:Fire() end
        end
    end)
end
UIS.JumpRequest:Connect(Skyjump.DoJump)
function Skyjump.StartLoop()
    if Skyjump.running then return end
    Skyjump.running = true
    task.spawn(function()
        while _G.InfiniteJump do
            pcall(Skyjump.Reset, LocalPlayer.Character)
            task.wait(0.1)
        end
        Skyjump.running = false
    end)
end
if _G.InfiniteJump then Skyjump.StartLoop() end
LocalPlayer.CharacterAdded:Connect(function()
    if _G.InfiniteJump then
        task.wait(1)
        Skyjump.StartLoop()
    end
end)
TVT[L("Tính năng chính")]:Toggle({
    Title = L("Nhảy vô hạn"),
    Value = _G.InfiniteJump,
    Callback = function(v)
        _G.InfiniteJump = v
        if v then Skyjump.StartLoop() end
        SaveConfiguration()
    end
})

local Noclip = {}
Noclip.conn = nil
Noclip.descConn = nil
Noclip.char = nil
Noclip.parts = nil
Noclip.saved = nil

do
local function NoclipStrip(part, saved)
    if not part:IsA("BasePart") then return end
    local waterSupport = _G.WalkOnWater == true and (
        part.Name == "HumanoidRootPart" or part.Name == "LowerTorso" or part.Name == "UpperTorso"
    )
    if waterSupport then
        if part.CanCollide then saved[part] = true end
        part.CanCollide = true
    elseif part.CanCollide then
        saved[part] = true
        part.CanCollide = false
    end
end

local function NoclipRestore(saved)
    if not saved then return end
    for part in pairs(saved) do
        pcall(function()
            if part.Parent then
                part.CanCollide = true
            end
        end)
    end
end

local function NoclipBind(char)
    NoclipRestore(Noclip.saved)
    Noclip.saved = {}
    Noclip.char = char
    Noclip.parts = {}
    if Noclip.descConn then
        Noclip.descConn:Disconnect()
        Noclip.descConn = nil
    end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") then
            Noclip.parts[#Noclip.parts + 1] = d
            NoclipStrip(d, Noclip.saved)
        end
    end
    Noclip.descConn = char.DescendantAdded:Connect(function(d)
        if d:IsA("BasePart") then
            Noclip.parts[#Noclip.parts + 1] = d
            NoclipStrip(d, Noclip.saved)
        end
    end)
end

function Noclip.Start()
    if Noclip.conn then return end
    Noclip.saved = {}
    local char = LocalPlayer.Character
    if char then NoclipBind(char) end
    Noclip.conn = RunService.Stepped:Connect(function()
        local current = LocalPlayer.Character
        if not current then return end
        if current ~= Noclip.char then
            NoclipBind(current)
            return
        end
        local parts = Noclip.parts
        for i = #parts, 1, -1 do
            local part = parts[i]
            if not part.Parent then
                table.remove(parts, i)
            else
                local waterSupport = _G.WalkOnWater == true and (
                    part.Name == "HumanoidRootPart" or part.Name == "LowerTorso" or part.Name == "UpperTorso"
                )
                if waterSupport then
                    part.CanCollide = true
                elseif part.CanCollide then
                    part.CanCollide = false
                end
            end
        end
    end)
end

function Noclip.Stop()
    if Noclip.conn then
        Noclip.conn:Disconnect()
        Noclip.conn = nil
    end
    if Noclip.descConn then
        Noclip.descConn:Disconnect()
        Noclip.descConn = nil
    end
    NoclipRestore(Noclip.saved)
    Noclip.char = nil
    Noclip.parts = nil
    Noclip.saved = nil
end
end
if _G.Noclip then Noclip.Start() end
TVT[L("Tính năng chính")]:Toggle({
    Title = L("Đi xuyên tường"),
    Value = ConfigGet("Noclip"),
    Callback = Bind("Noclip", { Start = Noclip.Start, Stop = Noclip.Stop })
})

local BoatNoclip = {}
BoatNoclip.gen = 0
BoatNoclip.boat = nil
BoatNoclip.saved = setmetatable({}, { __mode = "k" })

local function BoatNoclipStrip(part)
    if part:IsA("BasePart") and part.CanCollide then
        BoatNoclip.saved[part] = true
        part.CanCollide = false
    end
end

local function BoatNoclipClear()
    for part in pairs(BoatNoclip.saved) do
        BoatNoclip.saved[part] = nil
        if part.Parent then
            pcall(function()
                part.CanCollide = true
            end)
        end
    end
    BoatNoclip.boat = nil
end

local function BoatNoclipRiding()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    if not seat then return nil end
    local boats = Workspace:FindFirstChild("Boats")
    if not boats then return nil end
    for _, boat in ipairs(boats:GetChildren()) do
        if seat:IsDescendantOf(boat) then return boat end
    end
    return nil
end

local function BoatNoclipTick()
    local boat = BoatNoclipRiding()
    if boat ~= BoatNoclip.boat then
        BoatNoclipClear()
        BoatNoclip.boat = boat
    end
    if not boat then return end
    for _, d in ipairs(boat:GetDescendants()) do
        BoatNoclipStrip(d)
    end
    local char = LocalPlayer.Character
    if char then
        for _, d in ipairs(char:GetDescendants()) do
            BoatNoclipStrip(d)
        end
    end
end

function BoatNoclip.Start()
    BoatNoclip.gen = BoatNoclip.gen + 1
    local gen = BoatNoclip.gen
    task.spawn(function()
        while BoatNoclip.gen == gen do
            pcall(BoatNoclipTick)
            task.wait(0.1)
        end
    end)
end

function BoatNoclip.Stop()
    BoatNoclip.gen = BoatNoclip.gen + 1
    BoatNoclipClear()
end

if _G.BoatNoclip then BoatNoclip.Start() end
TVT[L("Tính năng chính")]:Toggle({
    Title = L("Thuyền xuyên tường"),
    Value = ConfigGet("BoatNoclip"),
    Callback = Bind("BoatNoclip", { Start = BoatNoclip.Start, Stop = BoatNoclip.Stop })
})
do
    local FLY_MIN_SPEED, FLY_MAX_SPEED = 1, 10000
    local flySpeed = 50
    local FlyOn = false
    local FlyLoopConn = nil
    local FlyHoldConn = nil
    local FlyPanel = nil
    local FlySpeedBox = nil
    local FlyStartBtn = nil
    local FlyToggleWidget = nil
    local FlyControls = nil
    local flyAttachment, flyLv, flyAo
    local flyCharacter, flyHumanoid, flyRoot
    local flyLockedTracks, flyAnimateScript = {}, nil
    local FlyHidePanel

    local function FlyClampSpeed(v)
        v = math.floor(tonumber(v) or 50)
        if v < FLY_MIN_SPEED then v = FLY_MIN_SPEED end
        if v > FLY_MAX_SPEED then v = FLY_MAX_SPEED end
        return v
    end

    flySpeed = FlyClampSpeed(_G.FlySpeed)
    _G.FlySpeed = flySpeed

    local function FlyGetControls()
        if FlyControls then return FlyControls end
        pcall(function()
            local PlayerModule = require(LocalPlayer.PlayerScripts:WaitForChild("PlayerModule", 5))
            FlyControls = PlayerModule:GetControls()
        end)
        return FlyControls
    end

    local function FlySetSpeed(v)
        flySpeed = FlyClampSpeed(v)
        _G.FlySpeed = flySpeed
        if FlySpeedBox then FlySpeedBox.Text = tostring(flySpeed) end
        SaveConfiguration()
    end

    local function FlyStopHold()
        if FlyHoldConn then
            FlyHoldConn:Disconnect()
            FlyHoldConn = nil
        end
    end

    local function FlyClearPhysics()
        if flyAttachment then
            flyAttachment:Destroy()
            flyAttachment = nil
        end
        flyLv, flyAo = nil, nil
    end

    local function FlyLockPose()
        if not flyHumanoid or not flyCharacter then return end
        flyAnimateScript = flyCharacter:FindFirstChild("Animate")
        if flyAnimateScript then
            flyAnimateScript.Disabled = true
        end
        flyLockedTracks = {}
        for _, track in ipairs(flyHumanoid:GetPlayingAnimationTracks()) do
            track:AdjustSpeed(0)
            table.insert(flyLockedTracks, track)
        end
    end

    local function FlyUnlockPose()
        for _, track in ipairs(flyLockedTracks) do
            if track then
                pcall(function() track:AdjustSpeed(1) end)
            end
        end
        flyLockedTracks = {}
        if flyAnimateScript then
            flyAnimateScript.Disabled = false
            flyAnimateScript = nil
        elseif flyCharacter then
            local a = flyCharacter:FindFirstChild("Animate")
            if a then a.Disabled = false end
        end
    end

    local function FlyKeepPoseLocked()
        if not FlyOn or not flyHumanoid then return end
        for _, track in ipairs(flyHumanoid:GetPlayingAnimationTracks()) do
            if track.Speed ~= 0 then
                track:AdjustSpeed(0)
            end
        end
    end

    local function FlySetupPhysics()
        flyCharacter = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        flyHumanoid = flyCharacter:WaitForChild("Humanoid")
        flyRoot = flyCharacter:WaitForChild("HumanoidRootPart")

        FlyClearPhysics()
        if not FlyOn then return end

        FlyLockPose()
        flyHumanoid.PlatformStand = true

        flyAttachment = Instance.new("Attachment")
        flyAttachment.Parent = flyRoot

        flyLv = Instance.new("LinearVelocity")
        flyLv.MaxForce = 9e9
        flyLv.VectorVelocity = Vector3.zero
        flyLv.Attachment0 = flyAttachment
        flyLv.RelativeTo = Enum.ActuatorRelativeTo.World
        flyLv.Parent = flyAttachment

        flyAo = Instance.new("AlignOrientation")
        flyAo.MaxTorque = 9e9
        flyAo.Responsiveness = 200
        flyAo.Mode = Enum.OrientationAlignmentMode.OneAttachment
        flyAo.Attachment0 = flyAttachment
        flyAo.Parent = flyAttachment
    end

    local function FlyBindLoop()
        if FlyLoopConn then return end
        local controls = FlyGetControls()
        if not controls then return end
        FlyLoopConn = RunService.RenderStepped:Connect(function()
            if not FlyOn or not flyRoot or not flyLv or not flyAo or not workspace.CurrentCamera then
                return
            end
            FlyKeepPoseLocked()

            local cam = workspace.CurrentCamera
            local moveVector = controls:GetMoveVector()
            local direction = Vector3.zero

            if moveVector.Magnitude > 0 then
                local rawDirection = (cam.CFrame.LookVector * -moveVector.Z) + (cam.CFrame.RightVector * moveVector.X)
                if rawDirection.Magnitude > 0.001 then
                    direction = rawDirection.Unit
                end
            end

            if direction.Magnitude > 0 then
                local exactSpeed = math.floor(flySpeed * 1000) / 1000
                local targetVelocity = direction * exactSpeed
                flyLv.VectorVelocity = targetVelocity
                flyRoot.AssemblyLinearVelocity = targetVelocity
            else
                flyLv.VectorVelocity = Vector3.zero
                flyRoot.AssemblyLinearVelocity = Vector3.zero
            end

            flyAo.CFrame = cam.CFrame
        end)
    end

    local function FlySyncButtonText()
        if FlyStartBtn then
            FlyStartBtn.Text = FlyOn and L("Dừng") or L("Bắt đầu")
        end
    end

    local function FlyStart()
        if FlyOn then return end
        FlyOn = true
        FlySetupPhysics()
        FlyBindLoop()
        FlySyncButtonText()
    end

    local function FlyStop()
        if not FlyOn then return end
        FlyOn = false
        if FlyLoopConn then
            FlyLoopConn:Disconnect()
            FlyLoopConn = nil
        end
        if flyHumanoid then
            pcall(function() flyHumanoid.PlatformStand = false end)
        end
        FlyClearPhysics()
        FlyUnlockPose()
        FlySyncButtonText()
    end

    local function FlyDestroyPanel()
        FlyStopHold()
        if FlyPanel then
            FlyPanel:Destroy()
            FlyPanel = nil
        end
        FlySpeedBox = nil
        FlyStartBtn = nil
    end

    function FlyBuildPanel()
        if FlyPanel then return end
        local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
        local existing = PlayerGui:FindFirstChild("TVTFly")
        if existing then existing:Destroy() end

        local m = Instance.new("ScreenGui")
        local f = Instance.new("Frame")
        local u = Instance.new("TextButton")
        local d = Instance.new("TextButton")
        local o = Instance.new("TextButton")
        local t = Instance.new("TextLabel")
        local p = Instance.new("TextButton")
        local s = Instance.new("TextBox")
        local n = Instance.new("TextButton")
        local c = Instance.new("TextButton")
        local h = Instance.new("TextButton")
        local h2 = Instance.new("TextButton")

        m.Name = "TVTFly"
        m.Parent = PlayerGui
        m.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        m.ResetOnSpawn = false

        f.Parent = m
        f.BackgroundColor3 = Color3.fromRGB(163, 255, 137)
        f.BorderColor3 = Color3.fromRGB(103, 221, 213)
        f.Position = UDim2.new(0.100320168, 0, 0.379746825, 0)
        f.Size = UDim2.new(0, 190, 0, 57)
        f.Active = true
        f.Draggable = true

        local function b(x, y, z, q)
            x.Name = y
            x.Parent = f
            x.Position = z
            x.Size = q
            x.Font = Enum.Font.SourceSans
            x.Text = y
            x.TextColor3 = Color3.fromRGB(0, 0, 0)
            x.TextSize = 14
            x.TextScaled = true
            x.TextWrapped = true
        end

        b(u, "↑", UDim2.new(0, 0, 0, 0), UDim2.new(0, 44, 0, 28))
        u.BackgroundColor3 = Color3.fromRGB(79, 255, 152)
        u.Text = L("Tăng tốc")

        b(d, "↓", UDim2.new(0, 0, 0.491228074, 0), UDim2.new(0, 44, 0, 28))
        d.BackgroundColor3 = Color3.fromRGB(215, 255, 121)
        d.Text = L("Giảm tốc")

        o.Name = "onoff"
        o.Parent = f
        o.BackgroundColor3 = Color3.fromRGB(255, 249, 74)
        o.Position = UDim2.new(0.702823281, 0, 0.491228074, 0)
        o.Size = UDim2.new(0, 56, 0, 28)
        o.Font = Enum.Font.SourceSans
        o.Text = L("Bắt đầu")
        o.TextColor3 = Color3.fromRGB(0, 0, 0)
        o.TextScaled = true
        o.TextSize = 14
        o.TextWrapped = true

        b(p, "plus", UDim2.new(0.231578946, 0, 0, 0), UDim2.new(0, 45, 0, 28))
        p.BackgroundColor3 = Color3.fromRGB(133, 145, 255)
        p.Text = "+5"

        s.Parent = f
        s.Name = "speed"
        s.BackgroundColor3 = Color3.fromRGB(255, 85, 0)
        s.Position = UDim2.new(0.468421042, 0, 0.491228074, 0)
        s.Size = UDim2.new(0, 44, 0, 28)
        s.Font = Enum.Font.SourceSans
        s.Text = tostring(flySpeed)
        s.TextColor3 = Color3.fromRGB(0, 0, 0)
        s.TextScaled = true
        s.TextSize = 14
        s.TextWrapped = true
        s.ClearTextOnFocus = false
        s.TextEditable = true
        s.PlaceholderText = "1-10000"

        b(n, "mine", UDim2.new(0.231578946, 0, 0.491228074, 0), UDim2.new(0, 45, 0, 29))
        n.BackgroundColor3 = Color3.fromRGB(123, 255, 247)
        n.Text = "-5"

        t.Parent = f
        t.BackgroundColor3 = Color3.fromRGB(242, 60, 255)
        t.Position = UDim2.new(0.469327301, 0, 0, 0)
        t.Size = UDim2.new(0, 100, 0, 28)
        t.Font = Enum.Font.SourceSans
        t.Text = "TVT FLY"
        t.TextColor3 = Color3.fromRGB(0, 0, 0)
        t.TextScaled = true
        t.TextSize = 14
        t.TextWrapped = true

        c.Name = "Close"
        c.Parent = f
        c.BackgroundColor3 = Color3.fromRGB(225, 25, 0)
        c.Font = Enum.Font.SourceSans
        c.Size = UDim2.new(0, 45, 0, 28)
        c.Text = L("Đóng")
        c.TextSize = 30
        c.Position = UDim2.new(0, 0, -1, 27)

        h.Name = "minimize"
        h.Parent = f
        h.BackgroundColor3 = Color3.fromRGB(192, 150, 230)
        h.Font = Enum.Font.SourceSans
        h.Size = UDim2.new(0, 45, 0, 28)
        h.Text = L("Ẩn")
        h.TextSize = 30
        h.Position = UDim2.new(0, 44, -1, 27)

        h2.Name = "minimize2"
        h2.Parent = f
        h2.BackgroundColor3 = Color3.fromRGB(192, 150, 230)
        h2.Font = Enum.Font.SourceSans
        h2.Size = UDim2.new(0, 45, 0, 28)
        h2.Text = L("Hiện")
        h2.TextSize = 30
        h2.Position = UDim2.new(0, 44, -1, 57)
        h2.Visible = false

        FlyPanel, FlySpeedBox, FlyStartBtn = m, s, o
        FlySyncButtonText()

        o.MouseButton1Click:Connect(function()
            if FlyOn then
                FlyStop()
            else
                FlyStart()
            end
        end)

        p.MouseButton1Click:Connect(function()
            FlySetSpeed(flySpeed + 5)
        end)

        n.MouseButton1Click:Connect(function()
            FlySetSpeed(flySpeed - 5)
        end)

        local function startHold(delta)
            FlyStopHold()
            FlySetSpeed(flySpeed + delta)
            FlyHoldConn = RunService.Heartbeat:Connect(function()
                FlySetSpeed(flySpeed + delta)
            end)
        end

        u.MouseButton1Down:Connect(function() startHold(1) end)
        u.MouseButton1Up:Connect(FlyStopHold)
        u.MouseLeave:Connect(FlyStopHold)

        d.MouseButton1Down:Connect(function() startHold(-1) end)
        d.MouseButton1Up:Connect(FlyStopHold)
        d.MouseLeave:Connect(FlyStopHold)

        s.FocusLost:Connect(function()
            if s.Text == "" then
                s.Text = tostring(flySpeed)
                return
            end
            local ns = tonumber(s.Text)
            if ns then
                FlySetSpeed(ns)
            else
                s.Text = tostring(flySpeed)
            end
        end)

        c.MouseButton1Click:Connect(function()
            if FlyToggleWidget and FlyToggleWidget.Set then
                pcall(function() FlyToggleWidget:Set(false) end)
            else
                FlyHidePanel()
            end
        end)

        h.MouseButton1Click:Connect(function()
            u.Visible = false
            d.Visible = false
            o.Visible = false
            p.Visible = false
            s.Visible = false
            n.Visible = false
            h.Visible = false
            h2.Visible = true
            f.BackgroundTransparency = 1
            c.Position = UDim2.new(0, 0, -1, 57)
        end)

        h2.MouseButton1Click:Connect(function()
            u.Visible = true
            d.Visible = true
            o.Visible = true
            p.Visible = true
            s.Visible = true
            n.Visible = true
            h.Visible = true
            h2.Visible = false
            f.BackgroundTransparency = 0
            c.Position = UDim2.new(0, 0, -1, 27)
        end)
    end

    local function FlyShowPanel()
        FlyBuildPanel()
    end

    function FlyHidePanel()
        FlyStop()
        FlyDestroyPanel()
    end

    LocalPlayer.CharacterAdded:Connect(function()
        task.wait(0.15)
        flyCharacter = LocalPlayer.Character
        flyHumanoid = flyCharacter and flyCharacter:FindFirstChildOfClass("Humanoid")
        flyRoot = flyCharacter and flyCharacter:FindFirstChild("HumanoidRootPart")
        if FlyOn then
            FlySetupPhysics()
        end
    end)

    FlyToggleWidget = TVT[L("Tính năng chính")]:Toggle({
        Title = L("Bay"),
        Icon = "wind",
        Value = ConfigGet("Fly"),
        Callback = Bind("Fly", { Start = FlyShowPanel, Stop = FlyHidePanel })
    })
    if _G.Fly then
        FlyShowPanel()
    end
end
TVT["ESP"]:Toggle({
    Title = L("Bật/Tắt ESP"),
    Value = ConfigGet("ESPEnabled"),
    Callback = Bind("ESPEnabled", { Start = EnableESP, Stop = DisableESP })
})
TVT["ESP"]:Toggle({
    Title = L("Hiện tên người chơi"),
    Value = ConfigGet("ESP_Name"),
    Callback = Bind("ESP_Name")
})
TVT["ESP"]:Toggle({
    Title = L("Hiện cấp độ người chơi"),
    Value = ConfigGet("ESP_Level"),
    Callback = Bind("ESP_Level")
})
TVT["ESP"]:Toggle({
    Title = L("Hiện tiền thưởng người chơi"),
    Value = ConfigGet("ESP_Bounty"),
    Callback = Bind("ESP_Bounty")
})
TVT["ESP"]:Toggle({
    Title = L("Hiện trái ác quỷ"),
    Value = ConfigGet("ESP_Fruit"),
    Callback = Bind("ESP_Fruit")
})
TVT["ESP"]:Toggle({
    Title = L("Hiện khoảng cách"),
    Value = ConfigGet("ESP_Distance"),
    Callback = Bind("ESP_Distance")
})
TVT["ESP"]:Toggle({
    Title = L("Hiện máu"),
    Value = ConfigGet("ESP_HP"),
    Callback = Bind("ESP_HP")
})
TVT["ESP"]:Toggle({
    Title = L("Tô sáng người chơi"),
    Value = ConfigGet("ESP_Highlight"),
    Callback = Bind("ESP_Highlight")
})
local function SaveHexColor(key, color)
    _G[key] = string.format("%02X%02X%02X",
        math.floor(color.R * 255 + 0.5),
        math.floor(color.G * 255 + 0.5),
        math.floor(color.B * 255 + 0.5))
    SaveConfiguration()
end
TVT["ESP"]:Colorpicker({
    Title = L("Màu tô sáng"),
    Default = hexToColor3(_G.ESP_HighlightColor),
    Transparency = 0,
    Callback = function(color)
        SaveHexColor("ESP_HighlightColor", color)
    end
})
TVT["ESP"]:Divider()
TVT["ESP"]:Dropdown(LDropdown({
    Title = L("Kiểu hiển thị ESP"),
    Values = {"Cổ điển", "Kiểu thanh máu"},
    Value = NormalizeLayout(ConfigGet("ESP_Layout")),
    Callback = Bind("ESP_Layout")
}))
TVT["ESP"]:Toggle({
    Title = L("Hiện ảnh đại diện người chơi"),
    Value = ConfigGet("ESP_Avatar"),
    Callback = Bind("ESP_Avatar")
})
TVT["ESP"]:Dropdown(LDropdown({
    Title = L("Vị trí ảnh đại diện"),
    Values = {"Bên trái", "Bên phải"},
    Value = ConfigGet("ESP_AvatarSide"),
    Callback = Bind("ESP_AvatarSide")
}))
TVT["ESP"]:Colorpicker({
    Title = L("Màu tên"),
    Default = hexToColor3(_G.ESP_NameColor),
    Callback = function(color)
        SaveHexColor("ESP_NameColor", color)
    end
})
TVT["ESP"]:Colorpicker({
    Title = L("Màu cấp độ"),
    Default = hexToColor3(_G.ESP_LevelColor),
    Callback = function(color)
        SaveHexColor("ESP_LevelColor", color)
    end
})
TVT["ESP"]:Colorpicker({
    Title = L("Màu tiền thưởng"),
    Default = hexToColor3(_G.ESP_BountyColor),
    Callback = function(color)
        SaveHexColor("ESP_BountyColor", color)
    end
})
TVT["ESP"]:Colorpicker({
    Title = L("Màu trái ác quỷ"),
    Default = hexToColor3(_G.ESP_FruitColor),
    Callback = function(color)
        SaveHexColor("ESP_FruitColor", color)
    end
})
TVT["ESP"]:Colorpicker({
    Title = L("Màu khoảng cách"),
    Default = hexToColor3(_G.ESP_DistanceColor),
    Callback = function(color)
        SaveHexColor("ESP_DistanceColor", color)
    end
})
TVT["ESP"]:Colorpicker({
    Title = L("Màu máu"),
    Default = hexToColor3(_G.ESP_HPColor),
    Callback = function(color)
        SaveHexColor("ESP_HPColor", color)
    end
})
TVT["ESP"]:Slider({
    Title = L("Cỡ chữ ESP"),
    Value = {
        Min = 8,
        Max = 32,
        Default = ConfigGet("ESP_TextSize")
    },
    Callback = Bind("ESP_TextSize")
})

local function ApplyCameraZoom()
    if _G.currentZoom and _G.currentZoom > 0 then
        LocalPlayer.CameraMaxZoomDistance = _G.currentZoom
        LocalPlayer.CameraMinZoomDistance = 0.5
    else
        LocalPlayer.CameraMaxZoomDistance = 128
        LocalPlayer.CameraMinZoomDistance = 0.5
    end
end

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    ApplyCameraZoom()
end)

task.spawn(function()
    task.wait(0.5)
    ApplyCameraZoom()
end)

local DodgeNoCooldownRunning = false
local function DodgeNoCooldown()
    if _G.DodgeNoCooldown and not DodgeNoCooldownRunning then
        DodgeNoCooldownRunning = true
        task.spawn(function()
            if not getgc or not getupvalues or not setupvalue then DodgeNoCooldownRunning = false; return end

            for i,v in next, getgc() do
                local char = LocalPlayer.Character
                if char and char:FindFirstChild("Dodge") then
                    if typeof(v) == "function" and getfenv(v).script == char.Dodge then
                        for i2,v2 in next, getupvalues(v) do
                            if tostring(v2) == "0.4" then
                                task.spawn(function()
                                    repeat
                                        setupvalue(v,i2,0)
                                        task.wait(0.1)
                                    until not _G.DodgeNoCooldown
                                    DodgeNoCooldownRunning = false
                                end)
                            end
                        end
                    end
                end
            end
        end)
    end
end

if _G.DodgeNoCooldown then DodgeNoCooldown() end

LocalPlayer.CharacterAdded:Connect(function()
    if _G.DodgeNoCooldown then
        task.wait(1)
        DodgeNoCooldown()
    end
end)

local DashConnection = nil
local function ManageDashLength()
    if _G.DashLengthEnabled then
        if DashConnection then task.cancel(DashConnection) end
        DashConnection = task.spawn(function()
            while _G.DashLengthEnabled do
                task.wait(0.1)
                local character = LocalPlayer.Character
                if character then
                    local currentValue = character:GetAttribute("DashLength")
                    if currentValue ~= _G.DashLength then
                        character:SetAttribute("DashLength", _G.DashLength)
                        character:SetAttribute("DashLengthAir", _G.DashLength)
                    end
                end
            end
        end)
    else
        if DashConnection then
            local character = LocalPlayer.Character
            if character then
                character:SetAttribute("DashLength", 1)
                character:SetAttribute("DashLengthAir", 1)
            end
            task.cancel(DashConnection)
            DashConnection = nil
        end
    end
end
if _G.DashLengthEnabled then ManageDashLength() end

local lavaConnection = nil

local function CheckAndDestroyLava(v)
    if not v then return end
    local name = v.Name
    if name == "Lava" then
        pcall(function() v:Destroy() end)
    elseif name == "LavaParts" then
        local parent = v.Parent
        if parent then
            local pName = parent.Name
            if (pName == "CircleIsland" or pName == "GhostShipInterior") then
                 local grandParent = parent.Parent
                 if grandParent and grandParent.Name == "Map" then
                     pcall(function() v:Destroy() end)
                 end
            end
        end
    end
end

local function StartRemoveLava()
    -- Quét theo từng khung hình, Tránh duyệt toàn bộ cùng một lúc Workspace Làm treo quá trình tải
    task.spawn(function()
        for _, root in ipairs({ Workspace, ReplicatedStorage }) do
            local ok, list = pcall(function() return root:GetDescendants() end)
            if ok then
                for i = 1, #list do
                    local v = list[i]
                    local n = v.Name
                    if n == "Lava" or n == "LavaParts" then
                        CheckAndDestroyLava(v)
                    end
                    if i % 4000 == 0 then task.wait() end
                end
            end
            task.wait()
        end
    end)
end

local function StopRemoveLava()
    if lavaConnection then
        lavaConnection:Disconnect()
        lavaConnection = nil
    end
end

local function DoRemoveFog()
    pcall(function()
        local lightingService = game:GetService("Lighting")
        if lightingService:FindFirstChild("LightingLayers") then lightingService.LightingLayers:Destroy() end
        if lightingService:FindFirstChild("Sky") then lightingService.Sky:Destroy() end
        lightingService.FogEnd = 9000000000
    end)
end

if _G.RemoveLava then StartRemoveLava() end
if _G.RemoveFog then DoRemoveFog() end

local walkOnWaterConn = nil
local walkOnWaterState = nil
local waterRemoverConn = nil
local waterPlaneMissingWarned = false

local function SetWaterWalkOverride(value)
    local enabled = value == true
    _G.WalkOnWater = enabled
    _G.TVTWaterWalkOverride = enabled
    if type(TVTSessionEnv) == "table" then
        TVTSessionEnv.TVTWaterWalkOverride = enabled
    end
end

local function GetWaterBasePlane()
    local map = Workspace:FindFirstChild("Map")
    local plane = map and map:FindFirstChild("WaterBase-Plane", true)
    if plane and plane:IsA("BasePart") then return plane end
    return nil
end

local function RestoreWaterBasePlane()
    local state = walkOnWaterState
    if not state then return end
    local plane = state.Plane
    if plane and plane.Parent then
        pcall(function()
            if state.AppliedSize and plane.Size == state.AppliedSize then
                plane.Size = state.OriginalSize
            end
            if state.AppliedCFrame and plane.CFrame == state.AppliedCFrame then
                plane.CFrame = state.OriginalCFrame
            end
            if plane.Anchored == true then
                plane.Anchored = state.OriginalAnchored
            end
            if plane.CanCollide == true then
                plane.CanCollide = state.OriginalCanCollide
            end
            if state.OriginalCollisionGroup and plane.CollisionGroup == "Default" then
                plane.CollisionGroup = state.OriginalCollisionGroup
            end
        end)
    end
    walkOnWaterState = nil
end

local function ApplyWaterBasePlane()
    if _G.RemoveWater then return false end
    local plane = GetWaterBasePlane()
    if not plane then
        RestoreWaterBasePlane()
        if _G.WalkOnWater and not waterPlaneMissingWarned then
            waterPlaneMissingWarned = true
            pcall(function()
                WindUI:Notify({
                    Title = "TVT | Đi trên nước",
                    Content = "Không tìm thấy WaterBase-Plane trong Map. Có thể game chưa tải xong hoặc Remove Water đã xóa mặt phẳng; hãy tắt Remove Water rồi thử lại.",
                    Duration = 7
                })
            end)
        end
        return false
    end
    waterPlaneMissingWarned = false
    if walkOnWaterState and walkOnWaterState.Plane ~= plane then
        RestoreWaterBasePlane()
    end
    if not walkOnWaterState then
        local originalSize = plane.Size
        local originalCFrame = plane.CFrame
        local targetSize = Vector3.new(
            math.max(originalSize.X, 1000),
            math.max(originalSize.Y, 112),
            math.max(originalSize.Z, 1000)
        )
        local originalCollisionGroup
        pcall(function() originalCollisionGroup = plane.CollisionGroup end)
        walkOnWaterState = {
            Plane = plane,
            OriginalSize = originalSize,
            OriginalCFrame = originalCFrame,
            OriginalCanCollide = plane.CanCollide,
            OriginalAnchored = plane.Anchored,
            OriginalCollisionGroup = originalCollisionGroup,
            AppliedSize = targetSize,
            AppliedCFrame = originalCFrame
        }
    end
    local state = walkOnWaterState
    -- Use the common Blox Fruits water-walk layout: a 112-stud collision plane
    -- centered at the original WaterBase-Plane CFrame. Do not shift it downward;
    -- that would leave the collision surface below the visible sea surface.
    if plane.Size ~= state.AppliedSize then plane.Size = state.AppliedSize end
    if plane.CFrame ~= state.AppliedCFrame then plane.CFrame = state.AppliedCFrame end
    plane.Anchored = true
    pcall(function() plane.CollisionGroup = "Default" end)
    plane.CanCollide = true
    return true
end

local function StartWalkOnWater()
    SetWaterWalkOverride(true)
    if _G.RemoveWater then
        _G.RemoveWater = false
        if waterRemoverConn then
            pcall(task.cancel, waterRemoverConn)
            waterRemoverConn = nil
        end
    end
    if walkOnWaterConn then
        pcall(ApplyWaterBasePlane)
        return
    end
    walkOnWaterConn = RunService.Heartbeat:Connect(function()
        if not _G.WalkOnWater then return end
        pcall(ApplyWaterBasePlane)
    end)
    pcall(ApplyWaterBasePlane)
end

local function StopWalkOnWater()
    SetWaterWalkOverride(false)
    if walkOnWaterConn then
        walkOnWaterConn:Disconnect()
        walkOnWaterConn = nil
    end
    RestoreWaterBasePlane()
end

local function TVTSetWaterWalk(value)
    if value == true then StartWalkOnWater() else StopWalkOnWater() end
end
_G.TVTSetWaterWalk = TVTSetWaterWalk
if type(getgenv) == "function" then
    local envOK, env = pcall(getgenv)
    if envOK and type(env) == "table" then env.TVTSetWaterWalk = TVTSetWaterWalk end
end

SetWaterWalkOverride(_G.WalkOnWater == true)
if _G.WalkOnWater then StartWalkOnWater() end

local function WaterRemoveTick()
    pcall(function()
        local map = Workspace:FindFirstChild("Map")
        local waterBase = map and map:FindFirstChild("WaterBase-Plane", true)
        if waterBase then
            waterBase:Destroy()
        end
    end)
end

local function StartRemoveWater()
    if _G.WalkOnWater then StopWalkOnWater() end
    if waterRemoverConn then return end
    WaterRemoveTick()
    waterRemoverConn = task.spawn(function()
        while _G.RemoveWater do
            task.wait(5)
            if not _G.RemoveWater then break end
            WaterRemoveTick()
        end
        waterRemoverConn = nil
    end)
end

local function StopRemoveWater()
    _G.RemoveWater = false
    if waterRemoverConn then
        pcall(task.cancel, waterRemoverConn)
        waterRemoverConn = nil
    end
end

if _G.RemoveWater then StartRemoveWater() end

local CLICK_JUMP_DISTANCE = 300
local clickJumpConn = nil

local function ClickJumpDo()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return end

    local cam = Workspace.CurrentCamera
    if not cam then return end

    local ok, ray = pcall(function()
        return cam:ViewportPointToRay(UIS:GetMouseLocation().X, UIS:GetMouseLocation().Y)
    end)
    if not ok or not ray then return end

    local dir = ray.Direction
    if dir.Magnitude < 0.0001 then return end
    dir = dir.Unit

    pcall(function()
        for _, part in ipairs(char:GetChildren()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end)

    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    hrp.CFrame = CFrame.new(hrp.Position + dir * CLICK_JUMP_DISTANCE)
end

local function StartClickJump()
    if clickJumpConn then return end
    clickJumpConn = UIS.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if not _G.ClickJump then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        pcall(ClickJumpDo)
    end)
end

local function StopClickJump()
    if clickJumpConn then
        clickJumpConn:Disconnect()
        clickJumpConn = nil
    end
end

if _G.ClickJump then StartClickJump() end

local StartBringMobs, StopBringMobs

do
-- Gom quái (chuyển từ main.lua): gắn BodyPosition vào từng quái để kéo lại, không ép CFrame ở mỗi khung hình
local BRING_RANGE = 400          -- Bán kính tối đa tính từ nhân vật để kéo quái
local BRING_FEET_OFFSET = 20     -- Khoảng cách kéo quái xuống dưới HRP (ngay dưới chân nhân vật)
local BRING_MAX_ACTIVE = 8       -- Số quái tối đa được kéo cùng lúc
local BRING_NEW_PER_SCAN = 4     -- Số quái mới thêm tối đa mỗi lần quét
local BRING_SCAN_INTERVAL = 0.25

local BringJobs = {}
local bringRunning = false
local bringGen = 0
local simAt = 0

local function IsNoBringMob(model)
    local name = model and model.Name or ""
    return name == "Tyrant of the Skies" or name:find("Snowman", 1, true) ~= nil
end

local function GetFeetPosition()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return nil end
    return hrp.Position - Vector3.new(0, BRING_FEET_OFFSET, 0)
end

local function ClearBringJobs()
    for mob, job in pairs(BringJobs) do
        job.Done = true
        BringJobs[mob] = nil
    end
end

local function BringStart(mob)
    if BringJobs[mob] or IsNoBringMob(mob) then return end
    local root = mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart
    local hum = mob:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end
    local job = { Done = false, ExpireAt = tick() + 60 }
    BringJobs[mob] = job
    task.spawn(function()
        local bodyPos = root:FindFirstChild("BringBodyPos")
        if not bodyPos then
            bodyPos = Instance.new("BodyPosition")
            bodyPos.Name = "BringBodyPos"
            bodyPos.MaxForce = Vector3.new(1000000, 1000000, 1000000)
            bodyPos.P = 8000
            bodyPos.D = 600
            bodyPos.Position = root.Position
            bodyPos.Parent = root
        end
        pcall(function() hum.WalkSpeed = 0 end)
        pcall(function() hum.JumpPower = 0 end)
        local failCount = 0
        while _G.BringMobs and not job.Done and mob.Parent and root.Parent and hum.Health > 0
            and tick() < job.ExpireAt do
            local feet = GetFeetPosition()
            if feet and (root.Position - feet).Magnitude <= BRING_RANGE + 100 then
                for _, part in ipairs(mob:GetChildren()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
                bodyPos.Position = feet
                if (root.Position - feet).Magnitude > 1 then
                    root.CFrame = CFrame.new(feet)
                end
                failCount = 0
            else
                failCount = failCount + 1
            end
            if failCount > 15 then break end
            task.wait(0.04)
        end
        job.Done = true
        if BringJobs[mob] == job then BringJobs[mob] = nil end
        pcall(function()
            if bodyPos and bodyPos.Parent then bodyPos:Destroy() end
            for _, part in ipairs(mob:GetChildren()) do
                if part:IsA("BasePart") then part.CanCollide = true end
            end
        end)
    end)
end

local function BringScan()
    local feet = GetFeetPosition()
    if not feet then return end

    local now = tick()
    if now - simAt > 3 then
        simAt = now
        pcall(function()
            if sethiddenproperty then
                local sim = math.clamp(BRING_RANGE + 50, 100, 500)
                sethiddenproperty(LocalPlayer, "SimulationRadius", sim)
                sethiddenproperty(LocalPlayer, "MaxSimulationRadius", sim)
            end
        end)
    end

    local active = 0
    for mob, job in pairs(BringJobs) do
        local hum = mob:FindFirstChildOfClass("Humanoid")
        if not mob.Parent or not hum or hum.Health <= 0 then
            job.Done = true
            BringJobs[mob] = nil
        else
            job.ExpireAt = now + 60
            active = active + 1
        end
    end
    if active >= BRING_MAX_ACTIVE then return end

    local enemies = Workspace:FindFirstChild("Enemies")
    if not enemies then return end
    local candidates = {}
    for _, v in ipairs(enemies:GetChildren()) do
        if not BringJobs[v] and v:IsA("Model") and not IsNoBringMob(v) then
            local hum = v:FindFirstChildOfClass("Humanoid")
            local root = v:FindFirstChild("HumanoidRootPart") or v.PrimaryPart
            if hum and hum.Health > 0 and root then
                local d = (root.Position - feet).Magnitude
                if d <= BRING_RANGE then
                    candidates[#candidates + 1] = { mob = v, d = d }
                end
            end
        end
    end
    table.sort(candidates, function(a, b) return a.d < b.d end)
    local limit = math.min(BRING_NEW_PER_SCAN, BRING_MAX_ACTIVE - active)
    for i = 1, math.min(limit, #candidates) do
        BringStart(candidates[i].mob)
    end
end

StartBringMobs = function()
    if bringRunning then return end
    bringRunning = true
    bringGen = bringGen + 1
    local myGen = bringGen
    task.spawn(function()
        while bringGen == myGen and _G.BringMobs do
            pcall(BringScan)
            task.wait(BRING_SCAN_INTERVAL)
        end
        if bringGen == myGen then
            bringRunning = false
            ClearBringJobs()
        end
    end)
end

StopBringMobs = function()
    _G.BringMobs = false
    bringRunning = false
    bringGen = bringGen + 1
    ClearBringJobs()
end
end

if _G.BringMobs then StartBringMobs() end

TVT[L("Khác")]:Slider({
    Title = L("Khoảng cách zoom camera"),
    Value = {
        Min = 1,
        Max = 10000,
        Default = _G.currentZoom or 128
    },
    Callback = function(value)
        _G.currentZoom = value
        ApplyCameraZoom()
        SaveConfiguration()
    end
})

TVT[L("Khác")]:Toggle({
    Title = L("Lướt không hồi chiêu"),
    Value = _G.DodgeNoCooldown,
    Callback = function(v)
        _G.DodgeNoCooldown = v
        if v then DodgeNoCooldown() end
        SaveConfiguration()
    end
})

TVT[L("Khác")]:Toggle({
    Title = L("Bật chỉnh khoảng cách lướt"),
    Value = _G.DashLengthEnabled,
    Callback = function(state)
        _G.DashLengthEnabled = state
        ManageDashLength()
        SaveConfiguration()
    end
})

TVT[L("Khác")]:Slider({
    Title = L("Khoảng cách lướt"),
    Value = {
        Min = 20,
        Max = 300,
        Default = _G.DashLength or 50
    },
    Callback = function(value)
        _G.DashLength = value
        if _G.DashLengthEnabled then ManageDashLength() end
        SaveConfiguration()
    end
})

TVT[L("Khác")]:Button({
    Title = L("Giảm chất lượng đồ họa"),
    Icon = "monitor",
    Callback = function()
        pcall(function()
            for _, descendant in pairs(game:GetDescendants()) do
                if descendant:IsA("Part") or descendant:IsA("Union") or descendant:IsA("CornerWedgePart") or descendant:IsA("TrussPart") then
                    descendant.Material = "Plastic"
                    descendant.Reflectance = 0
                elseif descendant:IsA("Decal") or descendant:IsA("Texture") then
                    descendant.Transparency = 1
                elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") then
                    descendant.Lifetime = NumberRange.new(0)
                elseif descendant:IsA("Explosion") then
                    descendant.BlastPressure = 1
                    descendant.BlastRadius = 1
                elseif descendant:IsA("Fire") or descendant:IsA("SpotLight") or descendant:IsA("Smoke") then
                    descendant.Enabled = false
                end
            end
        end)
    end
})

TVT[L("Khác")]:Toggle({
    Title = L("Xóa dung nham (vào lại game để khôi phục)"),
    Value = ConfigGet("RemoveLava"),
    Callback = Bind("RemoveLava", { Start = StartRemoveLava, Stop = StopRemoveLava })
})

TVT[L("Khác")]:Toggle({
    Title = L("Xóa sương mù (vào lại game để khôi phục)"),
    Value = ConfigGet("RemoveFog"),
    Callback = Bind("RemoveFog", function(v)
        if v then DoRemoveFog() end
    end)
})

TVT[L("Khác")]:Toggle({
    Title = L("Đi trên mặt nước"),
    Value = ConfigGet("WalkOnWater"),
    Callback = Bind("WalkOnWater", { Start = StartWalkOnWater, Stop = StopWalkOnWater })
})

TVT[L("Khác")]:Toggle({
    Title = L("Xóa mặt nước"),
    Value = ConfigGet("RemoveWater"),
    Callback = Bind("RemoveWater", { Start = StartRemoveWater, Stop = StopRemoveWater })
})

TVT[L("Khác")]:Toggle({
    Title = L("Mở giới hạn FPS (chỉ PC)"),
    Value = false,
    Callback = function(v)
        if v and setfpscap then
            setfpscap(999)
        end
    end
})

TVT[L("Khác")]:Toggle({
    Title = L("Dịch chuyển bằng chuột trái"),
    Value = ConfigGet("ClickJump"),
    Callback = Bind("ClickJump", { Start = StartClickJump, Stop = StopClickJump })
})

TVT[L("Khác")]:Toggle({
    Title = "Bring Mob",
    Value = ConfigGet("BringMobs") or false,
    Callback = Bind("BringMobs", { Start = StartBringMobs, Stop = StopBringMobs })
})

TVT[L("Tiện ích")]:Button({
    Title = L("Đặt lại chỉ số"),
    Icon = "refresh-cw",
    Callback = function()
        local args = {
            "BlackbeardReward",
            "Refund",
            "2"
        }
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
})
TVT[L("Tiện ích")]:Button({
    Title = L("Đổi lại tộc"),
    Icon = "shuffle",
    Callback = function()
        local args = {
            "BlackbeardReward",
            "Reroll",
            "2"
        }
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
})
TVT[L("Tiện ích")]:Button({
    Title = L("Chuyển sang Hải tặc"),
    Icon = "anchor",
    Callback = function()
        local args = {
            "SetTeam",
            "Pirates"
        }
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
})
TVT[L("Tiện ích")]:Button({
    Title = L("Chuyển sang Hải quân"),
    Icon = "shield",
    Callback = function()
        local args = {
            "SetTeam",
            "Marines"
        }
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
})
TVT[L("Tiện ích")]:Button({
    Title = L("Đổi sang tộc Ghoul"),
    Icon = "moon",
    Callback = function()
        local args = {"Ectoplasm", "Change", 4}
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
})
TVT[L("Tiện ích")]:Button({
    Title = L("Đổi sang tộc Cyborg"),
    Icon = "cpu",
    Callback = function()
        local args = {"CyborgTrainer", "Buy"}
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
})

-- ================================================================
-- TVT BRAND ASSET: embedded 3x3 animated chrome logo sprite sheet.
-- Cached locally with getcustomasset/getsynasset; no RJR banner module.
-- ================================================================
do
    local TVTBrandData = [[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]]
    local TVTAlphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local TVTValues = {}
    for i = 1, #TVTAlphabet do
        TVTValues[TVTAlphabet:sub(i, i)] = i - 1
    end

    local function TVTDecodeImage(data)
        local chunks, bytes = {}, {}
        for i = 1, #data, 4 do
            local c1, c2 = data:sub(i, i), data:sub(i + 1, i + 1)
            local c3, c4 = data:sub(i + 2, i + 2), data:sub(i + 3, i + 3)
            local n = (TVTValues[c1] or 0) * 262144
                + (TVTValues[c2] or 0) * 4096
                + (TVTValues[c3] or 0) * 64
                + (TVTValues[c4] or 0)
            bytes[#bytes + 1] = string.char(math.floor(n / 65536) % 256)
            if c3 ~= "=" and c3 ~= "" then
                bytes[#bytes + 1] = string.char(math.floor(n / 256) % 256)
            end
            if c4 ~= "=" and c4 ~= "" then
                bytes[#bytes + 1] = string.char(n % 256)
            end
            if #bytes >= 4096 then
                chunks[#chunks + 1] = table.concat(bytes)
                bytes = {}
            end
        end
        chunks[#chunks + 1] = table.concat(bytes)
        return table.concat(chunks)
    end

    local env = (type(getgenv) == "function" and getgenv()) or _G
    local TVTAssetPath = "TVT_Hub/TVT_Banner_Spritesheet_Lite.png"
    local TVTAsset
    local TVTLoader = (type(getcustomasset) == "function" and getcustomasset)
        or (type(getsynasset) == "function" and getsynasset)

    if type(TVTLoader) == "function" and type(writefile) == "function" then
        local imageBytes = TVTDecodeImage(TVTBrandData)
        local okAsset, result = pcall(function()
            if type(isfolder) == "function" and type(makefolder) == "function" then
                if not isfolder("TVT_Hub") then makefolder("TVT_Hub") end
            end
            writefile(TVTAssetPath, imageBytes)
            return TVTLoader(TVTAssetPath)
        end)
        if not okAsset then
            TVTAssetPath = "TVT_Banner_Spritesheet_Lite.png"
            okAsset, result = pcall(function()
                writefile(TVTAssetPath, imageBytes)
                return TVTLoader(TVTAssetPath)
            end)
        end
        if okAsset and type(result) == "string" and result ~= "" then
            TVTAsset = result
        end
    end

    local TVTMountedBanners = setmetatable({}, { __mode = "k" })
    local function TVTMountBrandBanner(target)
        if typeof(target) ~= "Instance" or not target:IsA("ImageLabel") then
            return false
        end
        target.BackgroundColor3 = Color3.fromRGB(7, 8, 11)
        target.BackgroundTransparency = 0
        target.ScaleType = Enum.ScaleType.Fit

        if not TVTAsset then
            target.Image = "https://courageous-teal-ia8kw2ae.edgeone.dev/file.png"
            target.ImageRectSize = Vector2.zero
            target.ImageRectOffset = Vector2.zero
            return false
        end

        target.Image = TVTAsset
        target.ImageTransparency = 0
        target.ImageRectSize = Vector2.new(96, 96)
        if TVTMountedBanners[target] then return true end

        local handle = { Stopped = false }
        TVTMountedBanners[target] = handle
        task.spawn(function()
            local frame = 0
            while not handle.Stopped and target.Parent do
                target.ImageRectOffset = Vector2.new((frame % 3) * 96, math.floor(frame / 3) * 96)
                frame = (frame + 1) % 9
                task.wait(1.0)
            end
            TVTMountedBanners[target] = nil
        end)
        target.AncestryChanged:Connect(function(_, parent)
            if not parent then handle.Stopped = true end
        end)
        return true
    end

    env.TVTBrandBannerAsset = TVTAsset
    env.TVTMountBrandBanner = TVTMountBrandBanner
    _G.TVTBrandBannerAsset = TVTAsset
    _G.TVTMountBrandBanner = TVTMountBrandBanner
end

local DISCORD_INVITE_URL = "https://discord.gg/M9S6s5JzbU"
local DiscordCard = TVT[L("Cộng đồng")]:Paragraph({
    Title = "TVT Hub",
    Desc = L("Tham gia máy chủ cộng đồng của chúng tôi") .. "\n" .. DISCORD_INVITE_URL .. "\n\nPhát triển bởi TVT",
    Thumbnail = "",
    ThumbnailSize = 120,
    Buttons = {{
        Title = L("Sao chép liên kết mời Discord"),
        Callback = function()
            local writers = {
                setclipboard,
                toclipboard,
                writeclipboard,
                type(syn) == "table" and syn.write_clipboard or nil
            }
            for _, writer in ipairs(writers) do
                if type(writer) == "function" then
                    if select(1, pcall(writer, DISCORD_INVITE_URL)) then break end
                end
            end
            WindUI:Notify({ Type = "Success", Title = "TVT Hub", Content = L("Đã sao chép liên kết Discord"), Duration = 3 })
        end
    }}
})
-- Mount the animated TVT emblem on the community card.
pcall(function()
    local env = (type(getgenv) == "function" and getgenv()) or _G
    local thumb = DiscordCard and DiscordCard.UIElements and DiscordCard.UIElements.Thumbnail
    if thumb and type(env.TVTMountBrandBanner) == "function" then
        env.TVTMountBrandBanner(thumb)
    end
end)
pcall(function() Window:SelectTab(TVT[L("Tính năng chính")].Index) end)



TVT[L("Máy chủ")]:Button({
    Title = L("Vào lại máy chủ"),
    Callback = function()
        local env = (type(getgenv) == "function" and getgenv()) or _G
        env.IsServerHopping = true
        env.ShuttingDown = true
        local args = {
            "teleport",
            game.JobId
        }
        game:GetService("ReplicatedStorage"):WaitForChild("__ServerBrowser"):InvokeServer(unpack(args))
    end
})

local function FormatNumber(n)
    local s = tostring(math.floor(tonumber(n) or 0))
    local left, num, right = s:match("^([^%d]*%d)(%d*)(.-)$")
    return left .. (num:reverse():gsub("(%d%d%d)", "%1,"):reverse()) .. right
end

local function ApplyPlayerRange(label)
    _G.HopPlayerRange = label
    local minPlayers, maxPlayers = label:match("(%d+)%-(%d+)")
    if minPlayers and maxPlayers then
        _G.HopMinPlayers = tonumber(minPlayers)
        _G.HopMaxPlayers = tonumber(maxPlayers)
        return
    end
    _G.HopMinPlayers = 1
    _G.HopMaxPlayers = 12
end

local function ApplyBountyRange(label)
    _G.HopBountyRange = label
    local minOnly = label:match("Trên ([%d%.]+) triệu")
    if minOnly then
        local value = tonumber(minOnly) or 0
        _G.HopMinBounty = value * 1000000 + 1
        _G.HopMaxBounty = 999999999
        return
    end
    _G.HopMinBounty = 0
    _G.HopMaxBounty = 999999999
end

local function ParseServerInfo(text)
    if type(text) ~= "string" or text == "" then return nil end
    local region = text:match("Region:%s*(.-)%s*%-%s*Players:")
    local cur, max = text:match("Players:%s*(%d+)%s*/%s*(%d+)")
    local bt = text:match("Bounty:%s*([%d,]+)")
    if not cur or not max or not bt then return nil end
    local bounty = tonumber((bt:gsub(",", "")))
    if not bounty then return nil end
    return { Region = region or "Unknown", Players = tonumber(cur), MaxPlayers = tonumber(max), Bounty = bounty }
end

local function IsServerAllowed(info)
    if not info then return false end
    if info.Players < _G.HopMinPlayers or info.Players > _G.HopMaxPlayers then return false end
    if info.Bounty < _G.HopMinBounty or info.Bounty > _G.HopMaxBounty then return false end
    return true
end

ApplyPlayerRange(_G.HopPlayerRange)
ApplyBountyRange(_G.HopBountyRange)

function TVTPublishServerHopConfig()
    local env = (type(getgenv) == "function" and getgenv()) or _G
    local config = {
        Region = tostring(_G.ServerRegion or "Singapore"),
        MinPlayers = tonumber(_G.HopMinPlayers) or 1,
        MaxPlayers = tonumber(_G.HopMaxPlayers) or 12,
        MinBounty = tonumber(_G.HopMinBounty) or 0,
        MaxBounty = tonumber(_G.HopMaxBounty) or 999999999,
        MaxStaySeconds = tonumber(_G.AutoBountyMaxStaySeconds) or 360,
    }
    env.TVTServerHopConfig = config
    _G.TVTServerHopConfig = config
    return config
end
TVTPublishServerHopConfig()

local ServerHopCache = { List = nil, Fetching = false }

local function FetchServerList(timeout)
    local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
    if not browser then return nil end
    local servers, pending = {}, 0
    for page = 1, 100 do
        pending = pending + 1
        task.delay(page * 0.02, function()
            local ok, result = pcall(function()
                return browser:InvokeServer(page)
            end)
            if not ok then
                local tries = 0
                repeat
                    task.wait(0.5)
                    tries = tries + 1
                    ok, result = pcall(function()
                        return browser:InvokeServer(page)
                    end)
                until ok or tries >= 2
            end
            if ok and type(result) == "table" then
                for job, info in pairs(result) do
                    if type(info) == "table" then
                        servers[job] = {
                            Region = tostring(info.Region or "Unknown"),
                            Count = tonumber(info.Count) or 0,
                            Bounty = tonumber(info.Bounty) or 0,
                        }
                    end
                end
            end
            pending = pending - 1
        end)
    end
    local deadline = tick() + (timeout or 20)
    while pending > 0 and tick() < deadline do
        task.wait(0.1)
    end
    return servers
end

local function GetServerList()
    if ServerHopCache.List then
        return ServerHopCache.List
    end
    if ServerHopCache.Fetching then
        local deadline = tick() + 25
        while ServerHopCache.Fetching and tick() < deadline do
            task.wait(0.1)
        end
        return ServerHopCache.List
    end
    ServerHopCache.Fetching = true
    local ok, servers = pcall(FetchServerList, 20)
    ServerHopCache.Fetching = false
    if ok and type(servers) == "table" and next(servers) ~= nil then
        ServerHopCache.List = servers
    end
    return ServerHopCache.List
end

local function MatchServerRegion(info)
    if not info then return false end
    local regionFilter = tostring(_G.ServerRegion or ""):lower()
    if regionFilter ~= "" and regionFilter ~= "ngẫu nhiên" and regionFilter ~= "random" then
        local region = tostring(info.Region or ""):lower()
        if not region:find(regionFilter, 1, true) then return false end
    end
    return true
end

local function MatchServerInfo(info)
    if not MatchServerRegion(info) then return false end
    local count = tonumber(info.Count) or 0
    if count < _G.HopMinPlayers or count > _G.HopMaxPlayers then return false end
    local bounty = tonumber(info.Bounty) or 0
    if bounty < _G.HopMinBounty or bounty > _G.HopMaxBounty then return false end
    return true
end

local function PickServer(servers)
    if type(servers) ~= "table" then return nil, false end
    local currentJob = tostring(game.JobId)
    local strictMatches, relaxedMatches = {}, {}
    for job, info in pairs(servers) do
        if tostring(job) ~= currentJob then
            local item = {
                Job = tostring(job),
                Region = tostring(info.Region or "Unknown"),
                Count = tonumber(info.Count) or 0,
                Bounty = tonumber(info.Bounty) or 0,
            }
            if MatchServerInfo(info) then
                table.insert(strictMatches, item)
            elseif MatchServerRegion(info) then
                table.insert(relaxedMatches, item)
            end
        end
    end
    if #strictMatches > 0 then
        return strictMatches[math.random(1, #strictMatches)], false
    end
    if #relaxedMatches > 0 then
        return relaxedMatches[math.random(1, #relaxedMatches)], true
    end
    return nil, false
end

local function LegacyServerHop()
    local PlayerGui = LocalPlayer.PlayerGui
    if not PlayerGui:FindFirstChild("ServerBrowser") then return false end

    PlayerGui.ServerBrowser.Enabled = true
    task.wait(0.1)

    local Filters = PlayerGui.ServerBrowser.Frame:FindFirstChild("Filters")
    local SearchRegion = Filters and Filters:FindFirstChild("SearchRegion")
    local TextBox = SearchRegion and SearchRegion:FindFirstChild("TextBox")
    if not TextBox then return false end

    TextBox.Text = _G.ServerRegion

    local Full = Filters and Filters:FindFirstChild("Full")
    local FullCheck = Full and Full:FindFirstChild("Check")
    if FullCheck then
        FullCheck.Text = "\226\156\148\239\184\143"
        task.wait(0.1)
    end

    local ScrollingFrame = PlayerGui.ServerBrowser.Frame.ScrollingFrame
    local FakeScroll = PlayerGui.ServerBrowser.Frame.FakeScroll
    local Inside = FakeScroll.Inside

    task.spawn(function()
        while getgenv().IsServerHopping do
            ScrollingFrame.CanvasPosition = Vector2.new(0, math.random(100, 7000))
            task.wait(0.3)
        end
    end)

    task.wait()

    local currentJobId = game.JobId
    local ServerBrowserRemote = ReplicatedStorage:WaitForChild("__ServerBrowser")
    local passes = 0

    while getgenv().IsServerHopping and passes < 6 do
        passes = passes + 1
        for _, template in ipairs(Inside:GetChildren()) do
            if template.Name == "Template" then
                local joinButton = template:FindFirstChild("Join")
                local textLabel = template:FindFirstChild("TextLabel")
                local info = textLabel and ParseServerInfo(textLabel.Text)

                if joinButton and info and IsServerAllowed(info) then
                    local job = joinButton:GetAttribute("Job")
                    if job and tostring(job):find("-", 1, true) then
                        job = tostring(job)
                        if job ~= currentJobId then
                            WindUI:Notify({
                                Title = L("Đã tìm thấy máy chủ phù hợp"),
                                Content = L("Khu vực: ") .. tostring(info.Region) .. "\n"
                                    .. L("Số người: ") .. info.Players .. "/" .. info.MaxPlayers .. "\n"
                                    .. L("Tiền thưởng: ") .. FormatNumber(info.Bounty),
                                Icon = "wind",
                                Duration = 5
                            })

                            local success = pcall(function()
                                ServerBrowserRemote:InvokeServer("teleport", job)
                            end)
                            if not success then
                                pcall(function()
                                    ServerBrowserRemote:InvokeServer("teleport", job)
                                end)
                            end
                            task.wait(0.3)
                            return true
                        end
                    end
                end
            end
        end
        task.wait(3)
    end
    return false
end

TVT[L("Máy chủ")]:Dropdown({
    Title = L("Chọn khu vực máy chủ"),
    Desc = L("Khu vực máy chủ dùng khi đổi server"),
    Values = {"Ngẫu nhiên", "Oregon", "Florida", "Texas", "California", "Hong Kong", "Germany", "Brazil", "Singapore"},
    Value = _G.ServerRegion,
    Callback = function(v)
        _G.ServerRegion = v
        TVTPublishServerHopConfig()
        SaveConfiguration()
        WindUI:Notify({ Title = L("Cài đặt khu vực"), Content = L("Đã chuyển sang: ") .. v, Duration = 2 })
    end
})

TVT[L("Máy chủ")]:Dropdown({
    Title = L("Chọn số người chơi"),
    Desc = L("Lọc số lượng người chơi khi đổi server"),
    Values = {"1-12", "3-12", "5-12", "7-12", "9-12"},
    Value = _G.HopPlayerRange,
    Callback = function(v)
        ApplyPlayerRange(v)
        TVTPublishServerHopConfig()
        SaveConfiguration()
        WindUI:Notify({ Title = L("Cài đặt số người"), Content = v .. " (" .. _G.HopMinPlayers .. "-" .. _G.HopMaxPlayers .. ")", Duration = 2 })
    end
})

TVT[L("Máy chủ")]:Dropdown(LDropdown({
    Title = L("Chọn mức tiền thưởng"),
    Desc = L("Lọc mức tiền thưởng khi đổi server"),
    Values = {"Trên 3 triệu", "Trên 5 triệu", "Trên 10 triệu", "Trên 15 triệu", "Trên 25 triệu", "Trên 35 triệu", "Trên 50 triệu"},
    Value = _G.HopBountyRange,
    Callback = function(v)
        ApplyBountyRange(v)
        TVTPublishServerHopConfig()
        SaveConfiguration()
        WindUI:Notify({ Title = L("Cài đặt tiền thưởng"), Content = L(v) .. " (" .. FormatNumber(_G.HopMinBounty) .. " - " .. FormatNumber(_G.HopMaxBounty) .. ")", Duration = 2 })
    end
}))

TVT[L("Máy chủ")]:Slider({
    Title = "Thời gian tối đa ở mỗi server (giây)",
    Desc = "AutoBounty sẽ đổi server khi đạt giới hạn này hoặc không tìm thấy mục tiêu",
    Value = { Min = 60, Max = 1800, Default = tonumber(_G.AutoBountyMaxStaySeconds) or 360 },
    Step = 30,
    IsTextbox = true,
    Callback = function(value)
        _G.AutoBountyMaxStaySeconds = math.clamp(tonumber(value) or 360, 60, 1800)
        TVTPublishServerHopConfig()
        SaveConfiguration()
    end
})

TVT[L("Máy chủ")]:Button({
    Title = L("Đổi máy chủ"),
    Desc = "Đổi thủ công tại Hub. AutoBounty cũng tự hop theo bộ lọc ở tab này khi không có mục tiêu hoặc đạt giới hạn thời gian.",
    Icon = "wind",
    Callback = function()
        TVTPublishServerHopConfig()
        local hopEnv = (type(getgenv) == "function" and getgenv()) or _G
        if hopEnv.TVTAutoBountyKeepEnabled == true then
            hopEnv.TVTAutoBountyHubHopPending = true
        end
        if getgenv().IsServerHopping == true then return end

        getgenv().IsServerHopping = true
        getgenv().ShuttingDown = true

        WindUI:Notify({
            Title = L("Tự động đổi máy chủ"),
            Content = L("Đang chuẩn bị đổi máy chủ...") .. "\n\n"
                .. L("Đặt khu vực thành: ") .. _G.ServerRegion .. "\n"
                .. L("Số người: ") .. _G.HopPlayerRange .. "\n"
                .. L("Tiền thưởng: ") .. _G.HopBountyRange,
            Icon = "wind",
            Duration = 10
        })

        task.spawn(function()
            local servers = GetServerList()
            local total = 0
            if type(servers) == "table" then
                for _ in pairs(servers) do total = total + 1 end
            end

            local target, relaxedFilters = PickServer(servers)

            if not target then
                if total > 0 then
                    getgenv().IsServerHopping = false
                    getgenv().ShuttingDown = false
                    WindUI:Notify({
                        Title = L("Tự động đổi máy chủ"),
                        Content = L("Không tìm thấy máy chủ phù hợp"),
                        Icon = "wind",
                        Duration = 10
                    })
                    return
                end

                if LegacyServerHop() then return end

                getgenv().IsServerHopping = false
                getgenv().ShuttingDown = false
                WindUI:Notify({
                    Title = L("Tự động đổi máy chủ"),
                    Content = L("Đổi máy chủ thất bại") .. "\n\n" .. L("Vui lòng vào lại trò chơi"),
                    Icon = "wind",
                    Duration = 10
                })
                return
            end

            WindUI:Notify({
                Title = relaxedFilters and "Đã nới bộ lọc máy chủ" or L("Đã tìm thấy máy chủ phù hợp"),
                Content = L("Khu vực: ") .. tostring(target.Region) .. "\n"
                    .. L("Số người: ") .. target.Count .. "/" .. Players.MaxPlayers .. "\n"
                    .. L("Tiền thưởng: ") .. FormatNumber(target.Bounty),
                Icon = "wind",
                Duration = 5
            })

            local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
            local previousJob = tostring(game.JobId)
            local invokeOK, invokeResult = false, nil
            if browser then
                invokeOK, invokeResult = pcall(function()
                    return browser:InvokeServer("teleport", target.Job)
                end)
            end
            if not invokeOK or invokeResult == false then
                getgenv().IsServerHopping = false
                getgenv().ShuttingDown = false
                WindUI:Notify({
                    Title = L("Tự động đổi máy chủ"),
                    Content = L("Đổi máy chủ thất bại") .. "\n\n" .. L("Vui lòng vào lại trò chơi"),
                    Icon = "wind",
                    Duration = 10
                })
                return
            end

            -- Only accept the hop after Roblox reports a different JobId.
            local hopDeadline = tick() + 15
            while tick() < hopDeadline and tostring(game.JobId) == previousJob do
                task.wait(0.25)
            end
            if tostring(game.JobId) == previousJob then
                getgenv().IsServerHopping = false
                getgenv().ShuttingDown = false
                WindUI:Notify({
                    Title = L("Tự động đổi máy chủ"),
                    Content = "Đã gửi yêu cầu nhưng Roblox chưa chuyển sang server mới. Bạn có thể thử lại.",
                    Icon = "wind",
                    Duration = 8
                })
            end
        end)
    end
})

TVT[L("Máy chủ")]:Paragraph({
    Title = L("ID máy chủ"),
    Desc = game.JobId,
    Buttons = {{
        Title = "Copy",
        Callback = function()
            setclipboard(game.JobId)
            WindUI:Notify({ Title = L("Sao chép thành công"), Content = L("Đã sao chép ID máy chủ hiện tại"), Duration = 2 })
        end
    }}
})

TVT[L("Máy chủ")]:Input({
    Title = L("Nhập ID máy chủ"),
    Value = _G.JobId,
    Callback = function(value)
        _G.JobId = value
        SaveConfiguration()
    end
})

TVT[L("Máy chủ")]:Button({
    Title = L("Tham gia bằng ID máy chủ"),
    Callback = function()
        if not _G.JobId or _G.JobId == "" then
            WindUI:Notify({ Title = L("Thao tác thất bại"), Content = L("Vui lòng nhập ID máy chủ trước"), Duration = 2 })
            return
        end
        local env = (type(getgenv) == "function" and getgenv()) or _G
        env.IsServerHopping = true
        env.ShuttingDown = true
        local args = {
            "teleport",
            _G.JobId
        }
        pcall(function()
            game:GetService("ReplicatedStorage"):WaitForChild("__ServerBrowser"):InvokeServer(unpack(args))
        end)
    end
})

local currentThemeName = WindUI:GetCurrentTheme()
local availableThemes = WindUI:GetThemes()
local themeList = {}
for themeName, _ in pairs(availableThemes) do
    table.insert(themeList, themeName)
end

TVT[L("Cài đặt")]:Keybind({
    Title = L("Phím bật/tắt cửa sổ"),
    Desc = L("Ẩn/hiện cửa sổ giao diện"),
    Value = "G",
    Callback = function(v)
        Window:SetToggleKey(Enum.KeyCode[v])
    end
})

local function GetPlayerList()
    local playerList = {}
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            table.insert(playerList, player.Name)
        end
    end
    table.sort(playerList)
    return playerList
end

local function SetCollide()
    local character = LocalPlayer.Character
    if not character then return end
    for _, v in ipairs(character:GetChildren()) do
        if v:IsA("BasePart") then
            v.CanCollide = false
            v.CanTouch   = true
            v.CanQuery   = true
        end
    end
end

local function SetNoCollide()
    local character = LocalPlayer.Character
    if not character then return end
    for _, v in ipairs(character:GetChildren()) do
        if v:IsA("BasePart") then
            v.CanCollide = false
            v.CanTouch   = true
            v.CanQuery   = true
        end
    end
end

local ActiveTween = nil

local function GetTweenSpeed()
    local v = tonumber(_G.TweenSpeed)
    if not v then return 180 end
    if v < 0 then v = 0 end
    if v > 500 then v = 500 end
    return v
end

local function topos(Pos, Speed)
    if not LocalPlayer or not LocalPlayer.Character then return end
    local HRP = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    local Humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
    if not HRP or not Humanoid then return end

    HRP.AssemblyLinearVelocity  = Vector3.zero
    HRP.AssemblyAngularVelocity = Vector3.zero
    Humanoid:ChangeState(Enum.HumanoidStateType.Physics)

    local Distance = (Pos.Position - HRP.Position).Magnitude

    Speed = tonumber(Speed) or 300
    if Speed < 1 then Speed = 1 end

    if ActiveTween then ActiveTween:Cancel() end

    ActiveTween = game:GetService("TweenService"):Create(
        HRP,
        TweenInfo.new(Distance / Speed, Enum.EasingStyle.Linear),
        {CFrame = Pos}
    )

    local isActive = true
    task.spawn(function()
        while isActive and ActiveTween and ActiveTween.PlaybackState == Enum.PlaybackState.Playing do
            SetNoCollide()
            task.wait(0.001)
        end
    end)

    ActiveTween:Play()

    ActiveTween.Completed:Connect(function()
        isActive = false
        if Humanoid then
            SetCollide()
            Humanoid:ChangeState(Enum.HumanoidStateType.Running)
        end
    end)

    task.delay(0.05, function()
        if Humanoid then
            Humanoid:ChangeState(Enum.HumanoidStateType.Running)
        end
    end)
end

local function StopTween()
    if ActiveTween then
        ActiveTween:Cancel()
        ActiveTween = nil
    end
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local bodyClip = LocalPlayer.Character.HumanoidRootPart:FindFirstChild("BodyClip")
        if bodyClip then bodyClip:Destroy() end
    end
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Highlight") then
        LocalPlayer.Character.Highlight:Destroy()
    end
end

local function validateOffset(val)
    local num = tonumber(val)
    if not num then return 0 end
    return math.clamp(num, -3000, 3000)
end

local PlayerDropdown = TVT[L("Dịch chuyển")]:Dropdown({
    Title = L("Chọn người chơi mục tiêu"),
    Values = GetPlayerList(),
    Value = _G.SelectPly,
    Callback = function(selectedValue)
        if selectedValue and selectedValue ~= "" then
            _G.SelectPly = selectedValue
            WindUI:Notify({ Title = L("Chọn người chơi mục tiêu"), Content = L("Đã đặt thành ") .. selectedValue, Duration = 2 })
        else
            _G.SelectPly = ""
        end
    end
})

TVT[L("Dịch chuyển")]:Button({
    Title = L("Làm mới danh sách người chơi"),
    Callback = function()
        local newPlayerList = GetPlayerList()
        if PlayerDropdown and PlayerDropdown.Refresh then
            PlayerDropdown:Refresh(newPlayerList, true)
        end
        if _G.SelectPly ~= "" and PlayerDropdown and PlayerDropdown.SetValue then
            for _, name in ipairs(newPlayerList) do
                if name == _G.SelectPly then
                    pcall(function() PlayerDropdown:SetValue(_G.SelectPly) end)
                    break
                end
            end
        end
        WindUI:Notify({ Title = L("Làm mới danh sách người chơi"), Content = L("Tải hoàn tất"), Duration = 2 })
    end
})

getgenv().Key = "1"
getgenv().Key2 = "test"
getgenv().test = "hello"
TVT[L("Dịch chuyển")]:Toggle({
    Title = L("Theo dõi người chơi"),
    Value = _G.SpectatePlys,
    Callback = function(value)
        _G.SpectatePlys = value
        if value and _G.SelectPly == "" then
            WindUI:Notify({ Title = L("Thao tác thất bại"), Content = L("Vui lòng chọn người chơi mục tiêu trước"), Duration = 2 })
            _G.SpectatePlys = false
            return
        end
        task.spawn(function()
            local Camera = workspace.CurrentCamera
            repeat
                task.wait(0.1)
                local TargetPlr = Players:FindFirstChild(_G.SelectPly)
                if not TargetPlr or not TargetPlr.Character or not TargetPlr.Character:FindFirstChildOfClass("Humanoid") then
                    WindUI:Notify({ Title = L("Đã ngắt xem người chơi"), Content = L("Người chơi mục tiêu không tồn tại hoặc nhân vật đã biến mất"), Duration = 2 })
                    _G.SpectatePlys = false
                    break
                end
                Camera.CameraSubject = TargetPlr.Character.Humanoid
            until _G.SpectatePlys == false
            if LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
                Camera.CameraSubject = LocalPlayer.Character.Humanoid
                WindUI:Notify({ Title = L("Đã kết thúc theo dõi"), Content = L("Đã khôi phục góc nhìn của bạn"), Duration = 2 })
            end
        end)
    end
})

local TeleportPlyConnection

TVT[L("Dịch chuyển")]:Toggle({
    Title = L("Dịch chuyển mượt đến người chơi"),
    Value = _G.TeleportPly,
    Callback = function(value)
        _G.TeleportPly = value
        if value and _G.SelectPly == "" then
            WindUI:Notify({ Title = L("Thao tác thất bại"), Content = L("Vui lòng chọn người chơi mục tiêu trước"), Duration = 2 })
            _G.TeleportPly = false
            return
        end

        if TeleportPlyConnection then
            TeleportPlyConnection:Disconnect()
            TeleportPlyConnection = nil
        end

        if value then
            WindUI:Notify({
                Title = L("Đã bật dịch chuyển"),
                Content = L("Bắt đầu dịch chuyển người chơi (độ lệch X:")..(_G.TeleportOffsetX).." Y:"..(_G.TeleportOffsetY).." Z:"..(_G.TeleportOffsetZ).."）",
                Duration = 2
            })

            TeleportPlyConnection = RunService.Stepped:Connect(function()
                if not _G.TeleportPly then
                    if TeleportPlyConnection then
                        TeleportPlyConnection:Disconnect()
                        TeleportPlyConnection = nil
                    end
                    return
                end

                local TargetPlr = Players:FindFirstChild(_G.SelectPly)
                if not TargetPlr or not TargetPlr.Character or not TargetPlr.Character:FindFirstChild("HumanoidRootPart") then
                    return
                end

                local targetCFrame = TargetPlr.Character.HumanoidRootPart.CFrame + Vector3.new(_G.TeleportOffsetX, _G.TeleportOffsetY, _G.TeleportOffsetZ)
                topos(targetCFrame, GetTweenSpeed())
            end)
        else
            if TeleportPlyConnection then
                TeleportPlyConnection:Disconnect()
                TeleportPlyConnection = nil
            end
            StopTween()
            WindUI:Notify({ Title = L("Đã tắt dịch chuyển"), Content = L("Đã dừng dịch chuyển đến người chơi mục tiêu"), Duration = 2 })
        end
    end
})

local ChaseAPI = { Start = nil, Stop = nil, HotkeyTarget = nil }

do

local ChaseCFG = {
    snapDist       = 70,
    snapInterval   = 0.01,
    predictLead    = 0.18,
    sampleInterval = 0.08,
}

local ChaseActive = nil
local ChaseConn = nil
local ChaseLastSnap = 0
local ChaseSample = nil
local ChaseLastMoveAt = 0
local ChaseLastGoal = nil
local ChaseLastTarget = nil

local function ChaseStop()
    if ChaseConn then ChaseConn:Disconnect() ChaseConn = nil end
    StopTween()
    ChaseActive = nil
    ChaseSample = nil
    ChaseLastMoveAt = 0
    ChaseLastGoal = nil
    ChaseLastTarget = nil
end

local function ChaseStart(mode)
    ChaseStop()
    ChaseActive = mode
    ChaseConn = RunService.Stepped:Connect(function()
        if not ChaseActive then return end
        local myChar = LocalPlayer.Character
        local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
        local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
        if not myHRP or not myHum or myHum.Health <= 0 then
            return
        end

        local tH = nil
        if ChaseActive == "player" then
            local tPlr = Players:FindFirstChild(_G.SelectPly)
            tH = tPlr and tPlr.Character and tPlr.Character:FindFirstChild("HumanoidRootPart")
        elseif ChaseActive == "hotkey" then
            local tPlr = ChaseAPI.HotkeyTarget
            tH = tPlr and tPlr.Parent and tPlr.Character and tPlr.Character:FindFirstChild("HumanoidRootPart")
        elseif ChaseActive == "nearest" then
            local bestDist = math.huge
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then
                    local c = p.Character
                    local h = c and c:FindFirstChild("HumanoidRootPart")
                    local hum = c and c:FindFirstChildOfClass("Humanoid")
                    if h and hum and hum.Health > 0 then
                        local d = (h.Position - myHRP.Position).Magnitude
                        if d < bestDist then bestDist, tH = d, h end
                    end
                end
            end
        end
        if not tH then
            StopTween()
            ChaseLastGoal = nil
            ChaseLastTarget = nil
            return
        end

        local targetPos = tH.Position
        local myPos = myHRP.Position
        local dist = (myPos - targetPos).Magnitude

        local vel = Vector3.zero
        local now = tick()
        if ChaseSample then
            local dt = now - ChaseSample.t
            if dt > 0 and dt < 1 and (targetPos - ChaseSample.pos).Magnitude <= 500 then
                vel = (targetPos - ChaseSample.pos) / dt
            end
        end
        if not ChaseSample or now - ChaseSample.t >= ChaseCFG.sampleInterval then
            ChaseSample = { pos = targetPos, t = now }
        end

        local off = Vector3.new(_G.TeleportOffsetX, _G.TeleportOffsetY, _G.TeleportOffsetZ)

        if dist <= ChaseCFG.snapDist then
            StopTween()
            ChaseLastGoal = nil
            ChaseLastTarget = tH.Parent
            myHRP.AssemblyLinearVelocity = Vector3.zero
            myHRP.AssemblyAngularVelocity = Vector3.zero
            if now - ChaseLastSnap >= 0.05 then
                ChaseLastSnap = now
                pcall(function() myHRP.CFrame = tH.CFrame + vel * ChaseCFG.predictLead + off end)
            end
        else
            local chaseGoal = tH.CFrame + vel * ChaseCFG.predictLead + off
            local targetChanged = ChaseLastTarget ~= tH.Parent
            local goalMoved = not ChaseLastGoal or (chaseGoal.Position - ChaseLastGoal).Magnitude >= 7
            local tweenEnded = not ActiveTween or ActiveTween.PlaybackState ~= Enum.PlaybackState.Playing
            if tweenEnded or targetChanged or (goalMoved and now - ChaseLastMoveAt >= 0.10) then
                ChaseLastMoveAt = now
                ChaseLastGoal = chaseGoal.Position
                ChaseLastTarget = tH.Parent
                topos(chaseGoal, GetTweenSpeed())
            end
        end
    end)
end

ChaseAPI.Start = ChaseStart
ChaseAPI.Stop = ChaseStop

local Lock2Toggle = TVT[L("Dịch chuyển")]:Toggle({
    Title = L("Khóa mục tiêu 2"),
    Value = _G.Lock2,
    Callback = function(value)
        _G.Lock2 = value
        if value then
            if _G.SelectPly == "" then
                WindUI:Notify({ Title = L("Thao tác thất bại"), Content = L("Vui lòng chọn người chơi mục tiêu trước"), Duration = 2 })
                _G.Lock2 = false
                return
            end
            _G.TweenNearest = false
            ChaseStart("player")
            WindUI:Notify({ Title = L("Đã bật khóa mục tiêu 2"), Content = L("Bám theo mục tiêu mượt mà, tự khóa khi ở gần"), Duration = 2 })
        else
            ChaseStop()
            WindUI:Notify({ Title = L("Đã tắt khóa mục tiêu 2"), Content = L("Đã ngừng khóa mục tiêu"), Duration = 2 })
        end
        SaveConfiguration()
    end
})

local NearestToggle = TVT[L("Dịch chuyển")]:Toggle({
    Title = L("Dịch chuyển đến người chơi gần nhất"),
    Value = _G.TweenNearest,
    Callback = function(value)
        _G.TweenNearest = value
        if value then
            _G.Lock2 = false
            ChaseStart("nearest")
            WindUI:Notify({ Title = L("Đã bật dịch chuyển đến người chơi gần nhất"), Content = L("Bám theo người chơi gần nhất một cách mượt mà"), Duration = 2 })
        else
            ChaseStop()
            WindUI:Notify({ Title = L("Đã tắt dịch chuyển đến người chơi gần nhất"), Content = L("Đã ngừng khóa mục tiêu"), Duration = 2 })
        end
        SaveConfiguration()
    end
})

pcall(function()
    if Lock2Toggle.Unlock then Lock2Toggle:Unlock() end
    if NearestToggle.Unlock then NearestToggle:Unlock() end
end)

if _G.Lock2 and _G.SelectPly ~= "" then
    ChaseStart("player")
elseif _G.TweenNearest then
    ChaseStart("nearest")
end
end

TVT[L("Dịch chuyển")]:Slider({
    Title = L("Tốc độ dịch chuyển"),
    Desc = L("Tốc độ mặc định đã được khôi phục; tăng quá cao có thể bị máy chủ kéo ngược."),
    Value = {
        Min = 0,
        Max = 500,
        Default = GetTweenSpeed()
    },
    Callback = function(value)
        _G.TweenSpeed = math.clamp(tonumber(value) or 180, 0, 500)
        SaveConfiguration()
    end
})

TVT[L("Dịch chuyển")]:Divider()

TVT[L("Dịch chuyển")]:Input({
    Title = L("Độ lệch trục X"),
    Value = tostring(_G.TeleportOffsetX),
    Placeholder = "-3000 - 3000",
    Callback = function(inputVal)
        _G.TeleportOffsetX = validateOffset(inputVal)
        SaveConfiguration()
    end
})

TVT[L("Dịch chuyển")]:Input({
    Title = L("Độ lệch trục Y"),
    Value = tostring(_G.TeleportOffsetY),
    Placeholder = "-3000 - 3000",
    Callback = function(inputVal)
        _G.TeleportOffsetY = validateOffset(inputVal)
        SaveConfiguration()
    end
})

TVT[L("Dịch chuyển")]:Input({
    Title = L("Độ lệch trục Z"),
    Value = tostring(_G.TeleportOffsetZ),
    Placeholder = "-3000 - 3000",
    Callback = function(inputVal)
        _G.TeleportOffsetZ = validateOffset(inputVal)
        SaveConfiguration()
    end
})

TVT[L("Cài đặt")]:Dropdown({
    Title = L("Chọn giao diện"),
    Values = themeList,
    Value = _G.Theme,
    Callback = function(v)
        _G.Theme = v
        WindUI:SetTheme(v)
    end
})

TVT[L("Cài đặt")]:Button({
    Title = L("Lưu cấu hình"),
    Callback = function()
        SaveConfig(true)
        WindUI:Notify({ Title = L("Lưu cấu hình"), Content = L("Tải hoàn tất"), Duration = 2 })
    end
})

TVT[L("Cài đặt")]:Button({
    Title = L("Tải cấu hình"),
    Callback = function()
        LoadConfig()
        WindUI:Notify({ Title = L("Tải cấu hình"), Content = L("Tải hoàn tất"), Duration = 2 })
    end
})

local c = Drawing.new("Circle")
c.Visible = false
c.Color = Color3.fromRGB(255, 0, 0)
c.Radius = 150
c.Thickness = 2
c.Filled = false
if _G.SilentAimShowFOV then c.Visible = true end
if _G.SilentAimFOV then c.Radius = _G.SilentAimFOV end

local GetClosestTargetToMouse

do
local Line = Drawing.new("Line")
Line.Thickness = 2
Line.Color = Color3.fromRGB(255, 0, 0)
Line.Transparency = 1
Line.Visible = false

local Camera = workspace.CurrentCamera
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Camera = workspace.CurrentCamera or Camera
end)

local function IsAlive(character)
    if not character then return false end
    local hum = character:FindFirstChildOfClass("Humanoid")
    return hum ~= nil and hum.Health > 0
end

local function GetAimOrigin()
    local vs = Camera.ViewportSize
    if _G.FOVMode == "Giữa màn hình" then
        return Vector2.new(vs.X / 2, vs.Y / 2)
    end
    local p = UIS:GetMouseLocation()
    if p.X <= 0 or p.Y <= 0 then
        return Vector2.new(vs.X / 2, vs.Y / 2)
    end
    return p
end

RunService.RenderStepped:Connect(function()
    if c.Visible then
        c.Position = GetAimOrigin()
    end
end)

local currentSilentAimTarget = nil

local allyFrame, allyFrameCheckAt = nil, 0
local function GetAllyFrame()
    if allyFrame and allyFrame.Parent then return allyFrame end
    local now = os.clock()
    if now - allyFrameCheckAt < 1 then return nil end
    allyFrameCheckAt = now
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local f = pg and pg:FindFirstChild("Main")
    f = f and f:FindFirstChild("Allies")
    f = f and f:FindFirstChild("Container")
    f = f and f:FindFirstChild("Allies")
    f = f and f:FindFirstChild("ScrollingFrame")
    f = f and f:FindFirstChild("Frame")
    allyFrame = f
    return f
end

local function IsSilentAimEnemy(player)
    if not player or player == LocalPlayer then return false end
    local frame = GetAllyFrame()
    if frame and frame:FindFirstChild(player.Name) then return false end
    local myTeam, targetTeam = LocalPlayer.Team, player.Team
    if myTeam and targetTeam and myTeam.Name == "Marines" and targetTeam.Name == "Marines" then
        return false
    end
    return true
end

local SafeZonePositions = {
    World1 = {
        { pos = Vector3.new(-3000, 250, 2057), radius = 700 },
        { pos = Vector3.new(1101, 16, 1446), radius = 400 },
    },
    World2 = {
        { pos = Vector3.new(-12, 29, 2840), radius = 200 },
        { pos = Vector3.new(-376, 149, 307), radius = 150 },
        { pos = Vector3.new(-6437, 306, -4730), radius = 150 },
    },
    World3 = {
        { pos = Vector3.new(-338, 21, 5539), radius = 200 },
        { pos = Vector3.new(-12550, 337, -7506), radius = 400 },
        { pos = Vector3.new(-5046, 315, -2993), radius = 300 },
        { pos = Vector3.new(-16228, 9, 443), radius = 300 },
        { pos = Vector3.new(28695, 14959, -81), radius = 10000 },
        { pos = Vector3.new(9637, -1989, 9618), radius = 10000 },
    },
}

local function IsInSafeZone(plr)
    if plr:GetAttribute("SafeZone") == true or plr:GetAttribute("InSafeZone") == true then
        return true
    end
    local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    local zones = (World1 and SafeZonePositions.World1)
        or (World2 and SafeZonePositions.World2)
        or (World3 and SafeZonePositions.World3)
    if not zones then return false end
    local pos = hrp.Position
    for _, zone in ipairs(zones) do
        if (pos - zone.pos).Magnitude <= zone.radius then
            return true
        end
    end
    return false
end

local function PlayerPassesFilters(player)
    if player == LocalPlayer then return false end
    if _G.SilentAimTeamCheck and not IsSilentAimEnemy(player) then return false end
    if _G.SilentAimExcludePVP and player:GetAttribute("PvpDisabled") == true then return false end
    if _G.SilentAimExcludeSafeZone and IsInSafeZone(player) then return false end
    return true
end

local function GetAimPart(character)
    return character:FindFirstChild(_G.SilentAimPart) or character:FindFirstChild("HumanoidRootPart")
end

-- Kiểm tra mục tiêu có nằm trong màn hình hay không (Nằm phía trước camera và trong khung hình)
local function IsOnScreen(part)
    local _, onScreen = Camera:WorldToViewportPoint(part.Position)
    return onScreen
end

local function FindTarget()
    local method = _G.SilentAimMethod or "Người chơi gần con trỏ chuột nhất"
    local allow360 = _G.SilentAim360 == true

    if method == "Người chơi đã chọn" then
        if not _G.SilentAimTargetPlayers then return nil end
        local name = _G.SilentAimSelectedPlayer
        if not name or name == "" then return nil end
        local player = Players:FindFirstChild(name)
        if not player or not PlayerPassesFilters(player) then return nil end
        local character = player.Character
        if not IsAlive(character) then return nil end
        local part = GetAimPart(character)
        if part and not allow360 and not IsOnScreen(part) then return nil end
        return part
    end

    if method == "Người chơi gần nhất" then
        local myChar = LocalPlayer.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        if not myRoot then return nil end
        local myPos = myRoot.Position
        local closest, shortest = nil, math.huge

        local function checkNearest(character)
            if not IsAlive(character) then return end
            local part = GetAimPart(character)
            if not part then return end
            local d = (part.Position - myPos).Magnitude
            if d >= shortest then return end
            if not allow360 and not IsOnScreen(part) then return end
            closest, shortest = part, d
        end

        if _G.SilentAimTargetPlayers then
            for _, player in ipairs(Players:GetPlayers()) do
                if PlayerPassesFilters(player) then
                    checkNearest(player.Character)
                end
            end
        end
        if _G.SilentAimTargetMobs then
            local enemies = workspace:FindFirstChild("Enemies")
            if enemies then
                for _, enemy in ipairs(enemies:GetChildren()) do
                    checkNearest(enemy)
                end
            end
        end
        return closest
    end

    local origin = GetAimOrigin()
    local fov = _G.SilentAimFOV or 150
    local closest, shortest = nil, math.huge

    local function check(character)
        if not IsAlive(character) then return end
        local part = GetAimPart(character)
        if not part then return end
        local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
        if onScreen then
            local dist = (Vector2.new(pos.X, pos.Y) - origin).Magnitude
            if dist <= fov and dist < shortest then closest, shortest = part, dist end
        end
    end

    if _G.SilentAimTargetPlayers then
        for _, player in ipairs(Players:GetPlayers()) do
            if PlayerPassesFilters(player) then
                check(player.Character)
            end
        end
    end
    if _G.SilentAimTargetMobs then
        local enemies = workspace:FindFirstChild("Enemies")
        if enemies then
            for _, enemy in ipairs(enemies:GetChildren()) do
                check(enemy)
            end
        end
    end
    return closest
end
GetClosestTargetToMouse = FindTarget

local MouseModuleInstance = ReplicatedStorage:FindFirstChild("Mouse")
local MouseModule = nil
if MouseModuleInstance then
    pcall(function() MouseModule = require(MouseModuleInstance) end)
end
local skillAimOn = false
if MouseModule and typeof(MouseModule) == "table" then
    pcall(function()
        local realStore = { Hit = rawget(MouseModule, "Hit"), Target = rawget(MouseModule, "Target") }
        local mmt = getrawmetatable(MouseModule)
        if mmt then setreadonly(mmt, false) else mmt = {}; setmetatable(MouseModule, mmt) end
        rawset(MouseModule, "Hit", nil); rawset(MouseModule, "Target", nil)
        mmt.__index = function(self, key)
            if key == "Hit" then
                if skillAimOn and currentSilentAimTarget and IsCurrentSkillEnabled() then return CFrame.new(currentSilentAimTarget.Position) end
                return realStore.Hit
            elseif key == "Target" then
                if skillAimOn and currentSilentAimTarget and IsCurrentSkillEnabled() then return currentSilentAimTarget end
                return realStore.Target
            end
        end
        mmt.__newindex = function(self, key, value)
            if key == "Hit" or key == "Target" then realStore[key] = value else rawset(self, key, value) end
        end
        setreadonly(mmt, true)
    end)
end

-- __index hook Đây là đoạn được gọi thường xuyên nhất trong toàn bộ trò chơi: Khi không ngắm, thoát ngay ở dòng đầu tiên, Không kiểm tra _G
local mouse = LocalPlayer:GetMouse()
local m1AimOn = false
local oldIndex
pcall(function()
    oldIndex = hookmetamethod(game, "__index", function(self, key)
        if not m1AimOn or self ~= mouse then
            return oldIndex(self, key)
        end
        local target = currentSilentAimTarget
        if not target or checkcaller() or not IsCurrentSkillEnabled() then
            return oldIndex(self, key)
        end
        if key == "Hit" then
            return CFrame.new(target.Position)
        elseif key == "Target" then
            return target
        elseif key == "UnitRay" or key == "Origin" or key == "Direction" then
            local tp = target.Position
            local cp = Camera.CFrame.Position
            if key == "Origin" then return cp end
            local dir = (tp - cp).Unit
            if key == "Direction" then return dir end
            return Ray.new(cp, dir)
        end
        return oldIndex(self, key)
    end)
end)

-- Mục tiêu ngoài màn hình: Đường đỏ chỉ về phía cạnh màn hình theo hướng mục tiêu
local function GetLineEnd(part, origin)
    local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
    if onScreen then
        return Vector2.new(pos.X, pos.Y)
    end
    local rel = Camera.CFrame:PointToObjectSpace(part.Position)
    local dir = Vector2.new(rel.X, -rel.Y)
    if dir.Magnitude < 1e-3 then dir = Vector2.new(0, 1) end
    dir = dir.Unit
    local vs = Camera.ViewportSize
    local center = Vector2.new(vs.X / 2, vs.Y / 2)
    local margin = 20
    local sx = dir.X ~= 0 and (vs.X / 2 - margin) / math.abs(dir.X) or math.huge
    local sy = dir.Y ~= 0 and (vs.Y / 2 - margin) / math.abs(dir.Y) or math.huge
    return center + dir * math.min(sx, sy)
end

local TARGET_SCAN_INTERVAL = 0.05
local lastScanAt = 0
RunService.RenderStepped:Connect(function()
    local wantAim = _G.SilentAimM1R or _G.SilentAimSkill
    if not wantAim and not _G.SilentAimShowLine then
        currentSilentAimTarget = nil
        m1AimOn, skillAimOn = false, false
        SkillAimHookActive = false
        if Line.Visible then Line.Visible = false end
        return
    end

    if wantAim then
        local now = os.clock()
        local cur = currentSilentAimTarget
        if now - lastScanAt >= TARGET_SCAN_INTERVAL or (cur and not cur.Parent) then
            lastScanAt = now
            currentSilentAimTarget = FindTarget()
        end
    else
        currentSilentAimTarget = nil
    end
    m1AimOn = _G.SilentAimM1R == true and currentSilentAimTarget ~= nil
    skillAimOn = _G.SilentAimSkill == true
    SkillAimHookActive = skillAimOn and _G.SilentAimTargetPos ~= nil

    local target = currentSilentAimTarget
    if _G.SilentAimShowLine and target and target.Parent then
        local origin = GetAimOrigin()
        Line.From = origin
        Line.To = GetLineEnd(target, origin)
        Line.Visible = true
    elseif Line.Visible then
        Line.Visible = false
    end
end)
end

local LockHotkey = {
    gui = nil,
    panel = nil,
    title = nil,
    status = nil,
    info = nil,
    btn = nil,
    conns = {},
    conn = nil,
    active = false,
    target = nil,
    distance = 0,
    uiTick = 0,
}

local function GetLockHotkeyName()
    local hotkey = _G.LockHotkeyKey or "H"
    if type(hotkey) ~= "string" then hotkey = "H" end
    hotkey = tostring(hotkey):upper()
    if hotkey == "" or hotkey == "NONE" then hotkey = "H" end
    return hotkey
end

local function DestroyLockHotkeyGui()
    for _, conn in pairs(LockHotkey.conns) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(LockHotkey.conns)
    if LockHotkey.gui then
        pcall(function() LockHotkey.gui:Destroy() end)
    end
    LockHotkey.gui = nil
    LockHotkey.panel = nil
    LockHotkey.title = nil
    LockHotkey.status = nil
    LockHotkey.info = nil
    LockHotkey.btn = nil
end

local function LockHotkeyUpdateUI()
    local status = LockHotkey.status
    local info = LockHotkey.info
    local btn = LockHotkey.btn
    local title = LockHotkey.title
    if not status or not info or not btn then return end
    local hotkeyText = GetLockHotkeyName()
    if title then
        title.Text = L("Khóa mục tiêu nhanh")
    end
    if LockHotkey.active and LockHotkey.target then
        status.Text = L("Đang khóa: ") .. LockHotkey.target.Name
        status.TextColor3 = Color3.fromRGB(90, 255, 140)
        info.Text = L("Khoảng cách: ") .. math.floor(LockHotkey.distance) .. L("m") .. "  |  " .. L("Phím tắt: ") .. hotkeyText
        btn.Text = L("Bỏ khóa mục tiêu")
        btn.BackgroundColor3 = Color3.fromRGB(160, 50, 50)
    elseif LockHotkey.active then
        status.Text = L("Đang khóa mục tiêu...")
        status.TextColor3 = Color3.fromRGB(255, 200, 70)
        info.Text = L("Phím tắt: ") .. hotkeyText
        btn.Text = L("Bỏ khóa mục tiêu")
        btn.BackgroundColor3 = Color3.fromRGB(160, 50, 50)
    else
        status.Text = L("Chưa khóa mục tiêu")
        status.TextColor3 = Color3.fromRGB(255, 95, 95)
        info.Text = L("Phím tắt: ") .. hotkeyText .. "  |  " .. L("Nhấn phím để bắt đầu khóa mục tiêu")
        btn.Text = L("Bắt đầu khóa")
        btn.BackgroundColor3 = Color3.fromRGB(45, 120, 70)
    end
end

local function LockHotkeyStopLoop()
    LockHotkey.active = false
    ChaseAPI.HotkeyTarget = nil
    if ChaseAPI.Stop then ChaseAPI.Stop() end
    StopTween()
    LockHotkey.target = nil
    LockHotkey.distance = 0
    LockHotkeyUpdateUI()
end

local function LockHotkeyStartLoop()
    if LockHotkey.active then return end

    local firstTarget = GetClosestTargetToMouse()
    local targetPlayer = nil
    if firstTarget then
        local tc = firstTarget.Parent
        if tc and tc:IsA("Model") then
            targetPlayer = Players:GetPlayerFromCharacter(tc)
        end
    end
    if not targetPlayer then
        WindUI:Notify({ Title = L("Khóa mục tiêu nhanh"), Content = L("Vui lòng chọn người chơi mục tiêu trước"), Duration = 1.5 })
        return
    end

    LockHotkey.target = targetPlayer
    LockHotkey.active = true
    LockHotkey.uiTick = 0
    LockHotkeyUpdateUI()

    ChaseAPI.HotkeyTarget = targetPlayer
    ChaseAPI.Start("hotkey")

    task.spawn(function()
        while LockHotkey.active do
            task.wait(0.1)
            local tPlayer = LockHotkey.target
            if not tPlayer or not tPlayer.Parent or not tPlayer.Character then
                LockHotkeyStopLoop()
                break
            end
            local tHum = tPlayer.Character:FindFirstChildOfClass("Humanoid")
            local tHRP = tPlayer.Character:FindFirstChild("HumanoidRootPart")
            if not tHRP or (tHum and tHum.Health <= 0) then
                LockHotkeyStopLoop()
                break
            end
            local myChar = LocalPlayer.Character
            local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
            if myHRP then
                LockHotkey.distance = (tHRP.Position - myHRP.Position).Magnitude
            end
            LockHotkeyUpdateUI()
        end
    end)
end

local function CreateLockHotkeyGui()
    DestroyLockHotkeyGui()

    local parentGui
    pcall(function()
        if gethui then
            parentGui = gethui()
        end
    end)
    if not parentGui then
        pcall(function()
            parentGui = game:GetService("CoreGui")
        end)
    end
    if not parentGui then
        parentGui = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui")
    end

    local sgui = Instance.new("ScreenGui")
    sgui.Name = "LockHotkeyGui"
    sgui.ResetOnSpawn = false
    sgui.IgnoreGuiInset = true
    sgui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sgui.DisplayOrder = 999
    sgui.Parent = parentGui
    pcall(function()
        if syn and syn.protect_gui then
            syn.protect_gui(sgui)
        elseif protect_gui then
            protect_gui(sgui)
        end
    end)

    local panel = Instance.new("Frame")
    panel.Name = "Panel"
    panel.AnchorPoint = Vector2.new(0, 1)
    panel.Position = UDim2.new(0, 14, 1, -18)
    panel.Size = UDim2.new(0, 250, 0, 112)
    panel.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
    panel.BackgroundTransparency = 0.12
    panel.BorderSizePixel = 0
    panel.Active = true
    panel.Parent = sgui

    local panelCorner = Instance.new("UICorner")
    panelCorner.CornerRadius = UDim.new(0, 10)
    panelCorner.Parent = panel

    local panelStroke = Instance.new("UIStroke")
    panelStroke.Color = Color3.fromRGB(255, 150, 55)
    panelStroke.Thickness = 1.2
    panelStroke.Transparency = 0.15
    panelStroke.Parent = panel

    local titleBar = Instance.new("Frame")
    titleBar.Name = "TitleBar"
    titleBar.Size = UDim2.new(1, 0, 0, 28)
    titleBar.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
    titleBar.BackgroundTransparency = 0.15
    titleBar.BorderSizePixel = 0
    titleBar.Active = true
    titleBar.Parent = panel

    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 10)
    titleCorner.Parent = titleBar

    local titleFix = Instance.new("Frame")
    titleFix.Size = UDim2.new(1, 0, 0, 12)
    titleFix.Position = UDim2.new(0, 0, 1, -12)
    titleFix.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
    titleFix.BackgroundTransparency = 0.15
    titleFix.BorderSizePixel = 0
    titleFix.Parent = titleBar

    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.BackgroundTransparency = 1
    title.Size = UDim2.new(1, -12, 1, 0)
    title.Position = UDim2.new(0, 10, 0, 0)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 14
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Color3.fromRGB(255, 190, 95)
    title.Text = L("Khóa mục tiêu nhanh")
    title.Parent = titleBar

    local status = Instance.new("TextLabel")
    status.Name = "Status"
    status.BackgroundTransparency = 1
    status.Position = UDim2.new(0, 12, 0, 36)
    status.Size = UDim2.new(1, -24, 0, 20)
    status.Font = Enum.Font.GothamBold
    status.TextSize = 14
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.TextColor3 = Color3.fromRGB(255, 95, 95)
    status.Text = L("Chưa khóa mục tiêu")
    status.Parent = panel

    local info = Instance.new("TextLabel")
    info.Name = "Info"
    info.BackgroundTransparency = 1
    info.Position = UDim2.new(0, 12, 0, 56)
    info.Size = UDim2.new(1, -24, 0, 16)
    info.Font = Enum.Font.Gotham
    info.TextSize = 12
    info.TextXAlignment = Enum.TextXAlignment.Left
    info.TextColor3 = Color3.fromRGB(190, 190, 200)
    info.Text = ""
    info.Parent = panel

    local btn = Instance.new("TextButton")
    btn.Name = "ToggleBtn"
    btn.Position = UDim2.new(0, 12, 1, -32)
    btn.Size = UDim2.new(1, -24, 0, 24)
    btn.BackgroundColor3 = Color3.fromRGB(45, 120, 70)
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = true
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = L("Bắt đầu khóa")
    btn.Parent = panel

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn

    LockHotkey.gui = sgui
    LockHotkey.panel = panel
    LockHotkey.title = title
    LockHotkey.status = status
    LockHotkey.info = info
    LockHotkey.btn = btn

    LockHotkey.conns.btn = btn.MouseButton1Click:Connect(function()
        if LockHotkey.active then
            LockHotkeyStopLoop()
        else
            LockHotkeyStartLoop()
        end
    end)

    local dragging = false
    local dragStart = Vector2.zero
    local startPos = UDim2.new()
    LockHotkey.conns.dragBegin = titleBar.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        dragging = true
        dragStart = Vector2.new(input.Position.X, input.Position.Y)
        startPos = panel.Position
        local ended
        ended = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
                if ended then ended:Disconnect() end
            end
        end)
    end)
    LockHotkey.conns.dragMove = UIS.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
        panel.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end)

    LockHotkeyUpdateUI()
end

local function StartLockHotkey()
    if not LockHotkey.gui or not LockHotkey.gui.Parent then
        CreateLockHotkeyGui()
    else
        LockHotkeyUpdateUI()
    end

    if LockHotkey.conn then return end
    LockHotkey.conn = UIS.InputBegan:Connect(function(input)
        if not _G.LockHotkey then return end
        if UIS:GetFocusedTextBox() then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if input.KeyCode.Name:upper() ~= GetLockHotkeyName() then return end
        if LockHotkey.active then
            LockHotkeyStopLoop()
        else
            LockHotkeyStartLoop()
        end
    end)
end

local function StopLockHotkey()
    LockHotkeyStopLoop()
    if LockHotkey.conn then
        LockHotkey.conn:Disconnect()
        LockHotkey.conn = nil
    end
    DestroyLockHotkeyGui()
end

TVT[L("Tâm ngắm")]:Divider()
do
local FOVSection = TVT[L("Tâm ngắm")]:Section({ Title = L("Cài đặt phạm vi tự ngắm") })

FOVSection:Toggle({
    Title = L("Hiện vùng FOV"),
    Value = _G.SilentAimShowFOV,
    Callback = function(v)
        c.Visible = v
        _G.SilentAimShowFOV = v
        SaveConfiguration()
    end
})

FOVSection:Dropdown(LDropdown({
    Title = L("Vị trí FOV"),
    Values = {"Theo con trỏ chuột", "Giữa màn hình"},
    Value = _G.FOVMode,
    Callback = function(v)
        _G.FOVMode = v
        _G.SilentAimFOVMode = v
        SaveConfiguration()
    end
}))

FOVSection:Slider({
    Title = L("Bán kính FOV"),
    Value = {
        Min = 10,
        Max = 1500,
        Default = _G.SilentAimFOV or 150
    },
    Callback = function(value)
        c.Radius = value
        _G.SilentAimFOV = value
        SaveConfiguration()
    end
})

FOVSection:Colorpicker({
    Title = L("Màu vùng FOV"),
    Default = Color3.fromRGB(255, 0, 0),
    Callback = function(v)
        c.Color = v
    end
})

TVT[L("Tâm ngắm")]:Divider()

local AimSection = TVT[L("Tâm ngắm")]:Section({ Title = L("Cài đặt tự ngắm") })

AimSection:Toggle({
    Title = L("Tự ngắm M1 R"),
    Value = ConfigGet("SilentAimM1R"),
    Callback = Bind("SilentAimM1R")
})

AimSection:Toggle({
    Title = L("Tự ngắm kỹ năng"),
    Value = ConfigGet("SilentAimSkill"),
    Callback = Bind("SilentAimSkill")
})

AimSection:Dropdown({
    Title = L("Chọn kỹ năng tự ngắm"),
    Values = {"Z", "X", "C", "V", "F"},
    Value = ConfigGet("SilentAimSkills"),
    Multi = true,
    Callback = Bind("SilentAimSkills")
})

AimSection:Dropdown(LDropdown({
    Title = L("Phương thức tự ngắm im lặng"),
    Values = {"Người chơi gần con trỏ chuột nhất", "Người chơi gần nhất", "Người chơi đã chọn"},
    Value = ConfigGet("SilentAimMethod") or "Người chơi gần con trỏ chuột nhất",
    Callback = Bind("SilentAimMethod")
}))

AimSection:Toggle({
    Title = L("Ngắm 360°"),
    Desc = L("Bật: chế độ Người chơi gần nhất/Người chơi đã chọn có thể khóa mục tiêu ngoài màn hình. Tắt: chỉ khóa mục tiêu trong tầm nhìn."),
    Value = ConfigGet("SilentAim360"),
    Callback = Bind("SilentAim360")
})

AimSection:Toggle({
    Title = L("Ngắm người chơi"),
    Value = ConfigGet("SilentAimTargetPlayers"),
    Callback = Bind("SilentAimTargetPlayers")
})

AimSection:Toggle({
    Title = L("Ngắm NPC"),
    Value = ConfigGet("SilentAimTargetMobs"),
    Callback = Bind("SilentAimTargetMobs")
})

AimSection:Toggle({
    Title = L("Kiểm tra đội"),
    Value = ConfigGet("SilentAimTeamCheck"),
    Callback = Bind("SilentAimTeamCheck")
})

AimSection:Toggle({
    Title = L("Loại trừ người chơi chưa bật PvP"),
    Value = ConfigGet("SilentAimExcludePVP"),
    Callback = Bind("SilentAimExcludePVP")
})

AimSection:Toggle({
    Title = L("Loại trừ khu an toàn"),
    Value = ConfigGet("SilentAimExcludeSafeZone"),
    Callback = Bind("SilentAimExcludeSafeZone")
})

AimSection:Toggle({
    Title = L("Hiện đường ngắm mục tiêu"),
    Value = ConfigGet("SilentAimShowLine"),
    Callback = Bind("SilentAimShowLine")
})

AimSection:Dropdown({
    Title = L("Bộ phận ngắm"),
    Values = {"HumanoidRootPart", "Head", "Torso", "UpperTorso", "LowerTorso"},
    Value = ConfigGet("SilentAimPart"),
    Callback = Bind("SilentAimPart")
})

TVT[L("Tâm ngắm")]:Divider()

local SilentAimPlayerDropdown = TVT[L("Tâm ngắm")]:Dropdown({
    Title = L("Chọn người chơi để ngắm"),
    Values = GetPlayerList(),
    Value = _G.SilentAimSelectedPlayer,
    Callback = function(v)
        _G.SilentAimSelectedPlayer = v or ""
        SaveConfiguration()
    end
})

TVT[L("Tâm ngắm")]:Button({
    Title = L("Làm mới danh sách người chơi"),
    Callback = function()
        local newPlayerList = GetPlayerList()
        if SilentAimPlayerDropdown and SilentAimPlayerDropdown.Refresh then
            SilentAimPlayerDropdown:Refresh(newPlayerList, true)
        end
        if _G.SilentAimSelectedPlayer ~= "" and SilentAimPlayerDropdown and SilentAimPlayerDropdown.SetValue then
            for _, name in ipairs(newPlayerList) do
                if name == _G.SilentAimSelectedPlayer then
                    pcall(function() SilentAimPlayerDropdown:SetValue(_G.SilentAimSelectedPlayer) end)
                    break
                end
            end
        end
    end
})
end

TVT[L("Tâm ngắm")]:Toggle({
    Title = L("Phím tắt khóa mục tiêu"),
    Value = _G.LockHotkey,
    Callback = function(v)
        _G.LockHotkey = v
        if v then
            StartLockHotkey()
        else
            StopLockHotkey()
        end
        SaveConfiguration()
    end
})

TVT[L("Tâm ngắm")]:Keybind({
    Title = L("Phím tắt khóa mục tiêu"),
    Value = _G.LockHotkeyKey or "H",
    Callback = function(v)
        _G.LockHotkeyKey = v
        LockHotkeyUpdateUI()
        SaveConfiguration()
    end
})

if _G.LockHotkey then StartLockHotkey() end

TVT[L("Tâm ngắm")]:Divider()

do
    local autoSoruConn = nil

    local function soruTo(targetPosition)
        local Character = LocalPlayer.Character
        if not Character then return end

        local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")
        local Humanoid = Character:FindFirstChild("Humanoid")
        if not HumanoidRootPart or not Humanoid or Humanoid.Health <= 0 then return end

        local startCFrame = HumanoidRootPart.CFrame
        local finalCFrame = (startCFrame - startCFrame.Position) + targetPosition + Vector3.new(0, HumanoidRootPart.Size.Y * 1.5, 0)

        ReplicatedStorage.Remotes.CommE:FireServer(
            "Soru",
            startCFrame,
            finalCFrame,
            workspace:GetServerTimeNow(),
            math.random(1, 999999999)
        )
    end

    local function soruToClosestPlayer()
        local Character = LocalPlayer.Character
        local myRoot = Character and Character:FindFirstChild("HumanoidRootPart")
        if not myRoot then return end

        -- Prefer the selected player; otherwise use the nearest alive player.
        local closestPlayer = nil
        if type(_G.SelectPly) == "string" and _G.SelectPly ~= "" then
            local selected = Players:FindFirstChild(_G.SelectPly)
            local selectedChar = selected and selected.Character
            local selectedHum = selectedChar and selectedChar:FindFirstChildOfClass("Humanoid")
            local selectedRoot = selectedChar and selectedChar:FindFirstChild("HumanoidRootPart")
            if selected and selected ~= LocalPlayer and selectedHum and selectedRoot and selectedHum.Health > 0 then
                closestPlayer = selected
            end
        end

        local shortestDistance = math.huge
        if not closestPlayer then
            local myPos = myRoot.Position
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer then
                    local otherChar = player.Character
                    local otherHum = otherChar and otherChar:FindFirstChildOfClass("Humanoid")
                    local otherRoot = otherChar and otherChar:FindFirstChild("HumanoidRootPart")
                    if otherHum and otherRoot and otherHum.Health > 0 then
                        local distance = (otherRoot.Position - myPos).Magnitude
                        if distance < shortestDistance then
                            shortestDistance = distance
                            closestPlayer = player
                        end
                    end
                end
            end
        end

        local targetChar = closestPlayer and closestPlayer.Character
        local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
        if targetRoot and (targetRoot.Position - myRoot.Position).Magnitude <= 900 then
            soruTo((targetRoot.CFrame * CFrame.new(0, 0, 3)).Position)
        end
    end

    local function startAutoSoru()
        if autoSoruConn then return end
        autoSoruConn = task.spawn(function()
            while _G.AutoSoru do
                pcall(soruToClosestPlayer)
                task.wait(math.clamp(tonumber(_G.AutoSoruInterval) or 0.75, 0.5, 2.5))
            end
            autoSoruConn = nil
        end)
    end

    local function stopAutoSoru()
        _G.AutoSoru = false
        autoSoruConn = nil
    end

    TVT[L("Tâm ngắm")]:Toggle({
        Title = L("Tự động Soru liên tục"),
        Desc = L("Ưu tiên người chơi đã chọn; tốc độ thực tế vẫn phụ thuộc hồi chiêu máy chủ."),
        Value = _G.AutoSoru,
        Callback = function(v)
            _G.AutoSoru = v
            if v then
                startAutoSoru()
            else
                stopAutoSoru()
            end
            SaveConfiguration()
        end
    })
    TVT[L("Tâm ngắm")]:Slider({
        Title = L("Nhịp Soru (giây)"),
        Desc = L("Khoảng cách giữa các lần thử dùng Soru; máy chủ có thể từ chối khi đang hồi chiêu."),
        Value = { Min = 0.5, Max = 2.5, Default = math.clamp(tonumber(_G.AutoSoruInterval) or 0.75, 0.5, 2.5) },
        Step = 0.05,
        Callback = function(value)
            _G.AutoSoruInterval = math.clamp(tonumber(value) or 0.75, 0.5, 2.5)
            SaveConfiguration()
        end
    })

    if _G.AutoSoru then startAutoSoru() end
end


-- ================================================================
-- TVT | TỰ ĐỘNG CÀY VÀ ĐÁNH HOÀNG TỬ BỘT (CAKE PRINCE)
-- Tích hợp vào TVT Hub; sử dụng lại hệ thống Tween/đánh nhanh sẵn có.
-- ================================================================
TVTCakeTab = TVT["TVT | Auto Farm"]

TVTCakeRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_")
TVTCakeEnabled = false
TVTCakeWorkerId = 0
TVTCakePreviousSettings = nil
TVTCakeUseHaki = true
TVTCakeLastMessage = ""
TVTAutoFarmEnabled = false
TVTAutoFarmWorkerId = 0
TVTAutoFarmPreviousSettings = nil
TVTAutoFarmLastMessage = ""
TVTAutoFarmStop = nil

-- Bộ điều khiển di chuyển riêng cho Auto Farm / Cake Prince.
-- Không tạo lại tween mỗi vòng lặp; khi người chơi tự điều khiển,
-- tạm nhường di chuyển và tự bám mục tiêu trở lại sau khi thả phím.
TVTFarmMoveGoal = nil
TVTFarmMoveTarget = nil
TVTFarmOwnedTween = nil
TVTFarmManualUntil = 0

function TVTFarmCancelOwnedTween()
    local tween = TVTFarmOwnedTween
    if tween and ActiveTween == tween then
        pcall(function()
            if tween.PlaybackState == Enum.PlaybackState.Playing then
                tween:Cancel()
            end
        end)
        if ActiveTween == tween then
            ActiveTween = nil
        end
    end
    TVTFarmOwnedTween = nil
end

function TVTFarmResetMovement()
    TVTFarmCancelOwnedTween()
    TVTFarmMoveGoal = nil
    TVTFarmMoveTarget = nil
    TVTFarmManualUntil = 0
end

function TVTFarmHasManualInput(humanoid)
    if not humanoid then return false end

    local focused = false
    pcall(function()
        focused = UIS:GetFocusedTextBox() ~= nil
    end)

    if not focused then
        local movementKeys = {
            Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D,
            Enum.KeyCode.Up, Enum.KeyCode.Down, Enum.KeyCode.Left, Enum.KeyCode.Right,
        }
        for _, keyCode in ipairs(movementKeys) do
            local down = false
            pcall(function() down = UIS:IsKeyDown(keyCode) end)
            if down then return true end
        end
    end

    -- Hỗ trợ joystick trên điện thoại / máy tính bảng.
    local moveDirection = humanoid.MoveDirection
    return moveDirection ~= nil and moveDirection.Magnitude > 0.12
end

function TVTFarmMoveTo(goalCFrame, speed, targetKey, stopDistance)
    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid or not goalCFrame then return false end

    local now = os.clock()
    if TVTFarmHasManualInput(humanoid) then
        TVTFarmManualUntil = now + 0.7
        TVTFarmCancelOwnedTween()
        return false
    end

    -- Chờ một nhịp ngắn sau khi thả phím để tránh giành quyền điều khiển.
    if now < TVTFarmManualUntil then
        return false
    end

    local destination = goalCFrame.Position
    local distance = (destination - root.Position).Magnitude
    local threshold = tonumber(stopDistance) or 10
    if distance <= threshold then
        TVTFarmCancelOwnedTween()
        TVTFarmMoveGoal = nil
        TVTFarmMoveTarget = nil
        return true
    end

    local tween = TVTFarmOwnedTween
    local tweenPlaying = tween ~= nil
        and ActiveTween == tween
        and tween.PlaybackState == Enum.PlaybackState.Playing
    local changedTarget = targetKey ~= TVTFarmMoveTarget
    local changedGoal = TVTFarmMoveGoal == nil
        or (goalCFrame.Position - TVTFarmMoveGoal.Position).Magnitude > 18

    -- Chỉ tạo tween mới khi cần; không hủy tween đang đi mỗi 0,2 giây.
    if not tweenPlaying or changedTarget or changedGoal then
        topos(goalCFrame, speed)
        TVTFarmOwnedTween = ActiveTween
        TVTFarmMoveGoal = goalCFrame
        TVTFarmMoveTarget = targetKey
    end

    return true
end

TVTCakeMobNames = {
    ["Cookie Crafter"] = true,
    ["Cake Guard"] = true,
    ["Baking Staff"] = true,
    ["Head Baker"] = true,
}

TVTCakeSpawnPoints = {
    CFrame.new(-1436.86011, 167.753616, -12296.9512),
    CFrame.new(-2383.78979, 150.450592, -12126.4961),
    CFrame.new(-2231.2793, 168.256653, -12845.7559),
    CFrame.new(-1820.06348, 210.74782, -12297.4961),
}

TVTCakeArena = CFrame.new(-2130.80713, 69.95634, -12327.83984)

function TVTCakeNotify(message, duration)
    WindUI:Notify({
        Title = "TVT | Hoàng Tử Bột",
        Content = tostring(message),
        Duration = duration or 4,
    })
end

function TVTCakeHasItem(itemName)
    local character = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    return (character and character:FindFirstChild(itemName) ~= nil)
        or (backpack and backpack:FindFirstChild(itemName) ~= nil)
end

function TVTCakeFindModel(container, nameCheck)
    if not container then return nil end
    for _, model in ipairs(container:GetChildren()) do
        if nameCheck(model.Name) then
            local humanoid = model:FindFirstChildOfClass("Humanoid")
            local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
            if humanoid and root and humanoid.Health > 0 then
                return model, humanoid, root
            end
        end
    end
    return nil
end

function TVTCakeFindBoss()
    local enemies = Workspace:FindFirstChild("Enemies")
    return TVTCakeFindModel(enemies, function(name)
        return string.find(string.lower(name), "cake prince", 1, true) ~= nil
    end)
end

function TVTCakeFindDoughKing()
    local enemies = Workspace:FindFirstChild("Enemies")
    return TVTCakeFindModel(enemies, function(name)
        return string.find(string.lower(name), "dough king", 1, true) ~= nil
    end)
end

function TVTCakeFindNearestMob()
    local enemies = Workspace:FindFirstChild("Enemies")
    local character = LocalPlayer.Character
    local myRoot = character and character:FindFirstChild("HumanoidRootPart")
    if not enemies or not myRoot then return nil end

    local nearest, nearestHumanoid, nearestRoot
    local bestDistance = math.huge
    for _, model in ipairs(enemies:GetChildren()) do
        if TVTCakeMobNames[model.Name] then
            local humanoid = model:FindFirstChildOfClass("Humanoid")
            local root = model:FindFirstChild("HumanoidRootPart")
            if humanoid and root and humanoid.Health > 0 then
                local distance = (root.Position - myRoot.Position).Magnitude
                if distance < bestDistance then
                    bestDistance = distance
                    nearest, nearestHumanoid, nearestRoot = model, humanoid, root
                end
            end
        end
    end
    return nearest, nearestHumanoid, nearestRoot
end

function TVTCakeEquipWeapon()
    local character = LocalPlayer.Character
    if not character then return false end

    local currentlyEquipped = character:FindFirstChildOfClass("Tool")
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not backpack or not humanoid then return false end

    local selectedName = _G.TVTCakeWeapon
    if selectedName and selectedName ~= "Tự chọn" then
        if currentlyEquipped and currentlyEquipped.Name == selectedName then
            return true
        end
        local selectedTool = character:FindFirstChild(selectedName) or backpack:FindFirstChild(selectedName)
        if selectedTool and selectedTool:IsA("Tool") then
            pcall(function()
                humanoid:UnequipTools()
                humanoid:EquipTool(selectedTool)
            end)
            return character:FindFirstChildOfClass("Tool") ~= nil
        end
    elseif currentlyEquipped then
        return true
    end

    local tool = selectedName and selectedName ~= "Tự chọn" and backpack:FindFirstChild(selectedName)
    if not tool then
        for _, candidate in ipairs(backpack:GetChildren()) do
            if candidate:IsA("Tool") and (candidate.ToolTip == "Sword" or candidate.ToolTip == "Melee") then
                tool = candidate
                break
            end
        end
    end
    if not tool then
        for _, candidate in ipairs(backpack:GetChildren()) do
            if candidate:IsA("Tool") then
                tool = candidate
                break
            end
        end
    end

    if tool then
        pcall(function() humanoid:EquipTool(tool) end)
        return character:FindFirstChildOfClass("Tool") ~= nil
    end
    return false
end

function TVTCakeReadProgress()
    local ok, result = pcall(function()
        return TVTCakeRemote:InvokeServer("CakePrinceSpawner", true)
    end)
    if not ok then return nil, false, "Không đọc được tiến độ từ máy chủ." end
    if type(result) ~= "string" then
        return nil, false, tostring(result)
    end

    local lowerResult = string.lower(result)
    local ready = string.find(lowerResult, "open the portal now", 1, true) ~= nil
        or string.find(lowerResult, "portal is already open", 1, true) ~= nil

    local count = tonumber(result:match("(%d+)%s*/%s*500"))
    if not count and (#result == 86 or #result == 87 or #result == 88) then
        local legacyCount = result:sub(39, 41):match("%d+")
        count = tonumber(legacyCount)
    end

    if count and count >= 500 then ready = true end
    return count, ready, result
end

function TVTCakeOpenPortal()
    if TVTCakeHasItem("Sweet Chalice") then
        return false, "Bạn đang giữ Sweet Chalice. Mình không tự mở cổng để tránh gọi nhầm Dough King."
    end

    local ok, result = pcall(function()
        return TVTCakeRemote:InvokeServer("CakePrinceSpawner")
    end)
    if not ok then return false, "Không thể tương tác Drip Mama: " .. tostring(result) end
    return true, tostring(result or "Đã gửi yêu cầu mở cổng.")
end

function TVTCakeSetCombat(enabled)
    if enabled then
        if not TVTCakePreviousSettings then
            TVTCakePreviousSettings = {
                FastAttackMobs = _G.FastAttackMobs,
                FastAttackPlayers = _G.FastAttackPlayers,
                AutoHaki = _G.AutoHaki,
            }
        end
        _G.FastAttackMobs = true
        _G.FastAttackPlayers = false
        _G.AutoHaki = TVTCakeUseHaki
    else
        if TVTCakePreviousSettings then
            _G.FastAttackMobs = TVTCakePreviousSettings.FastAttackMobs
            _G.FastAttackPlayers = TVTCakePreviousSettings.FastAttackPlayers
            _G.AutoHaki = TVTCakePreviousSettings.AutoHaki
            TVTCakePreviousSettings = nil
        end
    end
end

function TVTCakeStop()
    TVTCakeEnabled = false
    TVTCakeWorkerId += 1
    TVTCakeSetCombat(false)
    TVTFarmResetMovement()
    pcall(StopTween)
    SaveConfiguration()
end

function TVTCakeStart()
    if not World3 then
        TVTCakeNotify("Tính năng này chỉ hoạt động ở Biển 3.", 5)
        return
    end
    if TVTCakeEnabled then return end
    if TVTAutoFarmEnabled and TVTAutoFarmStop then
        TVTAutoFarmStop()
    end

    TVTCakeEnabled = true
    TVTCakeLastMessage = ""
    TVTCakeWorkerId += 1
    local myWorkerId = TVTCakeWorkerId
    TVTCakeSetCombat(true)
    if not TVTCakeEquipWeapon() then
        TVTCakeNotify("Chưa tìm thấy vũ khí. Hãy lấy vũ khí vào túi hoặc trang bị trước khi farm.", 6)
    else
        TVTCakeNotify("Đã bật tự động cày Cake Land và săn Cake Prince.", 5)
    end

    task.spawn(function()
        local nextProgressCheck = 0
        local nextSpawnAttempt = 0
        local nextEmptyMove = 0
        local spawnIndex = 0
        local lastTarget = nil
        local lastError = ""

        while TVTCakeEnabled and myWorkerId == TVTCakeWorkerId do
            local ok, err = pcall(function()
                TVTCakeSetCombat(true)

                local boss, bossHumanoid, bossRoot = TVTCakeFindBoss()
                if boss and bossHumanoid and bossRoot then
                    if lastTarget ~= boss then
                        lastTarget = boss
                        TVTCakeNotify("Đã tìm thấy Hoàng Tử Bột. Đang áp sát và tấn công!", 4)
                    end

                    TVTCakeEquipWeapon()
                    if TVTCakeUseHaki then _G.AutoHaki = true end

                    local character = LocalPlayer.Character
                    local myRoot = character and character:FindFirstChild("HumanoidRootPart")
                    local targetCFrame = bossRoot.CFrame * CFrame.new(0, 14, 8)
                    if not myRoot or (myRoot.Position - targetCFrame.Position).Magnitude > 10 then
                        TVTFarmMoveTo(targetCFrame, math.max(GetTweenSpeed(), 220), boss, 10)
                    end
                    return
                end

                local doughKing = TVTCakeFindDoughKing()
                if doughKing then
                    if TVTCakeLastMessage ~= "DOUGH_KING_PRESENT" then
                        TVTCakeLastMessage = "DOUGH_KING_PRESENT"
                        TVTCakeNotify("Máy chủ đang có Dough King, không phải Hoàng Tử Bột. Đang chờ.", 5)
                    end
                    task.wait(2)
                    return
                end

                local now = os.clock()
                local progress, portalReady, rawStatus
                if now >= nextProgressCheck then
                    progress, portalReady, rawStatus = TVTCakeReadProgress()
                    nextProgressCheck = now + 3

                    local statusText
                    if progress then
                        local milestone = math.min(500, math.floor(progress / 50) * 50)
                        statusText = "Tiến độ Cake Land: " .. tostring(milestone) .. "/500"
                    elseif portalReady then
                        statusText = "Đã đủ điều kiện mở cổng Cake Prince."
                    else
                        statusText = tostring(rawStatus)
                    end
                    if statusText ~= TVTCakeLastMessage then
                        TVTCakeLastMessage = statusText
                        TVTCakeNotify(statusText, 3)
                    end
                else
                    progress, portalReady = nil, false
                end

                if portalReady or (progress and progress >= 500) then
                    if TVTCakeHasItem("Sweet Chalice") then
                        if TVTCakeLastMessage ~= "SWEET_CHALICE_WARNING" then
                            TVTCakeLastMessage = "SWEET_CHALICE_WARNING"
                            TVTCakeNotify("Bạn có Sweet Chalice. Đã dừng thao tác triệu hồi để tránh gọi Dough King.", 7)
                        end
                        task.wait(2)
                        return
                    end

                    if now >= nextSpawnAttempt then
                        nextSpawnAttempt = now + 8
                        local opened, response = TVTCakeOpenPortal()
                        if opened then
                            TVTCakeNotify("Đã gửi yêu cầu mở cổng: " .. response, 4)
                        else
                            TVTCakeNotify(response, 6)
                        end
                    end

                    local character = LocalPlayer.Character
                    local myRoot = character and character:FindFirstChild("HumanoidRootPart")
                    if myRoot and (myRoot.Position - TVTCakeArena.Position).Magnitude > 12 then
                        TVTFarmMoveTo(TVTCakeArena, math.max(GetTweenSpeed(), 220), "CAKE_ARENA", 12)
                    end
                    task.wait(0.35)
                    return
                end

                lastTarget = nil
                local mob, mobHumanoid, mobRoot = TVTCakeFindNearestMob()
                if mob and mobHumanoid and mobRoot then
                    TVTCakeEquipWeapon()
                    if TVTCakeUseHaki then _G.AutoHaki = true end

                    local character = LocalPlayer.Character
                    local myRoot = character and character:FindFirstChild("HumanoidRootPart")
                    local targetCFrame = mobRoot.CFrame * CFrame.new(0, 24, 0)
                    if not myRoot or (myRoot.Position - targetCFrame.Position).Magnitude > 10 then
                        TVTFarmMoveTo(targetCFrame, math.max(GetTweenSpeed(), 220), mob, 10)
                    end
                else
                    if now >= nextEmptyMove then
                        nextEmptyMove = now + 7
                        spawnIndex = (spawnIndex % #TVTCakeSpawnPoints) + 1
                        TVTFarmMoveTo(TVTCakeSpawnPoints[spawnIndex], math.max(GetTweenSpeed(), 220), "CAKE_SPAWN_" .. tostring(spawnIndex), 12)
                    end
                end
            end)

            if not ok then
                local errorText = tostring(err)
                if errorText ~= lastError then
                    lastError = errorText
                    TVTCakeNotify("Lỗi khi chạy tự động: " .. errorText, 6)
                end
            end
            task.wait(0.25)
        end
    end)
end

-- ================================================================
-- TVT | AUTO FARM QUÁI (dùng chung hệ thống đánh nhanh có sẵn)
-- Hỗ trợ bám quái theo nhiệm vụ đang nhận hoặc farm mọi NPC gần đó.
-- ================================================================
TVTAutoFarmMode = _G.TVTAutoFarmMode or "Theo nhiệm vụ đang nhận"
TVTAutoFarmHeight = tonumber(_G.TVTAutoFarmHeight) or 22
TVTAutoFarmUseHaki = _G.TVTAutoFarmHaki ~= false

function TVTAutoFarmGetQuestText()
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local main = playerGui and playerGui:FindFirstChild("Main")
    if not main then return "" end
    local questPanel = main:FindFirstChild("Quest")
    if not questPanel or (questPanel:IsA("GuiObject") and not questPanel.Visible) then
        return ""
    end

    local texts = {}
    for _, obj in ipairs(questPanel:GetDescendants()) do
        if obj:IsA("TextLabel") and obj.Visible then
            local value = tostring(obj.Text or "")
            if value ~= "" then
                texts[#texts + 1] = string.lower(value)
            end
        end
    end
    return table.concat(texts, " | ")
end

function TVTAutoFarmFindQuestTargetName()
    local enemies = Workspace:FindFirstChild("Enemies")
    if not enemies then return nil end
    local questText = TVTAutoFarmGetQuestText()
    if questText == "" then return nil end

    for _, model in ipairs(enemies:GetChildren()) do
        local name = string.lower(model.Name)
        local singular = name:gsub("s$", "")
        if string.find(questText, name, 1, true)
            or (singular ~= name and string.find(questText, singular, 1, true)) then
            return model.Name
        end
    end
    return nil
end

function TVTAutoFarmFindTarget()
    local enemies = Workspace:FindFirstChild("Enemies")
    local character = LocalPlayer.Character
    local myRoot = character and character:FindFirstChild("HumanoidRootPart")
    if not enemies or not myRoot then return nil end

    local wantedName
    if TVTAutoFarmMode == "Theo nhiệm vụ đang nhận" then
        wantedName = TVTAutoFarmFindQuestTargetName()
        if not wantedName then return nil end
    end

    local best, bestHumanoid, bestRoot
    local bestDistance = math.huge
    for _, model in ipairs(enemies:GetChildren()) do
        local matches = (not wantedName) or (string.lower(model.Name) == string.lower(wantedName))
        if matches then
            local humanoid = model:FindFirstChildOfClass("Humanoid")
            local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
            if humanoid and root and humanoid.Health > 0 then
                local distance = (root.Position - myRoot.Position).Magnitude
                if distance < bestDistance then
                    best, bestHumanoid, bestRoot = model, humanoid, root
                    bestDistance = distance
                end
            end
        end
    end
    return best, bestHumanoid, bestRoot, wantedName
end

function TVTAutoFarmSetCombat(enabled)
    if enabled then
        if not TVTAutoFarmPreviousSettings then
            TVTAutoFarmPreviousSettings = {
                FastAttackMobs = _G.FastAttackMobs,
                FastAttackPlayers = _G.FastAttackPlayers,
                AutoHaki = _G.AutoHaki,
            }
        end
        _G.FastAttackMobs = true
        _G.FastAttackPlayers = false
        _G.AutoHaki = TVTAutoFarmUseHaki
    elseif TVTAutoFarmPreviousSettings then
        _G.FastAttackMobs = TVTAutoFarmPreviousSettings.FastAttackMobs
        _G.FastAttackPlayers = TVTAutoFarmPreviousSettings.FastAttackPlayers
        _G.AutoHaki = TVTAutoFarmPreviousSettings.AutoHaki
        TVTAutoFarmPreviousSettings = nil
    end
end

TVTAutoFarmStop = function()
    TVTAutoFarmEnabled = false
    TVTAutoFarmWorkerId += 1
    TVTAutoFarmSetCombat(false)
    TVTFarmResetMovement()
    pcall(StopTween)
    _G.TVTAutoFarmEnabled = false
    SaveConfiguration()
end

function TVTAutoFarmStart()
    if TVTAutoFarmEnabled then return end
    if TVTCakeEnabled then
        TVTCakeStop()
    end

    TVTAutoFarmEnabled = true
    _G.TVTAutoFarmEnabled = true
    TVTAutoFarmLastMessage = ""
    TVTAutoFarmWorkerId += 1
    local workerId = TVTAutoFarmWorkerId
    TVTAutoFarmSetCombat(true)

    if not TVTCakeEquipWeapon() then
        TVTCakeNotify("Chưa có vũ khí. Hãy cầm hoặc để vũ khí trong túi trước khi bật Auto Farm.", 6)
    else
        TVTCakeNotify("Đã bật Auto Farm. Đang tìm quái theo chế độ đã chọn.", 4)
    end

    task.spawn(function()
        local lastTarget = nil
        local lastError = ""
        while TVTAutoFarmEnabled and workerId == TVTAutoFarmWorkerId do
            local ok, err = pcall(function()
                TVTAutoFarmSetCombat(true)
                TVTCakeEquipWeapon()

                local target, targetHumanoid, targetRoot, wantedName = TVTAutoFarmFindTarget()
                if target and targetHumanoid and targetRoot then
                    if lastTarget ~= target then
                        lastTarget = target
                        TVTCakeNotify("Đang farm: " .. target.Name, 3)
                    end
                    if TVTAutoFarmUseHaki then _G.AutoHaki = true end

                    local character = LocalPlayer.Character
                    local myRoot = character and character:FindFirstChild("HumanoidRootPart")
                    local height = math.clamp(tonumber(TVTAutoFarmHeight) or 22, 8, 60)
                    local goal = targetRoot.CFrame * CFrame.new(0, height, 0)
                    if not myRoot or (myRoot.Position - goal.Position).Magnitude > 10 then
                        TVTFarmMoveTo(goal, math.max(GetTweenSpeed(), 220), target, 10)
                    end
                else
                    lastTarget = nil
                    if TVTAutoFarmMode == "Theo nhiệm vụ đang nhận" then
                        if TVTAutoFarmLastMessage ~= "NO_QUEST_TARGET" then
                            TVTAutoFarmLastMessage = "NO_QUEST_TARGET"
                            TVTCakeNotify("Chưa đọc được quái trong nhiệm vụ. Hãy nhận nhiệm vụ ở NPC hoặc chuyển chế độ sang Tất cả quái.", 6)
                        end
                    elseif TVTAutoFarmLastMessage ~= "NO_MOBS" then
                        TVTAutoFarmLastMessage = "NO_MOBS"
                        TVTCakeNotify("Chưa thấy quái trong khu vực hiện tại. Hãy đến đảo có quái rồi thử lại.", 5)
                    end
                    task.wait(1)
                end
            end)

            if not ok then
                local errorText = tostring(err)
                if errorText ~= lastError then
                    lastError = errorText
                    TVTCakeNotify("Auto Farm gặp lỗi: " .. errorText, 6)
                end
            end
            task.wait(0.2)
        end
    end)
end

TVTCakeTab:Section({ Title = "AUTO FARM QUÁI" })
TVTCakeTab:Paragraph({
    Title = "Auto Farm thường",
    Desc = "Farm quái trong Workspace.Enemies. Có thể tự di chuyển bằng WASD/joystick: bot tạm nhường điều khiển rồi tự bám quái lại sau khi bạn thả phím. Chọn theo nhiệm vụ hoặc tất cả quái gần đó. Script không tự chọn đảo hay nhận quest.",
})
TVTCakeTab:Dropdown({
    Title = "Chế độ Auto Farm",
    Values = { "Theo nhiệm vụ đang nhận", "Tất cả quái trong vùng" },
    Value = TVTAutoFarmMode,
    Callback = function(value)
        TVTAutoFarmMode = value
        _G.TVTAutoFarmMode = value
        SaveConfiguration()
    end,
})
TVTCakeTab:Slider({
    Title = "Độ cao khi đánh quái",
    Value = { Min = 8, Max = 60, Default = TVTAutoFarmHeight },
    Step = 1,
    IsTextbox = true,
    Callback = function(value)
        TVTAutoFarmHeight = math.clamp(tonumber(value) or 22, 8, 60)
        _G.TVTAutoFarmHeight = TVTAutoFarmHeight
        SaveConfiguration()
    end,
})
TVTCakeTab:Toggle({
    Title = "Tự bật Haki khi Auto Farm",
    Value = TVTAutoFarmUseHaki,
    Callback = function(value)
        TVTAutoFarmUseHaki = value == true
        _G.TVTAutoFarmHaki = TVTAutoFarmUseHaki
        if TVTAutoFarmEnabled then _G.AutoHaki = TVTAutoFarmUseHaki end
        SaveConfiguration()
    end,
})
TVTCakeTab:Toggle({
    Title = "BẬT AUTO FARM",
    Desc = "Bật/tắt tự tìm quái và tự đánh. Không tự động tấn công người chơi.",
    Value = false,
    Callback = function(value)
        if value then
            TVTAutoFarmStart()
        else
            TVTAutoFarmStop()
            TVTCakeNotify("Đã dừng Auto Farm.", 3)
        end
    end,
})
TVTCakeTab:Button({
    Title = "DỪNG AUTO FARM NGAY",
    Icon = "square-stop",
    Callback = function()
        TVTAutoFarmStop()
        TVTCakeNotify("Đã dừng Auto Farm và khôi phục cài đặt đánh.", 4)
    end,
})

TVTCakeTab:Section({ Title = "SĂN HOÀNG TỬ BỘT" })

TVTCakeTab:Paragraph({
    Title = "TVT Auto Cake Prince",
    Desc = "Tự tìm quái Cake Land, cày đủ 500, mở cổng và đánh Cake Prince. Chỉ dành cho Biển 3. Hãy tự trang bị vũ khí mạnh trước khi bật.",
})

function TVTCakeGetWeaponList()
    local values = { "Tự chọn" }
    local seen = { ["Tự chọn"] = true }
    local character = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    for _, container in ipairs({ character, backpack }) do
        if container then
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") and not seen[item.Name] then
                    seen[item.Name] = true
                    table.insert(values, item.Name)
                end
            end
        end
    end
    table.sort(values, function(a, b)
        if a == b then return false end
        if a == "Tự chọn" then return true end
        if b == "Tự chọn" then return false end
        return a < b
    end)
    return values
end

TVTCakeTab:Dropdown({
    Title = "Chọn vũ khí để tự động trang bị",
    Values = TVTCakeGetWeaponList(),
    Value = "Tự chọn",
    Callback = function(value)
        _G.TVTCakeWeapon = value
        if TVTCakeEnabled then TVTCakeEquipWeapon() end
    end,
})

TVTCakeTab:Paragraph({
    Title = "Lưu ý",
    Desc = "Nếu danh sách vũ khí chưa có món bạn cần, hãy lấy món đó vào túi trước khi chạy script. 'Tự chọn' sẽ giữ vũ khí đang cầm hoặc chọn kiếm/cận chiến đầu tiên.",
})

TVTCakeTab:Toggle({
    Title = "Tự động cày + triệu hồi + đánh Hoàng Tử Bột",
    Desc = "Tự farm quái Cake Land và chuyển sang đánh boss khi xuất hiện.",
    Value = false,
    Callback = function(value)
        if value then
            TVTCakeStart()
        else
            TVTCakeStop()
            TVTCakeNotify("Đã dừng Auto Cake Prince.", 3)
        end
    end,
})

TVTCakeTab:Toggle({
    Title = "Tự bật Haki khi farm",
    Desc = "Bật Haki vũ trang trong lúc tự động đánh.",
    Value = true,
    Callback = function(value)
        TVTCakeUseHaki = value
        if TVTCakeEnabled then
            _G.AutoHaki = value
        end
    end,
})

TVTCakeTab:Button({
    Title = "Dừng ngay và trả lại cài đặt đánh",
    Icon = "square-stop",
    Callback = function()
        TVTCakeStop()
        TVTCakeNotify("Đã dừng và khôi phục cài đặt đánh trước đó.", 4)
    end,
})

TVTCakeTab:Button({
    Title = "Kiểm tra tiến độ 500 quái",
    Icon = "refresh-cw",
    Callback = function()
        local progress, ready, response = TVTCakeReadProgress()
        if progress then
            TVTCakeNotify("Tiến độ: " .. tostring(progress) .. "/500", 5)
        elseif ready then
            TVTCakeNotify("Đã đủ điều kiện mở cổng Cake Prince.", 5)
        else
            TVTCakeNotify(tostring(response), 6)
        end
    end,
})


-- ================================================================
-- TVT | AUTO BOUNTY (nạp mã nguồn từ GitHub)
-- Tab này luôn hiện trong TVT Hub. Mô-đun AutoBounty mở cửa sổ riêng
-- để giữ nguyên toàn bộ các tính năng và vòng lặp của script nguồn.
-- ================================================================
TVTAutoBountyEnv = (type(getgenv) == "function" and getgenv()) or _G
TVTAutoBountyCurrentJob = tostring(game.JobId)
if TVTAutoBountyEnv.TVTAutoBountyJobId ~= TVTAutoBountyCurrentJob then
    TVTAutoBountyEnv.TVTAutoBountyLoaded = nil
    TVTAutoBountyEnv.TVTAutoBountyJobId = TVTAutoBountyCurrentJob
    TVTAutoBountyEnv.AutoBountyMainLoaded = nil
    TVTAutoBountyEnv.AutoBountyMainReady = nil
    if _G then _G.RJR_HUB_autobounty_Loaded = nil end
end
TVTAutoBountyLoading = false
TVTBountyTab = TVT["TVT | Săn thưởng"]

function TVTLiteralReplace(text, old, new)
    local a, b = string.find(text, old, 1, true)
    if not a then return text, false end
    return string.sub(text, 1, a - 1) .. new .. string.sub(text, b + 1), true
end

TVTOldTranslator = [[local function T(text)
    if not LangEnglish then return text end
    return LangMap[text] or text
end]]
TVTVietnameseTranslator = [[local TVTVietnamese = {
    ["水上行走 / 防落水"] = "Đi trên nước / chống rơi xuống nước",
    ["加厚水面，并保护追人及瞬步落点"] = "Làm dày mặt nước, hỗ trợ đuổi mục tiêu và điểm đáp Soru",
    ["V4 后释放"] = "Chỉ dùng khi biến hình V4",
    ["开启后，本栏所选技能仅在 V4 变身期间释放"] = "Chỉ dùng các kỹ năng đã chọn khi đang biến hình V4",
    ["性能优化"] = "Tối ưu hiệu năng",
    ["简化地图与特效，分帧处理"] = "Giảm chi tiết bản đồ và hiệu ứng để tăng FPS",
    ["画质正在恢复；flag 原值无法读取，需重进游戏恢复"] = "Đang khôi phục đồ họa; hãy vào lại game nếu chưa trở lại bình thường",
    ["脚本已在运行中，请勿重复执行！"] = "Script đang chạy, không chạy lặp lại",
    ["基础版"] = "Cơ bản",
    ["自动赏金"] = "Tự động săn thưởng",
    ["技能配置"] = "Cấu hình kỹ năng",
    ["战斗设置"] = "Cài đặt chiến đấu",
    ["服务器"] = "Máy chủ",
    ["设置"] = "Cài đặt",
    ["自己"] = "Bản thân",
    ["已离开服务器"] = "Đã rời máy chủ",
    ["未加载角色"] = "Nhân vật chưa tải xong",
    ["缺少 Humanoid/HRP"] = "Thiếu Humanoid/HRP",
    ["已死亡"] = "Đã chết",
    ["安全区且未战斗"] = "Đang ở vùng an toàn và chưa chiến đấu",
    ["PVP 已关闭"] = "PVP đang tắt",
    ["单人竞技场"] = "Đấu trường đơn",
    ["同队海军"] = "Cùng phe Hải quân",
    ["读不到等级"] = "Không đọc được cấp độ",
    ["等级差 > 700"] = "Chênh lệch cấp độ trên 700",
    ["本地角色未就绪"] = "Nhân vật của bạn chưa sẵn sàng",
    ["距离 > 30000"] = "Khoảng cách quá 30.000",
    ["锁定时间到"] = "Đã hết thời gian khóa mục tiêu",
    ["信息面板更新异常"] = "Lỗi cập nhật bảng thông tin",
    ["未知"] = "Không rõ",
    ["当前赏金"] = "Tiền thưởng hiện tại",
    ["运行时间"] = "Thời gian chạy",
    ["随机"] = "Ngẫu nhiên",
    ["自动跳服"] = "Tự động đổi máy chủ",
    ["没有找到符合区域条件的服务器，稍后重试"] = "Không tìm thấy máy chủ phù hợp khu vực, sẽ thử lại",
    ["传送前检测到赏金危险状态，已中止传送：继续上升等待危险解除"] = "Phát hiện trạng thái nguy hiểm tiền thưởng trước khi dịch chuyển; đang bay lên chờ an toàn",
    ["没有完全符合人数/赏金条件的服务器，已放宽筛选\n跳到：%s | %d人 | 赏金 %s"] = "Không có máy chủ khớp đủ điều kiện; đã nới bộ lọc\nChuyển tới: %s | %d người | thưởng %s",
    ["已匹配服务器\n区域：%s | 人数：%d | 赏金：%s"] = "Đã tìm thấy máy chủ\nKhu vực: %s | Người chơi: %d | Thưởng: %s",
    ["传送前出现目标，已取消传送"] = "Có mục tiêu xuất hiện trước khi đổi máy chủ, đã hủy",
    ["赏金危险状态：禁止跳服，正在上升等待危险解除"] = "Tiền thưởng đang gặp nguy hiểm: tạm cấm đổi máy chủ, đang bay lên chờ",
    ["当前服务器无目标，正在跳服..."] = "Không có mục tiêu trong máy chủ này, đang đổi máy chủ",
    ["跳服途中进入赏金危险状态，已中止传送：继续上升等待"] = "Tiền thưởng gặp nguy hiểm khi đổi máy chủ; đã dừng và tiếp tục bay lên chờ",
    ["危险已解除，继续跳服"] = "Đã hết nguy hiểm, tiếp tục đổi máy chủ",
    ["目标 %s 不符合条件（%s），立刻换人"] = "Mục tiêu %s không hợp lệ (%s), đang đổi mục tiêu",
    ["锁定 %s 已达 %.0f 秒（上限 %d 秒），换人锁定（该玩家 %d 秒内不再选）"] = "Đã khóa %s %.0f giây (giới hạn %d giây), đổi mục tiêu; tạm bỏ qua người này %d giây",
    ["跳服途中出现目标，已立刻中止跳服并前去攻击"] = "Có mục tiêu trong lúc đổi máy chủ, đã hủy và chuyển sang tấn công",
    ["主循环异常（已自动恢复）"] = "Vòng lặp chính gặp lỗi (đã tự khôi phục)",
    ["已进入新服务器，重新寻找目标"] = "Đã vào máy chủ mới, đang tìm mục tiêu",
    ["技能"] = "Kỹ năng",
    [" 蓄力"] = " Thời gian giữ",
    ["近战"] = "Cận chiến",
    ["剑"] = "Kiếm",
    ["果实"] = "Trái ác quỷ",
    ["枪械"] = "Súng",
    ["快速攻击"] = "Đánh nhanh",
    ["果实m1攻击"] = "Đánh thường trái ác quỷ",
    ["龙炮攻击"] = "Dragonstorm",
    ["虚空果实m1"] = "Đánh thường trái ác quỷ tầm xa",
    ["战斗辅助"] = "Hỗ trợ chiến đấu",
    ["自动开启 PVP"] = "Tự bật PVP",
    ["自动武装色"] = "Tự bật Haki vũ trang",
    ["自动见闻色"] = "Tự bật Haki quan sát",
    ["自动 V3"] = "Tự bật V3",
    ["自动使用种族 V3 技能"] = "Tự dùng kỹ năng tộc V3",
    ["单服最长停留(秒)"] = "Thời gian ở một máy chủ tối đa (giây)",
    ["本服停留已达 %d 分钟，赏金危险解除后立刻跳服"] = "Đã ở máy chủ này %d phút; sẽ đổi máy chủ khi hết nguy hiểm tiền thưởng",
    ["自动瞬步"] = "Tự dùng Soru",
    ["自动逃跑"] = "Tự động chạy trốn",
    ["逃跑血量阈值(%)"] = "Ngưỡng máu để chạy trốn (%)",
    ["手持武器类型"] = "Loại vũ khí sử dụng",
    ["选择阵营"] = "Chọn phe",
    ["启用 ESP"] = "Bật ESP",
    ["显示名称"] = "Hiện tên",
    ["显示等级"] = "Hiện cấp độ",
    ["显示血量"] = "Hiện máu",
    ["显示距离"] = "Hiện khoảng cách",
    ["显示 PVP 状态"] = "Hiện trạng thái PVP",
    ["字体大小"] = "Cỡ chữ",
    ["服务器区域"] = "Khu vực máy chủ",
    ["跳服人数范围"] = "Khoảng số người khi đổi máy chủ",
    ["只跳到该人数区间的服务器"] = "Chỉ chuyển tới máy chủ có số người trong khoảng này",
    ["跳服赏金范围"] = "Mức tiền thưởng của máy chủ",
    ["只跳到该赏金以上的服务器"] = "Chỉ chuyển tới máy chủ có mức thưởng từ ngưỡng này",
    ["大于3m"] = "Trên 3 triệu",
    ["大于5m"] = "Trên 5 triệu",
    ["大于10m"] = "Trên 10 triệu",
    ["大于15m"] = "Trên 15 triệu",
    ["大于25m"] = "Trên 25 triệu",
    ["大于35m"] = "Trên 35 triệu",
    ["大于50m"] = "Trên 50 triệu",
    ["手动跳服"] = "Đổi máy chủ thủ công",
    ["当前服务器 ID"] = "ID máy chủ hiện tại",
    ["锁定玩家时间"] = "Thời gian khóa người chơi",
    ["执行器不支持 writefile"] = "Executor không hỗ trợ writefile",
    ["当前执行器不支持 writefile"] = "Executor hiện tại không hỗ trợ writefile",
    ["当前执行器不支持 readfile"] = "Executor hiện tại không hỗ trợ readfile",
    ["保存配置"] = "Lưu cấu hình",
    ["保存配置失败"] = "Lưu cấu hình thất bại",
    ["序列化失败："] = "Lỗi chuyển dữ liệu: ",
    [" / 回退也失败："] = " / phương án dự phòng cũng lỗi: ",
    ["\n（设置不会被保存，请检查执行器权限）"] = "\n(Cài đặt sẽ không được lưu, hãy kiểm tra quyền của executor)",
    ["有标签页挂载自动保存失败，这些页面的改动可能不会写盘：\n"] = "Không thể bật tự lưu cho một số tab; thay đổi có thể không được ghi:\n",
    ["[ PVP 开启 ]"] = "[ ĐÃ BẬT PVP ]",
    ["；"] = "; ",
    ["[ PVP 关闭 ]"] = "[ ĐÃ TẮT PVP ]",
    ["已保存到 "] = "Đã lưu vào ",
    ["保存失败："] = "Lưu thất bại: ",
    ["加载配置"] = "Tải cấu hình",
    ["没有找到配置文件"] = "Không tìm thấy tệp cấu hình",
    ["读取失败"] = "Đọc tệp thất bại",
    ["配置格式错误"] = "Sai định dạng cấu hình",
    ["检测到旧版配置，技能蓄力已统一迁移为 "] = "Phát hiện cấu hình cũ; thời gian giữ kỹ năng được chuyển thành ",
    [" 秒"] = " giây",
    ["配置已加载并应用"] = "Đã tải và áp dụng cấu hình",
    ["配置保存"] = "Lưu cấu hình",
    ["设置变更时自动保存"] = "Tự lưu khi thay đổi cài đặt",
    ["启动时自动加载配置"] = "Tự tải cấu hình khi khởi động",
    ["删除配置"] = "Xóa cấu hình",
    ["导出配置到剪切板"] = "Xuất cấu hình ra bảng nhớ tạm",
    ["复制成 getgenv().Config = {...}，粘在加载脚本那行前面就能导入"] = "Sao chép thành getgenv().Config = {...}; dán trước dòng chạy script để nhập cấu hình",
    ["配置文件已删除"] = "Đã xóa tệp cấu hình",
    ["没有可删除的配置"] = "Không có cấu hình để xóa",
    ["脚本已加载"] = "Script đã tải",
    ["WindUI 加载失败：把 windui.lua 放到执行器根目录，或检查网络"] = "Không tải được WindUI: kiểm tra mạng hoặc tệp windui.lua",
    ["自动保存"] = "Tự động lưu",
    ["界面控件缺失："] = "Thiếu thành phần giao diện: ",
    ["控件回调异常："] = "Lỗi callback giao diện: ",
    ["DC 服务器"] = "Máy chủ Discord",
    ["点击复制 DC 链接"] = "Nhấn để sao chép liên kết Discord",
    ["复制成功"] = "Đã sao chép",
    ["已复制 DC 链接"] = "Đã sao chép liên kết Discord",
}
local function T(text)
    return TVTVietnamese[text] or LangMap[text] or text
end]]

function TVTLoadAutoBountyModule()
    if TVTAutoBountyLoading then
        WindUI:Notify({ Title = "TVT | Auto Bounty", Content = "AutoBounty đang được tải, vui lòng không bấm lặp.", Duration = 4 })
        return
    end
    if TVTAutoBountyEnv.TVTAutoBountyLoaded then
        WindUI:Notify({ Title = "TVT | Auto Bounty", Content = "AutoBounty đã được nạp. Hãy mở cửa sổ Auto Bounty đang có.", Duration = 5 })
        return
    end

    TVTAutoBountyLoading = true
    local url = "https://raw.githubusercontent.com/trung0205-oss/autobounty/refs/heads/main/autobounty"
    local okFetch, remoteSource = pcall(function()
        return game:HttpGet(url)
    end)
    if not okFetch or type(remoteSource) ~= "string" or #remoteSource < 10000 then
        TVTAutoBountyLoading = false
        WindUI:Notify({ Title = "TVT | Auto Bounty", Content = "Không tải được mã nguồn GitHub. Kiểm tra mạng/executor rồi bấm TẢI LẠI.", Duration = 7 })
        return
    end

    local patched = remoteSource:gsub("\r\n", "\n")
    local replaced
    patched, replaced = TVTLiteralReplace(patched, TVTOldTranslator, TVTVietnameseTranslator)
    if not replaced then
        TVTAutoBountyLoading = false
        WindUI:Notify({ Title = "TVT | Auto Bounty", Content = "Nguồn AutoBounty đã đổi cấu trúc phần ngôn ngữ. Đã dừng để tránh chạy lỗi.", Duration = 8 })
        return
    end

    -- Optional instant chase teleport: operates only on AutoBounty's validated CurrentTarget.
    local instantSettingPatched = false
    patched, instantSettingPatched = TVTLiteralReplace(
        patched,
        '    AutoBounty = false,',
        '    AutoBounty = false,\n    InstantTeleport = false,\n    MaxLevelGap = 700,\n    TargetPriority = "Bounty cao nhất",\n    ChaseSpeed = 200,\n    SoruInterval = 1.2,'
    )
    local bountyWaterDefaultPatched = false
    patched, bountyWaterDefaultPatched = TVTLiteralReplace(patched, '    WaterWalk = true,', '    WaterWalk = false,')
    -- Keep the original AutoBounty movement implementation: 200 normally, 250 in V4.
    local bountySpeedMethodPatched = true

    -- Preserve the source's original TweenRefreshDist = 4.
    local bountyRefreshPatched = true

    -- Improve target selection: make level-gap configurable, rank by bounty,
    -- and use a temporary lockout instead of permanently blacklisting players.
    local targetFilterPatched = false
    patched, targetFilterPatched = TVTLiteralReplace(
        patched,
        'if myLv and tgLv and math.abs(myLv - tgLv) > 700 then return false, "level_gap" end',
        'local maxGap = tonumber(Settings.MaxLevelGap) or 700\n    if maxGap > 0 and myLv and tgLv and math.abs(myLv - tgLv) > maxGap then return false, "level_gap" end'
    )

    local lockLimitPatched = false
    patched, lockLimitPatched = TVTLiteralReplace(
        patched,
        'local MAX_LOCKS_PER_PLAYER = 3',
        'local MAX_LOCKS_PER_PLAYER = 3\n    local LOCKOUT_DURATION = 45'
    )
    local lockCheckPatched = false
    patched, lockCheckPatched = TVTLiteralReplace(
        patched,
        'function LockGuard.IsBlacklisted(plr)\n        return LockGuard.Blacklist[PlayerKey(plr)] ~= nil\n    end',
        'function LockGuard.IsBlacklisted(plr)\n        local key = PlayerKey(plr)\n        local untilAt = LockGuard.Blacklist[key]\n        if type(untilAt) == "number" and tick() >= untilAt then\n            LockGuard.Blacklist[key] = nil\n            LockGuard.Counts[key] = 0\n            return false\n        end\n        return untilAt ~= nil\n    end'
    )
    local lockRegisterPatched = false
    patched, lockRegisterPatched = TVTLiteralReplace(
        patched,
        'LockGuard.Blacklist[key] = plr.Name',
        'LockGuard.Blacklist[key] = tick() + LOCKOUT_DURATION\n            LockGuard.Counts[key] = 0'
    )

    local targetSelectOld = [[local function GetNearestTarget()
    local myHRP = GetHRP(LocalPlayer)
    if not myHRP then return nil, math.huge end
    local best, bestDist = nil, math.huge
    local now = tick()
    for _, plr in ipairs(Players:GetPlayers()) do
        if TempSkipUntil[plr] and now >= TempSkipUntil[plr] then
            TempSkipUntil[plr] = nil
        end
        if not TempSkipUntil[plr] and not LockGuard.IsLockedOut(plr) then
            local ok = select(1, EvaluateTarget(plr))
            if ok then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                local dist = (hrp.Position - myHRP.Position).Magnitude
                if dist < bestDist then
                    best = plr
                    bestDist = dist
                end
            end
        end
    end
    return best, bestDist
end]]
    local targetSelectNew = [[local function GetPlayerBountyValue(plr)
    local stats = plr and plr:FindFirstChild("leaderstats")
    local value = stats and (
        stats:FindFirstChild("Bounty/Honor")
        or stats:FindFirstChild("Bounty")
        or stats:FindFirstChild("Honor")
    )
    return value and tonumber(value.Value) or 0
end

local function GetNearestTarget()
    local myHRP = GetHRP(LocalPlayer)
    if not myHRP then return nil, math.huge end
    local best, bestDist, bestScore = nil, math.huge, -math.huge
    local now = tick()
    for _, plr in ipairs(Players:GetPlayers()) do
        if TempSkipUntil[plr] and now >= TempSkipUntil[plr] then
            TempSkipUntil[plr] = nil
        end
        if not TempSkipUntil[plr] and not LockGuard.IsLockedOut(plr) then
            local ok = select(1, EvaluateTarget(plr))
            if ok then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                local dist = (hrp.Position - myHRP.Position).Magnitude
                local bounty = GetPlayerBountyValue(plr)
                local score
                if Settings.TargetPriority == "Bounty cao nhất" then
                    -- One million bounty offsets ten thousand studs of travel.
                    score = bounty - dist * 100
                else
                    score = -dist
                end
                if score > bestScore then
                    best = plr
                    bestDist = dist
                    bestScore = score
                end
            end
        end
    end
    return best, bestDist
end]]
    local targetSelectPatched = false
    patched, targetSelectPatched = TVTLiteralReplace(patched, targetSelectOld, targetSelectNew)

    local targetControlsCode = [[
UI["TargetPriority"] = Tabs.Bounty:Dropdown({
    Title = "Ưu tiên chọn mục tiêu",
    Desc = "Ưu tiên người có bounty cao hoặc chọn người gần nhất.",
    Values = { "Bounty cao nhất", "Gần nhất" },
    Multi = false,
    Value = Settings.TargetPriority or "Bounty cao nhất",
    Callback = function(value)
        Settings.TargetPriority = value
    end
})
UI["MaxLevelGap"] = Tabs.Bounty:Slider({
    Title = "Chênh lệch cấp tối đa (0 = không giới hạn)",
    Desc = "Mặc định 700. Tăng lên để xét thêm người chơi cấp thấp/cao hơn; game vẫn có thể không thưởng bounty nếu không đủ điều kiện.",
    Value = { Min = 0, Max = 1500, Default = Settings.MaxLevelGap or 700 },
    Step = 50,
    IsTextbox = true,
    Callback = function(value)
        Settings.MaxLevelGap = math.max(0, math.floor(tonumber(value) or 700))
    end
})
-- Reset any previously saved high-speed value to the original baseline on load.
Settings.ChaseSpeed = 200
Settings.InstantTeleport = false
RJR.TweenSpeed = 200
UI["ChaseSpeed"] = Tabs.Bounty:Slider({
    Title = "Tốc độ đuổi mục tiêu",
    Desc = "Mặc định 200 (V4 dùng 250) như bản gốc; tốc độ quá cao dễ bị máy chủ kéo ngược.",
    Value = { Min = 100, Max = 300, Default = 200 },
    Step = 25,
    IsTextbox = true,
    Callback = function(value)
        Settings.ChaseSpeed = math.clamp(math.floor(tonumber(value) or 200), 100, 300)
        RJR.TweenSpeed = Settings.ChaseSpeed
    end
})
Tabs.Bounty:Button({
    Title = "KIỂM TRA NGƯỜI CHƠI PVP",
    Desc = "Đếm người PVP bật và lý do AutoBounty bỏ qua họ.",
    Callback = function()
        local pvpOn, eligible, levelGap, safeZone, arena, pvpOff, tooFar, other, locked = 0, 0, 0, 0, 0, 0, 0, 0, 0
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                if IsPVPEnabled(plr) then pvpOn += 1 else pvpOff += 1 end
                local ok, reason = EvaluateTarget(plr)
                if ok then
                    if LockGuard.IsLockedOut(plr) then
                        locked += 1
                    else
                        eligible += 1
                    end
                elseif reason == "level_gap" then levelGap += 1
                elseif reason == "safe_zone" then safeZone += 1
                elseif reason == "friendly_pvp" then arena += 1
                elseif reason == "pvp_disabled" then pvpOff += 1
                elseif reason == "too_far" then tooFar += 1
                else other += 1 end
            end
        end
        WindUI:Notify({
            Title = "TVT | Kiểm tra mục tiêu",
            Content = string.format(
                "PVP bật: %d | Đủ điều kiện: %d\nLệch cấp: %d | Vùng an toàn: %d | Đấu trường: %d\nQuá xa: %d | Đang nghỉ: %d | Lý do khác: %d",
                pvpOn, eligible, levelGap, safeZone, arena, tooFar, locked, other
            ),
            Duration = 10
        })
    end
})
]]
    local targetControlsPatched = false
    local targetControlsAnchor = 'UI["LockTimeBounty"] = Tabs.Bounty:Slider({'
    local targetControlsPos = patched:find(targetControlsAnchor, 1, true)
    if targetControlsPos and not patched:find('UI["TargetPriority"]', 1, true) then
        patched = patched:sub(1, targetControlsPos - 1) .. targetControlsCode .. "\n" .. patched:sub(targetControlsPos)
        targetControlsPatched = true
    elseif patched:find('UI["TargetPriority"]', 1, true) then
        targetControlsPatched = true
    end

    local targetSyncPatched = false
    patched, targetSyncPatched = TVTLiteralReplace(
        patched,
        '    { "LockTimeBounty", "value", function() return Settings.LockTime end },',
        '    { "LockTimeBounty", "value", function() return Settings.LockTime end },\n    { "MaxLevelGap", "value", function() return Settings.MaxLevelGap end },\n    { "TargetPriority", "dropdown", function() return Settings.TargetPriority end },\n    { "ChaseSpeed", "value", function() return Settings.ChaseSpeed end },\n    { "SoruInterval", "value", function() return Settings.SoruInterval end },'
    )

    if not (targetFilterPatched and lockLimitPatched and lockCheckPatched
        and lockRegisterPatched and targetSelectPatched and targetControlsPatched and targetSyncPatched) then
        WindUI:Notify({
            Title = "TVT | Target Fix",
            Content = "Một số điểm vá chọn mục tiêu không khớp với mã nguồn AutoBounty hiện tại. Hãy gửi ảnh thông báo này để kiểm tra.",
            Duration = 9
        })
    end

    local instantChaseStatePatched = false
    patched, instantChaseStatePatched = TVTLiteralReplace(
        patched,
        'local function ChaseStep()',
        'local InstantTeleportLastTarget, InstantTeleportLastAt = nil, 0\nlocal function ChaseStep()'
    )

    local instantChaseReplacement = [[local chaseGoal = targetRoot.CFrame + vel * RJR.PredictLead + RandomOffset() + Vector3.new(0, 3, 0)
    if Settings.InstantTeleport then
        local now = tick()
        local targetChanged = CurrentTarget ~= InstantTeleportLastTarget
        local farFromTarget = (chaseGoal.Position - myHRP.Position).Magnitude > 35
        if targetChanged or (farFromTarget and now - InstantTeleportLastAt >= 3) then
            InstantTeleportLastTarget = CurrentTarget
            InstantTeleportLastAt = now
            StopTween()
            NoclipStart()
            myHRP.AssemblyLinearVelocity = Vector3.zero
            myHRP.AssemblyAngularVelocity = Vector3.zero
            pcall(function() myHum:ChangeState(Enum.HumanoidStateType.Physics) end)
            myHRP.CFrame = chaseGoal
        else
            MoveTo(chaseGoal, RJR:Speed())
        end
    else
        InstantTeleportLastTarget = nil
        MoveTo(chaseGoal, RJR:Speed())
    end]]
    local instantChasePatched = false
    local chaseMovePattern = 'MoveTo%(%s*targetRoot%.CFrame%s*%+%s*vel%s*%*%s*RJR%.PredictLead%s*%+%s*RandomOffset%(%),%s*RJR:Speed%(%)%s*%)'
    patched, instantChasePatched = patched:gsub(chaseMovePattern, function()
        return instantChaseReplacement
    end, 1)
    instantChasePatched = instantChasePatched > 0

    local instantToggleCode = [=[
UI["InstantTeleport"] = Tabs.Bounty:Toggle({
    Title = "Dịch chuyển thẳng đến mục tiêu",
    Desc = "Thử dịch chuyển tới gần mục tiêu AutoBounty đã khóa; nếu máy chủ từ chối, tự đuổi mượt như cũ.",
    Value = Settings.InstantTeleport == true,
    Callback = function(value)
        Settings.InstantTeleport = value == true
    end
})
]=]
    local instantTogglePatched = false
    local instantToggleAnchor = 'UI["LockTimeBounty"] = Tabs.Bounty:Slider({'
    local instantTogglePos = patched:find(instantToggleAnchor, 1, true)
    if instantTogglePos and not patched:find('UI["InstantTeleport"]', 1, true) then
        patched = patched:sub(1, instantTogglePos - 1) .. instantToggleCode .. "\n" .. patched:sub(instantTogglePos)
        instantTogglePatched = true
    elseif patched:find('UI["InstantTeleport"]', 1, true) then
        instantTogglePatched = true
    end

    if not (instantSettingPatched and instantChaseStatePatched and instantChasePatched and instantTogglePatched) then
        WindUI:Notify({
            Title = "TVT | Dịch chuyển săn thưởng",
            Content = "Không khớp đủ điểm tích hợp dịch chuyển nhanh. AutoBounty vẫn được tải bằng chế độ đuổi mượt.",
            Duration = 8
        })
    end

    patched = TVTLiteralReplace(patched, 'Title = "Auto Bounty"', 'Title = "TVT | Auto Bounty"')
    patched = TVTLiteralReplace(patched, 'Author = T(".gg/rjrhub")', 'Author = "TVT"')
    patched = TVTLiteralReplace(patched, 'Title = "RJR Hub"', 'Title = "TVT Auto Bounty"')
    patched = patched:gsub('Color3.fromHex("#FF4444")', 'Color3.fromHex("#626A78")')
    patched = patched:gsub('Color3.fromHex("#FF8800")', 'Color3.fromHex("#E6E8ED")')
    patched = patched:gsub('Folder = "AutoBountyMain"', 'Folder = "TVT_AutoBounty"')
    patched = patched:gsub('local CONFIG_FOLDER = "AutoBountyMain"', 'local CONFIG_FOLDER = "TVT_AutoBounty"')
    patched = TVTLiteralReplace(patched, 'local RE_EXECUTE_URL = "https://raw.githubusercontent.com/realkismile/RJRHub/refs/heads/main/AutoBounty"', 'local RE_EXECUTE_URL = "https://raw.githubusercontent.com/trung0205-oss/autobounty/refs/heads/main/autobounty"')
    local v4GatePatched
    -- Tắt vòng kích hoạt V4 riêng của mô-đun gốc; dùng chung worker AutoV4 của TVT Hub để tránh gọi trùng RemoteFunction.
    patched, v4GatePatched = TVTLiteralReplace(patched,
        'if energy and transformed and energy.Value >= 1 and not transformed.Value then',
        'if false and energy and transformed and energy.Value >= 1 and not transformed.Value then')
    if not v4GatePatched then
        TVTAutoBountyLoading = false
        WindUI:Notify({ Title = "TVT | Auto Bounty", Content = "Không tìm thấy vòng Auto V4 tương thích trong mã nguồn. Đã dừng nạp để tránh gọi lặp.", Duration = 8 })
        return
    end
    -- The full TVT file is configured in the executor's Auto Execute list.
    -- Do not queue a second, standalone AutoBounty copy during the same hop.
    patched = TVTLiteralReplace(patched, 'HUD.QueueAutoReExecute = QueueAutoReExecute', 'HUD.QueueAutoReExecute = function() return true end')
    -- Keep AutoBounty's water-walk toggle synchronized with the TVT Hub.
    -- This prevents the AutoBounty loop from resetting the plane size while the Hub is enabled.
    local function TVTReplaceSection(source, startAnchor, endAnchor, replacement)
        local a = source:find(startAnchor, 1, true)
        if not a then return source, false end
        local b = source:find(endAnchor, a + #startAnchor, true)
        if not b then return source, false end
        return source:sub(1, a - 1) .. replacement .. "\n" .. source:sub(b), true
    end

    local tvtBrandingBlockPatched = false
    patched, tvtBrandingBlockPatched = TVTReplaceSection(
        patched,
        'local DISCORD_INVITE_URL = "https://discord.gg/rjrhub"',
        "Tabs.Settings:Button({",
        [[local DISCORD_INVITE_URL = "https://discord.gg/M9S6s5JzbU"
local DiscordCard = Tabs.Discord:Paragraph({
    Title = "TVT Hub",
    Desc = "Tham gia máy chủ cộng đồng TVT\n" .. DISCORD_INVITE_URL .. "\n\nPhát triển bởi TVT",
    Thumbnail = "",
    ThumbnailSize = 120,
    Buttons = {{
        Title = "Sao chép liên kết mời Discord",
        Callback = function()
            CopyToClipboard(DISCORD_INVITE_URL)
            WindUI:Notify({ Type = "Success", Title = "TVT Hub", Content = "Đã sao chép liên kết Discord", Duration = 3 })
        end
    }}
})
-- Reuse the embedded animated TVT banner from the main hub. Never load the RJR icon module.
do
    local env = (type(getgenv) == "function" and getgenv()) or _G
    local thumb = DiscordCard and DiscordCard.UIElements and DiscordCard.UIElements.Thumbnail
    if thumb and type(env.TVTMountBrandBanner) == "function" then
        pcall(env.TVTMountBrandBanner, thumb)
    elseif thumb then
        thumb.Image = "https://courageous-teal-ia8kw2ae.edgeone.dev/file.png"
    end
end
]]
    )
    if not tvtBrandingBlockPatched then
        -- Fallback if upstream reformats the Discord card later.
        patched = patched:gsub('local DISCORD_INVITE_URL = "https://discord.gg/rjrhub"',
            'local DISCORD_INVITE_URL = "https://discord.gg/M9S6s5JzbU"', 1)
        patched = patched:gsub('Title = "RJR Hub"', 'Title = "TVT Hub"')
        patched = patched:gsub('loadstring%(%s*game:HttpGet%("https://raw.githubusercontent.com/realkismile/RJRHub/refs/heads/main/icon"%)%)%(%s*%)',
            'nil')
    end

    local waterApplyPatched = false
    local waterApplyReplacement = [[function RJR:ApplyWaterWalk(on)
    local env = (type(getgenv) == "function" and getgenv()) or _G
    if type(env.TVTSetWaterWalk) == "function" then
        pcall(env.TVTSetWaterWalk, on == true)
    end
end]]
    patched, waterApplyPatched = TVTReplaceSection(
        patched,
        "function RJR:ApplyWaterWalk(on)",
        "task.spawn(function()\n    while true do\n        SafeCall(RJR.ApplyWaterWalk, RJR, Settings.WaterWalk)",
        waterApplyReplacement
    )

    local waterLoopOld = [[task.spawn(function()
    while true do
        SafeCall(RJR.ApplyWaterWalk, RJR, Settings.WaterWalk)
        task.wait(0.2)
    end
end)]]
    local waterLoopNew = [[task.spawn(function()
    while true do
        local env = (type(getgenv) == "function" and getgenv()) or _G
        local override = env.TVTWaterWalkOverride
        local enabled
        if type(override) == "boolean" then enabled = override else enabled = Settings.WaterWalk end
        SafeCall(RJR.ApplyWaterWalk, RJR, enabled)
        task.wait(0.2)
    end
end)]]
    local waterLoopPatched = false
    patched, waterLoopPatched = TVTLiteralReplace(patched, waterLoopOld, waterLoopNew)

    local waterSurfaceLookupPatched = false
    patched, waterSurfaceLookupPatched = TVTLiteralReplace(
        patched,
        'local plane = map and map:FindFirstChild("WaterBase-Plane")',
        'local plane = map and map:FindFirstChild("WaterBase-Plane", true)'
    )

    local safeGoalOld = [[function RJR:SafeGoal(cf, cruise)
    if not Settings.WaterWalk then return cf end]]
    local safeGoalNew = [[function RJR:SafeGoal(cf, cruise)
    local env = (type(getgenv) == "function" and getgenv()) or _G
    local override = env.TVTWaterWalkOverride
    local waterEnabled
    if type(override) == "boolean" then waterEnabled = override else waterEnabled = Settings.WaterWalk end
    if not waterEnabled then return cf end]]
    local safeGoalPatched = false
    patched, safeGoalPatched = TVTLiteralReplace(patched, safeGoalOld, safeGoalNew)

    local waterNoclipStripOld = [[local function NoclipStrip(part, saved)
    if part:IsA("BasePart") and part.CanCollide then
        saved[part] = true
        part.CanCollide = false
    end
end]]
    local waterNoclipStripNew = [[local function NoclipStrip(part, saved)
    if not part:IsA("BasePart") then return end
    local env = (type(getgenv) == "function" and getgenv()) or _G
    local waterEnabled = type(env) == "table" and env.TVTWaterWalkOverride == true
    local supportPart = part.Name == "HumanoidRootPart" or part.Name == "LowerTorso" or part.Name == "UpperTorso"
    if waterEnabled and supportPart then
        if part.CanCollide then saved[part] = true end
        part.CanCollide = true
    elseif part.CanCollide then
        saved[part] = true
        part.CanCollide = false
    end
end]]
    local waterNoclipStripPatched = false
    patched, waterNoclipStripPatched = TVTLiteralReplace(patched, waterNoclipStripOld, waterNoclipStripNew)

    local waterNoclipLoopOld = [[        for i = #parts, 1, -1 do
            local part = parts[i]
            if not part.Parent then
                table.remove(parts, i)
            elseif part.CanCollide then
                part.CanCollide = false
            end
        end]]
    local waterNoclipLoopNew = [[        local env = (type(getgenv) == "function" and getgenv()) or _G
        local waterEnabled = type(env) == "table" and env.TVTWaterWalkOverride == true
        for i = #parts, 1, -1 do
            local part = parts[i]
            if not part.Parent then
                table.remove(parts, i)
            else
                local supportPart = part.Name == "HumanoidRootPart" or part.Name == "LowerTorso" or part.Name == "UpperTorso"
                if waterEnabled and supportPart then
                    part.CanCollide = true
                elseif part.CanCollide then
                    part.CanCollide = false
                end
            end
        end]]
    local waterNoclipLoopPatched = false
    patched, waterNoclipLoopPatched = TVTLiteralReplace(patched, waterNoclipLoopOld, waterNoclipLoopNew)

    -- Restore the upstream automatic hop engine. Server filters and max-stay are
    -- controlled from TVT Hub > Máy chủ, not from a duplicate AutoBounty tab.
    local serverSyncCode = [[
local function SyncTVTServerHopConfig()
    local env = (type(getgenv) == "function" and getgenv()) or _G
    local config = type(env) == "table" and env.TVTServerHopConfig or nil
    if type(config) ~= "table" and type(_G) == "table" then
        config = _G.TVTServerHopConfig
    end
    if type(config) ~= "table" then return false end

    local region = config.Region
    if type(region) == "string" and region ~= "" then
        Settings.ServerRegion = region
    end
    local minPlayers = tonumber(config.MinPlayers)
    local maxPlayers = tonumber(config.MaxPlayers)
    local minBounty = tonumber(config.MinBounty)
    local maxBounty = tonumber(config.MaxBounty)
    local maxStay = tonumber(config.MaxStaySeconds)
    if minPlayers then HopMinPlayers = math.max(1, math.floor(minPlayers)) end
    if maxPlayers then HopMaxPlayers = math.max(HopMinPlayers, math.floor(maxPlayers)) end
    if minBounty then HopMinBounty = math.max(0, math.floor(minBounty)) end
    if maxBounty then HopMaxBounty = math.max(HopMinBounty, math.floor(maxBounty)) end
    if maxStay then Settings.MaxStaySeconds = math.clamp(math.floor(maxStay), 60, 1800) end
    return true
end
SyncTVTServerHopConfig()
task.spawn(function()
    while true do
        SyncTVTServerHopConfig()
        task.wait(1)
    end
end)
]]
    local serverSyncAnchor = "ApplyBountyRange(Settings.HopBountyRange)"
    local serverSyncPos = patched:find(serverSyncAnchor, 1, true)
    local serverSyncPatched = false
    if serverSyncPos then
        local insertAt = serverSyncPos + #serverSyncAnchor
        patched = patched:sub(1, insertAt) .. "\n\n" .. serverSyncCode .. patched:sub(insertAt + 1)
        serverSyncPatched = true
    end

    local matchRegionOld = [[local function MatchRegion(info)
    if not info then return false end]]
    local matchRegionNew = [[local function MatchRegion(info)
    SyncTVTServerHopConfig()
    if not info then return false end]]
    local matchRegionPatched = false
    patched, matchRegionPatched = TVTLiteralReplace(patched, matchRegionOld, matchRegionNew)

    local matchServerOld = [[local function MatchServer(info)
    if not info then return false end]]
    local matchServerNew = [[local function MatchServer(info)
    SyncTVTServerHopConfig()
    if not info then return false end]]
    local matchServerPatched = false
    patched, matchServerPatched = TVTLiteralReplace(patched, matchServerOld, matchServerNew)

    local bountyServerStart = patched:find('UI["ServerRegion"] = Tabs.Server:Dropdown({', 1, true)
    local bountyServerEnd = bountyServerStart and patched:find('UI["LockTimeBounty"] = Tabs.Bounty:Slider({', bountyServerStart, true)
    local bountyServerUiFixed = false
    if bountyServerStart and bountyServerEnd then
        local serverNote = [[Tabs.Server:Section({ Title = "MÁY CHỦ | TVT HUB" })
Tabs.Server:Paragraph({
    Title = "Tự động đổi máy chủ vẫn hoạt động",
    Desc = "AutoBounty giữ cơ chế tự hop gốc: khi không tìm thấy mục tiêu sau thời gian chờ hoặc đạt giới hạn thời gian ở một server, script sẽ tự tìm server khác. Khu vực, số người, bounty và thời gian tối đa đều lấy từ TVT Hub > Máy chủ. Nút đổi thủ công cũng nằm ở TVT Hub."
})
]]
        patched = patched:sub(1, bountyServerStart - 1) .. serverNote .. patched:sub(bountyServerEnd)
        bountyServerUiFixed = true
    end

    if not (serverSyncPatched and matchRegionPatched and matchServerPatched and bountyServerUiFixed) then
        WindUI:Notify({
            Title = "TVT | Máy chủ",
            Content = "Không đồng bộ được một phần bộ lọc máy chủ từ Hub. AutoBounty vẫn giữ cơ chế hop gốc; hãy kiểm tra lại tab Máy chủ.",
            Duration = 8
        })
    end

    local remoteSoruTogglePatched = false
    patched, remoteSoruTogglePatched = TVTLiteralReplace(patched,
        [[UI["AutoSoru"] = Tabs.Attacks:Toggle({
    Title = T("自动瞬步"),
    Desc = "",
    Value = Settings.AutoSoru,
    Callback = function(v)
        Settings.AutoSoru = v
    end
})]],
        [[UI["AutoSoru"] = Tabs.Attacks:Toggle({
    Title = T("自动瞬步"),
    Desc = "",
    Value = Settings.AutoSoru,
    Callback = function(v)
        Settings.AutoSoru = v
    end
})
UI["SoruInterval"] = Tabs.Attacks:Slider({
    Title = "Nhịp Soru (giây)",
    Desc = "Thử dùng Soru thường xuyên hơn; hồi chiêu thật vẫn do máy chủ quyết định.",
    Value = { Min = 0.8, Max = 5, Default = math.clamp(tonumber(Settings.SoruInterval) or 1.2, 0.8, 5) },
    Step = 0.1,
    IsTextbox = true,
    Callback = function(value)
        Settings.SoruInterval = math.clamp(tonumber(value) or 1.2, 0.8, 5)
    end
})]])
    patched = TVTLiteralReplace(patched,
        '    if tick() - SoruLastTime < 10 then return end',
        '    local soruInterval = math.clamp(tonumber(Settings.SoruInterval) or 1.2, 0.8, 5)\n    if tick() - SoruLastTime < soruInterval then return end')
    patched = TVTLiteralReplace(patched,
        'task.spawn(function()\n    while true do\n        task.wait(1)\n        if Settings.AutoSoru and Settings.AutoBounty then\n            SafeCall(SoruToTarget)\n        end\n    end\nend)',
        'task.spawn(function()\n    while true do\n        task.wait(0.35)\n        if Settings.AutoSoru and Settings.AutoBounty then\n            SafeCall(SoruToTarget)\n        end\n    end\nend)')
    if not (bountyWaterDefaultPatched and bountySpeedMethodPatched and bountyRefreshPatched and waterApplyPatched and waterLoopPatched and waterSurfaceLookupPatched and safeGoalPatched and waterNoclipStripPatched and waterNoclipLoopPatched and remoteSoruTogglePatched) then
        WindUI:Notify({ Title = "TVT | Di chuyển", Content = "Một phần vá tốc độ/Soru/đi trên nước không khớp phiên bản AutoBounty; các chức năng còn lại vẫn được tải.", Duration = 8 })
    end

    if not fetchFixed or not beginFixed or not doHopFixed or not stayHopFixed or not bountyServerUiFixed then
        WindUI:Notify({
            Title = "TVT | Máy chủ",
            Content = "Một phần giao diện đổi server của AutoBounty không khớp nguồn hiện tại. Hãy dùng TVT Hub > Máy chủ; kiểm tra lại tab AutoBounty nếu còn nút đổi server riêng.",
            Duration = 8
        })
    end
    patched = patched:gsub('Settings%.AutoBounty = value%s+if value then', 'Settings.AutoBounty = value == true\n        local TVTEnv = getgenv and getgenv()\n        if TVTEnv then TVTEnv.TVTAutoBountyKeepEnabled = Settings.AutoBounty end\n        if value then', 1)
    patched = patched:gsub('if getgenv then getgenv%(%).AutoBountyMainReady = true end', [[task.spawn(function()
    local configDeadline = tick() + 10
    while ConfigLoading and tick() < configDeadline do task.wait(0.1) end
    local TVTEnv = getgenv and getgenv()
    if TVTEnv and type(TVTEnv.TVTAutoBountyKeepEnabled) == "boolean" then
        Settings.AutoBounty = TVTEnv.TVTAutoBountyKeepEnabled
        pcall(SyncUITo)
    end
    if Settings.AutoBounty then
        if TVTEnv then TVTEnv.TVTAutoBountyKeepEnabled = true end
        TargetLockStart = tick()
        StartChase()
        StartSkillLoop()
        InstallAimHooks()
    end
end)

if getgenv then getgenv().AutoBountyMainReady = true end]], 1)
    -- Insert Auto V4 by locating the declaration, not by matching the
    -- surrounding whitespace/newline layout (the GitHub file may reformat it).
    local v4ToggleCode = [[
UI["AutoV4"] = Tabs.Bounty:Toggle({
    Title = "Tự động kích hoạt V4",
    Desc = "Tự biến hình khi thanh Race V4 đầy; không tự mở khóa Trial/Gear.",
    Value = _G.AutoV4 == true,
    Callback = function(value)
        _G.AutoV4 = value == true
        if type(getgenv) == "function" then
            local env = getgenv()
            if type(env) == "table" then env.AutoV4 = value == true end
        end
    end
})
]]
    local v4TogglePatched = patched:find('UI["AutoV4"]', 1, true) ~= nil
    if not v4TogglePatched then
        local v4Anchor = patched:find("local WeaponSkillKeys", 1, true)
        if v4Anchor then
            patched = patched:sub(1, v4Anchor - 1) .. v4ToggleCode .. "\n" .. patched:sub(v4Anchor)
            v4TogglePatched = true
        end
    end
    if not v4TogglePatched then
        -- Do not discard the entire AutoBounty module if its source layout changes.
        -- Auto V4 remains available from TVT Hub > Tính năng chính.
        WindUI:Notify({
            Title = "TVT | Auto V4",
            Content = "Không tìm thấy vị trí chèn nút V4 trong cửa sổ AutoBounty. AutoBounty vẫn tiếp tục tải; hãy bật V4 ở tab Tính năng chính.",
            Duration = 8
        })
    end
    patched = patched:gsub('AutoBountyInfoPanel', 'TVTBountyInfoPanel')

    local compiled, compileError = loadstring(patched)
    if type(compiled) ~= "function" then
        TVTAutoBountyLoading = false
        WindUI:Notify({ Title = "TVT | Auto Bounty", Content = "Lỗi biên dịch AutoBounty: " .. tostring(compileError), Duration = 8 })
        return
    end

    local okRun, runError = pcall(compiled)
    TVTAutoBountyLoading = false
    if not okRun then
        WindUI:Notify({ Title = "TVT | Auto Bounty", Content = "AutoBounty lỗi khi khởi chạy: " .. tostring(runError), Duration = 8 })
        return
    end

    TVTAutoBountyEnv.TVTAutoBountyLoaded = true
    WindUI:Notify({ Title = "TVT | Auto Bounty", Content = "Đã mở cửa sổ AutoBounty của TVT. Bấm nút TVT/AutoBounty trên màn hình để mở hoặc thu nhỏ.", Duration = 7 })
end

TVTBountyTab:Section({ Title = "AUTO BOUNTY | TVT" })
TVTBountyTab:Button({
    Title = "MỞ / TẢI AUTO BOUNTY",
    Desc = "Đặt file TVT vào Auto Execute. Bộ lọc và đổi server thủ công nằm ở TVT Hub > Máy chủ; AutoBounty vẫn tự hop khi không có mục tiêu.",
    Callback = TVTLoadAutoBountyModule
})
TVTBountyTab:Button({
    Title = "KIỂM TRA NGUỒN AUTO BOUNTY",
    Desc = "Tải lại nội dung từ GitHub và khởi chạy nếu chưa được nạp.",
    Callback = TVTLoadAutoBountyModule
})
TVTBountyTab:Toggle({
    Title = "Thông báo TVT khi nhận kill",
    Desc = "Hiện 'buy auto ib tt tatrung25011' trên màn hình của bạn khi Bounty/Honor tăng; không gửi chat công khai.",
    Value = ConfigGet("AutoKillChat"),
    Callback = Bind("AutoKillChat")
})

-- Tự nạp khi mở Hub; vẫn có nút thủ công để thử lại khi mạng chưa sẵn sàng.
task.delay(3, TVTLoadAutoBountyModule)

task.defer(function()
    SaveConfig(true)
    WindUI:Notify({ Title = L("Lưu cấu hình"), Content = L("Đã bật tự động lưu"), Duration = 3 })
end)