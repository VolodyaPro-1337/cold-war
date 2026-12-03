local Players = game:GetService("Players")
local lines = {"Cold War player diagnostics v3", "PlaceId=" .. game.PlaceId}
local function add(value)
    table.insert(lines, value)
end
local list = Players:GetPlayers()
add("Players=" .. #list)
for _, player in ipairs(list) do
    local ok, err = pcall(function()
        local character = player.Character
        add("Player=" .. player.Name .. " | Local=" .. tostring(player == Players.LocalPlayer) .. " | Team=" .. (player.Team and player.Team.Name or "none"))
        if not character then
            add("Character=missing")
            return
        end
        add("Character=" .. character:GetFullName())
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        add("Health=" .. (humanoid and tostring(humanoid.Health) or "unknown") .. " | Root=" .. tostring(character:FindFirstChild("HumanoidRootPart") ~= nil) .. " | Head=" .. tostring(character:FindFirstChild("Head") ~= nil))
        local parts = {}
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("BasePart") and #parts < 20 then
                table.insert(parts, child.Name)
            end
        end
        add("Parts=" .. table.concat(parts, ", "))
    end)
    if not ok then add("Error=" .. tostring(err)) end
    task.wait(0.03)
end
add("Complete")
local report = table.concat(lines, "\n") .. "\n"
if type(writefile) == "function" then
    local ok, err = pcall(writefile, "cold_war_diagnostics.txt", report)
    if ok then
        print("[Cold War Diagnostics v3] Saved cold_war_diagnostics.txt (" .. #report .. " bytes)")
    else
        warn("[Cold War Diagnostics v3] Save failed: " .. tostring(err))
    end
else
    warn("[Cold War Diagnostics v3] writefile unavailable")
end