
--[[ ═══ APEX · INFINITE JUMP · v1 ═══ embedded · offline
      Jump again in mid-air while the jump key is held.
      Re-run to toggle off. ]]
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local G = (type(getgenv) == "function" and getgenv()) or _G
local KEY = "ApexUniversalInfJump"

if type(G[KEY]) == "table" and G[KEY].Enabled then
	pcall(function() G[KEY].Stop() end)
	G[KEY] = nil
	print("[APEX INF JUMP] disabled")
	return
end

local conn
conn = UserInputService.JumpRequest:Connect(function()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 and not UserInputService:GetFocusedTextBox() then
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
	end
end)

G[KEY] = {
	Enabled = true,
	Stop = function() if conn then conn:Disconnect() end end,
}
print("[APEX INF JUMP] enabled · re-run to disable")
