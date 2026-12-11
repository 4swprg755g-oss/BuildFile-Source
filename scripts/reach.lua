-- language: Lua, target: Roblox (Blox Fruits), runtime: Luau Executor (Mobile/PC)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local LP = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CommF = Remotes:WaitForChild("CommF_")
local CommE = Remotes:FindFirstChild("CommE")

local Cfg = {
    InfTeleport = false,      -- Dịch chuyển vô hạn (Blink hướng nhìn + Chạm để dịch chuyển)
    ClickTpMode = false,      -- Chạm màn hình/Click chuột để dịch chuyển tới điểm chỉ định
    BlinkDistance = 55,       -- Khoảng cách mỗi lần lướt dịch chuyển (studs)
    InfDodge = false,
    AutoDodge = false,
    Hitbox = false,
    AutoLowHpEscape = false,
    LowHpThreshold = 0.30,
    BoxSize = Vector3.new(70, 70, 70),
    DetectRange = 42,
    LastDodge = 0,
    LastEscape = 0,
    Escaped = false,
    SavedCFrame = nil
}

local Portals = {
    GhostShip_In  = Vector3.new(923.2125, 126.9760, 32852.8320),
    GhostShip_Out = Vector3.new(-6508.5581, 89.0350, -132.8395),
    Castle        = Vector3.new(-5075.5093, 314.5155, -3150.0225), -- Pháo Đài (Castle on the Sea)
    Hydra         = Vector3.new(5749.7861, 611.9737, -276.2498),   -- Đảo Phụ Nữ (Hydra Island)
    Tiki          = Vector3.new(-16542.4473, 55.6863, 1044.4160),  -- Đảo Tiki (Tiki Outpost)
    Mansion       = Vector3.new(-12463.6055, 374.9145, -7549.5327) -- Dinh Thự (Mansion)
}

local ActiveTween = nil

local function SmartTravel(targetPos, targetCFrame, skipPortalCheck)
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    if ActiveTween then
        ActiveTween:Cancel()
        ActiveTween = nil
    end

    local finalCF = targetCFrame or CFrame.new(targetPos + Vector3.new(0, 4, 0))
    local dist = (hrp.Position - finalCF.Position).Magnitude

    -- Khoảng cách ngắn/trung bình: dịch chuyển CFrame tức thì không độ trễ
    if dist <= 260 then
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.CFrame = finalCF
        return
    end

    -- Thử mở cổng dịch chuyển nếu cần
    if not skipPortalCheck then
        pcall(function()
            CommF:InvokeServer("requestEntrance", targetPos)
        end)
        task.wait(0.12)
        dist = (hrp.Position - finalCF.Position).Magnitude
        if dist <= 260 then
            hrp.CFrame = finalCF
            return
        end

        -- Tìm cổng trung gian gần điểm đích nhất để rút ngắn quãng đường
        local bestPortal = nil
        local bestDist = dist
        for _, pVec in pairs(Portals) do
            local d = (pVec - finalCF.Position).Magnitude
            if d < bestDist - 400 then
                bestDist = d
                bestPortal = pVec
            end
        end

        if bestPortal then
            pcall(function()
                CommF:InvokeServer("requestEntrance", bestPortal)
            end)
            task.wait(0.15)
            dist = (hrp.Position - finalCF.Position).Magnitude
        end
    end

    -- Lướt siêu tốc chống giật lùi (anti-rubberband)
    local speed = 370
    local duration = math.max(0.12, dist / speed)
    local bv = hrp:FindFirstChild("AxionAntiGrav") or Instance.new("BodyVelocity")
    bv.Name = "AxionAntiGrav"
    bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    bv.Velocity = Vector3.zero
    bv.Parent = hrp

    ActiveTween = TweenService:Create(hrp, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = finalCF})
    ActiveTween.Completed:Connect(function()
        if bv and bv.Parent then bv:Destroy() end
    end)
    ActiveTween:Play()
end

