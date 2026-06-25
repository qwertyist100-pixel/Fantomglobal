-- ============================================================
-- FANTOM TSUM ESP - ЧИСТАЯ ВЕРСИЯ
-- Основан на твоём рабочем скрипте
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

-- ============================================================
--  ЗАГРУЗКА CLOTHINGCONFIG
-- ============================================================

local function FindClothingConfig()
    local config = Workspace:FindFirstChild("ClothingConfig") or 
                   ReplicatedStorage:FindFirstChild("ClothingConfig") or
                   game:FindFirstChild("ClothingConfig")
    return config
end

local ClothingConfig = FindClothingConfig()
if not ClothingConfig then
    warn("ClothingConfig не найден")
end

-- ============================================================
--  ЧТЕНИЕ ДАННЫХ ИЗ КОНФИГА
-- ============================================================

local RarityColors = {
    Common = Color3.fromRGB(180, 180, 180),
    Uncommon = Color3.fromRGB(50, 255, 50),
    Rare = Color3.fromRGB(0, 150, 255),
    Epic = Color3.fromRGB(170, 0, 255),
    Legendary = Color3.fromRGB(255, 200, 0)
}

local RarityNames = {
    Common = "Обычная",
    Uncommon = "Необычная",
    Rare = "Редкая",
    Epic = "Эпическая",
    Legendary = "Легендарная"
}

-- Все редкости включены по умолчанию
local EnabledRarities = {
    Common = true,
    Uncommon = true,
    Rare = true,
    Epic = true,
    Legendary = true
}

-- Кэш для быстрого доступа
local RarityCache = {}
local NameCache = {}

local function GetRarityFromConfig(meshName)
    if RarityCache[meshName] then return RarityCache[meshName] end
    
    if ClothingConfig then
        local rarities = ClothingConfig:FindFirstChild("RARITIES")
        if rarities then
            for rarityKey, rarityData in pairs(rarities) do
                if type(rarityData) == "table" then
                    -- Прямое совпадение по ключу
                    if rarityData[meshName] ~= nil then
                        RarityCache[meshName] = rarityKey
                        return rarityKey
                    end
                    -- Проверка в Items
                    if rarityData.Items and type(rarityData.Items) == "table" then
                        for _, item in pairs(rarityData.Items) do
                            if item == meshName then
                                RarityCache[meshName] = rarityKey
                                return rarityKey
                            end
                        end
                    end
                end
            end
        end
    end
    
    -- Fallback: по ключевым словам
    local lower = string.lower(meshName)
    if string.find(lower, "legend") or string.find(lower, "легенд") then
        RarityCache[meshName] = "Legendary"
        return "Legendary"
    elseif string.find(lower, "epic") or string.find(lower, "эпик") then
        RarityCache[meshName] = "Epic"
        return "Epic"
    elseif string.find(lower, "rare") or string.find(lower, "редк") then
        RarityCache[meshName] = "Rare"
        return "Rare"
    elseif string.find(lower, "uncommon") or string.find(lower, "необ") then
        RarityCache[meshName] = "Uncommon"
        return "Uncommon"
    else
        RarityCache[meshName] = "Common"
        return "Common"
    end
end

local function GetDisplayNameFromConfig(meshName, partName)
    if NameCache[meshName] then return NameCache[meshName] end
    if NameCache[partName] then return NameCache[partName] end
    
    if ClothingConfig then
        local shopItems = ClothingConfig:FindFirstChild("SHOP_ITEMS")
        if shopItems then
            for brand, brandData in pairs(shopItems) do
                if type(brandData) == "table" then
                    for itemName, itemData in pairs(brandData) do
                        if type(itemData) == "table" then
                            if itemData.MeshId == meshName then
                                NameCache[meshName] = itemName
                                return itemName
                            end
                            if itemData.Name == meshName or itemData.Name == partName then
                                NameCache[meshName] = itemName
                                return itemName
                            end
                        end
                    end
                end
            end
        end
    end
    
    -- Fallback: очищаем имя
    local clean = partName
    clean = string.gsub(clean, "%.%d+$", "")
    clean = string.gsub(clean, "^mesh_", "")
    clean = string.gsub(clean, "^Mesh_", "")
    if clean == "" then clean = "Одежда" end
    NameCache[meshName] = clean
    return clean
end

-- ============================================================
--  ФУНКЦИЯ ПОЛУЧЕНИЯ ИНФОРМАЦИИ О ПРЕДМЕТЕ
-- ============================================================

