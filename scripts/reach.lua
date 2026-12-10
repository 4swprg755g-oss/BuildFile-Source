-- Blox Fruits Extended Attack Range (Hitbox & Weapon Reach)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

-- Cấu hình mặc định
local Config = {
    Enabled = true,
    Range = 55,              -- Tầm đánh (khuyên dùng 50-65 để server nhận sát thương ổn định)
    TargetEnemies = true,    -- Áp dụng cho Quái / Boss (workspace.Enemies)
    TargetPlayers = false,   -- Áp dụng cho Người chơi khác (PvP)
    ShowHitbox = true,       -- Hiển thị khung mờ để căn khoảng cách
    HitboxTransparency = 0.85
}

local OriginalSizes = setmetatable({}, { __mode = "k" })

-- Khôi phục kích thước gốc cho toàn bộ mục tiêu
local function RestoreAll()
    for hrp, origSize in pairs(OriginalSizes) do
        if hrp and hrp.Parent then
            pcall(function()
                hrp.Size = origSize
                hrp.Transparency = 1
                hrp.CanCollide = false
            end)
        end
    end
    table.clear(OriginalSizes)
end

-- Áp dụng mở rộng hitbox cho một nhân vật mục tiêu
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

-- Mở rộng Handle của vũ khí/Melee đang trang bị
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
local Connection = RunService.Heartbeat:Connect(function()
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

-- Tạo giao diện điều khiển nhanh trên màn hình
local uiParent = (gethui and gethui()) or game:GetService("CoreGui")
if uiParent:FindFirstChild("BF_Reach_GUI") then
    uiParent.BF_Reach_GUI:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BF_Reach_GUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = uiParent

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 220, 0, 175)
MainFrame.Position = UDim2.new(0.04, 0, 0.25, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local Corner = Instance.new("UICorner", MainFrame)
Corner.CornerRadius = UDim.new(0, 10)

local Stroke = Instance.new("UIStroke", MainFrame)
Stroke.Color = Color3.fromRGB(220, 38, 38)
Stroke.Thickness = 1.3

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -12, 0, 28)
Title.Position = UDim2.new(0, 10, 0, 2)
Title.BackgroundTransparency = 1
Title.Text = "BF REACH • TẦM ĐÁNH XA"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 12
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = MainFrame

-- Kéo thả khung UI trên cả cảm ứng & chuột
local dragging, dragStart, startPos
Title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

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

ToggleBtn.MouseButton1Click:Connect(function()
    Config.Enabled = not Config.Enabled
    if Config.Enabled then
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(16, 185, 129)
        ToggleBtn.Text = "TRẠNG THÁI: BẬT (" .. Config.Range .. " studs)"
    else
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(185, 28, 28)
        ToggleBtn.Text = "TRẠNG THÁI: TẮT"
        RestoreAll()
    end
end)

-- Hàng nút chọn nhanh tầm đánh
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

local presets = { 35, 55, 75, 100 }
for i, val in ipairs(presets) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 46, 0, 26)
    btn.Position = UDim2.new(0, 10 + (i - 1) * 51, 0, 92)
    btn.BackgroundColor3 = Color3.fromRGB(32, 32, 44)
    btn.Text = tostring(val)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.Parent = MainFrame
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    btn.MouseButton1Click:Connect(function()
        Config.Range = val
        if Config.Enabled then
            ToggleBtn.Text = "TRẠNG THÁI: BẬT (" .. Config.Range .. " studs)"
        end
    end)
end

-- Nút chuyển đổi mục tiêu Quái / Người chơi
local EnemyBtn = Instance.new("TextButton")
EnemyBtn.Size = UDim2.new(0, 97, 0, 28)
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
PlayerBtn.Size = UDim2.new(0, 97, 0, 28)
PlayerBtn.Position = UDim2.new(0, 113, 0, 128)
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