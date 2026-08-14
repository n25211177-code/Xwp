--// Touch Fling - Visual Only (Final)
--// Ragdoll Engine | Place ID: 5683833663

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

-- // НАСТРОЙКИ
local Settings = {
    Enabled = false,
    FlingPower = 200
}

-- // GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TouchFlingVisual"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local Button = Instance.new("TextButton")
Button.Size = UDim2.fromOffset(130, 35)
Button.Position = UDim2.new(1, -140, 0.5, -17)
Button.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
Button.Text = "FLING: OFF"
Button.TextColor3 = Color3.fromRGB(255, 255, 255)
Button.Font = Enum.Font.GothamBold
Button.TextSize = 13
Button.AutoButtonColor = false
Button.Parent = ScreenGui

Instance.new("UICorner", Button).CornerRadius = UDim.new(0, 8)

local function updateButton()
    if Settings.Enabled then
        Button.Text = "FLING: ON"
        Button.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
    else
        Button.Text = "FLING: OFF"
        Button.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    end
end

Button.MouseButton1Click:Connect(function()
    Settings.Enabled = not Settings.Enabled
    updateButton()
end)

-- // ВИЗУАЛЬНЫЙ ФЛИНГ
local function visualFling(target)
    -- Ищем корневую часть цели
    local targetRoot = target:FindFirstChild("HumanoidRootPart")
        or target:FindFirstChild("Torso")
        or target:FindFirstChild("UpperTorso")
        or target:FindFirstChild("Head")

    if not targetRoot then
        -- Если нет корня, берём первую BasePart
        for _, child in ipairs(target:GetChildren()) do
            if child:IsA("BasePart") then
                targetRoot = child
                break
            end
        end
    end

    if not targetRoot then return end

    -- Корень игрока
    local playerRoot = LocalPlayer.Character
        and (LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            or LocalPlayer.Character:FindFirstChild("Torso")
            or LocalPlayer.Character:FindFirstChild("Head"))

    if not playerRoot then return end

    local direction = (targetRoot.Position - playerRoot.Position).Unit
    if direction.Magnitude == 0 then
        direction = Vector3.new(0, 1, 0)
    end

    -- Клонируем модель цели для визуального полёта
    local clone = target:Clone()
    clone.Name = "FlingClone"

    -- Делаем все части клона невидимыми для физики
    for _, part in ipairs(clone:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Anchored = true
            part.CanCollide = false
            part.Transparency = 0.5
        end
    end

    clone.Parent = workspace

    -- Получаем клон корня для анимации
    local cloneRoot = clone:FindFirstChild("HumanoidRootPart")
        or clone:FindFirstChild("Torso")
        or clone:FindFirstChild("UpperTorso")
        or clone:FindFirstChild("Head")

    if not cloneRoot then
        -- Ищем первую часть в клоне
        for _, part in ipairs(clone:GetDescendants()) do
            if part:IsA("BasePart") then
                cloneRoot = part
                break
            end
        end
    end

    if not cloneRoot then
        clone:Destroy()
        return
    end

    -- Анимация полёта
    spawn(function()
        local startCFrame = clone:GetPrimaryPartCFrame() or cloneRoot.CFrame
        local velocity = direction * Settings.FlingPower
        local spinDirection = Vector3.new(math.random(-1, 1), math.random(-1, 1), math.random(-1, 1)).Unit

        for t = 0, 1, 0.03 do
            if not clone.Parent then break end

            local time = t * 1.2
            local newPos = startCFrame.Position
                + velocity * time
                + Vector3.new(0, workspace.Gravity * time * time * 0.5, 0)

            local newCFrame = CFrame.new(newPos)
                * CFrame.Angles(
                    math.rad(720 * t),
                    math.rad(720 * t),
                    math.rad(720 * t)
                )

            clone:SetPrimaryPartCFrame(newCFrame)

            -- Постепенное исчезновение
            for _, part in ipairs(clone:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.Transparency = 0.5 + (t * 0.5)
                end
            end

            task.wait()
        end

        clone:Destroy()
    end)
end

-- // КУЛДАУН
local lastTouch = 0
local COOLDOWN = 0.3

-- // ОБРАБОТКА КАСАНИЙ
local touchConnection

local function enableTouch()
    if touchConnection then
        touchConnection:Disconnect()
    end

    local character = LocalPlayer.Character
    if not character then return end

    local playerRoot = character:FindFirstChild("HumanoidRootPart")
        or character:FindFirstChild("Torso")
        or character:FindFirstChild("Head")

    if not playerRoot then return end

    touchConnection = playerRoot.Touched:Connect(function(hit)
        if not Settings.Enabled then return end

        -- Кулдаун
        local now = tick()
        if now - lastTouch < COOLDOWN then return end
        lastTouch = now

        local target = hit.Parent
        if not target then return end
        if target == character then return end

        if target:IsA("Model") then
            visualFling(target)
        end
    end)
end

-- // ПОДКЛЮЧЕНИЕ ПРИ ПОЯВЛЕНИИ ПЕРСОНАЖА
LocalPlayer.CharacterAdded:Connect(function(character)
    task.wait(0.5)
    enableTouch()
end)

if LocalPlayer.Character then
    task.wait(0.5)
    enableTouch()
end

-- // RightShift
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        Settings.Enabled = not Settings.Enabled
        updateButton()
    end
end)

print("Touch Fling Visual Final - Loaded")
