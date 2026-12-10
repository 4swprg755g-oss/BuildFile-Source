-- Blox Fruits Extended Attack Range (999 Studs) + Floating Toggle Button
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

-- Ngắt vòng lặp cũ nếu chạy lại script nhiều lần
if _G.BF_Reach_Conn then
    pcall(function() _G.BF_Reach_Conn:Disconnect() end)
    _G.BF_Reach_Conn = nil
end

-- Cấu hình mặc định (999 studs)
local Config = {
    Enabled = true,
    Range = 999,             -- Tầm đánh tối đa 999 studs
    TargetEnemies = true,    -- Áp dụng cho Quái / Boss
    TargetPlayers = false,   -- Áp dụng cho Người chơi (PvP)
    ShowHitbox = true,       -- Hiển thị khung mờ căn khoảng cách
    HitboxTransparency = 0.88
}

local OriginalSizes = setmetatable({}, { __mode = "k" })

-- Khôi phục kích thước gốc cho toàn bộ mục tiêu
local function RestoreAll()
    for part, origSize in pairs(OriginalSizes) do
        if part and part.Parent then
            pcall(function()
                part.Size = origSize
                if part.Name == "HumanoidRootPart" then
                    part.Transparency = 1
                end
                part.CanCollide = false
            end)
        end
    end
    table.clear(OriginalSizes)
end

-- Mở rộng Hitbox mục tiêu
local function ApplyReachToModel(model)
    if not model or model == LocalPlayer.Character then return end
    local hrp = model:FindFirstChild("HumanoidRootPart")
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return end

    if not OriginalSizes[hrp] then
        OriginalSizes[hrp] = hrp.Size
    end

    local targetSize = Vector3.new(Config.Range, Config.Range, Config.Range)
    if hrp.Size ~= targetSize then
        hrp.Size = targetSize
    end
    hrp.CanCollide = false
    hrp.Material = Enum.Material.Neon
    hrp.Color = Color3.fromRGB(220, 38, 38)
    hrp.Transparency = Config.ShowHitbox and Config.HitboxTransparency or 1
end

-- Mở rộng Handle vũ khí/Melee đang cầm (giữ Massless để không bị văng nhân vật)
local function ApplyToolReach()
    local char = LocalPlayer.Character
    if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        local handle = tool:FindFirstChild("Handle")
        if handle and handle:IsA("BasePart") then
            if not OriginalSizes[handle] then
                OriginalSizes[handle] = handle.Size
            end
            local reachVec = Vector3.new(Config.Range * 0.5, Config.Range * 0.5, Config.Range * 0.5)
            if handle.Size ~= reachVec then
                handle.Size = reachVec
                handle.Massless = true
                handle.CanCollide = false
            end
        end
    end
end

-- Vòng lặp cập nhật tối ưu FPS (0.12s/lần)
local lastTick = 0
_G.BF_Reach_Conn = RunService.Heartbeat:Connect(function()
    if not Config.Enabled then return end
    local now = tick()
    if now - lastTick < 0.12 then return end
    lastTick = now

    ApplyToolReach()

    if Config.TargetEnemies then
        local enemies = workspace:FindFirstChild("Enemies")
        if enemies then
            for _, enemy in ipairs(enemies:GetChildren()) do
                ApplyReachToModel(enemy)
            end
        end
    end

    if Config.TargetPlayers then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                ApplyReachToModel(plr.Character)
            end
        end
    end
end)

-- Khởi tạo ScreenGui
local uiParent = (gethui and gethui()) or game:GetService("CoreGui")
if uiParent:FindFirstChild("BF_Reach_GUI") then
    uiParent.BF_Reach_GUI:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BF_Reach_GUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = uiParent

-- Hỗ trợ kéo thả mượt trên cảm ứng & phân biệt Tap vs Drag
local function MakeDraggable(dragHandle, targetFrame, onTap)
    local dragging = false
    local moved = false
    local dragStart, startPos

    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            moved = false
            dragStart = input.Position
            startPos = targetFrame.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - dragStart
            if delta.Magnitude > 7 then
                moved = true
            end
            targetFrame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
            dragging = false
            if not moved and onTap then
                onTap()
            end
        end
    end)