-- Dịch chuyển vô hạn theo hướng camera/nhân vật (0 cooldown)
local function InfiniteForwardBlink()
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local cam = Workspace.CurrentCamera
    if not hrp then return end

    local lookVec = cam and cam.CFrame.LookVector or hrp.CFrame.LookVector
    local targetPos = hrp.Position + (lookVec * Cfg.BlinkDistance)
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.CFrame = CFrame.new(targetPos, targetPos + Vector3.new(lookVec.X, 0, lookVec.Z))

    if CommE then
        task.spawn(function()
            pcall(function() CommE:FireServer("Dodge") end)
        end)
    end
end

-- Dịch chuyển tới điểm chạm màn hình / click chuột vô hạn lần
local function TeleportToScreenPoint(screenPos)
    local cam = Workspace.CurrentCamera
    local char = LP.Character
    if not cam or not char then return end

    local ray = cam:ViewportPointToRay(screenPos.X, screenPos.Y)
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = {char}
    params.FilterType = Enum.RaycastFilterType.Exclude

    local result = Workspace:Raycast(ray.Origin, ray.Direction * 5000, params)
    if result and result.Position then
        local dest = result.Position + Vector3.new(0, 4, 0)
        SmartTravel(dest, CFrame.new(dest), true)
    end
end

-- Thoát hiểm xa nhất + vào cổng Thuyền Ma khi máu thấp
local function TriggerLowHpEscape()
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp or (tick() - Cfg.LastEscape) < 1.5 then return end

    Cfg.LastEscape = tick()
    if not Cfg.Escaped then
        Cfg.SavedCFrame = hrp.CFrame
        Cfg.Escaped = true
    end

    task.spawn(function()
        pcall(function()
            CommF:InvokeServer("requestEntrance", Portals.GhostShip_In)
        end)
    end)

    local farthestPortal = Portals.GhostShip_In
    local maxDist = 0
    for name, pos in pairs(Portals) do
        if name ~= "GhostShip_In" and name ~= "GhostShip_Out" and name ~= "Tiki" then
            local d = (hrp.Position - pos).Magnitude
            if d > maxDist then
                maxDist = d
                farthestPortal = pos
            end
        end
    end

    task.wait(0.1)
    if (hrp.Position - Portals.GhostShip_In).Magnitude > 300 then
        pcall(function()
            CommF:InvokeServer("requestEntrance", farthestPortal)
        end)
        task.wait(0.1)
        hrp.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y + 1800, hrp.Position.Z)
    end
end

local function ReturnToSavedPosition()
    if not Cfg.SavedCFrame then return end
    Cfg.Escaped = false
    SmartTravel(Cfg.SavedCFrame.Position, Cfg.SavedCFrame, false)
end

-- Bắt sự kiện phím F (PC) và chạm màn hình (Mobile) cho Dịch Chuyển Vô Hạn
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if Cfg.InfTeleport and input.KeyCode == Enum.KeyCode.F then
        InfiniteForwardBlink()
    end
    if Cfg.ClickTpMode then
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            TeleportToScreenPoint(input.Position)
        end
    end
end)

