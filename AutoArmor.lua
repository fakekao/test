-- Auto Armor module for Bedwars Client

local AutoArmor = {}
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Utils = require(script.Utils)

local LocalPlayer = Players.LocalPlayer

-- Module state
AutoArmor.Enabled = false
AutoArmor.Client = nil
AutoArmor.Connection = nil
AutoArmor.LastEquipTime = 0
AutoArmor.Priority = {"Diamond Armor", "Iron Armor", "Leather Armor"}
AutoArmor.Delay = 0.1

-- Initialize module
function AutoArmor:Initialize(client)
    self.Client = client
    self:LoadSettings()
end

-- Load settings from config
function AutoArmor:LoadSettings()
    if not self.Client or not self.Client.Config then return end
    
    local config = self.Client.Config
    self.Enabled = config:Get("AutoArmor.Enabled") or false
    self.Priority = config:Get("AutoArmor.Priority") or {"Diamond Armor", "Iron Armor", "Leather Armor"}
    self.Delay = config:Get("AutoArmor.Delay") or 0.1
end

-- Update settings
function AutoArmor:UpdateSettings()
    if not self.Client or not self.Client.Config then return end
    
    local config = self.Client.Config
    config:Set("AutoArmor.Enabled", self.Enabled)
    config:Set("AutoArmor.Priority", self.Priority)
    config:Set("AutoArmor.Delay", self.Delay)
end

-- Enable auto armor
function AutoArmor:Enable()
    self.Enabled = true
    self:UpdateSettings()
    self:Start()
end

-- Disable auto armor
function AutoArmor:Disable()
    self.Enabled = false
    self:UpdateSettings()
    self:Stop()
end

-- Toggle auto armor
function AutoArmor:Toggle()
    if self.Enabled then
        self:Disable()
    else
        self:Enable()
    end
    return self.Enabled
end

-- Start auto armor
function AutoArmor:Start()
    if self.Connection then
        self.Connection:Disconnect()
    end
    
    self.Connection = RunService.Heartbeat:Connect(function()
        self:Update()
    end)
end

-- Stop auto armor
function AutoArmor:Stop()
    if self.Connection then
        self.Connection:Disconnect()
        self.Connection = nil
    end
end

-- Main update loop
function AutoArmor:Update()
    if not self.Enabled then return end
    
    local currentTime = tick()
    if currentTime - self.LastEquipTime < self.Delay then
        return
    end
    
    local character = Utils.GetCharacter(LocalPlayer)
    if not character then return end
    
    -- Check if we need to equip armor
    if not self:ShouldEquipArmor() then return end
    
    -- Equip best armor
    self:EquipBestArmor()
    
    self.LastEquipTime = currentTime
end

-- Check if we should equip armor
function AutoArmor:ShouldEquipArmor()
    local character = Utils.GetCharacter(LocalPlayer)
    if not character then return false end
    
    -- Check if we have any armor equipped
    local hasArmor = false
    for _, child in pairs(character:GetChildren()) do
        if child:IsA("Accessory") and self:IsArmor(child) then
            hasArmor = true
            break
        end
    end
    
    -- If no armor, we should equip some
    if not hasArmor then return true end
    
    -- Check if there's better armor available
    local bestArmor = self:GetBestArmor()
    if not bestArmor then return false end
    
    return true -- Always try to equip better armor
end

-- Check if accessory is armor
function AutoArmor:IsArmor(accessory)
    if not accessory or not accessory:IsA("Accessory") then return false end
    
    local name = accessory.Name:lower()
    return name:find("helmet") or name:find("chestplate") or name:find("leggings") or name:find("boots")
end

-- Get the best armor from inventory
function AutoArmor:GetBestArmor()
    local character = Utils.GetCharacter(LocalPlayer)
    if not character then return nil end
    
    local backpack = character:FindFirstChild("Backpack")
    if not backpack then return nil end
    
    local bestArmor = nil
    local bestPriority = math.huge
    
    for _, tool in pairs(backpack:GetChildren()) do
        if tool:IsA("Tool") then
            for i, armorName in pairs(self.Priority) do
                if tool.Name:find(armorName) then
                    if i < bestPriority then
                        bestPriority = i
                        bestArmor = tool
                    end
                    break
                end
            end
        end
    end
    
    return bestArmor
end

-- Equip the best armor
function AutoArmor:EquipBestArmor()
    local bestArmor = self:GetBestArmor()
    if not bestArmor then return end
    
    local character = Utils.GetCharacter(LocalPlayer)
    if not character then return end
    
    local humanoid = Utils.GetHumanoid(LocalPlayer)
    if not humanoid then return end
    
    -- Equip the best armor
    humanoid:EquipTool(bestArmor)
end

-- Set priority list
function AutoArmor:SetPriority(priority)
    self.Priority = priority
    self:UpdateSettings()
end

-- Set delay
function AutoArmor:SetDelay(delay)
    self.Delay = math.max(0.01, delay)
    self:UpdateSettings()
end

-- Get status
function AutoArmor:GetStatus()
    return {
        Enabled = self.Enabled,
        Priority = self.Priority,
        Delay = self.Delay
    }
end

-- Cleanup
function AutoArmor:Cleanup()
    self:Stop()
end

return AutoArmor