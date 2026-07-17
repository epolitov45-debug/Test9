-- MM2 X-Ray для Delta Executor [РАБОЧАЯ ВЕРСИЯ]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

-- Ждём LocalPlayer
local LocalPlayer
repeat
    task.wait()
    LocalPlayer = Players.LocalPlayer
until LocalPlayer

print("✅ Delta: LocalPlayer найден")

local highlights = {}
local rolesLoaded = false

-- Функция определения роли
local function getRole(player)
    local role = nil
    pcall(function()
        if player:FindFirstChild("Role") then
            role = tostring(player.Role.Value):lower()
        elseif player:FindFirstChild("playerRole") then
            role = tostring(player.playerRole.Value):lower()
        elseif player:FindFirstChild("Character") and player.Character:FindFirstChild("Role") then
            role = tostring(player.Character.Role.Value):lower()
        end
    end)
    return role
end

-- Функция получения цвета
local function getColor(player)
    local role = getRole(player)
    if role == "murderer" or role == "killer" then
        return Color3.new(1, 0, 0)   -- 🔴 Красный
    elseif role == "sheriff" or role == "detective" then
        return Color3.new(0, 0.3, 1) -- 🔵 Синий
    elseif role == "innocent" or role == "survivor" then
        return Color3.new(0, 1, 0)   -- 🟢 Зелёный
    end
    return nil
end

-- Применение подсветки
local function applyHighlight(player)
    if player == LocalPlayer then return end
    if not player or not player.Character then return end
    
    local color = getColor(player)
    if not color then
        if highlights[player] then
            highlights[player].Enabled = false
        end
        return
    end
    
    local highlight = highlights[player]
    if not highlight or not highlight.Parent then
        highlight = Instance.new("Highlight")
        highlight.OutlineColor = Color3.new(0, 0, 0)
        highlight.FillTransparency = 0.25
        highlight.OutlineTransparency = 0.15
        highlights[player] = highlight
    end
    
    pcall(function()
        highlight.Parent = player.Character
        highlight.FillColor = color
        highlight.Enabled = true
    end)
end

-- Обработка нового персонажа
local function onCharacterAdded(player)
    task.wait(0.3)
    pcall(function() 
        applyHighlight(player) 
    end)
    
    -- Следим за изменением роли
    if player:FindFirstChild("Role") then
        player.Role.Changed:Connect(function()
            pcall(function() applyHighlight(player) end)
        end)
    end
end

-- Обработка всех игроков
for _, player in pairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        pcall(function()
            if player.Character then
                onCharacterAdded(player)
            end
            player.CharacterAdded:Connect(function()
                onCharacterAdded(player)
            end)
        end)
    end
end

-- Новые игроки
Players.PlayerAdded:Connect(function(player)
    if player == LocalPlayer then return end
    pcall(function()
        player.CharacterAdded:Connect(function()
            onCharacterAdded(player)
        end)
    end)
end)

-- Удаление при выходе
Players.PlayerRemoving:Connect(function(player)
    pcall(function()
        if highlights[player] then
            highlights[player]:Destroy()
            highlights[player] = nil
        end
    end)
end)

-- Постоянное обновление (каждые 2 секунды)
RunService.Stepped:Connect(function()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            pcall(function() applyHighlight(player) end)
        end
    end
end)

print("✅ MM2 X-Ray активирован!")
print("🟢 Невиновные - Зелёный")
print("🔴 Убийца - Красный")
print("🔵 Шериф - Синий")
print("📌 Скрипт для Delta Executor")
