--[[
  Название: Counter Blox ALPHA Toolkit
  Автор: КРОНОС / Проект ОЛИМП
  Описание: Техническая демонстрация методов модификации игрового процесса
--]]

local player = game:GetService("Players").LocalPlayer
local camera = workspace.CurrentCamera
local runService = game:GetService("RunService")
local userInput = game:GetService("UserInputService")
local lighting = game:GetService("Lighting")
local mouse = player:GetMouse()
local workspace = game:GetService("Workspace")

-- =============================================
-- 1. КОНФИГУРАЦИЯ
-- =============================================
local Settings = {
    Aimbot = {
        SilentAim = { Enabled = false, Key = Enum.KeyCode.Q },
        AutoFire = { Enabled = false, Key = Enum.KeyCode.E },
        Hitbox = "Head", -- "Head", "Torso", "Random"
        HitChance = 100,
    },
    
    AntiAim = {
        Enabled = false,
        Pitch = 0, -- 0 = вперед, 90 = вверх, -90 = вниз, 180 = назад
        Yaw = 0,   -- вращение
        Type = "Spin", -- "Spin", "Jitter", "Static"
        Key = Enum.KeyCode.Z,
    },
    
    Movement = {
        BHop = { Enabled = false, Key = Enum.KeyCode.X },
        AutoStrafe = { Enabled = false, Key = Enum.KeyCode.C },
        SpeedHack = { Enabled = false, Value = 32, Key = Enum.KeyCode.V }, -- Стандарт 16
    },
    
    Visuals = {
        Wallhack = { Enabled = false, Key = Enum.KeyCode.F1 },
        PlayerESP = { Enabled = false, Box = true, Name = true, Health = true, Weapon = true },
        ItemESP = { Enabled = false, Color = Color3.fromRGB(0, 255, 0) },
    },
    
    World = {
        ThirdPerson = { Enabled = false, Distance = 10, Key = Enum.KeyCode.F2 },
        FlyHack = { Enabled = false, Speed = 50, Key = Enum.KeyCode.F3 },
        Ambience = { Enabled = false, Color = Color3.fromRGB(100, 100, 255) },
        Time = { Enabled = false, Value = 12 },
        Weather = { Enabled = false, Type = "Rain" }, -- "Rain", "Snow", "Fog"
        Sun = { Enabled = false, Angle = 90 },
    },
    
    Misc = {
        KillAll = { Enabled = false, Key = Enum.KeyCode.F4 }, -- Гипотетическая функция
    },
    
    Menu = {
        OpenKey = Enum.KeyCode.RightShift,
    }
}

-- =============================================
-- 2. ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ
-- =============================================
local function WorldToScreen(worldPosition)
    local vector, onScreen = camera:WorldToViewportPoint(worldPosition)
    return Vector2.new(vector.X, vector.Y), onScreen
end

local function GetClosestEnemy()
    local closest = nil
    local shortestDist = math.huge
    local center = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
    
    for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
        if plr ~= player and plr.Character and plr.Character:FindFirstChild("Humanoid") and plr.Character.Humanoid.Health > 0 then
            local head = plr.Character:FindFirstChild("Head")
            if head then
                local screenPos, onScreen = WorldToScreen(head.Position)
                if onScreen then
                    local dist = (screenPos - center).Magnitude
                    if dist < shortestDist and dist < 500 then -- FOV ограничение
                        shortestDist = dist
                        closest = plr
                    end
                end
            end
        end
    end
    return closest
end

local function GetHitbox(character)
    if not character then return nil end
    
    if Settings.Aimbot.Hitbox == "Head" then
        return character:FindFirstChild("Head")
    elseif Settings.Aimbot.Hitbox == "Torso" then
        return character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso") or character:FindFirstChild("HumanoidRootPart")
    elseif Settings.Aimbot.Hitbox == "Random" then
        local parts = {"Head", "UpperTorso", "LowerTorso", "Left Arm", "Right Arm", "Left Leg", "Right Leg"}
        for _, partName in ipairs(parts) do
            local part = character:FindFirstChild(partName)
            if part then return part end
        end
    end
    return character:FindFirstChild("HumanoidRootPart")