local function GetItemInfo(part)
    local name = part.Name
    local meshId = part.MeshId or name
    
    local rarityKey = GetRarityFromConfig(meshId)
    local displayName = GetDisplayNameFromConfig(meshId, name)
    
    return rarityKey, displayName
end

-- ============================================================
--  СОЗДАНИЕ ESP
-- ============================================================

local ESPObjects = {}
local ESPEnabled = false
local UpdateConnection = nil
local LastUpdate = 0
local UpdateInterval = 2

local function CreateESP(part)
    if not part or not part:IsA("MeshPart") then return end
    if ESPObjects[part] then return end
    
    -- Пропускаем игроков
    local parent = part.Parent
    if parent and parent:IsA("Model") and parent:FindFirstChild("Humanoid") then
        return
    end
    
    local rarityKey, displayName = GetItemInfo(part)
    if not EnabledRarities[rarityKey] then return end
    
    local color = RarityColors[rarityKey]
    local rarityName = RarityNames[rarityKey]
    
    local bill = Instance.new("BillboardGui")
    bill.Adornee = part
    bill.Size = UDim2.new(0, 220, 0, 40)
    bill.StudsOffset = Vector3.new(0, 2.5, 0)
    bill.AlwaysOnTop = true
    bill.MaxDistance = 9999
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundColor3 = Color3.new(0, 0, 0)
    frame.BackgroundTransparency = 0.35
    frame.BorderSizePixel = 2
    frame.BorderColor3 = color
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = frame
    
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0.6, 0)
    nameLabel.Position = UDim2.new(0, 0, 0, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = displayName
    nameLabel.TextColor3 = color
    nameLabel.TextScaled = true
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextStrokeTransparency = 0.2
    nameLabel.Parent = frame
    
    local rarityLabel = Instance.new("TextLabel")
    rarityLabel.Size = UDim2.new(1, 0, 0.3, 0)
    rarityLabel.Position = UDim2.new(0, 0, 0.65, 0)
    rarityLabel.BackgroundTransparency = 1
    rarityLabel.Text = rarityName
    rarityLabel.TextColor3 = color
    rarityLabel.TextScaled = true
    rarityLabel.Font = Enum.Font.Gotham
    rarityLabel.TextStrokeTransparency = 0.3
    rarityLabel.Parent = frame
    
    frame.Parent = bill
    bill.Parent = part
    ESPObjects[part] = bill
end

local function ClearESP()
    for _, bill in pairs(ESPObjects) do
        if bill then bill:Destroy() end
    end
    ESPObjects = {}
end

local function UpdateESP()
    if not ESPEnabled then
        ClearESP()
        return
    end
    
    for part, bill in pairs(ESPObjects) do
        if not part or not part.Parent then
            bill:Destroy()
            ESPObjects[part] = nil
        end
    end
    
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("MeshPart") and not ESPObjects[obj] then
            CreateESP(obj)
        end
    end
end

-- ============================================================
--  МЕНЮ (30% ЭКРАНА, КРАСИВОЕ, В COREGUI)
-- ============================================================

local gui = Instance.new("ScreenGui")
gui.Name = "FantomESP"
gui.ResetOnSpawn = false
gui.Parent = CoreGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 260, 0, 310)
main.Position = UDim2.new(0.5, -130, 0.5, -155)
main.BackgroundColor3 = Color3.new(0.08, 0.08, 0.2)
main.BackgroundTransparency = 0.1
main.BorderSizePixel = 2
main.BorderColor3 = Color3.new(0.4, 0.6, 1)
main.Active = true
main.Draggable = true
main.Parent = gui
local mc = Instance.new("UICorner")
mc.CornerRadius = UDim.new(0, 12)
mc.Parent = main

-- Заголовок
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0.12, 0)
title.Position = UDim2.new(0, 0, 0, 0)
title.BackgroundColor3 = Color3.new(0.15, 0.12, 0.35)
title.BackgroundTransparency = 0.1
title.Text = "FANTOM"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = main
local tc = Instance.new("UICorner")
tc.CornerRadius = UDim.new(0, 12)
tc.Parent = title

-- Кнопка скрыть
local hideBtn = Instance.new("TextButton")
hideBtn.Size = UDim2.new(0.14, 0, 0.6, 0)
hideBtn.Position = UDim2.new(0.74, 0, 0.2, 0)
hideBtn.BackgroundColor3 = Color3.new(0.4, 0.3, 0.8)
hideBtn.BackgroundTransparency = 0.1
hideBtn.Text = "−"
hideBtn.TextColor3 = Color3.new(1, 1, 1)
hideBtn.TextScaled = true
hideBtn.Font = Enum.Font.GothamBold
hideBtn.BorderSizePixel = 1
hideBtn.BorderColor3 = Color3.new(0.6, 0.4, 1)
hideBtn.Parent = title
local hc = Instance.new("UICorner")
hc.CornerRadius = UDim.new(0, 6)
hc.Parent = hideBtn