end

-- ==========================================
-- 1. NÚT NỔI (FLOATING BUTTON)
-- ==========================================
local FloatBtn = Instance.new("TextButton")
FloatBtn.Name = "FloatingToggle"
FloatBtn.Size = UDim2.new(0, 50, 0, 50)
FloatBtn.Position = UDim2.new(0.03, 0, 0.16, 0)
FloatBtn.BackgroundColor3 = Color3.fromRGB(16, 16, 24)
FloatBtn.Text = ""
FloatBtn.AutoButtonColor = false
FloatBtn.Parent = ScreenGui

local FloatCorner = Instance.new("UICorner", FloatBtn)
FloatCorner.CornerRadius = UDim.new(1, 0)

local FloatStroke = Instance.new("UIStroke", FloatBtn)
FloatStroke.Color = Color3.fromRGB(16, 185, 129)
FloatStroke.Thickness = 2.2

local FloatTitle = Instance.new("TextLabel")
FloatTitle.Size = UDim2.new(1, 0, 0, 22)
FloatTitle.Position = UDim2.new(0, 0, 0, 6)
FloatTitle.BackgroundTransparency = 1
FloatTitle.Text = "BF"
FloatTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
FloatTitle.Font = Enum.Font.GothamBlack
FloatTitle.TextSize = 14
FloatTitle.Parent = FloatBtn

local FloatSub = Instance.new("TextLabel")
FloatSub.Size = UDim2.new(1, 0, 0, 16)
FloatSub.Position = UDim2.new(0, 0, 0, 26)
FloatSub.BackgroundTransparency = 1
FloatSub.Text = tostring(Config.Range)
FloatSub.TextColor3 = Color3.fromRGB(52, 211, 153)
FloatSub.Font = Enum.Font.GothamBold
FloatSub.TextSize = 11
FloatSub.Parent = FloatBtn

-- ==========================================
-- 2. KHUNG MENU CHÍNH
-- ==========================================
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainMenu"
MainFrame.Size = UDim2.new(0, 224, 0, 178)
MainFrame.Position = UDim2.new(0.03, 0, 0.26, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
MainFrame.BorderSizePixel = 0
MainFrame.Visible = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local Stroke = Instance.new("UIStroke", MainFrame)
Stroke.Color = Color3.fromRGB(220, 38, 38)
Stroke.Thickness = 1.3

local HeaderBar = Instance.new("Frame")
HeaderBar.Size = UDim2.new(1, 0, 0, 30)
HeaderBar.BackgroundTransparency = 1
HeaderBar.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -36, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "BF REACH • 999 STUDS"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 12
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = HeaderBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 24, 0, 22)
MinBtn.Position = UDim2.new(1, -30, 0, 4)
MinBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 44)
MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.fromRGB(220, 220, 230)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 12
MinBtn.Parent = HeaderBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

MinBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
end)

MakeDraggable(FloatBtn, FloatBtn, function()
    MainFrame.Visible = not MainFrame.Visible
end)
MakeDraggable(HeaderBar, MainFrame, nil)

-- Nút Bật / Tắt chính
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(1, -20, 0, 32)
ToggleBtn.Position = UDim2.new(0, 10, 0, 34)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(16, 185, 129)
ToggleBtn.Text = "TRẠNG THÁI: BẬT (" .. Config.Range .. " studs)"
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 12
ToggleBtn.Parent = MainFrame
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 7)

