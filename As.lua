-- Создаем GUI с кнопкой Spawn Gun
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SpawnGunGUI"
screenGui.Parent = game:GetService("CoreGui")

local frame = Instance.new("Frame")
frame.Name = "MainFrame"
frame.Size = UDim2.new(0, 200, 0, 150)
frame.Position = UDim2.new(0.5, -100, 0.3, -75)
frame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
title.Text = "Gun Spawner"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.SourceSansBold
title.TextSize = 18
title.Parent = frame

local spawnButton = Instance.new("TextButton")
spawnButton.Name = "SpawnButton"
spawnButton.Size = UDim2.new(0.8, 0, 0, 50)
spawnButton.Position = UDim2.new(0.1, 0, 0.4, 0)
spawnButton.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
spawnButton.Text = "SPAWN GUN"
spawnButton.TextColor3 = Color3.fromRGB(255, 255, 255)
spawnButton.Font = Enum.Font.SourceSansBold
spawnButton.TextSize = 20
spawnButton.Parent = frame

-- Функция для создания полностью рабочего пистолета
local function createGun()
    local player = game:GetService("Players").LocalPlayer
    if not player or not player.Character then return end
    
    local character = player.Character
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    
    -- Создаем инструмент
    local tool = Instance.new("Tool")
    tool.Name = "Pistol"
    tool.RequiresHandle = true
    tool.ToolTip = "Universal Pistol"
    
    -- Создаем Handle (рукоятку) - ОБЯЗАТЕЛЬНО ДОЛЖЕН БЫТЬ
    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(0.5, 0.5, 1.5)
    handle.BrickColor = BrickColor.new("Dark stone grey")
    handle.Material = Enum.Material.Metal
    handle.Parent = tool
    
    -- ВАЖНО: Создаем Attachment для правильной работы
    local handleAttachment = Instance.new("Attachment")
    handleAttachment.Name = "HandleAttachment"
    handleAttachment.Parent = handle
    
    -- Создаем ствол
    local barrel = Instance.new("Part")
    barrel.Name = "Barrel"
    barrel.Size = Vector3.new(0.3, 0.3, 1)
    barrel.BrickColor = BrickColor.new("Really black")
    barrel.Material = Enum.Material.Metal
    barrel.CanCollide = false
    barrel.Parent = tool
    
    local weld1 = Instance.new("Weld")
    weld1.Part0 = handle
    weld1.Part1 = barrel
    weld1.C0 = CFrame.new(0, 0.2, -1)
    weld1.Parent = barrel
    
    -- Создаем рукоятку
    local grip = Instance.new("Part")
    grip.Name = "Grip"
    grip.Size = Vector3.new(0.4, 0.8, 0.4)
    grip.BrickColor = BrickColor.new("Brown")
    grip.Material = Enum.Material.WoodPlanks
    grip.CanCollide = false
    grip.Parent = tool
    
    local weld2 = Instance.new("Weld")
    weld2.Part0 = handle
    weld2.Part1 = grip
    weld2.C0 = CFrame.new(0, -0.6, 0)
    weld2.Parent = grip
    
    -- Создаем точку выстрела (muzzle)
    local muzzle = Instance.new("Attachment")
    muzzle.Name = "Muzzle"
    muzzle.Position = Vector3.new(0, 0.2, -1.5)
    muzzle.Parent = handle
    
    -- Создаем основной скрипт для стрельбы
    local gunScript = Instance.new("Script")
    gunScript.Name = "GunScript"
    
    gunScript.Source = [[
        local tool = script.Parent
        local handle = tool:WaitForChild("Handle")
        
        -- Конфигурация оружия
        local DAMAGE = 35
        local FIRE_RATE = 0.15
        local RANGE = 500
        local MAX_AMMO = 12
        local RELOAD_TIME = 1.5
        local BULLET_SPEED = 300
        
        -- Переменные состояния
        local currentAmmo = MAX_AMMO
        local isReloading = false
        local canShoot = true
        local player = nil
        local humanoid = nil
        
        -- Создаем визуальные эффекты
        local function createMuzzleFlash(position, direction)
            local flash = Instance.new("Part")
            flash.Size = Vector3.new(0.3, 0.3, 0.8)
            flash.BrickColor = BrickColor.new("Bright yellow")
            flash.Material = Enum.Material.Neon
            flash.Anchored = true
            flash.CanCollide = false
            flash.Position = position
            flash.CFrame = CFrame.new(position, position + direction)
            flash.Parent = workspace
            
            -- Удаляем через 0.05 секунд
            game:GetService("Debris"):AddItem(flash, 0.05)
        end
        
        local function createHitEffect(position)
            local hit = Instance.new("Part")
            hit.Size = Vector3.new(0.5, 0.5, 0.5)
            hit.BrickColor = BrickColor.new("Bright orange")
            hit.Material = Enum.Material.Neon
            hit.Anchored = true
            hit.CanCollide = false
            hit.Position = position
            hit.Shape = Enum.PartType.Ball
            hit.Parent = workspace
            
            -- Анимация расширения
            spawn(function()
                for i = 1, 3 do
                    hit.Size = hit.Size + Vector3.new(0.3, 0.3, 0.3)
                    hit.Transparency = i / 3
                    wait(0.02)
                end
                hit:Destroy()
            end)
        end
        
        local function createBulletTrail(startPos, endPos)
            local trail = Instance.new("Part")
            trail.Size = Vector3.new(0.1, 0.1, (startPos - endPos).Magnitude)
            trail.BrickColor = BrickColor.new("Bright yellow")
            trail.Material = Enum.Material.Neon
            trail.Anchored = true
            trail.CanCollide = false
            trail.CFrame = CFrame.new((startPos + endPos) / 2, endPos)
            trail.Parent = workspace
            
            game:GetService("Debris"):AddItem(trail, 0.1)
        end
        
        -- Функция выстрела
        local function shoot()
            if not canShoot or isReloading or currentAmmo <= 0 then
                if currentAmmo <= 0 and not isReloading then
                    reload()
                end
                return
            end
            
            canShoot = false
            currentAmmo = currentAmmo - 1
            
            -- Обновляем GUI
            pcall(function()
                local playerGui = player:FindFirstChild("PlayerGui")
                if playerGui then
                    local ammoGui = playerGui:FindFirstChild("AmmoGUI")
                    if ammoGui and ammoGui:FindFirstChild("AmmoLabel") then
                        ammoGui.AmmoLabel.Text = "Ammo: " .. currentAmmo .. " / " .. MAX_AMMO
                    end
                end
            end)
            
            -- Получаем позицию выстрела
            local muzzleAttachment = handle:FindFirstChild("Muzzle")
            local shootPosition = muzzleAttachment and muzzleAttachment.WorldPosition or (handle.Position + handle.CFrame.LookVector * 1.5)
            local shootDirection = handle.CFrame.LookVector
            
            -- Визуальные эффекты
            createMuzzleFlash(shootPosition, shootDirection)
            
            -- Raycast для определения попадания
            local rayOrigin = shootPosition
            local rayDirection = shootDirection * RANGE
            
            local raycastParams = RaycastParams.new()
            raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
            raycastParams.FilterDescendantsInstances = {player.Character}
            
            local raycastResult = workspace:Raycast(rayOrigin, rayDirection, raycastParams)
            
            if raycastResult then
                local hitPart = raycastResult.Instance
                local hitPosition = raycastResult.Position
                local hitNormal = raycastResult.Normal
                
                -- Создаем эффект попадания
                createHitEffect(hitPosition)
                createBulletTrail(shootPosition, hitPosition)
                
                -- Наносим урон человеку
                local targetHumanoid = hitPart.Parent:FindFirstChild("Humanoid") or hitPart.Parent.Parent:FindFirstChild("Humanoid")
                if targetHumanoid and targetHumanoid ~= humanoid then
                    targetHumanoid:TakeDamage(DAMAGE)
                    
                    -- Отбрасывание при попадании
                    local rootPart = targetHumanoid.Parent:FindFirstChild("HumanoidRootPart")
                    if rootPart then
                        local knockback = Instance.new("BodyVelocity")
                        knockback.Velocity = shootDirection * 20
                        knockback.MaxForce = Vector3.new(10000, 10000, 10000)
                        knockback.P = 1000
                        knockback.Parent = rootPart
                        game:GetService("Debris"):AddItem(knockback, 0.1)
                    end
                end
                
                -- Если попали в часть тела NPC
                if hitPart.Parent:FindFirstChild("Health") then
                    hitPart.Parent.Health = hitPart.Parent.Health - DAMAGE
                end
            else
                -- Если никуда не попали, создаем след пули
                createBulletTrail(shootPosition, shootPosition + rayDirection)
            end
            
            -- Звук выстрела
            spawn(function()
                local sound = Instance.new("Sound")
                sound.SoundId = "rbxassetid://9119268939"
                sound.Volume = 0.5
                sound.Parent = handle
                sound:Play()
                game:GetService("Debris"):AddItem(sound, 1)
            end)
            
            -- Задержка между выстрелами
            wait(FIRE_RATE)
            canShoot = true
        end
        
        -- Функция перезарядки
        function reload()
            if isReloading or currentAmmo >= MAX_AMMO then return end
            isReloading = true
            
            pcall(function()
                local playerGui = player:FindFirstChild("PlayerGui")
                if playerGui then
                    local ammoGui = playerGui:FindFirstChild("AmmoGUI")
                    if ammoGui and ammoGui:FindFirstChild("AmmoLabel") then
                        ammoGui.AmmoLabel.Text = "Reloading..."
                    end
                end
            end)
            
            -- Звук перезарядки
            spawn(function()
                local sound = Instance.new("Sound")
                sound.SoundId = "rbxassetid://9120386436"
                sound.Volume = 0.5
                sound.Parent = handle
                sound:Play()
                game:GetService("Debris"):AddItem(sound, 1)
            end)
            
            wait(RELOAD_TIME)
            currentAmmo = MAX_AMMO
            
            pcall(function()
                local playerGui = player:FindFirstChild("PlayerGui")
                if playerGui then
                    local ammoGui = playerGui:FindFirstChild("AmmoGUI")
                    if ammoGui and ammoGui:FindFirstChild("AmmoLabel") then
                        ammoGui.AmmoLabel.Text = "Ammo: " .. currentAmmo .. " / " .. MAX_AMMO
                    end
                end
            end)
            
            isReloading = false
        end
        
        -- Создание GUI для патронов
        local function createAmmoDisplay()
            if not player then return end
            
            local playerGui = player:FindFirstChild("PlayerGui")
            if not playerGui then return end
            
            -- Удаляем старый GUI если есть
            local oldGui = playerGui:FindFirstChild("AmmoGUI")
            if oldGui then oldGui:Destroy() end
            
            local screenGui = Instance.new("ScreenGui")
            screenGui.Name = "AmmoGUI"
            screenGui.Parent = playerGui
            
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(0, 180, 0, 35)
            frame.Position = UDim2.new(0.7, 0, 0.88, 0)
            frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            frame.BackgroundTransparency = 0.5
            frame.BorderSizePixel = 0
            frame.Parent = screenGui
            
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, 8)
            corner.Parent = frame
            
            local ammoLabel = Instance.new("TextLabel")
            ammoLabel.Name = "AmmoLabel"
            ammoLabel.Size = UDim2.new(1, 0, 1, 0)
            ammoLabel.BackgroundTransparency = 1
            ammoLabel.Text = "Ammo: " .. currentAmmo .. " / " .. MAX_AMMO
            ammoLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            ammoLabel.Font = Enum.Font.SourceSansBold
            ammoLabel.TextSize = 22
            ammoLabel.Parent = frame
        end
        
        -- Обработчики событий
        tool.Equipped:Connect(function()
            player = game:GetService("Players"):GetPlayerFromCharacter(tool.Parent)
            if player and player.Character then
                humanoid = player.Character:FindFirstChildOfClass("Humanoid")
            end
            createAmmoDisplay()
        end)
        
        tool.Unequipped:Connect(function()
            local playerGui = player and player:FindFirstChild("PlayerGui")
            if playerGui then
                local ammoGui = playerGui:FindFirstChild("AmmoGUI")
                if ammoGui then
                    ammoGui:Destroy()
                end
            end
        end)
        
        tool.Activated:Connect(function()
            if player and player.Character then
                humanoid = player.Character:FindFirstChildOfClass("Humanoid")
            end
            shoot()
        end)
        
        -- Обработка клавиши R для перезарядки
        game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then return end
            if input.KeyCode == Enum.KeyCode.R then
                local currentTool = player and player.Character and player.Character:FindFirstChildOfClass("Tool")
                if currentTool == tool then
                    reload()
                end
            end
        end)
        
        -- Инициализация
        player = game:GetService("Players"):GetPlayerFromCharacter(tool.Parent)
        if player then
            humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        end
    ]]
    
    gunScript.Parent = tool
    
    -- Помещаем пистолет в инвентарь
    tool.Parent = player.Backpack
    
    -- Уведомление в чат
    spawn(function()
        pcall(function()
            game:GetService("StarterGui"):SetCore("ChatMakeSystemMessage", {
                Text = "🔫 Пистолет добавлен в инвентарь! Нажмите на него чтобы экипировать.",
                Color = Color3.fromRGB(0, 255, 0),
                Font = Enum.Font.SourceSansBold,
                FontSize = Enum.FontSize.Size24
            })
        end)
    end)
    
    return tool
end

-- Обработчик нажатия кнопки
spawnButton.MouseButton1Click:Connect(function()
    local success, result = pcall(createGun)
    if success then
        spawnButton.Text = "GUN SPAWNED!"
        spawnButton.BackgroundColor3 = Color3.fromRGB(0, 100, 0)
        wait(1)
        spawnButton.Text = "SPAWN GUN"
        spawnButton.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
    else
        spawnButton.Text = "ERROR!"
        spawnButton.BackgroundColor3 = Color3.fromRGB(170, 0, 0)
        print("Error spawning gun: " .. tostring(result))
        wait(2)
        spawnButton.Text = "SPAWN GUN"
        spawnButton.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
    end
end)

-- Уведомление о загрузке скрипта
spawn(function()
    pcall(function()
        game:GetService("StarterGui"):SetCore("ChatMakeSystemMessage", {
            Text = "✅ Gun Spawner успешно загружен! Нажмите SPAWN GUN для получения пистолета.",
            Color = Color3.fromRGB(255, 255, 0),
            Font = Enum.Font.SourceSansBold,
            FontSize = Enum.FontSize.Size18
        })
    end)
end)
