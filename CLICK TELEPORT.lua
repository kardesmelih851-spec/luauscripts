
--[[ ═══ APEX · CLICK TELEPORT · v1 ═══ embedded · offline
      While enabled: CTRL + Left-Click teleports you to the clicked spot.
      Re-run to toggle off. ]]
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local G = (type(getgenv) == "function" and getgenv()) or _G
local KEY = "ApexUniversalClickTP"

if type(G[KEY]) == "table" and G[KEY].Enabled then
	pcall(function() G[KEY].Stop() end)
	G[KEY] = nil
	print("[APEX CLICK TP] disabled")
	return
end

local mouse = LocalPlayer:GetMouse()
local conn
conn = UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
	if not (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
		or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then return end
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local hit = mouse.Hit
	if not hit then return end
	local target = mouse.Target
	-- Do not teleport to the mouse's arbitrary sky/empty-space hit point.
	if not target or target:IsDescendantOf(char) then return end
	pcall(function()
		root.CFrame = CFrame.new(hit.Position + Vector3.new(0, 3.2, 0))
	end)
end)

G[KEY] = {
	Enabled = true,
	Stop = function() if conn then conn:Disconnect() end end,
}
print("[APEX CLICK TP] enabled · CTRL+click to teleport · re-run to disable")
