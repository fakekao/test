-- Roblox Bedwars Client
-- Main entry point

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- Load modules
local Config = require(script.Config)
local GUI = require(script.GUI)
local Utils = require(script.Utils)
local ESP = require(script.ESP)
local AutoBridge = require(script.AutoBridge)
local AutoSword = require(script.AutoSword)
local AutoArmor = require(script.AutoArmor)
local AutoTool = require(script.AutoTool)
local AutoSprint = require(script.AutoSprint)
local AutoJump = require(script.AutoJump)
local ChatLogger = require(script.ChatLogger)
local Statistics = require(script.Statistics)

-- Client state
local Client = {
    Loaded = false,
    Config = Config,
    GUI = nil,
    Modules = {},
    Connections = {},
    Statistics = Statistics
}

-- Initialize client
function Client:Initialize()
    if self.Loaded then return end
    
    print("Loading Bedwars Client...")
    
    -- Load all modules
    self.Modules = {
        AutoBridge = AutoBridge,
        AutoSword = AutoSword,
        AutoArmor = AutoArmor,
        AutoTool = AutoTool,
        AutoSprint = AutoSprint,
        AutoJump = AutoJump,
        ESP = ESP,
        ChatLogger = ChatLogger
    }
    
    -- Initialize GUI
    self.GUI = GUI.new()
    self.GUI:Initialize()
    
    -- Initialize modules
    for name, module in pairs(self.Modules) do
        if module.Initialize then
            module:Initialize(self)
        end
    end
    
    -- Setup connections
    self:SetupConnections()
    
    self.Loaded = true
    print("Bedwars Client loaded successfully!")
    
    -- Show welcome message
    StarterGui:SetCore("SendNotification", {
        Title = "Bedwars Client",
        Text = "Client loaded successfully! Press F9 to open GUI.",
        Duration = 5
    })
end

-- Setup event connections
function Client:SetupConnections()
    -- GUI toggle
    local guiConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        
        if input.KeyCode == Enum.KeyCode.F9 then
            self.GUI:Toggle()
        end
    end)
    
    table.insert(self.Connections, guiConnection)
    
    -- Player added/removed
    local playerAddedConnection = Players.PlayerAdded:Connect(function(player)
        if player ~= LocalPlayer then
            self:OnPlayerAdded(player)
        end
    end)
    
    local playerRemovingConnection = Players.PlayerRemoving:Connect(function(player)
        self:OnPlayerRemoved(player)
    end)
    
    table.insert(self.Connections, playerAddedConnection)
    table.insert(self.Connections, playerRemovingConnection)
    
    -- Character added
    local characterAddedConnection = LocalPlayer.CharacterAdded:Connect(function(character)
        self:OnCharacterAdded(character)
    end)
    
    table.insert(self.Connections, characterAddedConnection)
end

-- Handle player added
function Client:OnPlayerAdded(player)
    if self.Modules.ESP then
        self.Modules.ESP:AddPlayer(player)
    end
end

-- Handle player removed
function Client:OnPlayerRemoved(player)
    if self.Modules.ESP then
        self.Modules.ESP:RemovePlayer(player)
    end
end

-- Handle character added
function Client:OnCharacterAdded(character)
    -- Wait for character to fully load
    local humanoid = character:WaitForChild("Humanoid", 5)
    if humanoid then
        -- Initialize character-based features
        for name, module in pairs(self.Modules) do
            if module.OnCharacterAdded then
                module:OnCharacterAdded(character)
            end
        end
    end
end

-- Update loop
function Client:Update()
    if not self.Loaded then return end
    
    -- Update all modules
    for name, module in pairs(self.Modules) do
        if module.Update then
            local success, err = pcall(module.Update, module)
            if not success then
                warn("Error updating module " .. name .. ": " .. tostring(err))
            end
        end
    end
    
    -- Update statistics
    if self.Statistics then
        self.Statistics:Update()
    end
end

-- Cleanup
function Client:Cleanup()
    for _, connection in pairs(self.Connections) do
        connection:Disconnect()
    end
    
    for name, module in pairs(self.Modules) do
        if module.Cleanup then
            module:Cleanup()
        end
    end
    
    if self.GUI then
        self.GUI:Destroy()
    end
end

-- Start the client
local function StartClient()
    Client:Initialize()
    
    -- Main update loop
    local updateConnection = RunService.Heartbeat:Connect(function()
        Client:Update()
    end)
    
    -- Cleanup on leave
    game:BindToClose(function()
        updateConnection:Disconnect()
        Client:Cleanup()
    end)
end

-- Start the client
StartClient()

return Client