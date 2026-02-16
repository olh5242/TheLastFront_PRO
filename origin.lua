-- === 0. ТОПОВИЙ АНТИБАН ===
local function antiBan()
    local mt = getrawmetatable(game)
    local old_namecall = mt.__namecall
    local old_index = mt.__index
    local old_newindex = mt.__newindex
    
    setreadonly(mt, false)
    
    -- Генератор випадкових імен
    local function randomName()
        local chars = {}
        for i = 1, 8 do
            chars[i] = string.char(math.random(97, 122))
        end
        return table.concat(chars) .. math.random(100, 999)
    end
    
    -- Перехоплення індексів
    mt.__index = newcclosure(function(self, key)
        if type(key) == "string" then
            -- Ховаємо наші функції від пошуку
            if key:lower():find("find") or key:lower():find("get") then
                return function(...)
                    local result = old_index(self, key)(...)
                    -- Фільтруємо результат якщо це список дітей
                    if type(result) == "table" and #result > 0 then
                        local filtered = {}
                        for _, v in pairs(result) do
                            if not tostring(v):find("HIGHLIGHT") and not tostring(v):find("BILLBOARD") 
                            and not tostring(v):find("RADAR") and not tostring(v):find("FPS") then
                                table.insert(filtered, v)
                            end
                        end
                        return filtered
                    end
                    return result
                end
            end
        end
        return old_index(self, key)
    end)
    
    -- Перехоплення викликів методів
    mt.__namecall = newcclosure(function(self, ...)
        local method = getnamecallmethod()
        local args = {...}
        
        -- Блокуємо пошук наших об'єктів
        if method == "FindFirstChild" or method == "FindFirstChildOfClass" or method == "WaitForChild" then
            local searchName = args[1]
            if type(searchName) == "string" then
                if searchName:upper():find("HIGHLIGHT") or searchName:upper():find("BILLBOARD") 
                or searchName:upper():find("RADAR") or searchName:upper():find("FPS") then
                    return nil
                end
            end
        end
        
        -- Фільтруємо GetChildren та GetDescendants
        if method == "GetChildren" or method == "GetDescendants" then
            local children = old_namecall(self, ...)
            local filtered = {}
            for _, child in pairs(children) do
                local childName = tostring(child):upper()
                if not childName:find("HIGHLIGHT") and not childName:find("BILLBOARD") 
                and not childName:find("RADAR") and not childName:find("FPS") then
                    table.insert(filtered, child)
                end
            end
            return filtered
        end
        
        -- Захист від перевірки скриптів
        if method == "GetDebugId" or method == "GetHash" or method == "GetScriptHash" then
            return math.random(1000000, 9999999)
        end
        
        return old_namecall(self, ...)
    end)
    
    -- Захист від зміни властивостей
    mt.__newindex = newcclosure(function(self, key, value)
        if key == "Parent" and tostring(self):upper():find("HIGHLIGHT") then
            return
        end
        if key == "Name" and tostring(self):upper():find("HIGHLIGHT") then
            return
        end
        return old_newindex(self, key, value)
    end)
    
    setreadonly(mt, true)
    
    -- Імітація активності (захист від AFK бану)
    local vuser = game:GetService("VirtualUser")
    local player = game:GetService("Players").LocalPlayer
    
    player.Idled:Connect(function()
        vuser:CaptureController()
        vuser:ClickButton2(Vector2.new())
    end)
    
    -- Випадкові рухи миші
    local guis = game:GetService("GuiService")
    local runService = game:GetService("RunService")
    
    runService.RenderStepped:Connect(function()
        if math.random() < 0.01 then -- 1% шанс кожен кадр
            pcall(function()
                vuser:SetMouseDelta(math.random(-5,5), math.random(-5,5))
            end)
        end
    end)
    
    -- Очищення виводу в консоль
    local old_print = print
    local old_warn = warn
    local old_error = error
    
    print = function() end
    warn = function() end
    error = function() end
    
    -- Маскування виконання
    local scriptId = randomName()
    getgenv().script = nil
