-- [[ SCRIPT.BAha - МЕНЮ ]] --

local Players = game:Service("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:Service("RunService")
local UserInputService = game:Service("UserInputService")

-- Создание GUI
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local Title = Instance.new("TextLabel")
local ContentFrame = Instance.new("ScrollingFrame")
local UIListLayout = Instance.new("UIListLayout")

ScreenGui.Parent = game:CoreGui
ScreenGui.ResetOnSpawn = false

-- Настройка главного окна
MainFrame.Name = "BahaMenu"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20) -- Темный фон
MainFrame.BorderColor3 = Color3.fromRGB(255, 0, 0) -- Красная обводка
MainFrame.BorderSizePixel = 2
MainFrame.Position = UDim2.new(0.05, 0, 0.2, 0)
MainFrame.Size = UDim2.new(0, 250, 0, 350)
MainFrame.Active = true
MainFrame.Draggable = true -- Можно двигать по экрану

-- Радужный заголовок SCRIPT.BAha
Title.Name = "Title"
Title.Parent = MainFrame
Title.BackgroundTransparency = 1
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Font = Enum.Font.SourceSansBold
Title.Text = "SCRIPT.BAha"
Title.TextSize = 24

-- Функция радужного текста
task.spawn(function()
    local hue = 0
    while task.wait() do
        Title.TextColor3 = Color3.fromHSV(hue, 1, 1)
        hue = (hue + 0.01) % 1
    end
end)

-- Контейнер для кнопок
ContentFrame.Parent = MainFrame
ContentFrame.BackgroundTransparency = 1
ContentFrame.Position = UDim2.new(0, 5, 0, 45)
ContentFrame.Size = UDim2.new(1, -10, 1, -50)
ContentFrame.CanvasSize = UDim2.new(0, 0, 1.2, 0)
ContentFrame.ScrollBarThickness = 4

UIListLayout.Parent = ContentFrame
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 8)

-- Функция для быстрого создания красно-белых кнопок
local function createButton(text, callback)
    local button = Instance.new("TextButton")
    button.Parent = ContentFrame
    button.Size = UDim2.new(1, 0, 0, 35)
    button.BackgroundColor3 = Color3.fromRGB(150, 0, 0) -- Красный
    button.TextColor3 = Color3.fromRGB(255, 255, 255) -- Белый текст
    button.Font = Enum.Font.SourceSansBold
    button.TextSize = 16
    button.Text = text
    button.BorderSizePixel = 0
    
    -- Скругление углов
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = button

    -- Простой эффект при наведении
    button.MouseEnter:Connect(function()
        button.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    end)
    button.MouseLeave:Connect(function()
        button.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
    end)

    button.MouseButton1Click:Connect(callback)
    return button
end

---------------------------------------------------------
-- ФУНКЦИОНАЛ
---------------------------------------------------------

-- 1. SPEED 100x
local speedEnabled = false
createButton("Speed 100x: OFF", function(self)
    speedEnabled = not speedEnabled
    if speedEnabled then
        ContentFrame:FindFirstChild("Speed 100x: OFF").Text = "Speed 100x: ON"
    else
        local btn = ContentFrame:FindFirstChild("Speed 100x: ON") or ContentFrame:FindFirstChild("Speed 100x: OFF")
        btn.Text = "Speed 100x: OFF"
    end
end)

RunService.RenderStepped:Connect(function()
    if speedEnabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = 160 -- 100x от стандартных 16
    end
end)

-- 2. FLY (Полет)
local flying = false
local flySpeed = 50
local keys = {W = 0, S = 0, A = 0, D = 0, Up = 0, Down = 0}

createButton("Fly: OFF", function()
    flying = not flying
    local btn = ContentFrame:FindFirstChild("Fly: ON") or ContentFrame:FindFirstChild("Fly: OFF")
    btn.Text = flying and "Fly: ON" or "Fly: OFF"
    
    if flying then
        task.spawn(function()
            local character = LocalPlayer.Character
            if not character or not character:FindFirstChild("HumanoidRootPart") then return end
            
            local root = character.HumanoidRootPart
            local bg = Instance.new("BodyGyro", root)
            bg.P = 9e4
            bg.maxTorque = Vector3.new(9e9, 9e9, 9e9)
            bg.cframe = root.CFrame
            
            local bv = Instance.new("BodyVelocity", root)
            bv.velocity = Vector3.new(0, 0.1, 0)
            bv.maxForce = Vector3.new(9e9, 9e9, 9e9)
            
            while flying and character and root.Parent do
                RunService.RenderStepped:Wait()
                local cam = workspace.CurrentCamera
                local dir = Vector3.new()
                
                if keys.W == 1 then dir = dir + cam.CFrame.LookVector end
                if keys.S == 1 then dir = dir - cam.CFrame.LookVector end
                if keys.A == 1 then dir = dir - cam.CFrame.RightVector end
                if keys.D == 1 then dir = dir + cam.CFrame.RightVector end
                
                bv.velocity = dir * flySpeed
                bg.cframe = cam.CFrame
            end
            
            bg:Destroy()
            bv:Destroy()
        end)
    end
end)

