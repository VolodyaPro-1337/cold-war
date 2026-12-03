local Players = game:GetService("Players")
local function log(message)
    print("[Cold War Diagnostics] " .. message)
end
log("PlaceId=" .. game.PlaceId)
log("Players=" .. #Players:GetPlayers())
for _, player in ipairs(Players:GetPlayers()) do
    local ok, err = pcall(function()
        local character = player.Character
        log("Player=" .. player.Name .. " | Local=" .. tostring(player == Players.LocalPlayer))
        log("Character=" .. (character and character:GetFullName() or "missing"))
        if not character then return end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        log("Humanoid=" .. tostring(humanoid ~= nil) .. " | Health=" .. (humanoid and tostring(humanoid.Health) or "unknown"))
        log("Root=" .. tostring(character:FindFirstChild("HumanoidRootPart") ~= nil) .. " | Head=" .. tostring(character:FindFirstChild("Head") ~= nil))
        for _, child in ipairs(character:GetChildren()) do
            log("Child=" .. child.Name .. " | Class=" .. child.ClassName)
        end
    end)
    if not ok then log("Error=" .. tostring(err)) end
end
log("Complete")