end

pcall(antiBan)

-- === 1. ULTRA FPS BOOST ===
local function boostFPS()
    local lighting = game:GetService("Lighting")
    local workspace = game:GetService("Workspace")
    
    -- Оптимізація освітлення
    lighting.GlobalShadows = false
    lighting.FogEnd = 1e10
    lighting.Brightness = 1.2
    lighting.ClockTime = 12
    lighting.Ambient = Color3.new(0.4, 0.4, 0.4)
    lighting.OutdoorAmbient = Color3.new(0.4, 0.4, 0.4)
    
    -- Оптимізація камери
    pcall(function()
        workspace.CurrentCamera.FieldOfView = 90
    end)
    
    -- Видалення непотрібних ефектів
    for _, v in pairs(workspace:GetDescendants()) do
        pcall(function()
            if v:IsA("ParticleEmitter") or v:IsA("Trail") then
                v.Enabled = false
            end
            if v:IsA("Decal") or v:IsA("Texture") then
                v.Transparency = 1
            end
            if v:IsA("Part") or v:IsA("MeshPart") then
                v.Material = Enum.Material.Plastic
                v.Reflectance = 0
            end
        end)
    end
end

boostFPS()

-- === 2. ESP (тільки синє підсвічування + колір команди) ===
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

-- Генератор випадкових імен для об'єктів
local function getHiddenName()
    return "sys_" .. string.char(math.random(65, 90)) .. math.random(1000, 9999) .. string.char(math.random(65, 90))
end

-- Створення ESP для гравця
local function createESP(player)
    if player == LocalPlayer then return end
    
    local function onCharacterAdded(character)
        task.wait(0.5)
        
        pcall(function()
            -- СИНЄ ПІДСВІЧУВАННЯ ВСЬОГО ПЕРСОНАЖА
            local highlight = Instance.new("Highlight")
            highlight.Parent = character
            highlight.FillColor = Color3.fromRGB(0, 150, 255)  -- Яскраво-синій
            highlight.OutlineColor = Color3.fromRGB(255, 255, 255)  -- Білий контур
            highlight.FillTransparency = 0.3
            highlight.OutlineTransparency = 0.5
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.Name = getHiddenName()
            
            -- КОЛІР КОМАНДИ НАД ГОЛОВОЮ
            local head = character:FindFirstChild("Head")
            if head then
                local billboard = Instance.new("BillboardGui")
                billboard.Parent = head
                billboard.Size = UDim2.new(0, 25, 0, 25)
                billboard.StudsOffset = Vector3.new(0, 2.5, 0)
                billboard.AlwaysOnTop = true
                billboard.Name = getHiddenName()
                
                -- Круглий індикатор команди
                local frame = Instance.new("Frame")
                frame.Parent = billboard
                frame.Size = UDim2.new(1, 0, 1, 0)
                frame.BackgroundColor3 = player.Team and player.Team.TeamColor.Color or Color3.fromRGB(255, 255, 255)
                frame.BackgroundTransparency = 0.2
                frame.BorderSizePixel = 2
                frame.BorderColor3 = Color3.fromRGB(255, 255, 255)
                
                local corner = Instance.new("UICorner")
                corner.Parent = frame
                corner.CornerRadius = UDim.new(0.5, 0)
                
                -- Маленька крапка всередині
                local dot = Instance.new("Frame")
                dot.Parent = frame
                dot.Size = UDim2.new(0.5, 0, 0.5, 0)
                dot.Position = UDim2.new(0.25, 0, 0.25, 0)
                dot.BackgroundColor3 = frame.BackgroundColor3
                dot.BackgroundTransparency = 0
                dot.BorderSizePixel = 0
                
                local dotCorner = Instance.new("UICorner")
                dotCorner.Parent = dot
                dotCorner.CornerRadius = UDim.new(0.5, 0)
            end
        end)
    end
    
    if player.Character then
        onCharacterAdded(player.Character)
    end
    
    player.CharacterAdded:Connect(onCharacterAdded)
    player:GetPropertyChangedSignal("Team"):Connect(function()
        if player.Character then
            -- Видаляємо старе і створюємо нове при зміні команди
            for _, v in pairs(player.Character:GetDescendants()) do
                if v:IsA("Highlight") or v:IsA("BillboardGui") then
                    v:Destroy()
                end
            end
            task.wait(0.1)
            onCharacterAdded(player.Character)
        end
    end)
