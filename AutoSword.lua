-- Auto Sword module for Bedwars Client

local AutoSword = {}
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Utils = require(script.Utils)

local LocalPlayer = Players.LocalPlayer

-- Module state
AutoSword.Enabled = false
AutoSword.Client = nil
AutoSword.Connection = nil
AutoSword.LastSwitchTime = 0
AutoSword.Priority = {"Diamond Sword", "Iron Sword", "Stone Sword", "Wooden Sword"}
AutoSword.Delay = 0.05

-- Initialize module
function AutoSword:Initialize(client)
    self.Client = client
    self:LoadSettings()
end

-- Load settings from config
function AutoSword:LoadSettings()
    if not self.Client or not self.Client.Config then return end
    
    local config = self.Client.Config
    self.Enabled = config:Get("AutoSword.Enabled") or false
    self.Priority = config:Get("AutoSword.Priority") or {"Diamond Sword", "Iron Sword", "Stone Sword", "Wooden Sword"}
    self.Delay = config:Get("AutoSword.Delay") or 0.05
end

-- Update settings
function AutoSword:UpdateSettings()
    if not self.Client or not self.Client.Config then return end
    
    local config = self.Client.Config
    config:Set("AutoSword.Enabled", self.Enabled)
    config:Set("AutoSword.Priority", self.Priority)
    config:Set("AutoSword.Delay", self.Delay)
end

-- Enable auto sword
function AutoSword:Enable()
    self.Enabled = true
    self:UpdateSettings()
    self:Start()
end

-- Disable auto sword
function AutoSword:Disable()
    self.Enabled = false
    self:UpdateSettings()
    self:Stop()
end

-- Toggle auto sword
function AutoSword:Toggle()
    if self.Enabled then
        self:Disable()
    else
        self:Enable()
    end
    return self.Enabled
end

-- Start auto sword
function AutoSword:Start()
    if self.Connection then
        self.Connection:Disconnect()
    end
    
    self.Connection = RunService.Heartbeat:Connect(function()
        self:Update()
    end)
end

-- Stop auto sword
function AutoSword:Stop()
    if self.Connection then
        self.Connection:Disconnect()
        self.Connection = nil
    end
end

-- Main update loop
function AutoSword:Update()
    if not self.Enabled then return end
    
    local currentTime = tick()
    if currentTime - self.LastSwitchTime < self.Delay then
        return
    end
    
    local character = Utils.GetCharacter(LocalPlayer)
    if not character then return end
    
    local humanoid = Utils.GetHumanoid(LocalPlayer)
    if not humanoid then return end
    
    -- Check if we need to switch swords
    if not self:ShouldSwitchSword() then return end
    
    -- Switch to best sword
    self:SwitchToBestSword()
    
    self.LastSwitchTime = currentTime
end

-- Check if we should switch swords
function AutoSword:ShouldSwitchSword()
    local character = Utils.GetCharacter(LocalPlayer)
    if not character then return false end
    
    local currentTool = Utils.GetToolInHand()
    if not currentTool then return true end
    
    -- Check if current tool is a sword
    local isSword = false
    for _, swordName in pairs(self.Priority) do
        if currentTool.Name:find(swordName) then
            isSword = true
            break
        end
    end
    
    -- If not a sword, we should switch
    if not isSword then return true end
    
    -- Check if there's a better sword available
    local bestSword = self:GetBestSword()
    if not bestSword then return false end
    
    return bestSword ~= currentTool
end

-- Get the best sword from inventory
function AutoSword:GetBestSword()
    local character = Utils.GetCharacter(LocalPlayer)
    if not character then return nil end
    
    local backpack = character:FindFirstChild("Backpack")
    if not backpack then return nil end
    
    local bestSword = nil
    local bestPriority = math.huge
    
    for _, tool in pairs(backpack:GetChildren()) do
        if tool:IsA("Tool") then
            for i, swordName in pairs(self.Priority) do
                if tool.Name:find(swordName) then
                    if i < bestPriority then
                        bestPriority = i
                        bestSword = tool
                    end
                    break
                end
            end
        end
    end
    
    return bestSword
end

-- Switch to the best sword
function AutoSword:SwitchToBestSword()
    local bestSword = self:GetBestSword()
    if not bestSword then return end
    
    local character = Utils.GetCharacter(LocalPlayer)
    if not character then return end
    
    local humanoid = Utils.GetHumanoid(LocalPlayer)
    if not humanoid then return end
    
    -- Equip the best sword
    humanoid:EquipTool(bestSword)
end

-- Set priority list
function AutoSword:SetPriority(priority)
    self.Priority = priority
    self:UpdateSettings()
end

-- Set delay
function AutoSword:SetDelay(delay)
    self.Delay = math.max(0.01, delay)
    self:UpdateSettings()
end

-- Get status
function AutoSword:GetStatus()
    return {
        Enabled = self.Enabled,
        Priority = self.Priority,
        Delay = self.Delay
    }
end

-- Cleanup
function AutoSword:Cleanup()
    self:Stop()
end

return AutoSword