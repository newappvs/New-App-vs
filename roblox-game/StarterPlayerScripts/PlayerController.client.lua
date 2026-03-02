--[[
    PlayerController.client.lua
    Location: StarterPlayerScripts

    Client-side player controller.
    Handles camera tweaks, jump / speed power-ups,
    and connects to server remote events.
--]]

local Players          = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local RunService        = game:GetService("RunService")

local player    = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid  = character:WaitForChild("Humanoid")
local camera    = workspace.CurrentCamera

-- ── Wait for remotes ──────────────────────────────────────────────────────────
local Remotes         = ReplicatedStorage:WaitForChild("Remotes")
local CoinCollected   = Remotes:WaitForChild("CoinCollected")
local PlayerDied      = Remotes:WaitForChild("PlayerDied")
local CheckpointSaved = Remotes:WaitForChild("CheckpointSaved")

-- ── Player Stats ──────────────────────────────────────────────────────────────
local BASE_WALKSPEED = 18
local BASE_JUMPPOWER = 50

humanoid.WalkSpeed = BASE_WALKSPEED
humanoid.JumpPower = BASE_JUMPPOWER

-- ── Camera Setup ──────────────────────────────────────────────────────────────
camera.CameraType = Enum.CameraType.Custom

-- ── Double-jump mechanic ──────────────────────────────────────────────────────
local canDoubleJump   = false
local hasDoubleJumped = false

humanoid.StateChanged:Connect(function(_, newState)
    if newState == Enum.HumanoidStateType.Jumping then
        canDoubleJump   = true
        hasDoubleJumped = false
    elseif newState == Enum.HumanoidStateType.Landed then
        canDoubleJump   = false
        hasDoubleJumped = false
    elseif newState == Enum.HumanoidStateType.Freefall then
        -- Allow double jump only while in air
    end
end)

UserInputService.JumpRequest:Connect(function()
    if canDoubleJump and not hasDoubleJumped then
        hasDoubleJumped = true
        canDoubleJump   = false
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- ── Speed Boost (hold Shift) ──────────────────────────────────────────────────
local isSprinting = false

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
        isSprinting = true
        humanoid.WalkSpeed = BASE_WALKSPEED * 1.7
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
        isSprinting = false
        humanoid.WalkSpeed = BASE_WALKSPEED
    end
end)

-- ── Re-apply speed when character reloads ─────────────────────────────────────
player.CharacterAdded:Connect(function(char)
    character = char
    humanoid  = char:WaitForChild("Humanoid")
    humanoid.WalkSpeed = BASE_WALKSPEED
    humanoid.JumpPower = BASE_JUMPPOWER

    canDoubleJump   = false
    hasDoubleJumped = false

    humanoid.StateChanged:Connect(function(_, newState)
        if newState == Enum.HumanoidStateType.Jumping then
            canDoubleJump   = true
            hasDoubleJumped = false
        elseif newState == Enum.HumanoidStateType.Landed then
            canDoubleJump   = false
            hasDoubleJumped = false
        end
    end)
end)

-- ── Remote callbacks ──────────────────────────────────────────────────────────
CoinCollected:OnClientEvent(function(amount)
    -- Feedback is handled in HUD script via the same event
    -- (Additional VFX could go here)
end)

PlayerDied:OnClientEvent(function()
    -- Respawn feedback handled by StarterGui HUD
end)

CheckpointSaved:OnClientEvent(function(stageNum)
    -- Checkpoint feedback handled by HUD
end)

print("[PlayerController] Client initialised for", player.Name)
