-- Anti-AFK: one active Idled connection per session; rerunning replaces it.
local Players = game:GetService("Players")
local VirtualUser = game:GetService("VirtualUser")
local env = (type(getgenv) == "function" and getgenv()) or _G
local old = env.ApexAntiAfkConnection
if old then pcall(function() old:Disconnect() end) end
local busy = false
env.ApexAntiAfkConnection = Players.LocalPlayer.Idled:Connect(function()
    if busy then return end
    local camera = workspace.CurrentCamera
    if not camera then return end
    busy = true
    local frame = camera.CFrame
    pcall(function() VirtualUser:Button2Down(Vector2.zero, frame) end)
    task.wait(1)
    pcall(function() VirtualUser:Button2Up(Vector2.zero, frame) end)
    busy = false
end)