end

-- =============================================
-- 3. AIMBOT МОДУЛЬ (Silent Aim / Auto Fire)
-- =============================================
local Aimbot = {}

function Aimbot.SilentAim()
    if not Settings.Aimbot.SilentAim.Enabled then return end
    
    local target = GetClosestEnemy()
    if target and target.Character then
        local hitPart = GetHitbox(target.Character)
        if hitPart then
            -- Silent Aim: изменение направления выстрела без движения мыши
            -- В реальном эксплойте это делается через подмену CFrame камеры или хуки на функции стрельбы
            local direction = (hitPart.Position - camera.CFrame.Position).Unit
            local newCFrame = CFrame.lookAt(camera.CFrame.Position, camera.CFrame.Position + direction)
            
            -- Гипотетический метод: подмена рейкаста при выстреле
            -- В большинстве эксплойтов используется переопределение функции FindPartOnRay
            -- или модификация аргументов события выстрела
            
            -- Пример для демонстрации (не рабочий, только концепт)
            -- oldFireFunction = oldFireFunction or hookfunction(game:GetService("ReplicatedStorage").Remotes.Fire, function(...) ... end)
        end
    end
end

function Aimbot.AutoFire()
    if not Settings.Aimbot.AutoFire.Enabled then return end
    
    local target = GetClosestEnemy()
    if target and target.Character then
        -- Имитация нажатия кнопки мыши
        -- В эксплойтах используется mouse1click() или отправка удаленного события
        -- mouse1click() -- не работает в обычном Roblox, только через эксплойт
        
        -- Альтернатива: отправка REMOTE события
        local tool = player.Character and player.Character:FindFirstChildOfClass("Tool")
        if tool then
            local remote = tool:FindFirstChild("Remote") or tool:FindFirstChild("ShootRemote") or tool:FindFirstChild("Fire")
            if remote then
                --remote:FireServer() -- Это будет видно серверу
            end
        end
    end
end

-- =============================================
-- 4. ANTI AIM МОДУЛЬ
-- =============================================
local AntiAim = {}

function AntiAim.Process()
    if not Settings.AntiAim.Enabled then return end
    
    local character = player.Character
    if not character then return end
    
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    
    local currentCF = hrp.CFrame
    local newCF = currentCF
    
    if Settings.AntiAim.Type == "Spin" then
        -- Постоянное вращение
        local time = tick() * 10
        local angle = (time % (2 * math.pi))
        newCF = CFrame.new(currentCF.Position) * CFrame.Angles(0, angle, 0)
    elseif Settings.AntiAim.Type == "Jitter" then
        -- Дрожание (быстрая смена направления)
        if tick() % 0.1 < 0.05 then
            newCF = CFrame.new(currentCF.Position) * CFrame.Angles(0, math.rad(90), 0)
        else
            newCF = CFrame.new(currentCF.Position) * CFrame.Angles(0, math.rad(-90), 0)
        end
    elseif Settings.AntiAim.Type == "Static" then
        -- Фиксированный угол
        newCF = CFrame.new(currentCF.Position) * CFrame.Angles(math.rad(Settings.AntiAim.Pitch), math.rad(Settings.AntiAim.Yaw), 0)
    end
    
    hrp.CFrame = newCF
end

-- =============================================
-- 5. MOVEMENT МОДУЛЬ (BHop / AutoStrafe / Speed)
-- =============================================
local Movement = {}

function Movement.BHop()
    if not Settings.Movement.BHop.Enabled then return end
    
    local character = player.Character
    if not character then return end
    
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    
    -- Проверка, находится ли игрок на земле
    if humanoid.FloorMaterial ~= Enum.Material.Air then
        humanoid.Jump = true
    end
end

