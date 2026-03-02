--[[
    GameManager.server.lua
    Location: ServerScriptService

    Core server-side game manager.
    Handles player joining, coin spawning, leaderboard stats,
    checkpoint saves, and obstacle spawning.
--]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")

-- ── Remote Events ─────────────────────────────────────────────────────────────
local Remotes = Instance.new("Folder")
Remotes.Name = "Remotes"
Remotes.Parent = ReplicatedStorage

local CoinCollected   = Instance.new("RemoteEvent"); CoinCollected.Name   = "CoinCollected";   CoinCollected.Parent   = Remotes
local PlayerDied      = Instance.new("RemoteEvent"); PlayerDied.Name      = "PlayerDied";      PlayerDied.Parent      = Remotes
local CheckpointSaved = Instance.new("RemoteEvent"); CheckpointSaved.Name = "CheckpointSaved"; CheckpointSaved.Parent = Remotes

-- ── Configuration ─────────────────────────────────────────────────────────────
local COIN_VALUE      = 10
local COIN_RESPAWN    = 8     -- seconds before a coin re-appears
local OBSTACLE_SPEED  = 12    -- studs / second for moving obstacles

-- ── Leaderboard Setup ─────────────────────────────────────────────────────────
local function setupLeaderboard(player)
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player

    local coins = Instance.new("IntValue")
    coins.Name  = "Coins"
    coins.Value = 0
    coins.Parent = leaderstats

    local stage = Instance.new("IntValue")
    stage.Name  = "Stage"
    stage.Value = 1
    stage.Parent = leaderstats
end

-- ── Checkpoint Tracking ───────────────────────────────────────────────────────
local playerCheckpoints = {}   -- [player] = CFrame

local function respawnAtCheckpoint(player)
    local cp = playerCheckpoints[player]
    local character = player.Character
    if cp and character then
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.CFrame = cp + Vector3.new(0, 3, 0)
        end
    end
end

-- ── Coin Spawning ──────────────────────────────────────────────────────────────
local function spawnCoin(position)
    local coin = Instance.new("Part")
    coin.Name        = "Coin"
    coin.Shape       = Enum.PartType.Ball
    coin.Size        = Vector3.new(2, 2, 2)
    coin.Position    = position
    coin.Anchored    = true
    coin.CanCollide  = false
    coin.BrickColor  = BrickColor.new("Bright yellow")
    coin.Material    = Enum.Material.Neon
    coin.Parent      = workspace

    -- Spin animation
    local startTime = tick()
    local conn
    conn = RunService.Heartbeat:Connect(function()
        if not coin.Parent then conn:Disconnect(); return end
        coin.CFrame = CFrame.new(position) * CFrame.Angles(0, (tick() - startTime) * 2, 0)
    end)

    -- Touch detection
    coin.Touched:Connect(function(hit)
        local character = hit.Parent
        local player    = Players:GetPlayerFromCharacter(character)
        if player and coin.Parent then
            coin.Parent = nil
            conn:Disconnect()

            -- Award coins
            local ls = player:FindFirstChild("leaderstats")
            if ls then
                ls.Coins.Value += COIN_VALUE
            end

            CoinCollected:FireClient(player, COIN_VALUE)

            -- Respawn coin after delay
            task.delay(COIN_RESPAWN, function()
                spawnCoin(position)
            end)
        end
    end)
end

-- ── Moving Obstacle Logic ──────────────────────────────────────────────────────
local function animateObstacle(part, axisVec, range)
    local origin    = part.Position
    local direction = 1
    local traveled  = 0

    RunService.Heartbeat:Connect(function(dt)
        if not part.Parent then return end
        local delta = direction * OBSTACLE_SPEED * dt
        traveled += delta
        if math.abs(traveled) >= range then
            direction = -direction
            traveled  = math.clamp(traveled, -range, range)
        end
        part.CFrame = CFrame.new(origin + axisVec * traveled)
    end)
end

-- ── Build the Map ─────────────────────────────────────────────────────────────
local function buildMap()
    local mapFolder = Instance.new("Folder")
    mapFolder.Name   = "Map"
    mapFolder.Parent = workspace

    -- Helper: make a coloured platform
    local function makePart(name, size, position, colour, anchored)
        local p = Instance.new("Part")
        p.Name       = name
        p.Size       = size
        p.Position   = position
        p.Anchored   = anchored ~= false
        p.BrickColor = BrickColor.new(colour or "Medium stone grey")
        p.Material   = Enum.Material.SmoothPlastic
        p.Parent     = mapFolder
        return p
    end

    -- ── Ground / Spawn ────────────────────────────────────────────────────────
    local spawn = makePart("SpawnPlatform", Vector3.new(30, 2, 30), Vector3.new(0, 0, 0), "Bright green")

    local spawnLocation = Instance.new("SpawnLocation")
    spawnLocation.Size     = Vector3.new(6, 1, 6)
    spawnLocation.Position = Vector3.new(0, 1, 0)
    spawnLocation.Anchored = true
    spawnLocation.TeamColor = BrickColor.new("Bright blue")
    spawnLocation.Parent   = workspace

    -- ── Stage 1 – Long platform with gap ──────────────────────────────────────
    makePart("Platform1", Vector3.new(50, 2, 10), Vector3.new(40, 0, 0),  "Bright red")
    makePart("Platform2", Vector3.new(20, 2, 10), Vector3.new(105, 0, 0), "Bright red")

    -- Coins above Platform1
    for i = 1, 4 do
        spawnCoin(Vector3.new(20 + i * 8, 4, 0))
    end

    -- ── Stage 2 – Moving platforms ────────────────────────────────────────────
    local mp1 = makePart("MovingPlat1", Vector3.new(12, 2, 10), Vector3.new(135, 0, 0), "Bright orange")
    mp1.Anchored = true
    animateObstacle(mp1, Vector3.new(0, 1, 0), 6)

    local mp2 = makePart("MovingPlat2", Vector3.new(12, 2, 10), Vector3.new(160, 0, 0), "Bright orange")
    mp2.Anchored = true
    animateObstacle(mp2, Vector3.new(0, 1, 0), 8)

    makePart("Platform3", Vector3.new(30, 2, 10), Vector3.new(190, 0, 0), "Bright red")

    -- Coin on moving platform area
    spawnCoin(Vector3.new(147, 5, 0))
    spawnCoin(Vector3.new(172, 5, 0))

    -- ── Checkpoint 1 ─────────────────────────────────────────────────────────
    local cp1 = makePart("Checkpoint1", Vector3.new(6, 6, 6), Vector3.new(190, 3, 0), "Bright blue")
    cp1.CanCollide = false
    cp1.Transparency = 0.5

    -- ── Stage 3 – Spinning obstacles ─────────────────────────────────────────
    makePart("Platform4", Vector3.new(60, 2, 10), Vector3.new(240, 0, 0), "Bright red")

    -- Spinning blade obstacles
    local function makeSpinner(pos)
        local blade = Instance.new("Part")
        blade.Name      = "SpinBlade"
        blade.Size      = Vector3.new(18, 1, 2)
        blade.Position  = pos
        blade.Anchored  = true
        blade.BrickColor = BrickColor.new("Bright red")
        blade.Material  = Enum.Material.Neon
        blade.Parent    = mapFolder

        local startT = tick()
        RunService.Heartbeat:Connect(function()
            if not blade.Parent then return end
            blade.CFrame = CFrame.new(pos) * CFrame.Angles(0, (tick() - startT) * 3, 0)
        end)
    end

    makeSpinner(Vector3.new(222, 2, 0))
    makeSpinner(Vector3.new(248, 2, 0))
    makeSpinner(Vector3.new(268, 2, 0))

    for i = 1, 3 do
        spawnCoin(Vector3.new(210 + i * 15, 4, 0))
    end

    -- ── Checkpoint 2 ─────────────────────────────────────────────────────────
    local cp2 = makePart("Checkpoint2", Vector3.new(6, 6, 6), Vector3.new(280, 3, 0), "Bright blue")
    cp2.CanCollide = false
    cp2.Transparency = 0.5

    -- ── Stage 4 – Narrow path with bouncing hazards ───────────────────────────
    makePart("Platform5", Vector3.new(80, 2, 4), Vector3.new(340, 0, 0), "Bright yellow")

    -- Bouncing killer balls
    local function makeBounceBall(pos)
        local ball = Instance.new("Part")
        ball.Name      = "BounceBall"
        ball.Shape     = Enum.PartType.Ball
        ball.Size      = Vector3.new(5, 5, 5)
        ball.Position  = pos
        ball.Anchored  = true
        ball.BrickColor = BrickColor.new("Really red")
        ball.Material  = Enum.Material.Neon
        ball.CanCollide = true
        ball.Parent    = mapFolder

        local startT = tick()
        RunService.Heartbeat:Connect(function()
            if not ball.Parent then return end
            local bounce = math.abs(math.sin((tick() - startT) * 2)) * 6
            ball.CFrame = CFrame.new(pos + Vector3.new(0, bounce, 0))
        end)
    end

    makeBounceBall(Vector3.new(310, 5, 0))
    makeBounceBall(Vector3.new(330, 5, 0))
    makeBounceBall(Vector3.new(355, 5, 0))
    makeBounceBall(Vector3.new(375, 5, 0))

    for i = 1, 4 do
        spawnCoin(Vector3.new(298 + i * 18, 4, 0))
    end

    -- ── Final Goal ────────────────────────────────────────────────────────────
    local goal = makePart("FinishLine", Vector3.new(20, 2, 20), Vector3.new(400, 0, 0), "Bright green")

    local trophy = makePart("Trophy", Vector3.new(4, 8, 4), Vector3.new(400, 5, 0), "Bright yellow")
    trophy.Material = Enum.Material.Neon

    -- Kill bricks (lava) – the void beneath each gap
    local function makeLava(x, sizeX)
        local lava = makePart("Lava_"..x, Vector3.new(sizeX, 2, 20), Vector3.new(x, -10, 0), "Really red")
        lava.CanCollide = true
        lava.Material   = Enum.Material.Neon
        return lava
    end

    makeLava(90,  8)
    makeLava(126, 8)

    -- ── Checkpoint & Finish touch handlers ───────────────────────────────────
    cp1.Touched:Connect(function(hit)
        local player = Players:GetPlayerFromCharacter(hit.Parent)
        if player then
            playerCheckpoints[player] = cp1.CFrame
            local ls = player:FindFirstChild("leaderstats")
            if ls and ls.Stage.Value < 2 then
                ls.Stage.Value = 2
            end
            CheckpointSaved:FireClient(player, 1)
        end
    end)

    cp2.Touched:Connect(function(hit)
        local player = Players:GetPlayerFromCharacter(hit.Parent)
        if player then
            playerCheckpoints[player] = cp2.CFrame
            local ls = player:FindFirstChild("leaderstats")
            if ls and ls.Stage.Value < 3 then
                ls.Stage.Value = 3
            end
            CheckpointSaved:FireClient(player, 2)
        end
    end)

    goal.Touched:Connect(function(hit)
        local player = Players:GetPlayerFromCharacter(hit.Parent)
        if player then
            local ls = player:FindFirstChild("leaderstats")
            if ls then
                ls.Stage.Value = 4   -- "Finished!"
                ls.Coins.Value += 100 -- Bonus
            end
            CoinCollected:FireClient(player, 100)
            -- Reset player back to spawn after a short celebration
            task.delay(3, function()
                playerCheckpoints[player] = nil
                if player.Character then
                    player:LoadCharacter()
                end
            end)
        end
    end)

    -- Kill bricks kill players
    for _, obj in ipairs(mapFolder:GetChildren()) do
        if obj.Name:sub(1, 4) == "Lava" then
            obj.Touched:Connect(function(hit)
                local hum = hit.Parent:FindFirstChildWhichIsA("Humanoid")
                if hum then hum.Health = 0 end
            end)
        end
        if obj.Name == "SpinBlade" or obj.Name == "BounceBall" then
            obj.Touched:Connect(function(hit)
                local hum = hit.Parent:FindFirstChildWhichIsA("Humanoid")
                if hum then hum.Health = 0 end
            end)
        end
    end
end

-- ── Sky & Lighting ────────────────────────────────────────────────────────────
local function setupLighting()
    local Lighting = game:GetService("Lighting")
    Lighting.Ambient       = Color3.fromRGB(100, 100, 100)
    Lighting.OutdoorAmbient = Color3.fromRGB(120, 120, 140)
    Lighting.Brightness    = 2
    Lighting.ClockTime     = 14

    local sky = Instance.new("Sky")
    sky.SkyboxBk = "rbxassetid://1527389298"
    sky.SkyboxDn = "rbxassetid://1527389331"
    sky.SkyboxFt = "rbxassetid://1527389307"
    sky.SkyboxLf = "rbxassetid://1527389320"
    sky.SkyboxRt = "rbxassetid://1527389316"
    sky.SkyboxUp = "rbxassetid://1527389345"
    sky.Parent   = Lighting
end

-- ── Player Lifecycle ──────────────────────────────────────────────────────────
local function onPlayerAdded(player)
    setupLeaderboard(player)
    playerCheckpoints[player] = nil

    player.CharacterAdded:Connect(function(character)
        -- Brief wait for the character to fully load
        task.wait(0.1)
        respawnAtCheckpoint(player)

        local humanoid = character:WaitForChild("Humanoid")
        humanoid.Died:Connect(function()
            PlayerDied:FireClient(player)
            task.wait(character:WaitForChild("Humanoid").BreakJointsOnDeath and 1 or 3)
        end)
    end)
end

local function onPlayerRemoving(player)
    playerCheckpoints[player] = nil
end

-- ── Init ──────────────────────────────────────────────────────────────────────
buildMap()
setupLighting()

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

-- Handle players already in-game (Play Solo)
for _, player in ipairs(Players:GetPlayers()) do
    onPlayerAdded(player)
end

print("[GameManager] Server initialised – Obstacle Course ready!")
