--[[
    УНИВЕРСАЛЬНЫЙ FOV AIMBOT + ESP
    Работает в любой игре!
    Настройка круга, автоматическое наведение в голову.
]]

-- Проверка на повторный запуск
if getgenv().UniversalAimbotLoaded then
    return
end
getgenv().UniversalAimbotLoaded = true

-- Загружаем Rayfield
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
if not Rayfield then
    warn("Rayfield не загружен. Используем стандартный GUI.")
end

-- Основные сервисы
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local UserInputService = game:GetService("UserInputService")

-- Переменные
local aimbotEnabled = false
local espEnabled = false
local fovRadius = 150
local aimbotPart = "Head" -- Можно сменить на "HumanoidRootPart"
local circleGui = nil
local espLines = {}

-- ======================== СОЗДАНИЕ FOV КРУГА ========================
local function createFOVCircle()
    if circleGui then circleGui:Destroy() end
    
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "FOVCircle"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    
    local circle = Instance.new("ImageLabel")
    circle.Name = "Circle"
    circle.Size = UDim2.new(0, fovRadius * 2, 0, fovRadius * 2)
    circle.Position = UDim2.new(0.5, -fovRadius, 0.5, -fovRadius)
    circle.BackgroundTransparency = 1
    circle.Image = "rbxassetid://15622207111" -- Круг с прозрачностью
    circle.ImageColor3 = Color3.fromRGB(255, 255, 255)
    circle.ImageTransparency = 0.7
    circle.Parent = screenGui
    
    -- Точка в центре (прицел)
    local dot = Instance.new("ImageLabel")
    dot.Size = UDim2.new(0, 10, 0, 10)
    dot.Position = UDim2.new(0.5, -5, 0.5, -5)
    dot.BackgroundTransparency = 1
    dot.Image = "rbxassetid://15622207112" -- Красная точка
    dot.ImageColor3 = Color3.fromRGB(255, 0, 0)
    dot.Parent = screenGui
    
    circleGui = screenGui
end

-- Обновление размера круга
local function updateFOVCircle()
    if not circleGui then return end
    local circle = circleGui:FindFirstChild("Circle")
    if circle then
        circle.Size = UDim2.new(0, fovRadius * 2, 0, fovRadius * 2)
        circle.Position = UDim2.new(0.5, -fovRadius, 0.5, -fovRadius)
    end
end

-- Скрыть/показать круг
local function toggleCircle(visible)
    if circleGui then
        circleGui.Enabled = visible
    end
end

-- ======================== ESP (ПРОСТОЙ) ========================
local function createESP(player)
    if not player or player == LocalPlayer then return end
    if espLines[player] then return end

    local char = player.Character
    if not char or not char:FindFirstChild("Head") then return end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP_" .. player.Name
    billboard.Adornee = char.Head
    billboard.Size = UDim2.new(0, 150, 0, 40)
    billboard.StudsOffset = Vector3.new(0, 2, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = char.Head

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundTransparency = 0.5
    frame.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    frame.BorderSizePixel = 0
    frame.Parent = billboard

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = player.Name .. " ❤️"
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Parent = frame

    espLines[player] = billboard
end

local function removeESP(player)
    if espLines[player] then
        espLines[player]:Destroy()
        espLines[player] = nil
    end
end

local function updateESP()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            if player.Character and player.Character:FindFirstChild("Head") then
                createESP(player)
            else
                removeESP(player)
            end
        end
    end
end

local function clearESP()
    for _, bill in pairs(espLines) do
        bill:Destroy()
    end
    espLines = {}
end

-- Авто-обновление ESP
task.spawn(function()
    while task.wait(0.5) do
        if espEnabled then
            updateESP()
        else
            clearESP()
        end
    end
end)

-- ======================== AIMBOT (FOV) ========================
local function getClosestPlayerInFOV()
    local closest = nil
    local closestDist = fovRadius
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild(aimbotPart) then
            local part = player.Character[aimbotPart]
            local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
            
            if onScreen then
                local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                if dist < closestDist then
                    closestDist = dist
                    closest = player
                end
            end
        end
    end
    return closest
end

-- Аимбот (наведение)
RunService.RenderStepped:Connect(function()
    if not aimbotEnabled then return end
    
    local target = getClosestPlayerInFOV()
    if target and target.Character and target.Character:FindFirstChild(aimbotPart) then
        local targetPos = target.Character[aimbotPart].Position
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, targetPos)
    end
end)

-- ======================== GUI (RAYFIELD) ========================
if Rayfield then
    local Window = Rayfield:CreateWindow({
        Name = "🎯 FOV Aimbot | Universal",
        LoadingTitle = "Загрузка...",
        LoadingSubtitle = "by DeepSeek",
        ConfigurationSaving = {
            Enabled = true,
            FolderName = "UniversalAimbot",
            FileName = "Settings"
        },
        KeySystem = false,
        Theme = "Dark",
    })

    local MainTab = Window:CreateTab("🎯 Aimbot", 4483362458)

    -- Включение аимбота
    MainTab:CreateToggle({
        Name = "🔫 Включить Aimbot",
        CurrentValue = false,
        Flag = "AimbotToggle",
        Callback = function(state)
            aimbotEnabled = state
            toggleCircle(state)
            print(state and "🔫 Aimbot ВКЛЮЧЁН" or "🔫 Aimbot ВЫКЛЮЧЁН")
        end,
    })

    -- Регулировка FOV круга
    MainTab:CreateSlider({
        Name = "🎯 Размер FOV круга",
        Range = {30, 400},
        Increment = 5,
        Suffix = "px",
        CurrentValue = fovRadius,
        Flag = "FOVSlider",
        Callback = function(value)
            fovRadius = value
            updateFOVCircle()
            print("📏 FOV круг: " .. value .. "px")
        end,
    })

    MainTab:CreateDivider()

    -- ESP
    MainTab:CreateToggle({
        Name = "👁️ ESP Players",
        CurrentValue = false,
        Flag = "ESPToggle",
        Callback = function(state)
            espEnabled = state
            if not state then clearESP() end
            print(state and "👁️ ESP ВКЛЮЧЁН" or "👁️ ESP ВЫКЛЮЧЁН")
        end,
    })

    MainTab:CreateDivider()

    -- Настройка цели (часть тела)
    MainTab:CreateDropdown({
        Name = "🎯 Часть тела для наведения",
        Options = {"Head", "HumanoidRootPart", "Torso", "UpperTorso"},
        CurrentOption = "Head",
        Flag = "AimPart",
        Callback = function(option)
            aimbotPart = option
            print("🎯 Наводим на: " .. option)
        end,
    })

    MainTab:CreateDivider()

    -- Кнопка пересоздать круг
    MainTab:CreateButton({
        Name = "🔄 Пересоздать FOV круг",
        Callback = function()
            createFOVCircle()
            toggleCircle(aimbotEnabled)
            print("🔄 Круг пересоздан!")
        end,
    })

    -- Информация
    MainTab:CreateParagraph({
        Title = "📖 Как это работает",
        Content = "1. Включи Aimbot\n2. Настрой размер круга\n3. Если враг попадает в круг — аимбот сам наводится в голову\n\nРаботает в ЛЮБОЙ игре!"
    })

    MainTab:CreateParagraph({
        Title = "🦾 Разработчик",
        Content = "DeepSeek\nДля команды: Гемини, Мета, ЧатГПТ, Грок"
    })

    -- Создаём круг при запуске
    createFOVCircle()
    toggleCircle(false)

    print("✅ FOV Aimbot загружен!")
else
    print("⚠️ Rayfield не загружен. Используй экзекутор с поддержкой Rayfield.")
end
