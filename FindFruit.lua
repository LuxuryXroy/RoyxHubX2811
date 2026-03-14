--[[
╔══════════════════════════════════════════════════════╗
║         Switch Hub ( Find Fruit )                    ║
║         Blox Fruits - Auto Find & Store Fruit        ║
╚══════════════════════════════════════════════════════╝

── SCRIPT NGOÀI ─────────────────────────────────────
getgenv().Config_SwitchHub = {
    ["Team"]              = "Pirates",  -- "Pirates" hoặc "Marines"
    ["Auto Random Fruit"] = true,       -- true = mua random fruit liên tục
    ["Auto Store Fruit"]  = true,       -- true = tự lưu trữ fruit
    ["Random Interval"]   = 7200,       -- thời gian giữa 2 lần random (7200 = 2h)
    ["Webhook"] = {
        ["Enabled"]   = true,           -- true = gửi Discord | false = tắt
        ["Url"]       = "",             -- Link Discord Webhook
        ["Delay hop"] = 1,             -- Giây delay trước khi hop
    },
}
loadstring(game:HttpGet("URL_SCRIPT"))()
─────────────────────────────────────────────────────
]]

-- ════════════════════════════════════════════════════
-- SERVICES
-- ════════════════════════════════════════════════════
local Players          = game:GetService("Players")
local ReplicatedStorage= game:GetService("ReplicatedStorage")
local HttpService      = game:GetService("HttpService")
local TeleportService  = game:GetService("TeleportService")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser      = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local PlaceId     = game.PlaceId
local JobId       = game.JobId

-- ════════════════════════════════════════════════════
-- CONFIG (đọc từ script ngoài, fallback mặc định)
-- ════════════════════════════════════════════════════
getgenv().Config_SwitchHub = getgenv().Config_SwitchHub or {}
local Cfg = getgenv().Config_SwitchHub

local CFG_TEAM            = Cfg["Team"]               or "Pirates"
local CFG_AUTO_RANDOM     = Cfg["Auto Random Fruit"]  ~= false   -- mặc định true
local CFG_AUTO_STORE      = Cfg["Auto Store Fruit"]   ~= false   -- mặc định true
local CFG_RANDOM_INTERVAL = Cfg["Random Interval"]    or 7200
local CFG_WH_ON           = (Cfg["Webhook"] and Cfg["Webhook"]["Enabled"] == true)
local CFG_WH_URL          = (Cfg["Webhook"] and Cfg["Webhook"]["Url"])       or ""
local CFG_DELAY_HOP       = (Cfg["Webhook"] and Cfg["Webhook"]["Delay hop"]) or 1

-- ════════════════════════════════════════════════════
-- AUTO JOIN TEAM (ngay khi load)
-- ════════════════════════════════════════════════════
local function JoinTeam()
    if LocalPlayer.Team and
       (LocalPlayer.Team.Name == "Marines" or LocalPlayer.Team.Name == "Pirates") then
        return
    end
    pcall(function()
        ReplicatedStorage:WaitForChild("Remotes")
            :WaitForChild("CommF_"):InvokeServer("SetTeam", CFG_TEAM)
    end)
end
task.spawn(JoinTeam)
-- Re-join khi respawn
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(2)
    task.spawn(JoinTeam)
end)

-- ════════════════════════════════════════════════════
-- FRUIT DATA
-- ════════════════════════════════════════════════════
local FruitRarity = {
    ["Rocket Fruit"]        = "Common",
    ["Spin Fruit"]          = "Common",
    ["Blade Fruit"]         = "Common",
    ["Spring Fruit"]        = "Common",
    ["Bomb Fruit"]          = "Common",
    ["Smoke Fruit"]         = "Common",
    ["Spike Fruit"]         = "Common",
    ["Flame Fruit"]         = "Uncommon",
    ["Ice Fruit"]           = "Uncommon",
    ["Sand Fruit"]          = "Uncommon",
    ["Dark Fruit"]          = "Uncommon",
    ["Eagle Fruit"]         = "Uncommon",
    ["Diamond Fruit"]       = "Uncommon",
    ["Light Fruit"]         = "Rare",
    ["Rubber Fruit"]        = "Rare",
    ["Ghost Fruit"]         = "Rare",
    ["Magma Fruit"]         = "Rare",
    ["Quake Fruit"]         = "Legendary",
    ["Buddha Fruit"]        = "Legendary",
    ["Love Fruit"]          = "Legendary",
    ["Creation Fruit"]      = "Legendary",
    ["Spider Fruit"]        = "Legendary",
    ["Sound Fruit"]         = "Legendary",
    ["Phoenix Fruit"]       = "Legendary",
    ["Portal Fruit"]        = "Legendary",
    ["Lightning Fruit"]     = "Legendary",
    ["Pain Fruit"]          = "Legendary",
    ["Blizzard Fruit"]      = "Legendary",
    ["Gravity Fruit"]       = "Mythical",
    ["Mammoth Fruit"]       = "Mythical",
    ["T-Rex Fruit"]         = "Mythical",
    ["Dough Fruit"]         = "Mythical",
    ["Shadow Fruit"]        = "Mythical",
    ["Venom Fruit"]         = "Mythical",
    ["Gas Fruit"]           = "Mythical",
    ["Spirit Fruit"]        = "Mythical",
    ["Tiger Fruit"]         = "Mythical",
    ["Yeti Fruit"]          = "Mythical",
    ["Kitsune Fruit"]       = "Mythical",
    ["Control Fruit"]       = "Mythical",
    ["Dragon Fruit (West)"] = "Mythical",
    ["Dragon Fruit (East)"] = "Mythical",
    ["Dragon Fruit"]        = "Mythical",
}