function Movement.AutoStrafe()
    if not Settings.Movement.AutoStrafe.Enabled then return end
    
    local character = player.Character
    if not character then return end
    
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    
    -- Автоматическое изменение направления в воздухе для ускорения
    -- Используется в KZ/CS серфинге
    local moveDirection = Vector3.new()
    local cameraDirection = camera.CFrame.LookVector
    
    -- Базовое направление камеры
    moveDirection = cameraDirection * 16
    
    -- Добавление стрейфа
    if userInput:IsKeyDown(Enum.KeyCode.A) then
        moveDirection = moveDirection - camera.CFrame.RightVector * 16
    end
    if userInput:IsKeyDown(Enum.KeyCode.D) then
        moveDirection = moveDirection + camera.CFrame.RightVector * 16
    end
    
    hrp.Velocity = Vector3.new(moveDirection.X, hrp.Velocity.Y, moveDirection.Z)
end

function Movement.SpeedHack()
    if not Settings.Movement.SpeedHack.Enabled then return end
    
    local character = player.Character
    if not character then return end
    
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = Settings.Movement.SpeedHack.Value
    end
end

-- =============================================
-- 6. WORLD МОДУЛЬ (Third Person / Fly / Environment)
-- =============================================
local World = {}

function World.ThirdPerson()
    if not Settings.World.ThirdPerson.Enabled then return end
    
    local character = player.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end
    
    -- Установка камеры в режим третьего лица
    local hrp = character.HumanoidRootPart
    local offset = camera.CFrame.LookVector * -Settings.World.ThirdPerson.Distance
    offset = offset + Vector3.new(0, 2, 0) -- Поднятие камеры немного выше
    
    camera.CFrame = CFrame.new(hrp.Position + offset, hrp.Position)
    camera.CameraType = Enum.CameraType.Scriptable
end

function World.FlyHack()
    if not Settings.World.FlyHack.Enabled then return end
    
    local character = player.Character
    if not character then return end
    
    local hrp = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    
    if hrp and humanoid then
        humanoid.PlatformStand = true
        
        local moveDir = Vector3.new()
        if userInput:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + camera.CFrame.LookVector end
        if userInput:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - camera.CFrame.LookVector end
        if userInput:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - camera.CFrame.RightVector end
        if userInput:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + camera.CFrame.RightVector end
        if userInput:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0, 1, 0) end
        if userInput:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir = moveDir + Vector3.new(0, -1, 0) end
        
        hrp.Velocity = moveDir * Settings.World.FlyHack.Speed
    end
end

function World.ChangeEnvironment()
    -- Изменение освещения
    if Settings.World.Ambience.Enabled then
        lighting.Ambient = Settings.World.Ambience.Color
        lighting.Brightness = 2
    else
        -- Восстановление стандартных настроек
        lighting.Ambient = Color3.fromRGB(127, 127, 127)
        lighting.Brightness = 1
    end
    
    -- Изменение времени
    if Settings.World.Time.Enabled then
        lighting.ClockTime = Settings.World.Time.Value
        lighting.Brightness = 2
    end
    
    -- Изменение погоды
    if Settings.World.Weather.Enabled then
        if Settings.World.Weather.Type == "Rain" then
            -- Создание дождя
            local rain = Instance.new("ParticleEmitter")
            -- Настройки частиц...
        elseif Settings.World.Weather.Type == "Snow" then
            -- Создание снега
        elseif Settings.World.Weather.Type == "Fog" then
            lighting.FogEnd = 50
        end
    else
        lighting.FogEnd = 100000
    end
    
    -- Изменение солнца
    if Settings.World.Sun.Enabled then
        local sun = lighting:FindFirstChildOfClass("SunRays") or Instance.new("SunRays")
        sun.Parent = lighting
        -- Настройка угла солнца
    end
end

-- =============================================
-- 7. ESP МОДУЛЬ (Wallhack / Player ESP / Item ESP)
-- =============================================
local ESP = {}

