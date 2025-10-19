-- Configuration system for Bedwars Client

local Config = {}

-- Default configuration
Config.Defaults = {
    -- Auto Bridge
    AutoBridge = {
        Enabled = false,
        BlockType = "Wool",
        Delay = 0.1,
        MaxDistance = 50,
        SafeMode = true
    },
    
    -- Auto Sword
    AutoSword = {
        Enabled = false,
        Priority = {"Diamond Sword", "Iron Sword", "Stone Sword", "Wooden Sword"},
        Delay = 0.05
    },
    
    -- Auto Armor
    AutoArmor = {
        Enabled = false,
        Priority = {"Diamond Armor", "Iron Armor", "Leather Armor"},
        Delay = 0.1
    },
    
    -- Auto Tool
    AutoTool = {
        Enabled = false,
        Priority = {"Diamond Pickaxe", "Iron Pickaxe", "Stone Pickaxe", "Wooden Pickaxe"},
        Delay = 0.1
    },
    
    -- Auto Sprint
    AutoSprint = {
        Enabled = false,
        AlwaysOn = true
    },
    
    -- Auto Jump
    AutoJump = {
        Enabled = false,
        JumpHeight = 50,
        Delay = 0.1
    },
    
    -- ESP
    ESP = {
        Enabled = false,
        Players = {
            Enabled = true,
            ShowName = true,
            ShowHealth = true,
            ShowDistance = true,
            ShowTeam = true,
            Color = Color3.fromRGB(255, 0, 0)
        },
        Beds = {
            Enabled = true,
            ShowDistance = true,
            Color = Color3.fromRGB(255, 255, 0)
        },
        Items = {
            Enabled = true,
            ShowName = true,
            ShowDistance = true,
            MinValue = 1,
            Color = Color3.fromRGB(0, 255, 0)
        },
        Tracers = {
            Enabled = false,
            Color = Color3.fromRGB(255, 255, 255)
        }
    },
    
    -- Safety
    Safety = {
        AntiAFK = true,
        SafeMode = true,
        RandomDelays = true,
        MaxDelay = 0.2
    },
    
    -- GUI
    GUI = {
        Theme = "Dark",
        Position = UDim2.new(0, 10, 0, 10),
        Size = UDim2.new(0, 300, 0, 400)
    }
}

-- Current configuration
Config.Settings = {}

-- Initialize configuration
function Config:Initialize()
    -- Load saved settings or use defaults
    local success, savedSettings = pcall(function()
        return game:GetService("HttpService"):JSONDecode(
            game:GetService("Players").LocalPlayer:GetAttribute("BedwarsClientConfig") or "{}"
        )
    end)
    
    if success and savedSettings then
        self.Settings = self:MergeTables(self.Defaults, savedSettings)
    else
        self.Settings = self:DeepCopy(self.Defaults)
    end
end

-- Get a setting value
function Config:Get(path)
    local keys = string.split(path, ".")
    local current = self.Settings
    
    for _, key in pairs(keys) do
        if current and type(current) == "table" then
            current = current[key]
        else
            return nil
        end
    end
    
    return current
end

-- Set a setting value
function Config:Set(path, value)
    local keys = string.split(path, ".")
    local current = self.Settings
    
    for i = 1, #keys - 1 do
        local key = keys[i]
        if not current[key] or type(current[key]) ~= "table" then
            current[key] = {}
        end
        current = current[key]
    end
    
    current[keys[#keys]] = value
    self:Save()
end

-- Toggle a boolean setting
function Config:Toggle(path)
    local current = self:Get(path)
    if type(current) == "boolean" then
        self:Set(path, not current)
        return not current
    end
    return current
end

-- Save configuration
function Config:Save()
    local success, err = pcall(function()
        local json = game:GetService("HttpService"):JSONEncode(self.Settings)
        game:GetService("Players").LocalPlayer:SetAttribute("BedwarsClientConfig", json)
    end)
    
    if not success then
        warn("Failed to save configuration: " .. tostring(err))
    end
end

-- Deep copy a table
function Config:DeepCopy(original)
    local copy = {}
    for key, value in pairs(original) do
        if type(value) == "table" then
            copy[key] = self:DeepCopy(value)
        else
            copy[key] = value
        end
    end
    return copy
end

-- Merge two tables (second table takes priority)
function Config:MergeTables(default, override)
    local result = self:DeepCopy(default)
    
    for key, value in pairs(override) do
        if type(value) == "table" and type(result[key]) == "table" then
            result[key] = self:MergeTables(result[key], value)
        else
            result[key] = value
        end
    end
    
    return result
end

-- Reset to defaults
function Config:Reset()
    self.Settings = self:DeepCopy(self.Defaults)
    self:Save()
end

-- Get all settings
function Config:GetAll()
    return self.Settings
end

-- Initialize on load
Config:Initialize()

return Config