local FruitStoreList = {
    {"Rocket Fruit",        "Rocket-Rocket"},
    {"Spin Fruit",          "Spin-Spin"},
    {"Blade Fruit",         "Blade-Blade"},
    {"Spring Fruit",        "Spring-Spring"},
    {"Bomb Fruit",          "Bomb-Bomb"},
    {"Smoke Fruit",         "Smoke-Smoke"},
    {"Spike Fruit",         "Spike-Spike"},
    {"Flame Fruit",         "Flame-Flame"},
    {"Ice Fruit",           "Ice-Ice"},
    {"Sand Fruit",          "Sand-Sand"},
    {"Dark Fruit",          "Dark-Dark"},
    {"Eagle Fruit",         "Eagle-Eagle"},
    {"Diamond Fruit",       "Diamond-Diamond"},
    {"Light Fruit",         "Light-Light"},
    {"Rubber Fruit",        "Rubber-Rubber"},
    {"Ghost Fruit",         "Ghost-Ghost"},
    {"Magma Fruit",         "Magma-Magma"},
    {"Quake Fruit",         "Quake-Quake"},
    {"Buddha Fruit",        "Buddha-Buddha"},
    {"Love Fruit",          "Love-Love"},
    {"Creation Fruit",      "Creation-Creation"},
    {"Spider Fruit",        "Spider-Spider"},
    {"Sound Fruit",         "Sound-Sound"},
    {"Phoenix Fruit",       "Phoenix-Phoenix"},
    {"Portal Fruit",        "Portal-Portal"},
    {"Lightning Fruit",     "Lightning-Lightning"},
    {"Pain Fruit",          "Pain-Pain"},
    {"Blizzard Fruit",      "Blizzard-Blizzard"},
    {"Gravity Fruit",       "Gravity-Gravity"},
    {"Mammoth Fruit",       "Mammoth-Mammoth"},
    {"T-Rex Fruit",         "T-Rex-T-Rex"},
    {"Dough Fruit",         "Dough-Dough"},
    {"Shadow Fruit",        "Shadow-Shadow"},
    {"Venom Fruit",         "Venom-Venom"},
    {"Gas Fruit",           "Gas-Gas"},
    {"Spirit Fruit",        "Spirit-Spirit"},
    {"Tiger Fruit",         "Tiger-Tiger"},
    {"Yeti Fruit",          "Yeti-Yeti"},
    {"Kitsune Fruit",       "Kitsune-Kitsune"},
    {"Control Fruit",       "Control-Control"},
    {"Dragon Fruit (West)", "Dragon-Dragon"},
    {"Dragon Fruit (East)", "DragonEast-DragonEast"},
    {"Dragon Fruit",        "Dragon-Dragon"},
}

local StoredThisSession = {}

-- ════════════════════════════════════════════════════
-- WEBHOOK
-- ════════════════════════════════════════════════════
local RarityColors = {
    Mythical  = 16711680, Legendary = 16753920,
    Rare      = 10170623, Uncommon  = 43775, Common = 9868950,
}

