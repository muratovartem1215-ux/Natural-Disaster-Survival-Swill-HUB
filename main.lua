-- SWILL ULTIMATE (FIXED RADIUS ДЛЯ КОЛЬЦА)
-- Телекинез работает как обычно, кольцо собирает блоки ТОЛЬКО в радиусе 60 студий

local player = game.Players.LocalPlayer
local mouse = player:GetMouse()
local workspace = game:GetService("Workspace")
local runService = game:GetService("RunService")
local userInput = game:GetService("UserInputService")

-- ============================================================
-- 1. GUI
-- ============================================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SWILL_GUI"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = player.PlayerGui

if not screenGui.Parent then
    screenGui.Parent = game:GetService("CoreGui")
end

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 320, 0, 500)
frame.Position = UDim2.new(0.5, -160, 0.5, -250)
frame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
frame.BackgroundTransparency = 0.15
frame.BorderSizePixel = 2
frame.BorderColor3 = Color3.fromRGB(0, 200, 255)
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.Position = UDim2.new(0, 0, 0, 5)
title.Text = "SWILL ULTIMATE"
title.TextColor3 = Color3.fromRGB(0, 200, 255)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.Parent = frame

local countLabel = Instance.new("TextLabel")
countLabel.Size = UDim2.new(1, 0, 0, 25)
countLabel.Position = UDim2.new(0, 0, 0, 38)
countLabel.Text = "Блоков: 0/6 | Кольцо: OFF"
countLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
countLabel.BackgroundTransparency = 1
countLabel.Font = Enum.Font.Gotham
countLabel.TextSize = 14
countLabel.Parent = frame

local function createButton(text, y, color, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 32)
    btn.Position = UDim2.new(0.05, 0, 0, y)
    btn.Text = text
    btn.BackgroundColor3 = color or Color3.fromRGB(50, 50, 80)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.Parent = frame
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = btn
    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- ============================================================
-- 2. ДАННЫЕ
-- ============================================================
local grabbedBlocks = {}
local ringBlocks = {}
local maxBlocks = 6
local distance = 15
local minDist = 3
local maxDist = 40
local ringActive = false
local ringRadius = 20 -- радиус кольца (размер)
local collectRadius = 60 -- РАДИУС СБОРА БЛОКОВ ДЛЯ КОЛЬЦА (НЕ ВСЯ КАРТА)

-- ============================================================
-- 3. ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ
-- ============================================================
local function isPlayerPart(part)
    if not part then return false end
    for _, plr in ipairs(game.Players:GetPlayers()) do
        if plr.Character and plr.Character:IsAncestorOf(part) then
            return true
        end
    end
    return false
end

local function setNoGravity(part)
    part.CustomPhysicalProperties = PhysicalProperties.new(0.0001, 0, 0, 0, 0)
end

local function resetPart(part)
    if part and part.Parent then
        part.Material = Enum.Material.Plastic
        part.Color = Color3.fromRGB(255,255,255)
        part.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, 0.5, 0.5, 0.5)
        part.Velocity = Vector3.new(0,0,0)
        part.RotVelocity = Vector3.new(0,0,0)
        part.CanCollide = true
        part.Transparency = 0
    end
end

local function updateCount()
    local ringStatus = ringActive and "ON" or "OFF"
    countLabel.Text = "Блоков: " .. #grabbedBlocks .. "/6 | Кольцо: " .. ringStatus
end

-- ============================================================
-- 4. ПОИСК БЛОКА
-- ============================================================
local function findBlock()
    local mousePos = mouse.Hit.Position
    local best = nil
    local bestDist = 60
    local grabbed = {}
    for _, b in ipairs(grabbedBlocks) do grabbed[b] = true end
    for _, r in ipairs(ringBlocks) do grabbed[r.part] = true end
    for _, part in ipairs(workspace:GetDescendants()) do
        if part:IsA("BasePart") and not part.Anchored and not isPlayerPart(part) and not grabbed[part] then
            local d = (part.Position - mousePos).Magnitude
            if d < bestDist then
                bestDist = d
                best = part
            end
        end
    end
    return best
end

