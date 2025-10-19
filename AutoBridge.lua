-- Auto Bridge module for Bedwars Client

local AutoBridge = {}
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Utils = require(script.Utils)

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- Module state
AutoBridge.Enabled = false
AutoBridge.Client = nil
AutoBridge.Connection = nil
AutoBridge.LastPlaceTime = 0
AutoBridge.BlockType = "Wool"
AutoBridge.Delay = 0.1
AutoBridge.MaxDistance = 50
AutoBridge.SafeMode = true

-- Initialize module
function AutoBridge:Initialize(client)
    self.Client = client
    self:LoadSettings()
end

-- Load settings from config
function AutoBridge:LoadSettings()
    if not self.Client or not self.Client.Config then return end
    
    local config = self.Client.Config
    self.Enabled = config:Get("AutoBridge.Enabled") or false
    self.BlockType = config:Get("AutoBridge.BlockType") or "Wool"
    self.Delay = config:Get("AutoBridge.Delay") or 0.1
    self.MaxDistance = config:Get("AutoBridge.MaxDistance") or 50
    self.SafeMode = config:Get("AutoBridge.SafeMode") or true
end

-- Update settings
function AutoBridge:UpdateSettings()
    if not self.Client or not self.Client.Config then return end
    
    local config = self.Client.Config
    config:Set("AutoBridge.Enabled", self.Enabled)
    config:Set("AutoBridge.BlockType", self.BlockType)
    config:Set("AutoBridge.Delay", self.Delay)
    config:Set("AutoBridge.MaxDistance", self.MaxDistance)
    config:Set("AutoBridge.SafeMode", self.SafeMode)
end

-- Enable auto bridge
function AutoBridge:Enable()
    self.Enabled = true
    self:UpdateSettings()
    self:Start()
end

-- Disable auto bridge
function AutoBridge:Disable()
    self.Enabled = false
    self:UpdateSettings()
    self:Stop()
end

-- Toggle auto bridge
function AutoBridge:Toggle()
    if self.Enabled then
        self:Disable()
    else
        self:Enable()
    end
    return self.Enabled
end

-- Start auto bridge
function AutoBridge:Start()
    if self.Connection then
        self.Connection:Disconnect()
    end
    
    self.Connection = RunService.Heartbeat:Connect(function()
        self:Update()
    end)
end

-- Stop auto bridge
function AutoBridge:Stop()
    if self.Connection then
        self.Connection:Disconnect()
        self.Connection = nil
    end
end

-- Main update loop
function AutoBridge:Update()
    if not self.Enabled then return end
    
    local character = Utils.GetCharacter(LocalPlayer)
    if not character then return end
    
    local humanoid = Utils.GetHumanoid(LocalPlayer)
    if not humanoid then return end
    
    -- Check if player is moving forward
    if not self:IsMovingForward() then return end
    
    -- Check if we need to place a block
    if not self:ShouldPlaceBlock() then return end
    
    -- Place block
    self:PlaceBlock()
end

-- Check if player is moving forward
function AutoBridge:IsMovingForward()
    local character = Utils.GetCharacter(LocalPlayer)
    if not character then return false end
    
    local humanoid = Utils.GetHumanoid(LocalPlayer)
    if not humanoid then return false end
    
    local moveVector = humanoid.MoveDirection
    local lookDirection = character:GetPrimaryPartCFrame().LookVector
    
    -- Check if moving forward relative to camera
    local dot = moveVector:Dot(lookDirection)
    return dot > 0.5
end

-- Check if we should place a block
function AutoBridge:ShouldPlaceBlock()
    local currentTime = tick()
    if currentTime - self.LastPlaceTime < self.Delay then
        return false
    end
    
    local character = Utils.GetCharacter(LocalPlayer)
    if not character then return false end
    
    local rootPart = Utils.GetRootPart(LocalPlayer)
    if not rootPart then return false end
    
    -- Check if there's a gap in front of us
    local lookDirection = character:GetPrimaryPartCFrame().LookVector
    local checkPosition = rootPart.Position + lookDirection * 4
    
    -- Raycast to check for ground
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    raycastParams.FilterDescendantsInstances = {character}
    
    local raycastResult = workspace:Raycast(checkPosition, Vector3.new(0, -10, 0), raycastParams)
    
    -- If no ground found, we need to place a block
    return raycastResult == nil
end

-- Place a block
function AutoBridge:PlaceBlock()
    local character = Utils.GetCharacter(LocalPlayer)
    if not character then return end
    
    local backpack = character:FindFirstChild("Backpack")
    if not backpack then return end
    
    -- Find the block tool
    local blockTool = self:GetBlockTool()
    if not blockTool then return end
    
    -- Equip the tool
    local humanoid = Utils.GetHumanoid(LocalPlayer)
    if not humanoid then return end
    
    humanoid:EquipTool(blockTool)
    
    -- Wait a bit for tool to equip
    wait(0.1)
    
    -- Place the block
    local rootPart = Utils.GetRootPart(LocalPlayer)
    if not rootPart then return end
    
    local lookDirection = character:GetPrimaryPartCFrame().LookVector
    local placePosition = rootPart.Position + lookDirection * 4
    
    -- Check if position is safe
    if self.SafeMode and not Utils.IsPositionSafe(placePosition) then
        return
    end
    
    -- Click to place block
    mouse1click()
    
    self.LastPlaceTime = tick()
end

-- Get block tool from inventory
function AutoBridge:GetBlockTool()
    local character = Utils.GetCharacter(LocalPlayer)
    if not character then return nil end
    
    local backpack = character:FindFirstChild("Backpack")
    if not backpack then return nil end
    
    -- Look for block tools in priority order
    local blockTypes = {"Wool", "Wood", "Stone", "Iron", "Diamond"}
    
    for _, blockType in pairs(blockTypes) do
        for _, tool in pairs(backpack:GetChildren()) do
            if tool:IsA("Tool") and tool.Name:find(blockType) then
                return tool
            end
        end
    end
    
    return nil
end

-- Set block type
function AutoBridge:SetBlockType(blockType)
    self.BlockType = blockType
    self:UpdateSettings()
end

-- Set delay
function AutoBridge:SetDelay(delay)
    self.Delay = math.max(0.05, delay)
    self:UpdateSettings()
end

-- Set max distance
function AutoBridge:SetMaxDistance(distance)
    self.MaxDistance = math.max(1, distance)
    self:UpdateSettings()
end

-- Set safe mode
function AutoBridge:SetSafeMode(safeMode)
    self.SafeMode = safeMode
    self:UpdateSettings()
end

-- Get status
function AutoBridge:GetStatus()
    return {
        Enabled = self.Enabled,
        BlockType = self.BlockType,
        Delay = self.Delay,
        MaxDistance = self.MaxDistance,
        SafeMode = self.SafeMode
    }
end

-- Cleanup
function AutoBridge:Cleanup()
    self:Stop()
end

return AutoBridge