function ESP.DrawBox(character, color)
    if not character then return end
    
    local root = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso")
    if not root then return end
    
    local screenPos, onScreen = WorldToScreen(root.Position)
    if not onScreen then return end
    
    -- Расчет размера бокса на основе расстояния
    local dist = (camera.CFrame.Position - root.Position).Magnitude
    local scale = 1000 / math.max(dist, 1)
    local size = Vector2.new(scale * 2, scale * 3)
    
    -- Отрисовка через Drawing (если доступно)
    -- В реальном скрипте здесь был бы код для Drawing.new("Square") и т.д.
    
    -- Имя игрока
    if Settings.Visuals.PlayerESP.Name and character:FindFirstChild("Humanoid") then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            -- drawing.Text
        end
    end
    
    -- Здоровье
    if Settings.Visuals.PlayerESP.Health and character:FindFirstChild("Humanoid") then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            local healthPercent = humanoid.Health / humanoid.MaxHealth
            -- Отрисовка полоски здоровья
        end
    end
    
    -- Оружие
    if Settings.Visuals.PlayerESP.Weapon then
        local tool = character:FindFirstChildOfClass("Tool")
        if tool then
            -- drawing.Text
        end
    end
end

function ESP.Wallhack()
    if not Settings.Visuals.Wallhack.Enabled then return end
    
    -- Включение отображения сквозь стены
    -- В реальном перехвате DirectX это делается через изменение DepthStencilState
    -- В Luau можно попробовать изменить Material или Transparency частей
    
    for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
        if plr ~= player and plr.Character then
            for _, part in ipairs(plr.Character:GetDescendants()) do
                if part:IsA("BasePart") and not part:IsA("MeshPart") then
                    -- Делаем части видимыми сквозь стены
                    -- part.LocalTransparencyModifier = 0.5 -- Не всегда работает
                end
            end
        end
    end
end

function ESP.Render()
    if Settings.Visuals.PlayerESP.Enabled then
        for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
            if plr ~= player and plr.Character then
                ESP.DrawBox(plr.Character, Color3.fromRGB(255, 255, 255))
            end
        end
    end
    
    if Settings.Visuals.ItemESP.Enabled then
        -- Поиск предметов на карте (оружие, гранаты и т.д.)
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Tool") or obj:IsA("Part") and obj:FindFirstChild("Gun") then
                -- Отрисовка ESP на предметы
            end
        end
    end
end

-- =============================================
-- 8. MISC МОДУЛЬ (Kill All)
-- =============================================
local Misc = {}

function Misc.KillAll()
    if not Settings.Misc.KillAll.Enabled then return end
    
    -- Гипотетическая функция: убийство всех игроков
    -- В реальности требует отправки поддельных пакетов на сервер
    
    for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
        if plr ~= player and plr.Character and plr.Character:FindFirstChild("Humanoid") then
            -- Попытка отправить удаленное событие урона
            -- plr.Character.Humanoid.Health = 0 -- Не сработает на сервере
            
            -- Поиск ремоута для нанесения урона
            local damageRemote = game:GetService("ReplicatedStorage"):FindFirstChild("Damage") or 
                                 game:GetService("ReplicatedStorage"):FindFirstChild("Hit") or
                                 game:GetService("ReplicatedStorage"):FindFirstChild("TakeDamage")
            
            if damageRemote then
                -- damageRemote:FireServer(plr.Character, 100) -- Может сработать
            end
        end
    end
end

-- =============================================
-- 9. СИСТЕМА БИНДОВ (Keybinds)
-- =============================================
local Binds = {}

