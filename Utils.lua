-- Utility functions for Bedwars Client

local Utils = {}

-- Get player character
function Utils.GetCharacter(player)
    return player and player.Character or nil
end

-- Get player humanoid
function Utils.GetHumanoid(player)
    local character = Utils.GetCharacter(player)
    return character and character:FindFirstChild("Humanoid") or nil
end

-- Get player root part
function Utils.GetRootPart(player)
    local character = Utils.GetCharacter(player)
    return character and character:FindFirstChild("HumanoidRootPart") or nil
end

-- Get player health
function Utils.GetHealth(player)
    local humanoid = Utils.GetHumanoid(player)
    return humanoid and humanoid.Health or 0
end

-- Get player max health
function Utils.GetMaxHealth(player)
    local humanoid = Utils.GetHumanoid(player)
    return humanoid and humanoid.MaxHealth or 100
end

-- Check if player is alive
function Utils.IsAlive(player)
    local humanoid = Utils.GetHumanoid(player)
    return humanoid and humanoid.Health > 0 or false
end

-- Get distance between two positions
function Utils.GetDistance(pos1, pos2)
    return (pos1 - pos2).Magnitude
end

-- Get distance between two players
function Utils.GetPlayerDistance(player1, player2)
    local root1 = Utils.GetRootPart(player1)
    local root2 = Utils.GetRootPart(player2)
    
    if not root1 or not root2 then
        return math.huge
    end
    
    return Utils.GetDistance(root1.Position, root2.Position)
end

-- Get closest player to position
function Utils.GetClosestPlayer(position, excludeSelf)
    local closestPlayer = nil
    local closestDistance = math.huge
    
    for _, player in pairs(game:GetService("Players"):GetPlayers()) do
        if excludeSelf and player == game:GetService("Players").LocalPlayer then
            continue
        end
        
        if Utils.IsAlive(player) then
            local rootPart = Utils.GetRootPart(player)
            if rootPart then
                local distance = Utils.GetDistance(position, rootPart.Position)
                if distance < closestDistance then
                    closestDistance = distance
                    closestPlayer = player
                end
            end
        end
    end
    
    return closestPlayer, closestDistance
end

-- Get all players in range
function Utils.GetPlayersInRange(position, range, excludeSelf)
    local players = {}
    
    for _, player in pairs(game:GetService("Players"):GetPlayers()) do
        if excludeSelf and player == game:GetService("Players").LocalPlayer then
            continue
        end
        
        if Utils.IsAlive(player) then
            local rootPart = Utils.GetRootPart(player)
            if rootPart then
                local distance = Utils.GetDistance(position, rootPart.Position)
                if distance <= range then
                    table.insert(players, {
                        Player = player,
                        Distance = distance
                    })
                end
            end
        end
    end
    
    return players
end

-- Find items on the ground
function Utils.GetItemsOnGround(minValue)
    local items = {}
    local workspace = game:GetService("Workspace")
    
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name:find("Item") then
            local itemValue = obj:FindFirstChild("Value")
            if itemValue and itemValue.Value >= (minValue or 0) then
                table.insert(items, {
                    Object = obj,
                    Value = itemValue.Value,
                    Position = obj.Position
                })
            end
        end
    end
    
    return items
end

-- Find beds
function Utils.GetBeds()
    local beds = {}
    local workspace = game:GetService("Workspace")
    
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name:find("Bed") then
            table.insert(beds, {
                Object = obj,
                Position = obj.Position
            })
        end
    end
    
    return beds
end

-- Get best tool from inventory
function Utils.GetBestTool(priority)
    local character = Utils.GetCharacter(game:GetService("Players").LocalPlayer)
    if not character then return nil end
    
    local backpack = character:FindFirstChild("Backpack")
    if not backpack then return nil end
    
    local bestTool = nil
    local bestPriority = math.huge
    
    for _, tool in pairs(backpack:GetChildren()) do
        if tool:IsA("Tool") then
            for i, priorityName in pairs(priority) do
                if tool.Name:find(priorityName) then
                    if i < bestPriority then
                        bestPriority = i
                        bestTool = tool
                    end
                    break
                end
            end
        end
    end
    
    return bestTool
end

-- Equip tool
function Utils.EquipTool(tool)
    if not tool then return false end
    
    local character = Utils.GetCharacter(game:GetService("Players").LocalPlayer)
    if not character then return false end
    
    local humanoid = Utils.GetHumanoid(game:GetService("Players").LocalPlayer)
    if not humanoid then return false end
    
    humanoid:EquipTool(tool)
    return true
end

-- Get tool in hand
function Utils.GetToolInHand()
    local character = Utils.GetCharacter(game:GetService("Players").LocalPlayer)
    if not character then return nil end
    
    return character:FindFirstChildOfClass("Tool")
end

-- Check if position is safe to walk to
function Utils.IsPositionSafe(position)
    local workspace = game:GetService("Workspace")
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    raycastParams.FilterDescendantsInstances = {Utils.GetCharacter(game:GetService("Players").LocalPlayer)}
    
    local raycastResult = workspace:Raycast(position, Vector3.new(0, -10, 0), raycastParams)
    return raycastResult ~= nil
end

-- Get random delay for safety
function Utils.GetRandomDelay(baseDelay, maxDelay)
    local randomFactor = math.random() * (maxDelay or 0.1)
    return baseDelay + randomFactor
end

-- Format number with commas
function Utils.FormatNumber(num)
    local formatted = tostring(num)
    local k
    while true do
        formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", '%1,%2')
        if k == 0 then
            break
        end
    end
    return formatted
end

-- Color interpolation
function Utils.LerpColor(color1, color2, alpha)
    return Color3.new(
        color1.R + (color2.R - color1.R) * alpha,
        color1.G + (color2.G - color1.G) * alpha,
        color1.B + (color2.B - color1.B) * alpha
    )
end

-- Get team color
function Utils.GetTeamColor(player)
    if player.Team then
        return player.Team.TeamColor.Color
    end
    return Color3.fromRGB(255, 255, 255)
end

-- Check if players are on same team
function Utils.AreSameTeam(player1, player2)
    if not player1.Team or not player2.Team then
        return false
    end
    return player1.Team == player2.Team
end

-- Get direction to target
function Utils.GetDirection(from, to)
    return (to - from).Unit
end

-- Check if target is in field of view
function Utils.IsInFOV(position, fov)
    local camera = workspace.CurrentCamera
    if not camera then return false end
    
    local screenPos = camera:WorldToViewportPoint(position)
    if screenPos.Z < 0 then return false end
    
    local center = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
    local distance = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
    local maxDistance = (camera.ViewportSize.Y / 2) * math.tan(math.rad(fov / 2))
    
    return distance <= maxDistance
end

-- Create notification
function Utils.CreateNotification(title, text, duration)
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = title,
        Text = text,
        Duration = duration or 5
    })
end

-- Wait for condition
function Utils.WaitForCondition(condition, timeout)
    timeout = timeout or 5
    local startTime = tick()
    
    while not condition() and (tick() - startTime) < timeout do
        wait(0.1)
    end
    
    return condition()
end

-- Safe call with error handling
function Utils.SafeCall(func, ...)
    local success, result = pcall(func, ...)
    if not success then
        warn("SafeCall error: " .. tostring(result))
        return nil
    end
    return result
end

return Utils