local function RefreshUIState()
    if Config.Enabled then
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(16, 185, 129)
        ToggleBtn.Text = "TRẠNG THÁI: BẬT (" .. Config.Range .. " studs)"
        FloatStroke.Color = Color3.fromRGB(16, 185, 129)
        FloatSub.Text = tostring(Config.Range)
        FloatSub.TextColor3 = Color3.fromRGB(52, 211, 153)
    else
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(185, 28, 28)
        ToggleBtn.Text = "TRẠNG THÁI: TẮT"
        FloatStroke.Color = Color3.fromRGB(220, 38, 38)
        FloatSub.Text = "OFF"
        FloatSub.TextColor3 = Color3.fromRGB(248, 113, 113)
    end
end

ToggleBtn.MouseButton1Click:Connect(function()
    Config.Enabled = not Config.Enabled
    if not Config.Enabled then
        RestoreAll()
    end
    RefreshUIState()
end)

-- Hàng nút chọn nhanh tầm đánh (55, 150, 500, 999)
local PresetLabel = Instance.new("TextLabel")
PresetLabel.Size = UDim2.new(1, -20, 0, 18)
PresetLabel.Position = UDim2.new(0, 10, 0, 72)
PresetLabel.BackgroundTransparency = 1
PresetLabel.Text = "Chọn tầm đánh (Studs):"
PresetLabel.TextColor3 = Color3.fromRGB(180, 180, 195)
PresetLabel.Font = Enum.Font.Gotham
PresetLabel.TextSize = 11
PresetLabel.TextXAlignment = Enum.TextXAlignment.Left
PresetLabel.Parent = MainFrame

local presets = { 55, 150, 500, 999 }
for i, val in ipairs(presets) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 47, 0, 26)
    btn.Position = UDim2.new(0, 10 + (i - 1) * 52, 0, 92)
    btn.BackgroundColor3 = Color3.fromRGB(32, 32, 44)
    btn.Text = tostring(val)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.Parent = MainFrame
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    btn.MouseButton1Click:Connect(function()
        Config.Range = val
        RefreshUIState()
    end)
end

-- Nút chuyển đổi mục tiêu Quái / Người chơi
local EnemyBtn = Instance.new("TextButton")
EnemyBtn.Size = UDim2.new(0, 99, 0, 28)
EnemyBtn.Position = UDim2.new(0, 10, 0, 128)
EnemyBtn.BackgroundColor3 = Color3.fromRGB(37, 99, 235)
EnemyBtn.Text = "Quái: BẬT"
EnemyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
EnemyBtn.Font = Enum.Font.GothamBold
EnemyBtn.TextSize = 11
EnemyBtn.Parent = MainFrame
Instance.new("UICorner", EnemyBtn).CornerRadius = UDim.new(0, 6)

EnemyBtn.MouseButton1Click:Connect(function()
    Config.TargetEnemies = not Config.TargetEnemies
    EnemyBtn.BackgroundColor3 = Config.TargetEnemies and Color3.fromRGB(37, 99, 235) or Color3.fromRGB(45, 45, 55)
    EnemyBtn.Text = Config.TargetEnemies and "Quái: BẬT" or "Quái: TẮT"
    if not Config.TargetEnemies then RestoreAll() end
end)

local PlayerBtn = Instance.new("TextButton")
PlayerBtn.Size = UDim2.new(0, 99, 0, 28)
PlayerBtn.Position = UDim2.new(0, 115, 0, 128)
PlayerBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
PlayerBtn.Text = "PvP: TẮT"
PlayerBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
PlayerBtn.Font = Enum.Font.GothamBold
PlayerBtn.TextSize = 11
PlayerBtn.Parent = MainFrame
Instance.new("UICorner", PlayerBtn).CornerRadius = UDim.new(0, 6)

PlayerBtn.MouseButton1Click:Connect(function()
    Config.TargetPlayers = not Config.TargetPlayers
    PlayerBtn.BackgroundColor3 = Config.TargetPlayers and Color3.fromRGB(220, 38, 38) or Color3.fromRGB(45, 45, 55)
    PlayerBtn.Text = Config.TargetPlayers and "PvP: BẬT" or "PvP: TẮT"
    if not Config.TargetPlayers then RestoreAll() end
end)