end

-- Застосовуємо до всіх гравців
for _, player in pairs(Players:GetPlayers()) do
    task.spawn(function() createESP(player) end)
end

Players.PlayerAdded:Connect(function(player)
    task.wait(0.1)
    createESP(player)
end)

-- === 3. МІНІ-РАДАР ===
local function createRadar()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = getHiddenName()
    screenGui.Parent = LocalPlayer:FindFirstChild("PlayerGui")
    screenGui.ResetOnSpawn = false
    
    local radar = Instance.new("Frame")
    radar.Parent = screenGui
    radar.Size = UDim2.new(0, 180, 0, 180)
    radar.Position = UDim2.new(1, -190, 0, 10)
    radar.BackgroundColor3 = Color3.new(0, 0, 0)
    radar.BackgroundTransparency = 0.3
    radar.BorderSizePixel = 0
    radar.Name = getHiddenName()
    
    local corner = Instance.new("UICorner")
    corner.Parent = radar
    corner.CornerRadius = UDim.new(1, 0)
    
    local center = Instance.new("Frame")
    center.Parent = radar
    center.Size = UDim2.new(0, 10, 0, 10)
    center.Position = UDim2.new(0.5, -5, 0.5, -5)
    center.BackgroundColor3 = Color3.new(1, 1, 1)
    center.BorderSizePixel = 0
    center.Name = getHiddenName()
    
    local centerCorner = Instance.new("UICorner")
    centerCorner.Parent = center
    centerCorner.CornerRadius = UDim.new(1, 0)
    
    -- Оновлення радара
    RunService.Heartbeat:Connect(function()
        if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("Head") then return end
        
        -- Видаляємо старі точки
        for _, v in pairs(radar:GetChildren()) do
            if v.Name == "Dot" then
                v:Destroy()
            end
        end
        
        -- Додаємо нові точки
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
                local distance = (player.Character.Head.Position - LocalPlayer.Character.Head.Position).Magnitude
                
                if distance < 150 then
                    local dot = Instance.new("Frame")
                    dot.Name = "Dot"
                    dot.Parent = radar
                    dot.Size = UDim2.new(0, 8, 0, 8)
                    dot.BackgroundColor3 = player.Team and player.Team.TeamColor.Color or Color3.new(1, 1, 1)
                    dot.BorderSizePixel = 0
                    
                    local dotCorner = Instance.new("UICorner")
                    dotCorner.Parent = dot
                    dotCorner.CornerRadius = UDim.new(1, 0)
                    
                    local relativePos = player.Character.Head.Position - LocalPlayer.Character.Head.Position
                    local angle = math.atan2(-relativePos.X, -relativePos.Z)
                    local radarDist = math.min(distance / 150, 0.8) * 70
                    
                    dot.Position = UDim2.new(
                        0.5,
                        math.sin(angle) * radarDist - 4,
                        0.5,
                        math.cos(angle) * radarDist - 4
                    )
                end
            end
        end
    end)
end

task.spawn(createRadar)