local function SendWebhook(fruitName, rarity)
    if not CFG_WH_ON or CFG_WH_URL == "" then return end
    pcall(function()
        game:HttpPost(CFG_WH_URL, HttpService:JSONEncode({
            username = "Switch Hub • Find Fruit",
            embeds = {{
                title       = "🍎 Đã lưu trữ Trái!",
                description = string.format(
                    "**Trái:** `%s`\n**Rarity:** `%s`\n**Server:** `%s`\n**Player:** `%s`",
                    fruitName, rarity, tostring(JobId), tostring(LocalPlayer.Name)
                ),
                color  = RarityColors[rarity] or 16777215,
                footer = { text = "Switch Hub ( Find Fruit ) • BloxFruits" },
            }}
        }), false, "application/json")
    end)
end

-- ════════════════════════════════════════════════════
-- STORE FRUIT
-- ════════════════════════════════════════════════════

-- Hàm store nội bộ - không check CFG, dùng cho mọi trường hợp
local function DoStoreFruit()
    local bp   = LocalPlayer:WaitForChild("Backpack")
    local char = LocalPlayer.Character
    for _, entry in ipairs(FruitStoreList) do
        local name = entry[1]
        local key  = entry[2]
        local obj  = bp:FindFirstChild(name) or (char and char:FindFirstChild(name))
        if obj and not StoredThisSession[name] then
            pcall(function()
                ReplicatedStorage.Remotes.CommF_:InvokeServer("StoreFruit", key, obj)
            end)
            StoredThisSession[name] = true
            task.wait(0.3)
            task.spawn(SendWebhook, name, FruitRarity[name] or "Common")
        end
    end
end

-- Hàm store public - check CFG_AUTO_STORE
local function StoreFruitFromBackpack()
    if not CFG_AUTO_STORE then return end
    DoStoreFruit()
end

local function IsFruitStored(fruitName)
    if StoredThisSession[fruitName] then return true end
    local ok, stored = pcall(function()
        return ReplicatedStorage.Remotes.CommF_:InvokeServer("GetFruits", false)
    end)
    if ok and stored then
        for _, f in pairs(stored) do
            if f.Name == fruitName then return true end
        end
    end
    return false
end

-- ════════════════════════════════════════════════════
-- AUTO RANDOM FRUIT
-- Flow: Mua random → Store ngay → đợi interval → lặp
-- ════════════════════════════════════════════════════
-- ════════════════════════════════════════════════════
-- AUTO RANDOM FRUIT - Mua mỗi 5 phút, lặp vô hạn
-- ════════════════════════════════════════════════════
if CFG_AUTO_RANDOM then
    task.spawn(function()
        while true do
            -- Mua random fruit
            pcall(function()
                ReplicatedStorage.Remotes.CommF_:InvokeServer("Cousin", "Buy")
            end)
            task.wait(1)

            -- Store ngay sau khi mua
            DoStoreFruit()
            task.wait(0.5)

            -- Đợi 5 phút rồi lặp lại
            task.wait(300)
        end
    end)
end

-- Auto store song song (nhặt fruit ngoài map)
if CFG_AUTO_STORE then
    task.spawn(function()
        while task.wait(0.4) do
            pcall(DoStoreFruit)
        end
    end)
end

-- ════════════════════════════════════════════════════
-- FIND FRUITS IN WORKSPACE
-- ════════════════════════════════════════════════════
local function FindFruitsInServer()
    local fruits = {}
    local seen   = {}
    for _, obj in pairs(workspace:GetDescendants()) do
        if not seen[obj] and obj:IsA("Tool")
        and string.find(obj.Name, "Fruit")
        and obj:FindFirstChild("Handle") then
            seen[obj] = true
            table.insert(fruits, obj)
        end
    end
    return fruits
end

local function GetFruitDist(fruit)
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return 999999 end
    if not fruit:FindFirstChild("Handle") then return 999999 end
    return (fruit.Handle.Position - char.HumanoidRootPart.Position).Magnitude
end

-- ════════════════════════════════════════════════════
-- NOCLIP (tích hợp sẵn)
-- ════════════════════════════════════════════════════
RunService.Stepped:Connect(function()
    local char = LocalPlayer.Character
    if not char then return end
    for _, p in pairs(char:GetDescendants()) do
        if p:IsA("BasePart") then p.CanCollide = false end
    end
end)

-- ════════════════════════════════════════════════════
-- ANTI AFK
-- ════════════════════════════════════════════════════
LocalPlayer.Idled:Connect(function()
    VirtualUser:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
    task.wait(0.5)
    VirtualUser:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
end)

