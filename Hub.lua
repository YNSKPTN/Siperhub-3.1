local player = game.Players.LocalPlayer
local camera = game.Workspace.CurrentCamera
local runService = game:GetService("RunService")

-- --- ARAYÜZ ---
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "YNS_Mobile_V3"
screenGui.Parent = player:WaitForChild("PlayerGui")
screenGui.ResetOnSpawn = false

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 480, 0, 380)
mainFrame.Position = UDim2.new(0.5, -240, 0.2, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
mainFrame.Draggable = true
mainFrame.Active = true
mainFrame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.Text = "📱 YNSKPTN V3.1 - MOBİL PANEL"
title.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.SourceSansBold
title.Parent = mainFrame

-- --- SOL TARAF: KİŞİSEL PANEL ---
local selfFrame = Instance.new("Frame")
selfFrame.Size = UDim2.new(0.45, 0, 1, -50)
selfFrame.Position = UDim2.new(0, 10, 0, 45)
selfFrame.BackgroundTransparency = 1
selfFrame.Parent = mainFrame

local function createBtn(text, pos, color, func)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 40)
    btn.Position = pos
    btn.Text = text .. " [KAPALI]"
    btn.BackgroundColor3 = color
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.SourceSansBold
    btn.Parent = selfFrame
    
    local active = false
    btn.MouseButton1Click:Connect(function()
        active = not active
        btn.Text = text .. (active and " [AÇIK]" or " [KAPALI]")
        btn.BackgroundColor3 = active and Color3.fromRGB(0, 180, 0) or color
        func(active)
    end)
end

-- 🛡️ ÖLÜMSÜZLÜK
createBtn("🛡️ ÖLÜMSÜZLÜK", UDim2.new(0,0,0,0), Color3.fromRGB(120, 0, 0), function(state)
    if state then
        player.Character.Humanoid.MaxHealth = math.huge
        player.Character.Humanoid.Health = math.huge
    end
end)

-- 👻 GERÇEK GÖRÜNMEZLİK (Kareyi Siler)
createBtn("👻 GÖRÜNMEZLİK", UDim2.new(0,0,0,45), Color3.fromRGB(60, 60, 60), function(state)
    local char = player.Character
    if char then
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") or part:IsA("Decal") then
                part.Transparency = state and 1 or 0
            end
        end
        -- Karın bölgesindeki kareyi (HumanoidRootPart) kesin siler
        if char:FindFirstChild("HumanoidRootPart") then
            char.HumanoidRootPart.Transparency = state and 1 or 0
        end
    end
end)

-- 🕊️ MOBİL UÇMA (Joystick Uyumlu)
local flying = false
createBtn("🕊️ MOBİL UÇMA", UDim2.new(0,0,0,90), Color3.fromRGB(0, 100, 200), function(state)
    flying = state
    local char = player.Character
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    
    if flying then
        hum.PlatformStand = true -- Karakterin ayaklarını yerden keser
        local bv = Instance.new("BodyVelocity", root)
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.Velocity = Vector3.new(0,0,0)
        
        local bg = Instance.new("BodyGyro", root)
        bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
        bg.P = 15000
        
        task.spawn(function()
            while flying do
                -- Mobildeki Joystick yönüne göre hareket eder
                bv.Velocity = hum.MoveDirection * 70 + Vector3.new(0, 0.1, 0) 
                -- Eğer joystick oynamıyorsa havada asılı kalır
                if hum.MoveDirection.Magnitude > 0 then
                    bg.CFrame = CFrame.new(root.Position, root.Position + hum.MoveDirection)
                else
                    bv.Velocity = Vector3.new(0, 0.1, 0)
                end
                task.wait()
            end
            bv:Destroy()
            bg:Destroy()
            hum.PlatformStand = false
        end)
    end
end)

-- 👁️ ESP
createBtn("👁️ ESP", UDim2.new(0,0,0,135), Color3.fromRGB(100, 0, 180), function(state)
    for _, v in pairs(game.Players:GetPlayers()) do
        if v ~= player and v.Character then
            if state then
                local h = Instance.new("Highlight", v.Character)
                h.Name = "YNS_ESP"
                h.FillColor = Color3.new(1, 0, 0)
            else
                if v.Character:FindFirstChild("YNS_ESP") then v.Character.YNS_ESP:Destroy() end
            end
        end
    end
end)

-- --- SAĞ TARAF: OYUNCU LİSTESİ ---
local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(0.5, 0, 1, -50)
scroll.Position = UDim2.new(0.48, 0, 0, 45)
scroll.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
scroll.Parent = mainFrame
Instance.new("UIListLayout", scroll)

local function updateList()
    for _, c in pairs(scroll:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
    for _, v in pairs(game.Players:GetPlayers()) do
        if v ~= player then
            local f = Instance.new("Frame")
            f.Size = UDim2.new(1, -10, 0, 45)
            f.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
            f.Parent = scroll
            
            local l = Instance.new("TextLabel")
            l.Size = UDim2.new(0.4, 0, 1, 0)
            l.Text = v.DisplayName
            l.TextColor3 = Color3.new(1, 1, 1)
            l.BackgroundTransparency = 1
            l.TextScaled = true
            l.Parent = f
            
            local function btn(txt, pos, col, func)
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(0.18, 0, 0.8, 0)
                b.Position = pos
                b.Text = txt
                b.BackgroundColor3 = col
                b.TextColor3 = Color3.new(1, 1, 1)
                b.Parent = f
                b.MouseButton1Click:Connect(func)
            end
            
            btn("G", UDim2.new(0.42, 0, 0.1, 0), Color3.new(0, 0.5, 0), function() player.Character.HumanoidRootPart.CFrame = v.Character.HumanoidRootPart.CFrame * CFrame.new(0, 3, 0) end)
            btn("Ç", UDim2.new(0.61, 0, 0.1, 0), Color3.new(0.5, 0, 0), function() 
                for i=1,15 do
                    v.Character.HumanoidRootPart.CFrame = player.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, -4)
                    task.wait(0.01)
                end
            end)
            btn("İ", UDim2.new(0.8, 0, 0.1, 0), Color3.new(0, 0.3, 0.8), function() camera.CameraSubject = (camera.CameraSubject == v.Character.Humanoid and player.Character.Humanoid or v.Character.Humanoid) end)
        end
    end
end

game.Players.PlayerAdded:Connect(updateList)
game.Players.PlayerRemoving:Connect(updateList)
updateList()