-- Vòng lặp chính tốc độ cao
RunService.RenderStepped:Connect(function()
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    -- Reset liên tục cooldown dịch chuyển/flash step/dash khi bật Dịch Chuyển Vô Hạn hoặc Né Vô Hạn
    if Cfg.InfTeleport or Cfg.InfDodge then
        for _, v in ipairs(char:GetChildren()) do
            if (v:IsA("NumberValue") or v:IsA("IntValue")) then
                local n = v.Name:lower()
                if n:find("dodge") or n:find("dash") or n:find("flash") or n:find("teleport") then
                    v.Value = 0
                end
            end
        end
    end

    if Cfg.InfDodge and CommE then
        CommE:FireServer("Ken", true)
    end

    -- Kiểm tra máu thấp để tự thoát hiểm
    if Cfg.AutoLowHpEscape and hum.Health > 0 then
        local ratio = hum.Health / math.max(1, hum.MaxHealth)
        if ratio <= Cfg.LowHpThreshold then
            TriggerLowHpEscape()
        elseif ratio >= 0.75 and Cfg.Escaped then
            Cfg.Escaped = false
        end
    end

    -- Tự động dịch chuyển né chiêu tức thì
    if Cfg.AutoDodge and (tick() - Cfg.LastDodge) >= 0.06 then
        local dodgeDir = nil
        for _, obj in ipairs(Workspace:GetChildren()) do
            if obj ~= char then
                local p = obj:IsA("BasePart") and obj or (obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")))
                if p and p.AssemblyLinearVelocity.Magnitude > 50 then
                    local offset = hrp.Position - p.Position
                    if offset.Magnitude <= Cfg.DetectRange then
                        local side = p.AssemblyLinearVelocity.Unit:Cross(Vector3.new(0, 1, 0))
                        dodgeDir = (side.Magnitude > 0.1 and side.Unit or Vector3.new(1, 0, 0)) * 28 + Vector3.new(0, 12, 0)
                        break
                    end
                end
            end
        end

        if dodgeDir then
            Cfg.LastDodge = tick()
            if CommE then CommE:FireServer("Dodge") end
            hrp.CFrame = hrp.CFrame + dodgeDir
        end
    end

    -- Mở rộng Hitbox & Tầm đánh xa
    if Cfg.Hitbox then
        local enemies = Workspace:FindFirstChild("Enemies")
        if enemies then
            for _, m in ipairs(enemies:GetChildren()) do
                local eHrp = m:FindFirstChild("HumanoidRootPart")
                local eHum = m:FindFirstChildOfClass("Humanoid")
                if eHrp and eHum and eHum.Health > 0 and eHrp.Size ~= Cfg.BoxSize then
                    eHrp.Size = Cfg.BoxSize
                    eHrp.Transparency = 0.85
                    eHrp.CanCollide = false
                end
            end
        end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP and plr.Character then
                local pHrp = plr.Character:FindFirstChild("HumanoidRootPart")
                local pHum = plr.Character:FindFirstChildOfClass("Humanoid")
                if pHrp and pHum and pHum.Health > 0 and pHrp.Size ~= Cfg.BoxSize then
                    pHrp.Size = Cfg.BoxSize
                    pHrp.Transparency = 0.85
                    pHrp.CanCollide = false
                end
            end
        end
        local tool = char:FindFirstChildOfClass("Tool")
        local handle = tool and tool:FindFirstChild("Handle")
        if handle and handle:IsA("BasePart") then
            handle.Size = Vector3.new(30, 30, 30)
            handle.Massless = true
        end
    end
end)

-- Giao diện điều khiển gọn cho Mobile & PC
local ParentGui = (pcall(function() return CoreGui.Name end) and CoreGui) or LP:WaitForChild("PlayerGui")
if ParentGui:FindFirstChild("BF_FastUI_V3") then ParentGui.BF_FastUI_V3:Destroy() end

local Gui = Instance.new("ScreenGui", ParentGui)
Gui.Name = "BF_FastUI_V3"
Gui.ResetOnSpawn = false

local ToggleBtn = Instance.new("TextButton", Gui)
ToggleBtn.Size = UDim2.new(0, 44, 0, 44)
ToggleBtn.Position = UDim2.new(0.02, 0, 0.14, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(22, 25, 34)
ToggleBtn.Text = "MENU"
ToggleBtn.TextColor3 = Color3.fromRGB(0, 230, 160)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 11
ToggleBtn.Active = true
ToggleBtn.Draggable = true
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)

-- Nút nổi Dịch Chuyển Vô Hạn (BLINK) dành cho thao tác nhanh trên Mobile
local BlinkBtn = Instance.new("TextButton", Gui)
BlinkBtn.Size = UDim2.new(0, 52, 0, 52)
BlinkBtn.Position = UDim2.new(0.84, 0, 0.55, 0)
BlinkBtn.BackgroundColor3 = Color3.fromRGB(30, 115, 195)
BlinkBtn.Text = "TP\nLƯỚT"
BlinkBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
BlinkBtn.Font = Enum.Font.GothamBold
BlinkBtn.TextSize = 11
BlinkBtn.Visible = false
BlinkBtn.Active = true
BlinkBtn.Draggable = true
Instance.new("UICorner", BlinkBtn).CornerRadius = UDim.new(1, 0)

BlinkBtn.MouseButton1Click:Connect(function()
    if Cfg.InfTeleport then
        InfiniteForwardBlink()
    end
end)

local Panel = Instance.new("Frame", Gui)
Panel.Size = UDim2.new(0, 245, 0, 350)
Panel.Position = UDim2.new(0.08, 0, 0.14, 0)
Panel.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
Panel.Active = true
Panel.Draggable = true
Instance.new("UICorner", Panel).CornerRadius = UDim.new(0, 8)

ToggleBtn.MouseButton1Click:Connect(function()
    Panel.Visible = not Panel.Visible
end)

local Scroll = Instance.new("ScrollingFrame", Panel)
Scroll.Size = UDim2.new(1, 0, 1, -10)
Scroll.Position = UDim2.new(0, 0, 0, 5)
Scroll.BackgroundTransparency = 1
Scroll.ScrollBarThickness = 3
Scroll.CanvasSize = UDim2.new(0, 0, 0, 480)

local Layout = Instance.new("UIListLayout", Scroll)
Layout.Padding = UDim.new(0, 5)
Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
Instance.new("UIPadding", Scroll).PaddingTop = UDim.new(0, 4)

local function MakeToggle(label, flag, onChanged)
    local b = Instance.new("TextButton", Scroll)
    b.Size = UDim2.new(0.92, 0, 0, 28)
    b.BackgroundColor3 = Color3.fromRGB(30, 34, 46)
    b.Text = label .. ": OFF"
    b.TextColor3 = Color3.fromRGB(215, 220, 230)
    b.Font = Enum.Font.GothamSemibold
    b.TextSize = 11
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    b.MouseButton1Click:Connect(function()
        Cfg[flag] = not Cfg[flag]
        b.Text = label .. (Cfg[flag] and ": ON" or ": OFF")
        b.BackgroundColor3 = Cfg[flag] and Color3.fromRGB(35, 135, 92) or Color3.fromRGB(30, 34, 46)
        if onChanged then onChanged(Cfg[flag]) end
    end)
end

local function MakeBtn(label, bgColor, fn)
    local b = Instance.new("TextButton", Scroll)
    b.Size = UDim2.new(0.92, 0, 0, 26)
    b.BackgroundColor3 = bgColor or Color3.fromRGB(36, 42, 58)
    b.Text = label
    b.TextColor3 = Color3.fromRGB(235, 240, 250)
    b.Font = Enum.Font.GothamSemibold
    b.TextSize = 11
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    b.MouseButton1Click:Connect(fn)
    return b
end

MakeToggle("Dịch Chuyển Vô Hạn (Nút Lướt / F)", "InfTeleport", function(state)
    BlinkBtn.Visible = state
end)
MakeToggle("Chạm Màn Hình Để Dịch Chuyển", "ClickTpMode")
MakeToggle("Auto Thoát Khi Máu Thấp (<30%)", "AutoLowHpEscape")
MakeToggle("Né Vô Hạn", "InfDodge")
MakeToggle("Tự Động Né Chiêu", "AutoDodge")
MakeToggle("Hitbox + Tầm Đánh Xa", "Hitbox")

MakeBtn("<< Về Nhanh Chỗ Cũ Đã Lưu", Color3.fromRGB(165, 85, 35), function()
    ReturnToSavedPosition()
end)

MakeBtn("Lưu Vị Trí Hiện Tại Thủ Công", Color3.fromRGB(52, 60, 82), function()
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if hrp then
        Cfg.SavedCFrame = hrp.CFrame
        Cfg.Escaped = false
    end
end)

MakeBtn("Cổng Thuyền Ma (Vào - Sea 2)", nil, function() SmartTravel(Portals.GhostShip_In) end)
MakeBtn("Cổng Thuyền Ma (Ra - Sea 2)", nil, function() SmartTravel(Portals.GhostShip_Out) end)
MakeBtn("Sea 3: Cổng Pháo Đài (Castle)", nil, function() SmartTravel(Portals.Castle) end)
MakeBtn("Sea 3: Đảo Phụ Nữ (Hydra)", nil, function() SmartTravel(Portals.Hydra) end)
MakeBtn("Sea 3: Đảo Tiki (Tiki Outpost)", nil, function() SmartTravel(Portals.Tiki) end)
MakeBtn("Sea 3: Dinh Thự (Mansion)", nil, function() SmartTravel(Portals.Mansion) end)