-- ════════════════════════════════════════════════════
-- BYPASS THẲNG - Teleport CFrame trực tiếp, không bay
-- ════════════════════════════════════════════════════
local function BypassTo(targetPos)
    local char = LocalPlayer.Character
    if not char then return end
    local hrp      = char:FindFirstChild("HumanoidRootPart")
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not hrp then return end

    -- Tắt humanoid state để không bị kick/fall
    if humanoid then
        humanoid.PlatformStand = true
        pcall(function() humanoid:ChangeState(Enum.HumanoidStateType.Physics) end)
    end

    -- Teleport thẳng vào vị trí trái
    hrp.CFrame = CFrame.new(targetPos)
    task.wait(0.1)

    if humanoid then
        humanoid.PlatformStand = false
        pcall(function() humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end)
    end
end

-- ════════════════════════════════════════════════════
-- SERVER HOP SYSTEM
-- Quét TẤT CẢ server qua pagination
-- Chỉ vào server có trái (player count > threshold)
-- Không bao giờ vào trùng server (VisitedServers persistent)
-- ════════════════════════════════════════════════════

-- Lưu TẤT CẢ server đã từng vào (không reset giữa chừng)
local VisitedServers  = { [JobId] = true }
local ServerScanCache = {}   -- cache danh sách server để tránh spam API
local LastScanTime    = 0
local SCAN_COOLDOWN   = 10   -- giây giữa 2 lần quét API

-- Forward declare labels
local HopStatusLabel
local FruitInfoLabel
local FruitListLabel
local RandomStatusLabel

-- Quét TẤT CẢ page server (pagination đầy đủ)
local function ScanAllServers()
    -- Dùng cache nếu quét gần đây
    if tick() - LastScanTime < SCAN_COOLDOWN and #ServerScanCache > 0 then
        -- Lọc lại visited từ cache
        local fresh = {}
        for _, s in ipairs(ServerScanCache) do
            if not VisitedServers[s.id] then
                table.insert(fresh, s)
            end
        end
        return fresh
    end

    local all      = {}
    local cursor   = ""
    local pagesDone = 0

    if HopStatusLabel then HopStatusLabel.Text = "🔍 Đang quét server... (page 1)" end

    repeat
        pagesDone = pagesDone + 1
        local url = "https://games.roblox.com/v1/games/" .. PlaceId
            .. "/servers/Public?sortOrder=Desc&limit=100"
            .. (cursor ~= "" and ("&cursor=" .. HttpService:UrlEncode(cursor)) or "")

        local ok, req = pcall(game.HttpGet, game, url)
        if not ok or not req then break end

        local ok2, data = pcall(HttpService.JSONDecode, HttpService, req)
        if not ok2 or not data or not data.data then break end

        for _, s in ipairs(data.data) do
            if s.id and s.playing and s.maxPlayers
            and s.playing < s.maxPlayers then
                table.insert(all, s)
            end
        end

        cursor = data.nextPageCursor or ""

        if HopStatusLabel then
            HopStatusLabel.Text = string.format(
                "Quét server... page %d (%d tìm thấy)", pagesDone, #all
            )
        end

        if cursor ~= "" then task.wait(0.12) end

    until cursor == "" or pagesDone >= 10  -- tối đa 1000 server

    -- Lưu cache
    ServerScanCache = all
    LastScanTime    = tick()

    -- Lọc server chưa thăm
    local unvisited = {}
    for _, s in ipairs(all) do
        if not VisitedServers[s.id] then
            table.insert(unvisited, s)
        end
    end

    return unvisited
end

