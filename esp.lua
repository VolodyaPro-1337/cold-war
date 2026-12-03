local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local player = Players.LocalPlayer
local env = getgenv and getgenv() or _G
if env.ColdWarEagle then env.ColdWarEagle() end
local gui = Instance.new("ScreenGui")
gui.Name = "ColdWarEagle"
gui.ResetOnSpawn = false
 gui.Parent = player:WaitForChild("PlayerGui")
local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(280, 190)
panel.Position = UDim2.new(0, 24, 0.5, -95)
panel.BackgroundColor3 = Color3.fromRGB(20, 27, 22)
panel.BorderColor3 = Color3.fromRGB(117, 130, 77)
panel.Parent = gui
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -24, 0, 36)
title.Position = UDim2.fromOffset(12, 4)
title.BackgroundTransparency = 1
title.Text = "ОРЛИНОЕ ЗРЕНИЕ"
title.Font = Enum.Font.Code
title.TextSize = 19
title.TextColor3 = Color3.fromRGB(206, 214, 159)
title.Parent = panel
local toggle = Instance.new("TextButton")
toggle.Position = UDim2.fromOffset(12, 48)
toggle.Size = UDim2.new(1, -24, 0, 36)
toggle.BackgroundColor3 = Color3.fromRGB(49, 65, 40)
toggle.TextColor3 = Color3.fromRGB(222, 230, 184)
toggle.Font = Enum.Font.Code
toggle.TextSize = 16
toggle.Parent = panel
local status = Instance.new("TextLabel")
status.Position = UDim2.fromOffset(12, 90)
status.Size = UDim2.new(1, -24, 0, 28)
status.BackgroundTransparency = 1
status.Font = Enum.Font.Code
status.TextSize = 12
status.TextColor3 = Color3.fromRGB(160, 174, 133)
status.Parent = panel
local distanceLabel = Instance.new("TextLabel")
distanceLabel.Position = UDim2.fromOffset(12, 124)
distanceLabel.Size = UDim2.fromOffset(150, 36)
distanceLabel.BackgroundTransparency = 1
distanceLabel.Text = "ДАЛЬНОСТЬ (studs)"
distanceLabel.Font = Enum.Font.Code
distanceLabel.TextSize = 12
distanceLabel.TextColor3 = Color3.fromRGB(206, 214, 159)
distanceLabel.Parent = panel
local distanceInput = Instance.new("TextBox")
distanceInput.Position = UDim2.fromOffset(166, 124)
distanceInput.Size = UDim2.fromOffset(102, 36)
distanceInput.BackgroundColor3 = Color3.fromRGB(49, 65, 40)
distanceInput.TextColor3 = Color3.fromRGB(222, 230, 184)
distanceInput.Font = Enum.Font.Code
distanceInput.TextSize = 16
distanceInput.ClearTextOnFocus = false
distanceInput.Text = "2000"
distanceInput.Parent = panel
local maxDistance = 2000
local enabled = true
local entries = {}
local connections = {}
local function remove(target)
    local entry = entries[target]
    if entry then
        entry.highlight:Destroy()
        entry.label:Destroy()
        entries[target] = nil
    end
end
local function enemy(target)
    local ownTeam = player.Team and player.Team.Name
    local otherTeam = target.Team and target.Team.Name
    return target ~= player and not player.Neutral and not target.Neutral
        and ((ownTeam == "NATO" and otherTeam == "PACT")
        or (ownTeam == "PACT" and otherTeam == "NATO"))
end
local function create(target, character, head)
    local highlight = Instance.new("Highlight")
    highlight.Adornee = character
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillColor = Color3.fromRGB(201, 111, 58)
    highlight.OutlineColor = Color3.fromRGB(255, 215, 136)
    highlight.FillTransparency = 0.75
    highlight.OutlineTransparency = 0.1
    highlight.Parent = gui
    local billboard = Instance.new("BillboardGui")
    billboard.Adornee = head
    billboard.Size = UDim2.fromOffset(200, 36)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = gui
    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundTransparency = 1
    text.Font = Enum.Font.Code
    text.TextSize = 13
    text.TextColor3 = Color3.fromRGB(255, 215, 136)
    text.TextStrokeTransparency = 0.25
    text.Parent = billboard
    entries[target] = {character = character, highlight = highlight, label = billboard, text = text}
end
local function update()
    local count = 0
    local ownCharacter = player.Character
    local ownRoot = ownCharacter and ownCharacter:FindFirstChild("HumanoidRootPart")
    for _, target in ipairs(Players:GetPlayers()) do
        local character = target.Character
        local head = character and character:FindFirstChild("Head")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local distance = ownRoot and root and (ownRoot.Position - root.Position).Magnitude
        local visible = enabled and distance and distance <= maxDistance and enemy(target) and character and character:IsDescendantOf(workspace)
            and head and root and humanoid and humanoid.Health > 0
        local entry = entries[target]
        if entry and (not visible or entry.character ~= character) then remove(target) end
        if visible then
            if not entries[target] then create(target, character, head) end
            entries[target].text.Text = math.floor(distance) .. " studs"
            count += 1
        end
    end
    toggle.Text = enabled and "[ ВКЛЮЧЕНО ]  •  INSERT" or "[ ВЫКЛЮЧЕНО ]  •  INSERT"
    status.Text = "ЦЕЛЕЙ " .. count .. "  /  " .. (player.Team and player.Team.Name or "ЛОББИ")
end
table.insert(connections, distanceInput.FocusLost:Connect(function()
    local value = tonumber(distanceInput.Text)
    if value and value == value and value > 0 and value < math.huge then
        maxDistance = math.clamp(math.floor(value), 1, 100000)
    end
    distanceInput.Text = tostring(maxDistance)
    update()
end))
local function flip()
    enabled = not enabled
    update()
end
table.insert(connections, toggle.Activated:Connect(flip))
table.insert(connections, Input.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.Insert then flip() end
end))
table.insert(connections, Players.PlayerRemoving:Connect(remove))
local elapsed = 0
table.insert(connections, RunService.Heartbeat:Connect(function(delta)
    elapsed += delta
    if elapsed >= 0.15 then
        elapsed = 0
        update()
    end
end))
-- Clear stale team markers immediately when any player changes team.
local function watch(target)
    table.insert(connections, target:GetPropertyChangedSignal("Team"):Connect(update))
    table.insert(connections, target:GetPropertyChangedSignal("Neutral"):Connect(update))
end
for _, target in ipairs(Players:GetPlayers()) do watch(target) end
table.insert(connections, Players.PlayerAdded:Connect(watch))
env.ColdWarEagle = function()
    for _, connection in ipairs(connections) do connection:Disconnect() end
    for target in pairs(entries) do remove(target) end
    gui:Destroy()
    env.ColdWarEagle = nil
end
update()
print("[Cold War] Eagle Vision loaded. Insert toggles ESP.")