-- ============================================================
-- 5. ТЕЛЕКИНЕЗ
-- ============================================================
local function grabBlock(part)
    if #grabbedBlocks >= maxBlocks then
        print("[SWILL] Максимум блоков!")
        return
    end
    if ringActive then
        print("[SWILL] Сначала отключи кольцо!")
        return
    end
    part.Material = Enum.Material.Neon
    part.Color = Color3.fromRGB(255, 140, 0)
    setNoGravity(part)
    part.Velocity = Vector3.new(0,0,0)
    part.RotVelocity = Vector3.new(0,0,0)
    part.CanCollide = true
    table.insert(grabbedBlocks, part)
    updateCount()
    print("[SWILL] Блок #" .. #grabbedBlocks .. " захвачен")
end

local function releaseAll()
    if ringActive then
        print("[SWILL] Сначала отключи кольцо!")
        return
    end
    for _, part in ipairs(grabbedBlocks) do
        resetPart(part)
    end
    grabbedBlocks = {}
    updateCount()
    print("[SWILL] Всё отпущено")
end

-- ============================================================
-- 6. КОЛЬЦО (СБОР ТОЛЬКО В РАДИУСЕ 60 СТУДИЙ)
-- ============================================================
local function toggleRing()
    ringActive = not ringActive
    
    if ringActive then
        local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then
            print("[SWILL] Нет HumanoidRootPart")
            ringActive = false
            return
        end
        
        local playerPos = hrp.Position
        local collected = {}
        
        -- Собираем Unanchored блоки ТОЛЬКО В РАДИУСЕ collectRadius
        for _, part in ipairs(workspace:GetDescendants()) do
            if part:IsA("BasePart") and not part.Anchored and not isPlayerPart(part) then
                local dist = (part.Position - playerPos).Magnitude
                if dist < collectRadius then -- ОГРАНИЧЕНИЕ РАДИУСА
                    local alreadyGrabbed = false
                    for _, b in ipairs(grabbedBlocks) do
                        if b == part then
                            alreadyGrabbed = true
                            break
                        end
                    end
                    if not alreadyGrabbed then
                        table.insert(collected, part)
                    end
                end
            end
        end
        
        if #collected == 0 then
            print("[SWILL] Нет блоков в радиусе " .. collectRadius .. " студий")
            ringActive = false
            updateCount()
            return
        end
        
        for _, data in ipairs(ringBlocks) do
            resetPart(data.part)
        end
        ringBlocks = {}
        
        local count = #collected
        for i, part in ipairs(collected) do
            local angle = (i / count) * math.pi * 2
            local radius = 20 + math.random(-2, 2)
            local height = 3 + math.random(-1, 1)
            local x = math.cos(angle) * radius
            local z = math.sin(angle) * radius
            local targetPos = playerPos + Vector3.new(x, height, z)
            
            part.CFrame = CFrame.new(targetPos)
            part.Velocity = Vector3.new(0,0,0)
            part.RotVelocity = Vector3.new(0,0,0)
            part.Material = Enum.Material.Neon
            part.Color = Color3.fromRGB(255, 0, 0)
            setNoGravity(part)
            part.CanCollide = true
            part.Transparency = 0.1
            
            table.insert(ringBlocks, {
                part = part,
                angle = angle,
                speed = 3.5 + math.random(-0.5, 0.5),
                radius = radius,
                height = height,
                startTime = tick()
            })
        end
        
        print("[SWILL] 💀 КОЛЬЦО АКТИВИРОВАНО! (" .. #ringBlocks .. " блоков в радиусе " .. collectRadius .. ")")
    else
        for _, data in ipairs(ringBlocks) do
            resetPart(data.part)
        end
        ringBlocks = {}
        print("[SWILL] КОЛЬЦО ВЫКЛЮЧЕНО")
    end
    
    updateCount()
end

-- ============================================================
-- 7. КНОПКИ GUI
-- ============================================================
createButton("ЗАХВАТИТЬ БЛОК (ЛКМ)", 70, Color3.fromRGB(0, 150, 200), function()
    if ringActive then print("[SWILL] Сначала отключи кольцо!") return end
    if #grabbedBlocks >= maxBlocks then return end
    local part = findBlock()
    if part then grabBlock(part) else print("[SWILL] Нет блока под курсором") end
end)

createButton("ПРИБЛИЗИТЬ (J)", 106, Color3.fromRGB(0, 200, 100), function()
    if not ringActive then distance = math.max(minDist, distance - 2) end
end)

createButton("ОТДАЛИТЬ (U)", 142, Color3.fromRGB(200, 200, 0), function()
    if not ringActive then distance = math.min(maxDist, distance + 2) end
end)

createButton("ОТПУСТИТЬ ВСЁ", 178, Color3.fromRGB(200, 50, 50), function()
    releaseAll()
end)

createButton("💀 КОЛЬЦО (X)", 214, Color3.fromRGB(255, 0, 0), function()
    toggleRing()
end)

createButton("УДАЛИТЬ ПОСЛЕДНИЙ БЛОК", 250, Color3.fromRGB(150, 0, 150), function()
    if ringActive then print("[SWILL] Сначала отключи кольцо!") return end
    if #grabbedBlocks > 0 then
        local part = grabbedBlocks[#grabbedBlocks]
        resetPart(part)
        table.remove(grabbedBlocks)
        updateCount()
    end
end)

createButton("ОТКЛЮЧИТЬ КОЛЬЦО", 286, Color3.fromRGB(100, 100, 100), function()
    if ringActive then toggleRing() else print("[SWILL] Кольцо и так выключено") end
end)

-- ============================================================
-- 8. УПРАВЛЕНИЕ
-- ============================================================
mouse.Button1Down:Connect(function()
    if ringActive then return end
    if #grabbedBlocks >= maxBlocks then return end
    local part = findBlock()
    if part then grabBlock(part) end
end)

userInput.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.J then
        if not ringActive then distance = math.max(minDist, distance - 2) end
    end
    if input.KeyCode == Enum.KeyCode.U then
        if not ringActive then distance = math.min(maxDist, distance + 2) end
    end
    if input.KeyCode == Enum.KeyCode.X then
        toggleRing()
    end
end)

-- ============================================================
-- 9. ДВИЖЕНИЕ
-- ============================================================
runService.RenderStepped:Connect(function()
    -- КОЛЬЦО
    if ringActive and #ringBlocks > 0 then
        local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then
            toggleRing()
            return
        end
        
        local center = hrp.Position
        local time = tick()
        
        for _, data in ipairs(ringBlocks) do
            local part = data.part
            if part and part.Parent then
                local currentAngle = data.angle + time * data.speed * 0.5
                local radius = data.radius
                local height = data.height
                local x = math.cos(currentAngle) * radius
                local z = math.sin(currentAngle) * radius
                local targetPos = center + Vector3.new(x, height, z)
                
                part.Velocity = (targetPos - part.Position) * 25
                part.RotVelocity = Vector3.new(0, 20, 0)
                setNoGravity(part)
                
                local pulse = (math.sin(time * 3 + data.angle) + 1) / 2
                local intensity = 0.3 + pulse * 0.7
                part.Color = Color3.new(1, 0.1 * intensity, 0.1 * intensity)
                part.Transparency = 0.1 + (1 - pulse) * 0.2
                part.Material = Enum.Material.Neon
            end
        end
        return
    end
    
    -- ТЕЛЕКИНЕЗ
    if #grabbedBlocks == 0 then return end
    if not player.Character then return end
    local hrp = player.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    
    local mousePos = mouse.Hit.Position
    local playerPos = hrp.Position
    local dir = (mousePos - playerPos).Unit
    local base = playerPos + dir * distance
    base = Vector3.new(base.X, base.Y + 2, base.Z)
    
    for i, part in ipairs(grabbedBlocks) do
        if part and part.Parent then
            local targetPos = base + Vector3.new(math.cos((i-1) * 1.047) * 3.5, 0, math.sin((i-1) * 1.047) * 3.5)
            local currentPos = part.Position
            local newPos = currentPos:Lerp(targetPos, 0.35)
            part.Velocity = (newPos - currentPos) * 30
            part.RotVelocity = Vector3.new(0,0,0)
            setNoGravity(part)
        end
    end
end)

print("[SWILL] ULTIMATE LOADED! (Радиус сбора для кольца: " .. collectRadius .. " студий)")
print("[SWILL] ЛКМ - захват блока | J/U - зум | X - КОЛЬЦО")