-- Кнопка закрыть
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0.14, 0, 0.6, 0)
closeBtn.Position = UDim2.new(0.86, 0, 0.2, 0)
closeBtn.BackgroundColor3 = Color3.new(0.6, 0.2, 0.2)
closeBtn.BackgroundTransparency = 0.1
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.new(1, 0.5, 0.5)
closeBtn.TextScaled = true
closeBtn.Font = Enum.Font.GothamBold
closeBtn.BorderSizePixel = 1
closeBtn.BorderColor3 = Color3.new(0.8, 0.4, 0.4)
closeBtn.Parent = title
local cc = Instance.new("UICorner")
cc.CornerRadius = UDim.new(0, 6)
cc.Parent = closeBtn

-- Статус
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, 0, 0.06, 0)
status.Position = UDim2.new(0, 0, 0.12, 0)
status.BackgroundColor3 = Color3.new(0.15, 0.15, 0.35)
status.BackgroundTransparency = 0.2
status.Text = "0"
status.TextColor3 = Color3.new(0.7, 0.9, 1)
status.TextScaled = true
status.Font = Enum.Font.Gotham
status.Parent = main

-- Контент
local content = Instance.new("Frame")
content.Size = UDim2.new(1, 0, 0.82, 0)
content.Position = UDim2.new(0, 0, 0.18, 0)
content.BackgroundTransparency = 1
content.Parent = main

-- Кнопка ESP
local espBtn = Instance.new("TextButton")
espBtn.Size = UDim2.new(0.92, 0, 0.12, 0)
espBtn.Position = UDim2.new(0.04, 0, 0.01, 0)
espBtn.BackgroundColor3 = Color3.new(0.25, 0.3, 0.6)
espBtn.BackgroundTransparency = 0.1
espBtn.Text = "ESP: ВЫКЛ"
espBtn.TextColor3 = Color3.new(1, 1, 1)
espBtn.TextScaled = true
espBtn.Font = Enum.Font.GothamBold
espBtn.BorderSizePixel = 2
espBtn.BorderColor3 = Color3.new(0.4, 0.6, 1)
espBtn.Parent = content
local ec = Instance.new("UICorner")
ec.CornerRadius = UDim.new(0, 8)
ec.Parent = espBtn

-- Все / Сброс
local allBtn = Instance.new("TextButton")
allBtn.Size = UDim2.new(0.44, 0, 0.09, 0)
allBtn.Position = UDim2.new(0.04, 0, 0.14, 0)
allBtn.BackgroundColor3 = Color3.new(0.2, 0.5, 0.2)
allBtn.BackgroundTransparency = 0.1
allBtn.Text = "ВСЕ"
allBtn.TextColor3 = Color3.new(0.8, 1, 0.8)
allBtn.TextScaled = true
allBtn.Font = Enum.Font.GothamBold
allBtn.BorderSizePixel = 1
allBtn.BorderColor3 = Color3.new(0.4, 0.8, 0.4)
allBtn.Parent = content
local ac = Instance.new("UICorner")
ac.CornerRadius = UDim.new(0, 8)
ac.Parent = allBtn

local resetBtn = Instance.new("TextButton")
resetBtn.Size = UDim2.new(0.44, 0, 0.09, 0)
resetBtn.Position = UDim2.new(0.52, 0, 0.14, 0)
resetBtn.BackgroundColor3 = Color3.new(0.5, 0.2, 0.2)
resetBtn.BackgroundTransparency = 0.1
resetBtn.Text = "СБРОС"
resetBtn.TextColor3 = Color3.new(1, 0.6, 0.6)
resetBtn.TextScaled = true
resetBtn.Font = Enum.Font.GothamBold
resetBtn.BorderSizePixel = 1
resetBtn.BorderColor3 = Color3.new(0.8, 0.4, 0.4)
resetBtn.Parent = content
local rsc = Instance.new("UICorner")
rsc.CornerRadius = UDim.new(0, 8)
rsc.Parent = resetBtn