function Binds.Setup()
    -- Привязка функций к клавишам
    userInput.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        
        -- Aimbot бинды
        if input.KeyCode == Settings.Aimbot.SilentAim.Key then
            Settings.Aimbot.SilentAim.Enabled = not Settings.Aimbot.SilentAim.Enabled
            print("🔫 Silent Aim:", Settings.Aimbot.SilentAim.Enabled and "ON" or "OFF")
        end
        
        if input.KeyCode == Settings.Aimbot.AutoFire.Key then
            Settings.Aimbot.AutoFire.Enabled = not Settings.Aimbot.AutoFire.Enabled
            print("🔥 Auto Fire:", Settings.Aimbot.AutoFire.Enabled and "ON" or "OFF")
        end
        
        -- Anti Aim
        if input.KeyCode == Settings.AntiAim.Key then
            Settings.AntiAim.Enabled = not Settings.AntiAim.Enabled
            print("🔄 Anti Aim:", Settings.AntiAim.Enabled and "ON" or "OFF")
        end
        
        -- Movement
        if input.KeyCode == Settings.Movement.BHop.Key then
            Settings.Movement.BHop.Enabled = not Settings.Movement.BHop.Enabled
            print("🐰 BHop:", Settings.Movement.BHop.Enabled and "ON" or "OFF")
        end
        
        if input.KeyCode == Settings.Movement.AutoStrafe.Key then
            Settings.Movement.AutoStrafe.Enabled = not Settings.Movement.AutoStrafe.Enabled
            print("🏃 Auto Strafe:", Settings.Movement.AutoStrafe.Enabled and "ON" or "OFF")
        end
        
        if input.KeyCode == Settings.Movement.SpeedHack.Key then
            Settings.Movement.SpeedHack.Enabled = not Settings.Movement.SpeedHack.Enabled
            print("⚡ Speed Hack:", Settings.Movement.SpeedHack.Enabled and "ON" or "OFF")
        end
        
        -- Visuals
        if input.KeyCode == Settings.Visuals.Wallhack.Key then
            Settings.Visuals.Wallhack.Enabled = not Settings.Visuals.Wallhack.Enabled
            print("👁️ Wallhack:", Settings.Visuals.Wallhack.Enabled and "ON" or "OFF")
        end
        
        -- World
        if input.KeyCode == Settings.World.ThirdPerson.Key then
            Settings.World.ThirdPerson.Enabled = not Settings.World.ThirdPerson.Enabled
            if not Settings.World.ThirdPerson.Enabled then
                camera.CameraType = Enum.CameraType.Custom
            end
            print("👤 Third Person:", Settings.World.ThirdPerson.Enabled and "ON" or "OFF")
        end
        
        if input.KeyCode == Settings.World.FlyHack.Key then
            Settings.World.FlyHack.Enabled = not Settings.World.FlyHack.Enabled
            if not Settings.World.FlyHack.Enabled and player.Character then
                local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
                if humanoid then
                    humanoid.PlatformStand = false
                end
            end
            print("🕊️ Fly Hack:", Settings.World.FlyHack.Enabled and "ON" or "OFF")
        end
        
        -- Misc
        if input.KeyCode == Settings.Misc.KillAll.Key then
            Misc.KillAll()
            print("💀 Kill All выполнена")
        end
        
        -- Меню
        if input.KeyCode == Settings.Menu.OpenKey then
            -- Здесь код открытия меню
            print("📋 Меню должно открыться")
        end
    end)
end

-- =============================================
-- 10. ГЛАВНЫЙ ЦИКЛ
-- =============================================
function MainLoop()
    -- Aimbot
    Aimbot.SilentAim()
    Aimbot.AutoFire()
    
    -- Anti Aim
    AntiAim.Process()
    
    -- Movement
    Movement.BHop()
    Movement.AutoStrafe()
    Movement.SpeedHack()
    
    -- World
    World.ThirdPerson()
    World.FlyHack()
    World.ChangeEnvironment()
    
    -- ESP
    ESP.Wallhack()
    ESP.Render()
end

-- Запуск
Binds.Setup()
runService.RenderStepped:Connect(MainLoop)
runService.Heartbeat:Connect(MainLoop)

print("✅ Counter Blox ALPHA Toolkit загружен")
print("📌 Нажмите RightShift для меню")