-- Chọn server tốt nhất: ưu tiên server có nhiều player (fruit spawn nhiều hơn)
local function PickBestServer(servers)
    if #servers == 0 then return nil end

    -- Sắp xếp: server ĐÔNG nhất lên đầu (trung bình 10-20 player = nhiều fruit nhất)
    -- Tránh server quá vắng (< 3 player) vì ít fruit spawn
    local good = {}
    for _, s in ipairs(servers) do
        if (s.playing or 0) >= 3 then
            table.insert(good, s)
        end
    end
    -- Nếu không có server đủ player thì dùng hết
    if #good == 0 then good = servers end

    table.sort(good, function(a,b) return (a.playing or 0) > (b.playing or 0) end)

    -- Chọn ngẫu nhiên trong top 35% đông nhất
    local topN = math.max(1, math.floor(#good * 0.35))
    return good[math.random(1, topN)]
end

local function HopToServer()
    pcall(function()
        -- Quét tất cả server
        local servers = ScanAllServers()

        -- Hết server chưa thăm → reset VisitedServers (giữ JobId hiện tại)
        if #servers == 0 then
            if HopStatusLabel then HopStatusLabel.Text = "♻️ Reset visited servers..." end
            local newVisited = { [JobId] = true }
            -- Giữ lại server hiện tại để không quay lại
            VisitedServers = newVisited
            LastScanTime   = 0   -- force rescan
            task.wait(1)
            servers = ScanAllServers()
        end

        if #servers == 0 then
            if HopStatusLabel then HopStatusLabel.Text = "⚠️ Không có server → Rejoin..." end
            task.wait(2)
            pcall(function() TeleportService:Teleport(PlaceId, LocalPlayer) end)
            return
        end

        local picked = PickBestServer(servers)
        if not picked then
            if HopStatusLabel then HopStatusLabel.Text = "⚠️ Lỗi chọn server..." end
            return
        end

        -- Đánh dấu đã vào TRƯỚC khi teleport (tránh race condition)
        VisitedServers[picked.id] = true

        -- Countdown
        for i = CFG_DELAY_HOP, 1, -1 do
            if HopStatusLabel then
                HopStatusLabel.Text = string.format(
                    "Hop sau %ds • %d players • còn %d svr chưa thăm",
                    i, picked.playing or 0, #servers - 1
                )
            end
            task.wait(1)
        end

        local ok = pcall(function()
            TeleportService:TeleportToPlaceInstance(PlaceId, picked.id, LocalPlayer)
        end)

        if not ok then
            if HopStatusLabel then HopStatusLabel.Text = "⚠️ Hop thất bại → Rejoin..." end
            task.wait(1)
            pcall(function() TeleportService:Teleport(PlaceId, LocalPlayer) end)
        end
    end)
end

-- ════════════════════════════════════════════════════
-- GUI
-- ════════════════════════════════════════════════════
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name           = "SwitchHubFindFruit"
ScreenGui.ResetOnSpawn   = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent         = LocalPlayer.PlayerGui

-- Overlay tối (không có ảnh nền avt)
local BgOverlay = Instance.new("Frame")
BgOverlay.Size              = UDim2.new(1,0,1,0)
BgOverlay.BackgroundColor3  = Color3.fromRGB(0,0,0)
BgOverlay.BackgroundTransparency = 0.45
BgOverlay.BorderSizePixel   = 0
BgOverlay.ZIndex            = 1
BgOverlay.Parent            = ScreenGui

-- Main Frame
local MainFrame = Instance.new("Frame")
MainFrame.Name               = "MainFrame"
MainFrame.Size               = UDim2.new(0,440,0,320)
MainFrame.Position           = UDim2.new(0.5,-220,0.5,-160)
MainFrame.BackgroundTransparency = 1
MainFrame.BorderSizePixel    = 0
MainFrame.ZIndex             = 5
MainFrame.Parent             = ScreenGui

-- Title
local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size              = UDim2.new(1,-44,0,75)
TitleLabel.Position          = UDim2.new(0,0,0,5)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text              = "Switch Hub  Find Fruit"
TitleLabel.TextColor3        = Color3.fromRGB(100,200,255)
TitleLabel.TextSize          = 60
TitleLabel.Font              = Enum.Font.GothamBold
TitleLabel.TextXAlignment    = Enum.TextXAlignment.Center
TitleLabel.TextYAlignment    = Enum.TextYAlignment.Center
TitleLabel.ZIndex            = 6
TitleLabel.Parent            = MainFrame

local TitleShadow = Instance.new("TextLabel")
TitleShadow.Size             = TitleLabel.Size
TitleShadow.Position         = UDim2.new(0,3,0,8)
TitleShadow.BackgroundTransparency = 1
TitleShadow.Text             = TitleLabel.Text
TitleShadow.TextColor3       = Color3.fromRGB(20,60,140)
TitleShadow.TextSize         = 60
TitleShadow.Font             = Enum.Font.GothamBold
TitleShadow.TextXAlignment   = Enum.TextXAlignment.Center
TitleShadow.TextYAlignment   = Enum.TextYAlignment.Center
TitleShadow.ZIndex           = 5
TitleShadow.Parent           = MainFrame

-- Divider
local Divider = Instance.new("Frame")
Divider.Size             = UDim2.new(0.7,0,0,1)
Divider.Position         = UDim2.new(0.15,0,0,85)
Divider.BackgroundColor3 = Color3.fromRGB(80,180,255)
Divider.BackgroundTransparency = 0.4
Divider.BorderSizePixel  = 0
Divider.ZIndex           = 6
Divider.Parent           = MainFrame

-- Status line 1: fruit info
FruitInfoLabel = Instance.new("TextLabel")
FruitInfoLabel.Size              = UDim2.new(1,-20,0,28)
FruitInfoLabel.Position          = UDim2.new(0,10,0,92)
FruitInfoLabel.BackgroundTransparency = 1
FruitInfoLabel.Text              = "🔍 Đang khởi động..."
FruitInfoLabel.TextColor3        = Color3.fromRGB(255,255,255)
FruitInfoLabel.TextSize          = 20
FruitInfoLabel.Font              = Enum.Font.Gotham
FruitInfoLabel.TextXAlignment    = Enum.TextXAlignment.Center
FruitInfoLabel.TextYAlignment    = Enum.TextYAlignment.Center
FruitInfoLabel.ZIndex            = 6
FruitInfoLabel.Parent            = MainFrame

-- Danh sách trái
FruitListLabel = Instance.new("TextLabel")
FruitListLabel.Size              = UDim2.new(1,-20,0,130)
FruitListLabel.Position          = UDim2.new(0,10,0,124)
FruitListLabel.BackgroundTransparency = 1
FruitListLabel.Text              = ""
FruitListLabel.TextColor3        = Color3.fromRGB(220,220,220)
FruitListLabel.TextSize          = 20
FruitListLabel.Font              = Enum.Font.Gotham
FruitListLabel.TextXAlignment    = Enum.TextXAlignment.Center
FruitListLabel.TextYAlignment    = Enum.TextYAlignment.Top
FruitListLabel.TextWrapped       = true
FruitListLabel.ZIndex            = 6
FruitListLabel.Parent            = MainFrame

-- Divider 2
local Divider2 = Instance.new("Frame")
Divider2.Size             = UDim2.new(0.9,0,0,1)
Divider2.Position         = UDim2.new(0.05,0,0,260)
Divider2.BackgroundColor3 = Color3.fromRGB(60,60,80)
Divider2.BorderSizePixel  = 0
Divider2.ZIndex           = 6
Divider2.Parent           = MainFrame

-- Hop status
HopStatusLabel = Instance.new("TextLabel")
HopStatusLabel.Size              = UDim2.new(1,-20,0,28)
HopStatusLabel.Position          = UDim2.new(0,10,0,266)
HopStatusLabel.BackgroundTransparency = 1
HopStatusLabel.Text              = "🌐 Server Đang tìm trái..."
HopStatusLabel.TextColor3        = Color3.fromRGB(100,255,150)
HopStatusLabel.TextSize          = 20
HopStatusLabel.Font              = Enum.Font.Gotham
HopStatusLabel.TextXAlignment    = Enum.TextXAlignment.Center
HopStatusLabel.TextYAlignment    = Enum.TextYAlignment.Center
HopStatusLabel.ZIndex            = 6
HopStatusLabel.Parent            = MainFrame

-- Random Fruit timer
RandomStatusLabel = Instance.new("TextLabel")
RandomStatusLabel.Size              = UDim2.new(1,-20,0,28)
RandomStatusLabel.Position          = UDim2.new(0,10,0,298)
RandomStatusLabel.BackgroundTransparency = 1
RandomStatusLabel.Text              = CFG_AUTO_RANDOM
    and "🎲 Auto Random BẬT  (5 phút / lần)"
    or  "🎲 Auto Random TẮT"
RandomStatusLabel.TextColor3        = CFG_AUTO_RANDOM
    and Color3.fromRGB(255,220,80) or Color3.fromRGB(150,150,150)
RandomStatusLabel.TextSize          = 20
RandomStatusLabel.Font              = Enum.Font.Gotham
RandomStatusLabel.TextXAlignment    = Enum.TextXAlignment.Center
RandomStatusLabel.TextYAlignment    = Enum.TextYAlignment.Center
RandomStatusLabel.ZIndex            = 6
RandomStatusLabel.Parent            = MainFrame

-- Auto Store status
local StoreStatusLabel = Instance.new("TextLabel")
StoreStatusLabel.Size              = UDim2.new(1,-20,0,28)
StoreStatusLabel.Position          = UDim2.new(0,10,0,330)
StoreStatusLabel.BackgroundTransparency = 1
StoreStatusLabel.Text              = CFG_AUTO_STORE
    and "Auto Store BẬT"
    or  "Auto Store TẮT"
StoreStatusLabel.TextColor3        = CFG_AUTO_STORE
    and Color3.fromRGB(100,255,150) or Color3.fromRGB(150,150,150)
StoreStatusLabel.TextSize          = 20
StoreStatusLabel.Font              = Enum.Font.Gotham
StoreStatusLabel.TextXAlignment    = Enum.TextXAlignment.Center
StoreStatusLabel.TextYAlignment    = Enum.TextYAlignment.Center
StoreStatusLabel.ZIndex            = 6
StoreStatusLabel.Parent            = MainFrame

-- Resize MainFrame
MainFrame.Size     = UDim2.new(0,520,0,375)
MainFrame.Position = UDim2.new(0.5,-260,0.5,-187)

-- Minimize button
local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size             = UDim2.new(0,30,0,30)
MinimizeBtn.Position         = UDim2.new(1,-34,0,8)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(40,140,255)
MinimizeBtn.BorderSizePixel  = 0
MinimizeBtn.Text             = "—"
MinimizeBtn.TextColor3       = Color3.fromRGB(255,255,255)
MinimizeBtn.TextSize         = 14
MinimizeBtn.Font             = Enum.Font.GothamBold
MinimizeBtn.ZIndex           = 7
MinimizeBtn.Parent           = MainFrame
Instance.new("UICorner", MinimizeBtn).CornerRadius = UDim.new(0,6)

-- Mini bar
local MiniBar = Instance.new("Frame")
MiniBar.Size             = UDim2.new(0,260,0,36)
MiniBar.Position         = UDim2.new(0.5,-130,0,6)
MiniBar.BackgroundColor3 = Color3.fromRGB(8,10,20)
MiniBar.BackgroundTransparency = 0.1
MiniBar.BorderSizePixel  = 0
MiniBar.Visible          = false
MiniBar.ZIndex           = 10
MiniBar.Parent           = ScreenGui
Instance.new("UICorner", MiniBar).CornerRadius = UDim.new(0,10)
local miniStroke = Instance.new("UIStroke", MiniBar)
miniStroke.Color     = Color3.fromRGB(60,160,255)
miniStroke.Thickness = 1.5

local MiniLabel = Instance.new("TextLabel")
MiniLabel.Size              = UDim2.new(1,-42,1,0)
MiniLabel.Position          = UDim2.new(0,8,0,0)
MiniLabel.BackgroundTransparency = 1
MiniLabel.Text              = "🍎 Switch Hub • Đang chạy..."
MiniLabel.TextColor3        = Color3.fromRGB(100,190,255)
MiniLabel.TextSize          = 11
MiniLabel.Font              = Enum.Font.GothamBold
MiniLabel.TextXAlignment    = Enum.TextXAlignment.Left
MiniLabel.ZIndex            = 11
MiniLabel.Parent            = MiniBar

local ExpandBtn = Instance.new("TextButton")
ExpandBtn.Size              = UDim2.new(0,30,0,26)
ExpandBtn.Position          = UDim2.new(1,-34,0.5,-13)
ExpandBtn.BackgroundColor3  = Color3.fromRGB(40,140,255)
ExpandBtn.BorderSizePixel   = 0
ExpandBtn.Text              = "⬆"
ExpandBtn.TextColor3        = Color3.fromRGB(255,255,255)
ExpandBtn.TextSize          = 12
ExpandBtn.Font              = Enum.Font.GothamBold
ExpandBtn.ZIndex            = 12
ExpandBtn.Parent            = MiniBar
Instance.new("UICorner", ExpandBtn).CornerRadius = UDim.new(0,6)

-- ════════════════════════════════════════════════════
-- MINIMIZE / EXPAND
-- ════════════════════════════════════════════════════
local isMinimized = false
MinimizeBtn.MouseButton1Click:Connect(function()
    isMinimized       = true
    MainFrame.Visible = false
    MiniBar.Visible   = true
end)
ExpandBtn.MouseButton1Click:Connect(function()
    isMinimized       = false
    MiniBar.Visible   = false
    MainFrame.Visible = true
end)

-- ════════════════════════════════════════════════════
-- DRAG (RunService.Heartbeat, kéo Title)
-- ════════════════════════════════════════════════════
do
    local dragging       = false
    local dragMouseStart = Vector2.new()
    local dragFrameStart = Vector2.new()

    local function startDrag(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging       = true
            dragMouseStart = Vector2.new(input.Position.X, input.Position.Y)
            local p        = MainFrame.Position
            dragFrameStart = Vector2.new(p.X.Offset, p.Y.Offset)
        end
    end

    TitleLabel.InputBegan:Connect(startDrag)
    TitleShadow.InputBegan:Connect(startDrag)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    RunService.Heartbeat:Connect(function()
        if not dragging then return end
        local m = UserInputService:GetMouseLocation()
        MainFrame.Position = UDim2.new(
            0, dragFrameStart.X + (m.X - dragMouseStart.X),
            0, dragFrameStart.Y + (m.Y - dragMouseStart.Y)
        )
    end)
end

-- ════════════════════════════════════════════════════
-- DISPLAY UPDATE
-- ════════════════════════════════════════════════════
local RIcon = {Common="⚪",Uncommon="🟢",Rare="🔵",Legendary="🟠",Mythical="🔴"}

local function UpdateDisplay()
    local fruits = FindFruitsInServer()
    if #fruits == 0 then
        FruitListLabel.Text = "Không có trái trong server"
        FruitInfoLabel.Text = "Đang tìm..."
        if isMinimized then MiniLabel.Text = "🍎 Switch Hub • No Fruit" end
        return fruits
    end
    local lines = {}
    for i, f in ipairs(fruits) do
        if i > 6 then break end
        local r = FruitRarity[f.Name] or "Common"
        table.insert(lines, string.format(
            "%s %s  •  %s  •  📍%d",
            RIcon[r] or "⚪", f.Name, r, math.floor(GetFruitDist(f))
        ))
    end
    FruitListLabel.Text = table.concat(lines, "\n")
    FruitInfoLabel.Text = string.format("🍎 %d trái trong server", #fruits)
    if isMinimized then
        MiniLabel.Text = string.format("🍎 Switch Hub  •  %d trái", #fruits)
    end
    return fruits
end

-- ════════════════════════════════════════════════════
-- MAIN LOOP
-- ════════════════════════════════════════════════════
local function MainLoop()
    while true do
        pcall(function()
            local fruits = UpdateDisplay()

            -- Không có trái → quét server mới
            if #fruits == 0 then
                HopStatusLabel.Text = "🌐 Không có trái → Quét & đổi server..."
                FruitInfoLabel.Text = "⚡ Đang quét server..."
                task.wait(0.5)
                HopToServer()
                return
            end

            -- Tìm trái chưa lưu
            local target = nil
            for _, f in ipairs(fruits) do
                if not StoredThisSession[f.Name] then
                    if IsFruitStored(f.Name) then
                        StoredThisSession[f.Name] = true
                    else
                        target = f
                        break
                    end
                end
            end

            -- Đã lưu hết → đổi server
            if not target then
                HopStatusLabel.Text = "✅ Đã lưu tất cả → Đổi server..."
                task.wait(0.5)
                HopToServer()
                return
            end

            -- Bypass thẳng đến trái + nhặt luôn
            if target:FindFirstChild("Handle") then
                FruitInfoLabel.Text = "⚡ Bypass đến: " .. target.Name
                HopStatusLabel.Text = "🟡 Đang nhặt..."
                -- Bypass thẳng vào vị trí Handle của trái
                BypassTo(target.Handle.Position)
                -- Snap CFrame chính xác để game nhận pickup
                local char = LocalPlayer.Character
                if char and char:FindFirstChild("HumanoidRootPart")
                and target.Parent and target:FindFirstChild("Handle") then
                    char.HumanoidRootPart.CFrame = target.Handle.CFrame
                end
                task.wait(0.2)
            end

            -- Lưu trữ
            FruitInfoLabel.Text = "Store..."
            StoreFruitFromBackpack()
            task.wait(0.3)

            UpdateDisplay()
            HopStatusLabel.Text = "✅ Đã lưu! Tiếp tục..."
            task.wait(0.5)
        end)
        task.wait(0.05)
    end
end

-- ════════════════════════════════════════════════════
-- TIMERS SONG SONG
-- ════════════════════════════════════════════════════

-- Display refresh
task.spawn(function()
    while task.wait(2) do pcall(UpdateDisplay) end
end)

-- ════════════════════════════════════════════════════
-- KHỞI ĐỘNG
-- ════════════════════════════════════════════════════
FruitInfoLabel.Text = "✅ Đang chạy tự động..."
HopStatusLabel.Text = "🌐 Đang tìm trái..."
RandomCycleStart    = tick()

task.spawn(MainLoop)

print(string.format([[
╔══════════════════════════════════════════════════════╗
║   Switch Hub ( Find Fruit ) — Loaded & Running!      ║
║   Team         : %-10s                              ║
║   Auto Random  : %-4s  (mỗi %ds)                    ║
║   Auto Store   : %-4s                               ║
║   Webhook      : %-4s                               ║
╚══════════════════════════════════════════════════════╝
]],
    CFG_TEAM,
    CFG_AUTO_RANDOM and "BẬT" or "TẮT", CFG_RANDOM_INTERVAL,
    CFG_AUTO_STORE  and "BẬT" or "TẮT",
    (CFG_WH_ON and CFG_WH_URL ~= "") and "BẬT" or "TẮT"
))
