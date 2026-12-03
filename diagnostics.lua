local Players = game:GetService("Players")
local lines = {}
local filename = "cold_war_diagnostics.txt"

local function log(message)
    local line = "[Cold War Diagnostics] " .. tostring(message)
    table.insert(lines, line)
    print(line)
end

log("PlaceId=" .. game.PlaceId)
log("Players=" .. #Players:GetPlayers())
for _, player in ipairs(Players:GetPlayers()) do
    local ok, err = pcall(function()
        local character = player.Character
        log("Player=" .. player.Name .. " | Local=" .. tostring(player == Players.LocalPlayer))
        log("Team=" .. (player.Team and player.Team.Name or "none"))
        log("Character=" .. (character and character:GetFullName() or "missing"))
        if not character then return end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        log("Humanoid=" .. tostring(humanoid ~= nil) .. " | Health=" .. (humanoid and tostring(humanoid.Health) or "unknown"))
        log("Root=" .. tostring(character:FindFirstChild("HumanoidRootPart") ~= nil) .. " | Head=" .. tostring(character:FindFirstChild("Head") ~= nil))
        for _, child in ipairs(character:GetDescendants()) do
            log("Object=" .. child:GetFullName() .. " | Class=" .. child.ClassName)
        end
    end)
    if not ok then log("Error=" .. tostring(err)) end
end
log("Complete")

local report = table.concat(lines, "\n") .. "\n"
if type(writefile) == "function" then
    local ok, err = pcall(writefile, filename, report)
    if ok then
        print("[Cold War Diagnostics] Saved to executor workspace/" .. filename)
    else
        warn("[Cold War Diagnostics] File save failed: " .. tostring(err))
    end
else
    warn("[Cold War Diagnostics] writefile unavailable. Report is in F9 console.")
end