-- Трекинг клавиш для полета
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.W then keys.W = 1
    elseif input.KeyCode == Enum.KeyCode.S then keys.S = 1
    elseif input.KeyCode == Enum.KeyCode.A then keys.A = 1
    elseif input.KeyCode == Enum.KeyCode.D then keys.D = 1 end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.W then keys.W = 0
    elseif input.KeyCode == Enum.KeyCode.S then keys.S = 0
    elseif input.KeyCode == Enum.KeyCode.A then keys.A = 0
    elseif input.KeyCode == Enum.KeyCode.D then keys.D = 0 end
end)


-- 3. NOCLIP (Проход сквозь стены)
local noclip = false
createButton("Noclip: OFF", function()
    noclip = not noclip
    local btn = ContentFrame:FindFirstChild("Noclip: ON") or ContentFrame:FindFirstChild("Noclip: OFF")
    btn.Text = noclip and "Noclip: ON" or "Noclip: OFF"
end)

RunService.Stepped:Connect(function()
    if noclip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)


-- 4. ESP (Подсветка игроков)
local espEnabled = false
local espHighlights = {}

createButton("ESP: OFF", function()
    espEnabled = not espEnabled
    local btn = ContentFrame:FindFirstChild("ESP: ON") or ContentFrame:FindFirstChild("ESP: OFF")
    btn.Text = espEnabled and "ESP: ON" or "ESP: OFF"
    
    if not espEnabled then
        for _, hl in pairs(espHighlights) do
            hl:Destroy()
        end
        table.clear(espHighlights)
    end
end)

local function applyESP(player)
    if player == LocalPlayer then return end
    player.CharacterAdded:Connect(function(char)
        if espEnabled then
            task.wait(0.5)
            local hl = Instance.new("Highlight")
            hl.Parent = char
            hl.FillColor = Color3.fromRGB(255, 0, 0) -- Красный силуэт
            hl.OutlineColor = Color3.fromRGB(255, 255, 255) -- Белая обводка
            espHighlights[player.Name] = hl
        end
    end)
end

Players.PlayerAdded:Connect(applyESP)
for _, p in pairs(Players:GetPlayers()) do
    applyESP(p)
end


-- 5. FLING PLAYER (Сбивать игроков)
local flingEnabled = false
createButton("Fling Player: OFF", function()
    flingEnabled = not flingEnabled
    local btn = ContentFrame:FindFirstChild("Fling Player: ON") or ContentFrame:FindFirstChild("Fling Player: OFF")
    btn.Text = flingEnabled and "Fling Player: ON" or "Fling Player: OFF"
    
    if flingEnabled then
        task.spawn(function()
            while flingEnabled do
                RunService.Heartbeat:Wait()
                local b = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if b then
                    -- Бешеное вращение физики для толчка (флинга)
                    b.Velocity = Vector3.new(0, 9999, 0)
                    b.RotVelocity = Vector3.new(9999, 9999, 9999)
                end
            end
        end)
    end
end)


-- 6. WALK ON WALLS (Хождение по стенам)
local wallWalkEnabled = false
createButton("Walk on Walls: OFF", function()
    wallWalkEnabled = not wallWalkEnabled
    local btn = ContentFrame:FindFirstChild("Walk on Walls: ON") or ContentFrame:FindFirstChild("Walk on Walls: OFF")
    btn.Text = wallWalkEnabled and "Walk on Walls: ON" or "Walk on Walls: OFF"
    
    local character = LocalPlayer.Character
    if character and character:FindFirstChild("Humanoid") then
        if wallWalkEnabled then
            -- Простой метод гравитации для ходьбы по вертикали
            workspace.Gravity = 0
            task.spawn(function()
                while wallWalkEnabled do
                    RunService.RenderStepped:Wait()
                    local root = character:FindFirstChild("HumanoidRootPart")
                    if root then
                        root.Velocity = root.Velocity + Vector3.new(0, 0.5, 0) -- Поддержка высоты
                    end
                end
                workspace.Gravity = 196.2 -- Возвращаем стандартную гравитацию
            end)
        else
            workspace.Gravity = 196.2
        end
    end
end)

print("[SCRIPT.BAha] Меню успешно запущено!")