-- Кнопки редкостей (все включены по умолчанию)
local rarityBtns = {}
local order = {"Common", "Uncommon", "Rare", "Epic", "Legendary"}
local yStart = 0.25
local yStep = 0.105

for i, key in ipairs(order) do
    local color = RarityColors[key]
    local name = RarityNames[key]
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.85, 0, 0.09, 0)
    btn.Position = UDim2.new(0.075, 0, yStart + (i-1) * yStep, 0)
    btn.BackgroundColor3 = color
    btn.BackgroundTransparency = 0.2
    btn.Text = "✅ " .. name
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamBold
    btn.BorderSizePixel = 1
    btn.BorderColor3 = color
    btn.Parent = content
    local bcorner = Instance.new("UICorner")
    bcorner.CornerRadius = UDim.new(0, 8)
    bcorner.Parent = btn
    rarityBtns[key] = btn

    btn.MouseButton1Click:Connect(function()
        EnabledRarities[key] = not EnabledRarities[key]
        local en = EnabledRarities[key]
        if en then
            btn.BackgroundColor3 = color
            btn.TextColor3 = Color3.new(1, 1, 1)
            btn.Text = "✅ " .. name
        else
            btn.BackgroundColor3 = Color3.new(0.3, 0.3, 0.4)
            btn.TextColor3 = Color3.new(0.7, 0.7, 0.7)
            btn.Text = "⬜ " .. name
        end
        if ESPEnabled then UpdateESP() end
    end)
end

-- ============================================================
--  ОБРАБОТЧИКИ
-- ============================================================

espBtn.MouseButton1Click:Connect(function()
    ESPEnabled = not ESPEnabled
    espBtn.Text = ESPEnabled and "ESP: ВКЛ" or "ESP: ВЫКЛ"
    espBtn.BorderColor3 = ESPEnabled and Color3.new(0, 1, 0.4) or Color3.new(0.4, 0.6, 1)
    if ESPEnabled then
        UpdateESP()
        if not UpdateConnection then
            UpdateConnection = RunService.Heartbeat:Connect(function()
                if ESPEnabled then
                    local now = tick()
                    if now - LastUpdate >= UpdateInterval then
                        LastUpdate = now
                        UpdateESP()
                        local count = 0
                        for _ in pairs(ESPObjects) do count = count + 1 end
                        status.Text = tostring(count)
                    end
                end
            end)
        end
    else
        ClearESP()
        status.Text = "0"
        if UpdateConnection then
            UpdateConnection:Disconnect()
            UpdateConnection = nil
        end
    end
end)

allBtn.MouseButton1Click:Connect(function()
    for key in pairs(EnabledRarities) do
        EnabledRarities[key] = true
    end
    for key, btn in pairs(rarityBtns) do
        btn.BackgroundColor3 = RarityColors[key]
        btn.TextColor3 = Color3.new(1, 1, 1)
        btn.Text = "✅ " .. RarityNames[key]
    end
    if ESPEnabled then UpdateESP() end
end)

resetBtn.MouseButton1Click:Connect(function()
    for key in pairs(EnabledRarities) do
        EnabledRarities[key] = false
    end
    for key, btn in pairs(rarityBtns) do
        btn.BackgroundColor3 = Color3.new(0.3, 0.3, 0.4)
        btn.TextColor3 = Color3.new(0.7, 0.7, 0.7)
        btn.Text = "⬜ " .. RarityNames[key]
    end
    if ESPEnabled then UpdateESP() end
end)

-- Скрыть/открыть
local hidden = false
hideBtn.MouseButton1Click:Connect(function()
    hidden = not hidden
    hideBtn.Text = hidden and "+" or "−"
    if hidden then
        content.Visible = false
        status.Visible = false
        title.Size = UDim2.new(1, 0, 1, 0)
        title.Text = "FANTOM"
        main.Size = UDim2.new(0, 180, 0, 35)
        main.Position = UDim2.new(0.5, -90, 0.5, -17)
    else
        content.Visible = true
        status.Visible = true
        title.Size = UDim2.new(1, 0, 0.12, 0)
        title.Text = "FANTOM"
        main.Size = UDim2.new(0, 260, 0, 310)
        main.Position = UDim2.new(0.5, -130, 0.5, -155)
    end
end)

closeBtn.MouseButton1Click:Connect(function()
    main.Visible = false
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Insert then
        main.Visible = not main.Visible
    end
end)

-- ============================================================
--  ЗАПУСК
-- ============================================================

task.wait(0.5)
UpdateESP()
main.Visible = true
print("FANTOM TSUM ESP ЗАПУЩЕН")
