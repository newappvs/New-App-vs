--[[
    HUD.client.lua
    Location: StarterGui  (as a LocalScript inside a ScreenGui)

    Draws the Heads-Up Display:
      • Coin counter (top-right)
      • Stage indicator (top-left)
      • Animated toast notifications (coin collected, checkpoint, finish!)
      • Death / respawn overlay
--]]

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService      = game:GetService("TweenService")

local player = Players.LocalPlayer

-- ── Wait for Remotes ──────────────────────────────────────────────────────────
local Remotes         = ReplicatedStorage:WaitForChild("Remotes")
local CoinCollected   = Remotes:WaitForChild("CoinCollected")
local PlayerDied      = Remotes:WaitForChild("PlayerDied")
local CheckpointSaved = Remotes:WaitForChild("CheckpointSaved")

-- ── Build ScreenGui ───────────────────────────────────────────────────────────
local screenGui = Instance.new("ScreenGui")
screenGui.Name            = "GameHUD"
screenGui.ResetOnSpawn    = false
screenGui.ZIndexBehavior  = Enum.ZIndexBehavior.Sibling
screenGui.Parent          = player.PlayerGui

-- ── Helper: make a label ──────────────────────────────────────────────────────
local function makeLabel(name, text, pos, size, fontSize, bgTransparency)
    local frame = Instance.new("Frame")
    frame.Name              = name .. "Frame"
    frame.Position          = pos
    frame.Size              = size
    frame.BackgroundColor3  = Color3.fromRGB(0, 0, 0)
    frame.BackgroundTransparency = bgTransparency or 0.4
    frame.BorderSizePixel   = 0
    frame.Parent            = screenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame

    local label = Instance.new("TextLabel")
    label.Name              = name
    label.Text              = text
    label.Size              = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextColor3        = Color3.fromRGB(255, 255, 255)
    label.TextScaled        = true
    label.Font              = Enum.Font.GothamBold
    label.Parent            = frame

    return label, frame
end

-- ── Coin Display (top-right) ──────────────────────────────────────────────────
local coinLabel, coinFrame = makeLabel(
    "CoinLabel",
    "🪙 0",
    UDim2.new(1, -170, 0, 10),
    UDim2.new(0, 160, 0, 50)
)

-- ── Stage Display (top-left) ──────────────────────────────────────────────────
local stageLabel, stageFrame = makeLabel(
    "StageLabel",
    "Stage 1",
    UDim2.new(0, 10, 0, 10),
    UDim2.new(0, 160, 0, 50)
)

-- ── Toast Notification ────────────────────────────────────────────────────────
local toastLabel, toastFrame = makeLabel(
    "Toast",
    "",
    UDim2.new(0.5, -150, 0, 80),
    UDim2.new(0, 300, 0, 60),
    14,
    0.2
)
toastFrame.Visible = false

local function showToast(message, colour)
    toastLabel.Text       = message
    toastLabel.TextColor3 = colour or Color3.fromRGB(255, 255, 255)
    toastFrame.Visible    = true
    toastFrame.Position   = UDim2.new(0.5, -150, 0, 80)
    toastFrame.BackgroundTransparency = 0.2

    -- Fade out after 2 seconds
    task.delay(2, function()
        local tween = TweenService:Create(toastFrame,
            TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { BackgroundTransparency = 1 }
        )
        local tween2 = TweenService:Create(toastLabel,
            TweenInfo.new(0.5),
            { TextTransparency = 1 }
        )
        tween:Play(); tween2:Play()
        tween.Completed:Wait()
        toastFrame.Visible = false
        toastLabel.TextTransparency = 0
    end)
end

-- ── Death Overlay ─────────────────────────────────────────────────────────────
local deathFrame = Instance.new("Frame")
deathFrame.Name              = "DeathOverlay"
deathFrame.Size              = UDim2.new(1, 0, 1, 0)
deathFrame.BackgroundColor3  = Color3.fromRGB(180, 0, 0)
deathFrame.BackgroundTransparency = 1
deathFrame.ZIndex            = 10
deathFrame.Parent            = screenGui

local deathLabel = Instance.new("TextLabel")
deathLabel.Text              = "You Died!\nRespawning..."
deathLabel.Size              = UDim2.new(1, 0, 1, 0)
deathLabel.BackgroundTransparency = 1
deathLabel.TextColor3        = Color3.fromRGB(255, 255, 255)
deathLabel.TextScaled        = true
deathLabel.Font              = Enum.Font.GothamBold
deathLabel.ZIndex            = 11
deathLabel.Parent            = deathFrame

-- ── Poll Leaderstats ──────────────────────────────────────────────────────────
task.spawn(function()
    local ls = player:WaitForChild("leaderstats")
    local coinsVal = ls:WaitForChild("Coins")
    local stageVal = ls:WaitForChild("Stage")

    local STAGE_NAMES = { "Stage 1", "Stage 2", "Stage 3", "Finished! 🏆" }

    coinsVal.Changed:Connect(function(val)
        coinLabel.Text = "🪙 " .. val
    end)

    stageVal.Changed:Connect(function(val)
        stageLabel.Text = STAGE_NAMES[val] or ("Stage " .. val)
        if val == 4 then
            showToast("You finished! +100 bonus coins 🏆", Color3.fromRGB(255, 215, 0))
        end
    end)
end)

-- ── Remote callbacks ──────────────────────────────────────────────────────────
CoinCollected:OnClientEvent(function(amount)
    if amount == 100 then return end  -- handled by stage change above
    showToast("+" .. amount .. " coins!", Color3.fromRGB(255, 220, 0))
end)

CheckpointSaved:OnClientEvent(function(stageNum)
    showToast("Checkpoint " .. stageNum .. " saved! ✔", Color3.fromRGB(0, 200, 255))
end)

PlayerDied:OnClientEvent(function()
    -- Flash red overlay
    deathFrame.BackgroundTransparency = 0.3
    task.delay(1.5, function()
        TweenService:Create(deathFrame, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
    end)
end)

print("[HUD] Loaded for", player.Name)
