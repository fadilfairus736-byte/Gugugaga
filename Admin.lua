--[[
    ZOMBIE BRUTAL FORCE - PASTI MATI & PASTI GERAK
    Cara: /pz NamaTarget
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

-- Fungsi menghancurkan target (PASTI MATI)
local function ForceKill(targetChar)
    if not targetChar then return end
    -- Hancurkan semua part di tubuh target
    for _, part in pairs(targetChar:GetDescendants()) do
        if part:IsA("BasePart") then
            part:Destroy()
        end
    end
    -- Hapus humanoid (jika ada)
    local hum = targetChar:FindFirstChildOfClass("Humanoid")
    if hum then hum:Destroy() end
    -- Set health ke 0 dengan berbagai cara
    pcall(function()
        local hum2 = targetChar:FindFirstChildOfClass("Humanoid")
        if hum2 then hum2.Health = 0 end
        hum2:BreakJoints()
    end)
    -- Cari nilai health custom
    for _, v in pairs(targetChar:GetChildren()) do
        if v:IsA("NumberValue") and (v.Name:lower():find("hp") or v.Name:lower():find("health")) then
            v.Value = 0
        end
    end
    for _, v in pairs(targetChar.Parent:GetChildren()) do
        if v:IsA("NumberValue") and (v.Name:lower():find("hp") or v.Name:lower():find("health")) then
            v.Value = 0
        end
    end
end

-- Fungsi membuat zombie custom yang bisa digerakkan dengan teleport paksa
local function CreateTeleportZombie(targetChar)
    local zombie = Instance.new("Model")
    zombie.Name = "BrutalZombie"
    
    -- Badan
    local torso = Instance.new("Part")
    torso.Size = Vector3.new(2, 2.5, 1.5)
    torso.BrickColor = BrickColor.new("Dark green")
    torso.Material = Enum.Material.SmoothPlastic
    torso.CanCollide = true
    torso.Parent = zombie
    
    -- Kepala
    local head = Instance.new("Part")
    head.Size = Vector3.new(1.2, 1.2, 1.2)
    head.BrickColor = BrickColor.new("Dark green")
    head.Parent = zombie
    local weld = Instance.new("Weld")
    weld.Part0 = torso
    weld.Part1 = head
    weld.C0 = CFrame.new(0, 1.2, 0)
    weld.Parent = head
    
    -- Root part untuk orientasi
    local root = Instance.new("Part")
    root.Name = "HumanoidRootPart"
    root.Size = Vector3.new(1, 1, 1)
    root.Transparency = 1
    root.CanCollide = false
    root.Parent = zombie
    local rootWeld = Instance.new("Weld")
    rootWeld.Part0 = root
    rootWeld.Part1 = torso
    rootWeld.C0 = CFrame.new(0, 0, 0)
    rootWeld.Parent = root
    
    -- Humanoid (biar bisa kena damage juga, tapi tidak digunakan untuk gerak)
    local hum = Instance.new("Humanoid")
    hum.MaxHealth = 100
    hum.Health = 100
    hum.WalkSpeed = 0
    hum.Parent = zombie
    
    zombie.Parent = Workspace
    
    -- Posisi awal acak di sekitar target
    local targetPos = targetChar.HumanoidRootPart.Position
    local offset = Vector3.new(math.random(-8, 8), 0, math.random(-8, 8))
    torso.CFrame = CFrame.new(targetPos + offset)
    root.CFrame = torso.CFrame
    
    -- Variabel serangan
    local lastAttack = 0
    
    -- Loop gerakan: setiap frame, zombie diteleport mendekati target
    local moveConn
    moveConn = game:GetService("RunService").Heartbeat:Connect(function()
        if not zombie.Parent or not targetChar or not targetChar.Parent then
            if moveConn then moveConn:Disconnect() end
            if zombie and zombie.Parent then zombie:Destroy() end
            return
        end
        local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
        if not targetRoot then return end
        
        -- Teleport zombie mendekati target (langsung loncat)
        local currentPos = root.Position
        local targetPos = targetRoot.Position
        local direction = (targetPos - currentPos).Unit
        local newPos = currentPos + direction * 5 -- geser 5 stud per frame (30-60 fps = cepat)
        root.CFrame = CFrame.new(newPos, targetPos)
        torso.CFrame = root.CFrame
        
        -- Serang jarak dekat
        if (root.Position - targetRoot.Position).Magnitude < 4 and tick() - lastAttack >= 0.3 then
            lastAttack = tick()
            -- Damage langsung ke humanoid target
            local tHum = targetChar:FindFirstChildOfClass("Humanoid")
            if tHum and tHum.Health > 0 then
                tHum.Health = tHum.Health - 30
            end
            -- Efek darah
            local blood = Instance.new("Part")
            blood.Size = Vector3.new(0.5,0.5,0.5)
            blood.BrickColor = BrickColor.new("Really red")
            blood.CFrame = targetRoot.CFrame * CFrame.new(math.random(-1,1), 1, math.random(-1,1))
            blood.Parent = Workspace
            game:GetService("Debris"):AddItem(blood, 0.2)
            
            -- Jika health target sudah 0 atau di bawah, paksa mati
            if tHum and tHum.Health <= 0 then
                ForceKill(targetChar)
            end
        end
    end)
    
    return zombie
end

-- Command handler
LocalPlayer.Chatted:Connect(function(msg)
    if msg:sub(1, 4) == "/pz " then
        local targetName = msg:sub(5)
        if targetName == "" then
            LocalPlayer:Chat("⚠️ Gunakan: /pz NamaPlayer", "All")
            return
        end
        local target = nil
        for _, p in pairs(Players:GetPlayers()) do
            if p.Name:lower() == targetName:lower() then
                target = p
                break
            end
        end
        if not target then
            LocalPlayer:Chat("❌ Player " .. targetName .. " tidak ditemukan", "All")
            return
        end
        if not target.Character then
            LocalPlayer:Chat("❌ Target tidak memiliki karakter", "All")
            return
        end
        
        LocalPlayer:Chat("🧟 Memanggil zombie brutal ke " .. target.Name, "All")
        -- Spawn 5-10 zombie teleport
        for i = 1, 8 do
            CreateTeleportZombie(target.Character)
            task.wait(0.1)
        end
        
        -- Juga langsung paksa kill sedikit demi sedikit
        spawn(function()
            for i = 1, 10 do
                if target.Character then
                    ForceKill(target.Character)
                end
                task.wait(0.5)
            end
        end)
    end
end)

LocalPlayer:Chat("🔥 [BRUTAL ZOMBIE] Aktif! Ketik /pz NamaTarget", "All")
print("Siap. Contoh: /pz Ronaldo")