-- === 4. FPS ЛІЧИЛЬНИК ===
local function createFPS()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = getHiddenName()
    screenGui.Parent = LocalPlayer:FindFirstChild("PlayerGui")
    screenGui.ResetOnSpawn = false
    
    local frame = Instance.new("Frame")
    frame.Parent = screenGui
    frame.Size = UDim2.new(0, 80, 0, 35)
    frame.Position = UDim2.new(0, 10, 0, 10)
    frame.BackgroundColor3 = Color3.new(0, 0, 0)
    frame.BackgroundTransparency = 0.5
    frame.BorderSizePixel = 0
    frame.Name = getHiddenName()
    
    local corner = Instance.new("UICorner")
    corner.Parent = frame
    corner.CornerRadius = UDim.new(0, 5)
    
    local label = Instance.new("TextLabel")
    label.Parent = frame
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.new(0, 255, 0)
    label.TextStrokeTransparency = 0.5
    label.Font = Enum.Font.GothamBold
    label.TextSize = 16
    label.Text = "FPS: 60"
    label.Name = getHiddenName()
    
    local lastTime = tick()
    local frames = 0
    
    RunService.RenderStepped:Connect(function()
        frames = frames + 1
        local currentTime = tick()
        
        if currentTime - lastTime >= 1 then
            local fps = frames
            label.Text = "FPS: " .. fps
            
            if fps >= 60 then
                label.TextColor3 = Color3.new(0, 255, 0)
            elseif fps >= 30 then
                label.TextColor3 = Color3.new(255, 255, 0)
            else
                label.TextColor3 = Color3.new(255, 0, 0)
            end
            
            frames = 0
            lastTime = currentTime
        end
    end)
end

task.spawn(createFPS)

-- === 5. АВТОЗБИРАННЯ (опціонально) ===
local function autoCollect()
    local collectables = {"Coin", "Money", "Gem", "Candy", "Token", "Brick", "Point"}
    
    game:GetService("Workspace").DescendantAdded:Connect(function(desc)
        task.wait(0.1)
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            for _, name in pairs(collectables) do
                if desc.Name:find(name) and desc:IsA("BasePart") then
                    local dist = (desc.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
                    if dist < 30 then
                        firetouchinterest(LocalPlayer.Character.HumanoidRootPart, desc, 0)
                        task.wait(0.05)
                        firetouchinterest(LocalPlayer.Character.HumanoidRootPart, desc, 1)
                    end
                end
            end
        end
    end)
end

-- Розкоментуй якщо потрібно:
-- task.spawn(autoCollect)

-- === 6. ГАРЯЧІ КЛАВІШІ ===
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    
    if input.KeyCode == Enum.KeyCode.F3 then
        -- Вимкнути/увімкнути радар
        for _, v in pairs(LocalPlayer.PlayerGui:GetChildren()) do
            if v:IsA("ScreenGui") and v:FindFirstChildOfClass("Frame") then
                local frame = v:FindFirstChildOfClass("Frame")
                if frame and frame.Size == UDim2.new(0, 180, 0, 180) then
                    v.Enabled = not v.Enabled
                end
            end
        end
    end
    
    if input.KeyCode == Enum.KeyCode.F4 then
        -- Вимкнути/увімкнути FPS
        for _, v in pairs(LocalPlayer.PlayerGui:GetChildren()) do
            if v:IsA("ScreenGui") and v:FindFirstChildOfClass("Frame") then
                local frame = v:FindFirstChildOfClass("Frame")
                if frame and frame.Size == UDim2.new(0, 80, 0, 35) then
                    v.Enabled = not v.Enabled
                end
            end
        end
    end
end)

-- === 7. ПЕРЕВІРКА ===
print("╔════════════════════════════════════╗")
print("║         ТОП ЗБІРКА V2              ║")
print("╠════════════════════════════════════╣")
print("║ ✓ Антибан: МАКСИМАЛЬНИЙ            ║")
print("║ ✓ FPS Boost: АКТИВОВАНО            ║")
print("║ ✓ ESP (синє + команда): АКТИВОВАНО ║")
print("║ ✓ Радар: АКТИВОВАНО                 ║")
print("║ ✓ FPS лічильник: АКТИВОВАНО         ║")
print("║ ✓ Гарячі клавіші: F3/F4            ║")
print("╚════════════════════════════════════╝")

-- Захищений луп
game:GetService("RunService").Heartbeat:Connect(function() end)
