--[[═══════════════════════════════════════════════════════════════════════════
  NEXUS · RIVALS LEGIT · v4.3
  Four tabs:  AIMBOT · SILENT AIM · ESP · APPLY SKINS (46)
  ---------------------------------------------------------------------------
  * AIMBOT     -> NEXUS AIM CORE: red FOV circle follows your cursor, picks
                  the enemy closest to the cursor, mouse is pulled with
                  (distance / max(1, smoothness / 10)) per frame
  * AUTO CONFIG-> every aimbot / ESP setting is saved to disk automatically
  ---------------------------------------------------------------------------
  * Apply Skins -> 46 Nexus skins + Ultra Rage animator remap (knife excluded)
  * Silent aim  -> same-frame fire + restore (zero flicker)
  * ESP         -> Drawing based, one pass per player
  * UI          -> rail + card layout, animated switches / sliders
═══════════════════════════════════════════════════════════════════════════]]

-- ░░ 0. executor shim · nothing dies silently ░░
if type(task) ~= "table" then
	local function packArgs(...)
		return { n = select("#", ...), ... }
	end
	local function unpackArgs(t)
		return unpack(t, 1, t.n or #t)
	end
	task = {
		wait = function(t) return wait(t or 0) end,
		spawn = function(fn, ...)
			local a = packArgs(...)
			coroutine.wrap(function() fn(unpackArgs(a)) end)()
		end,
		delay = function(t, fn, ...)
			local a = packArgs(...)
			coroutine.wrap(function() wait(t or 0); fn(unpackArgs(a)) end)()
		end,
		defer = function(fn, ...)
			local a = packArgs(...)
			coroutine.wrap(function() fn(unpackArgs(a)) end)()
		end,
	}
end

-- ░░ 1. close the previous copy ░░
pcall(function()
	local g = (type(getgenv) == "function" and getgenv()) or _G
	local prev = g.NexusLegitUnload
	if type(prev) == "function" then
		prev()
		task.wait(0.1)
	end
	g.NexusLegitUnload = nil
	g.NexusUnload = nil
end)

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Env          = (type(getgenv) == "function" and getgenv()) or _G

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	local waitedForPlayer = 0
	while not LocalPlayer and waitedForPlayer < 20 do
		task.wait(0.1)
		waitedForPlayer = waitedForPlayer + 0.1
		LocalPlayer = Players.LocalPlayer
	end
end
if not LocalPlayer then
	warn("[Nexus Legit] LocalPlayer not found · script stopped")
	return
end

local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:FindFirstChild("PlayerGui")
if not PlayerGui then
	local waitedForGui = 0
	while not PlayerGui and waitedForGui < 20 do
		task.wait(0.1)
		waitedForGui = waitedForGui + 0.1
		PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:FindFirstChild("PlayerGui")
	end
end
if not PlayerGui then
	pcall(function() PlayerGui = game:GetService("CoreGui") end)
end
if not PlayerGui then
	warn("[Nexus Legit] PlayerGui not found · script stopped")
	return
end

-- ░░ 2. boot chip: something is on screen the moment the script loads ░░
local BootGui = Instance.new("ScreenGui")
BootGui.Name = "NexusLegitBoot"
BootGui.ResetOnSpawn = false
BootGui.IgnoreGuiInset = true
BootGui.DisplayOrder = 90
pcall(function() BootGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling end)
local bootParentOk = pcall(function() BootGui.Parent = PlayerGui end)
if not bootParentOk then pcall(function() BootGui.Parent = game:GetService("CoreGui") end) end

local BootChip = Instance.new("TextButton")
BootChip.Name = "BootChip"
BootChip.Size = UDim2.fromOffset(206, 28)
BootChip.Position = UDim2.new(0, 14, 1, -48)
BootChip.BackgroundColor3 = Color3.fromRGB(14, 12, 22)
BootChip.BackgroundTransparency = 0.08
BootChip.BorderSizePixel = 0
BootChip.AutoButtonColor = false
BootChip.Text = ""
BootChip.Parent = BootGui
pcall(function()
	local bc = Instance.new("UICorner")
	bc.CornerRadius = UDim.new(0, 9)
	bc.Parent = BootChip
	local bs = Instance.new("UIStroke")
	bs.Color = Color3.fromRGB(96, 70, 160)
	bs.Thickness = 1
	bs.Parent = BootChip
end)
local BootLabel = Instance.new("TextLabel")
BootLabel.Size = UDim2.new(1, -20, 1, 0)
BootLabel.Position = UDim2.fromOffset(10, 0)
BootLabel.BackgroundTransparency = 1
BootLabel.Font = Enum.Font.GothamBold
BootLabel.TextSize = 11
BootLabel.TextXAlignment = Enum.TextXAlignment.Left
BootLabel.TextColor3 = Color3.fromRGB(150, 92, 255)
BootLabel.Text = "◈ NEXUS LEGIT v4 · loading"
BootLabel.Parent = BootChip
BootChip.MouseButton1Click:Connect(function()
	if type(NexusTogglePanel) == "function" then
		NexusTogglePanel()
	end
end)
print("[Nexus Legit] v4.4 · boot")

for _, name in ipairs({ "NexusLegitGui", "NexusLegitUI", "NexusRivalsGui" }) do
	local old = PlayerGui:FindFirstChild(name)
	if old then old:Destroy() end
end

local Drawing = rawget(_G, "Drawing") or Drawing
if not Drawing and type(getgenv) == "function" then
	pcall(function() Drawing = getgenv().Drawing end)
end

-- ░░ settings ░░
local Cfg = {
	Aimbot        = false,
	AimPart       = "Head",
	AimFOV        = 150,     -- px · normal aimbot FOV circle
	AimSmooth     = 65,      -- small = hard lock, large = smooth
	AimVisible    = true,
	AimRange      = 900,
	AimPredict    = 0.0,
	AimMode       = "Toggle",

	Silent        = false,
	SilentPart    = "Head",
	SilentFOV     = 200,
	SilentRange   = 1200,
	SilentVisible = false,
	SilentDelay   = 0.0,

	ESP           = true,
	ESPBox        = true,
	ESPName       = true,
	ESPDist       = true,
	ESPHealth     = true,
	ESPSkeleton   = false,
	ESPRange      = 1600,

	ShowFOV       = true,

	-- v4.3 · auto config
	AutoConfig    = true,    -- every change is written to disk

	TeamCheck     = false,   -- never target / show teammates

	SkinAutoApply = false,   -- apply the 46 pack on spawn (animations + sounds too)

	-- v4.0 · ESP settings taken from Ultra Rage (source: UltraCombat.Config)
	ESPBoxes      = true,
	ESPHealth     = true,
	ESPSkeleton   = true,
	ESPRainbow    = true,
	ESPTextSize   = 13,
}

-- ░░ settings persistence (when the executor supports writefile) ░░
local CONFIG_PATH = "NexusLegit_v4.json"
local CONFIG_KEYS = {
	"Aimbot", "AimPart", "AimFOV", "AimSmooth", "AimVisible", "AimRange", "AimPredict", "AimMode",
	"Silent", "SilentPart", "SilentFOV", "SilentRange", "SilentVisible", "SilentDelay",
	"ESP", "ESPBox", "ESPName", "ESPDist", "ESPHealth", "ESPSkeleton", "ESPRange",
	"ShowFOV", "TeamCheck", "SkinAutoApply", "AutoConfig",
}

local function saveConfig()
	if type(writefile) ~= "function" then return false end
	return (pcall(function()
		local out = {}
		for _, key in ipairs(CONFIG_KEYS) do
			local value = Cfg[key]
			if type(value) == "boolean" then
				table.insert(out, string.format('"%s":%s', key, tostring(value)))
			elseif type(value) == "number" then
				table.insert(out, string.format('"%s":%s', key, tostring(math.floor(value * 1000 + 0.5) / 1000)))
			elseif type(value) == "string" then
				table.insert(out, string.format('"%s":"%s"', key, value))
			end
		end
		writefile(CONFIG_PATH, "{" .. table.concat(out, ",") .. "}")
	end))
end

local function loadConfig()
	if type(readfile) ~= "function" then return false end
	return (pcall(function()
		if type(isfile) == "function" and not isfile(CONFIG_PATH) then return end
		local data = readfile(CONFIG_PATH)
		if type(data) ~= "string" or #data < 2 then return end
		for key, raw in string.gmatch(data, '"([%w_]+)"%s*:%s*([^,}]+)') do
			if Cfg[key] ~= nil then
				if raw == "true" then
					Cfg[key] = true
				elseif raw == "false" then
					Cfg[key] = false
				elseif tonumber(raw) then
					Cfg[key] = tonumber(raw)
				else
					Cfg[key] = (string.gsub(string.gsub(raw, '^"', ''), '"$', ''))
				end
			end
		end
	end))
end

local function resetConfig()
	if type(delfile) ~= "function" then return false end
	return (pcall(function() delfile(CONFIG_PATH) end))
end

pcall(loadConfig)

-- ░░ v4.3 · AUTO CONFIG ░░ every change is written to disk 0.7 s later
local __autosaveQueued = false
local function touchConfig()
	if not (Cfg.AutoConfig and type(writefile) == "function") then return end
	if __autosaveQueued then return end
	__autosaveQueued = true
	task.delay(0.7, function()
		__autosaveQueued = false
		pcall(saveConfig)
	end)
end

local C = {
	Bg      = Color3.fromRGB(10, 9, 16),
	Rail    = Color3.fromRGB(14, 12, 22),
	Panel   = Color3.fromRGB(17, 14, 27),
	Card    = Color3.fromRGB(22, 18, 34),
	CardHi  = Color3.fromRGB(30, 24, 46),
	Input   = Color3.fromRGB(15, 12, 24),
	Stroke  = Color3.fromRGB(48, 37, 70),
	Accent  = Color3.fromRGB(150, 92, 255),
	Accent2 = Color3.fromRGB(64, 208, 255),
	Pink    = Color3.fromRGB(255, 92, 170),
	Good    = Color3.fromRGB(74, 222, 128),
	Warn    = Color3.fromRGB(251, 191, 36),
	Bad     = Color3.fromRGB(244, 63, 94),
	Text    = Color3.fromRGB(246, 244, 252),
	Muted   = Color3.fromRGB(158, 148, 180),
	Dim     = Color3.fromRGB(104, 94, 126),
}

-- ░░ helpers ░░
local function mk(class, parent, props)
	local inst = Instance.new(class)
	if props then
		for k, v in pairs(props) do
			pcall(function() inst[k] = v end)
		end
	end
	if parent then inst.Parent = parent end
	return inst
end

local function corner(parent, radius)
	return mk("UICorner", parent, { CornerRadius = UDim.new(0, radius or 10) })
end

local function stroke(parent, color, thickness, transparency)
	return mk("UIStroke", parent, {
		Color = color or C.Stroke,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

local function txt(parent, text, size, color, font)
	return mk("TextLabel", parent, {
		BackgroundTransparency = 1,
		Text = text or "",
		TextSize = size or 12,
		TextColor3 = color or C.Text,
		Font = font or Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	})
end

local function tween(obj, time, props, style)
	local info = TweenInfo.new(time or 0.18, style or Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

local function round1(n)
	return math.floor((tonumber(n) or 0) * 10 + 0.5) / 10
end

-- ░░ player helpers ░░
local function alive(player)
	local char = player and player.Character
	if not char then return false, nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false, char end
	return true, char
end

-- ═══════════════════════════════════════════════════════════════════════════
-- v4.1 · NEXUS TEAM CORE + TEAM CHECK
-- Old code compared LocalPlayer.Team with plr.Team only; Team is nil in
-- Rivals so the toggle never skipped anyone. The core resolves the team
-- from Roblox Team/TeamColor, attributes, Team/Squad values and a manual
-- list, and every feature (aimbot, silent aim, ESP) asks it.
-- ═══════════════════════════════════════════════════════════════════════════
-- ══════════════════════════════════════════════════════════════════════════
-- NEXUS TEAM CORE · team resolver (Auto / Roblox / Friends / Manual)
-- Why: Player.Team is nil in most Rivals modes, so the old Team Check
-- (Team == Team comparison only) never matched anything and did nothing.
-- This core resolves a team key from six sources:
--   1) Teams service + Player.Team          4) character attributes
--   2) Teams service + Player.TeamColor     5) Team/Squad value objects
--   3) Player attributes                    6) manually marked players
-- When every source is empty the mode Friends or Manual still works.
-- ══════════════════════════════════════════════════════════════════════════
local NexusTeam = (function()
	local Players = game:GetService("Players")
	local Teams = game:GetService("Teams")
	local k = Players.LocalPlayer

	local T = {
		Mode = "Auto",          -- Auto | Roblox | Friends
		LastSource = "none",    -- diagnostics
		Manual = {},            -- [playerName] = true
	}

	local ATTR_KEYS = {
		"Team", "team", "TeamName", "teamName", "TeamId", "teamId", "TeamID",
		"TeamColor", "teamColor", "Squad", "squad", "Party", "party",
		"Side", "side", "Faction", "faction", "TeamIndex", "teamIndex",
	}
	local VALUE_HINTS = { "team", "squad", "party", "side", "faction" }

	local function safeGetAttribute(obj, key)
		if not obj then return nil end
		local ok, v = pcall(function() return obj:GetAttribute(key) end)
		if ok and v ~= nil and tostring(v) ~= "" then return tostring(v) end
		return nil
	end

	-- 3/4) attribute based team (Player and Character)
	local function attributeKey(plr)
		local sources = { plr, plr.Character }
		for _, obj in ipairs(sources) do
			if obj then
				for _, key in ipairs(ATTR_KEYS) do
					local v = safeGetAttribute(obj, key)
					if v then return "attr:" .. key .. "=" .. v end
				end
			end
		end
		return nil
	end

	-- 5) Team/Squad/Party value objects under Player or Character
	local function childValueKey(plr)
		local sources = { plr, plr.Character }
		for _, obj in ipairs(sources) do
			if obj then
				local ok, children = pcall(function() return obj:GetChildren() end)
				if ok then
					for _, child in ipairs(children) do
						if child:IsA("ValueBase") then
							local lower = string.lower(child.Name)
							for _, hint in ipairs(VALUE_HINTS) do
								if string.find(lower, hint, 1, true) then
									local okVal, value = pcall(function() return child.Value end)
									if okVal and value ~= nil and tostring(value) ~= "" then
										return "value:" .. child.Name .. "=" .. tostring(value)
									end
								end
							end
						end
					end
				end
			end
		end
		return nil
	end

	-- 1) Teams service: Player.Team
	local function robloxTeamKey(plr)
		local ok, team = pcall(function() return plr.Team end)
		if ok and team ~= nil then
			local name = "?"
			pcall(function() name = team.Name end)
			return "team:" .. tostring(name)
		end
		return nil
	end

	-- 2) only when the game really uses the Teams service
	local function teamColorKey(plr)
		local count = 0
		pcall(function() count = #Teams:GetTeams() end)
		if count <= 0 then return nil end
		local ok, color = pcall(function() return plr.TeamColor end)
		if ok and color ~= nil then
			local name = "?"
			pcall(function() name = color.Name end)
			return "color:" .. tostring(name)
		end
		return nil
	end

	function T.Key(plr)
		if not plr then return nil end
		if T.Mode == "Roblox" then
			local key = robloxTeamKey(plr) or teamColorKey(plr)
			T.LastSource = key and "Roblox Team" or "Roblox Team (empty)"
			return key
		end
		local key = robloxTeamKey(plr) or teamColorKey(plr) or attributeKey(plr) or childValueKey(plr)
		if key then
			if string.sub(key, 1, 5) == "team:" or string.sub(key, 1, 6) == "color:" then
				T.LastSource = "Roblox Team"
			elseif string.sub(key, 1, 5) == "attr:" then
				T.LastSource = "Player attribute"
			else
				T.LastSource = "Object value"
			end
		end
		return key
	end

	function T.SetMode(mode)
		T.Mode = (mode == "Roblox" or mode == "Friends") and mode or "Auto"
		return T.Mode
	end

	function T.AddManual(plr)
		if not plr then return false end
		local ok, name = pcall(function() return plr.Name end)
		if not ok or type(name) ~= "string" or name == "" then return false end
		T.Manual[name] = true
		return true
	end

	function T.RemoveManual(name)
		if name and T.Manual[name] then
			T.Manual[name] = nil
			return true
		end
		return false
	end

	function T.ClearManual()
		local n = 0
		for _ in pairs(T.Manual) do n = n + 1 end
		T.Manual = {}
		return n
	end

	function T.ManualCount()
		local n = 0
		for _ in pairs(T.Manual) do n = n + 1 end
		return n
	end

	function T.ManualNames()
		local list = {}
		for name in pairs(T.Manual) do list[#list + 1] = name end
		table.sort(list)
		return list
	end

	-- single comparison point used by aimbot, silent aim, triggerbot and ESP
	function T.IsTeammate(plr)
        if not plr or plr == k then return false end
        local localEnv, remoteEnv = k:GetAttribute("EnvironmentID"), plr:GetAttribute("EnvironmentID")
        if remoteEnv == nil or remoteEnv ~= localEnv then return true end
        local localTeam, remoteTeam = k:GetAttribute("TeamID"), plr:GetAttribute("TeamID")
        return localTeam ~= nil and remoteTeam == localTeam
    end
    function T.Info()
        return "Killer Ultra · EnvironmentID / TeamID · unknown environments blocked"
    end
    function T.Source() return "Killer Ultra" end

	pcall(function()
		if type(getgenv) == "function" then getgenv().NexusTeam = T end
		_G.NexusTeam = T
	end)

	return T
end)()

-- Mirrors Killer Ultra RemoteFighterState:SetLocalFighter.
-- Players outside the local EnvironmentID (including unknown environments) are
-- blocked; inside it, nil local TeamID means every other fighter is an enemy.
local function isTeammate(plr)
    if not plr or plr == LocalPlayer then return false end
    local localEnv = LocalPlayer:GetAttribute("EnvironmentID")
    local remoteEnv = plr:GetAttribute("EnvironmentID")
    if remoteEnv == nil or remoteEnv ~= localEnv then return true end
    local localTeam = LocalPlayer:GetAttribute("TeamID")
    local remoteTeam = plr:GetAttribute("TeamID")
    return localTeam ~= nil and remoteTeam == localTeam
end

local function isEnemy(plr)
	if plr == nil or plr == LocalPlayer then return false end
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum == nil or hum.Health <= 0 then return false end
	return not isTeammate(plr)
end

pcall(function()
	Env.isTeammate = isTeammate
	Env.isEnemy = isEnemy
	Env.isTeammate = isTeammate
	Env.isEnemy = isEnemy
	_G.isTeammate = isTeammate
	_G.isEnemy = isEnemy
end)

local function teammateBlocked(plr)
	return Cfg.TeamCheck and isTeammate(plr)
end

local function rootOf(char)
	if not char then return nil end
	return char:FindFirstChild("HumanoidRootPart")
		or char:FindFirstChild("UpperTorso")
		or char:FindFirstChild("Torso")
end

local rayParams = nil
local function visibleFromCamera(part)
	local cam = workspace.CurrentCamera
	if not cam or not part then return false end
	if not rayParams then
		rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		rayParams.IgnoreWater = true
	end
	local ignore = { cam }
	if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
	rayParams.FilterDescendantsInstances = ignore
	local origin = cam.CFrame.Position
	local hit = workspace:Raycast(origin, part.Position - origin, rayParams)
	if not hit then return true end
	return hit.Instance == part or hit.Instance:IsDescendantOf(part.Parent)
end

-- ░░ FOV circle ░░
local FovCircle = nil
if Drawing then
	pcall(function()
		FovCircle = Drawing.new("Circle")
		FovCircle.Thickness = 1
		FovCircle.NumSides = 72
		FovCircle.Radius = Cfg.AimFOV
		FovCircle.Filled = false
		FovCircle.Color = Color3.fromRGB(150, 92, 255)
		FovCircle.Transparency = 0.55
		FovCircle.Visible = false
	end)
end

-- ░░ target selection ░░
local function pickTarget(fovPx, partName, visibleOnly, maxRange)
	local cam = workspace.CurrentCamera
	if not cam then return nil end
	local center = cam.ViewportSize * 0.5
	local myRoot = rootOf(LocalPlayer.Character)
	local myPos = myRoot and myRoot.Position or cam.CFrame.Position
	local best, bestScore = nil, math.huge

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and not teammateBlocked(player) then
			local ok, char = alive(player)
			if ok and char then
				local root = rootOf(char)
				if root then
					local range = (root.Position - myPos).Magnitude
					if range <= maxRange then
						local part = char:FindFirstChild(partName) or char:FindFirstChild("Head") or root
						local screenPos, onScreen = cam:WorldToViewportPoint(part.Position)
						if onScreen and screenPos.Z > 0.5 then
							local score = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
							if score <= fovPx and score < bestScore then
								if (not visibleOnly) or visibleFromCamera(part) then
									bestScore = score
									best = player
								end
							end
						end
					end
				end
			end
		end
	end
	return best, bestScore
end

local function resolvePart(player, partName)
	local char = player and player.Character
	if not char then return nil end
	local wanted = partName or "Head"
	local part = char:FindFirstChild(wanted)
	if not part then
		for _, alt in ipairs({ "Head", "UpperTorso", "HumanoidRootPart", "Torso" }) do
			part = char:FindFirstChild(alt)
			if part then break end
		end
	end
	return part
end

local function targetPosition(player, partName, predict)
	if not player or not player.Character then return nil end
	local char = player.Character
	local part = char:FindFirstChild(partName) or char:FindFirstChild("Head") or rootOf(char)
	if not part then return nil end
	local pos = part.Position
	if predict and predict > 0 then
		local vel = part.AssemblyLinearVelocity or part.Velocity or Vector3.zero
		pos = pos + vel * predict
	end
	return pos, part
end

-- ══════════════════════════════════════════════════════════════════════════
--  v4.0 · ULTRA RAGE CORE (silent + ESP · skin engine)
-- ══════════════════════════════════════════════════════════════════════════

-- ══════════════════════════════════════════════════════════════════════════
-- NEXUS COMBAT CORE · copied from: RIVALS ULTRA RAGE v3.5
-- Ultra's target picking (getClosestSilentTarget), camera lock (fireSilentAim)
-- and its Drawing based ESP (box/name/distance/health/skeleton/rainbow) as is.
-- ══════════════════════════════════════════════════════════════════════════
local UltraCombat = (function()
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local k = Players.LocalPlayer
	local Camera = workspace.CurrentCamera
	local Drawing = rawget(_G, "Drawing") or ((type(getgenv) == "function") and getgenv().Drawing) or nil
	local aimbonePart = "Head"
	local silentEnabled = false
	local silentMaxFOV = math.huge
	local silentAimDelay = 0.02
	local teamCheckEnabled = false
	local function refreshCamera() Camera = workspace.CurrentCamera end
local aimbonePart = "Head"
local silentMaxFOV = math.huge
local silentAimDelay = 0.02

local function getTargetPart(char, partName)
	if not char then return nil end
	if partName == "Head" then
		return char:FindFirstChild("Head")
	end
	return char:FindFirstChild("HumanoidRootPart")
		or char:FindFirstChild("Torso")
		or char:FindFirstChild("UpperTorso")
		or char:FindFirstChild("Head")
end

-- ═══════════════════════════════════════════════════════════════════════════
-- v3.2 · TEAM CHECK  (TeamCheck-mini logic)
-- Single-point filter: isPlayerAlive() returns false for teammates, so
-- aimbot / silent aim / triggerbot / hitbox / ESP / loop goto all skip
-- teammates automatically.
-- ═══════════════════════════════════════════════════════════════════════════
teamCheckEnabled = true
silentTeamCheck = true
teamCheckMode = "Auto"

-- Mirrors Killer Ultra RemoteFighterState:SetLocalFighter.
-- Players outside the local EnvironmentID (including unknown environments) are
-- blocked; inside it, nil local TeamID means every other fighter is an enemy.
local function isTeammate(plr)
    if not plr or plr == k then return false end
    local localEnv = k:GetAttribute("EnvironmentID")
    local remoteEnv = plr:GetAttribute("EnvironmentID")
    if remoteEnv == nil or remoteEnv ~= localEnv then return true end
    local localTeam = k:GetAttribute("TeamID")
    local remoteTeam = plr:GetAttribute("TeamID")
    return localTeam ~= nil and remoteTeam == localTeam
end

local function isEnemy(plr)
	if plr == nil or plr == k then return false end
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum == nil or hum.Health <= 0 then return false end
	return not isTeammate(plr)
end

pcall(function()
	getgenv().isTeammate = isTeammate
	getgenv().isEnemy = isEnemy
	_G.isTeammate = isTeammate
	_G.isEnemy = isEnemy
end)

local function isPlayerAliveRaw(plr)
	local char = plr.Character
	if not char then return false end
	local hum = char:FindFirstChildOfClass("Humanoid")
	return hum and hum.Health > 0
end

local function isPlayerAlive(plr)
	if teamCheckEnabled and isTeammate(plr) then return false end
	return isPlayerAliveRaw(plr)
end

-- v3.6 · team state readback (does not change any toggle by itself)
pcall(function()
	local state = getgenv().NexusUltraState
	if type(state) == "table" then
		state.IsTeammate = function(plr) return isTeammate(plr) and true or false end
		state.IsAlive = function(plr) return isPlayerAlive(plr) and true or false end
		state.IsPlayerAlive = state.IsAlive
		state.GetTeamSource = function() return NexusTeam.Source() end
		state.GetTeamInfo = function() return NexusTeam.Info() end
	end
end)

local function getClosestSilentTarget()
	local viewport = Camera.ViewportSize
	if not viewport or viewport.Magnitude < 1 then return nil end

	local center = Vector2.new(viewport.X / 2, viewport.Y / 2)
	local bestPlayer, bestDist = nil, math.huge

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= k and isPlayerAlive(plr) then
			local char = plr.Character
			local targetPart = getTargetPart(char, aimbonePart)
			if targetPart then
				local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
				if onScreen and screenPos.Z > 0 then
					local dist2d = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
					if dist2d < silentMaxFOV and dist2d < bestDist then
						bestDist = dist2d
						bestPlayer = plr
					end
				end
			end
		end
	end

	return bestPlayer
end

local function fireSilentAim()
	local target = getClosestSilentTarget()
	if not target or not target.Character then return end

	local targetPart = getTargetPart(target.Character, aimbonePart)
	if not targetPart then return end

	local saved = Camera.CFrame
	Camera.CFrame = CFrame.new(Camera.CFrame.Position, targetPart.Position)

	task.delay(silentAimDelay, function()
		if Camera and Camera.Parent then
			Camera.CFrame = saved
		end
	end)
end

_G.SilentAim = {
	SetPart = function(part)
		if part == "Head" or part == "Torso" then
			aimbonePart = part
		end
	end,
	SetFOV = function(px)
		silentMaxFOV = px or math.huge
	end,
	SetDelay = function(sec)
		silentAimDelay = sec or 0.02
	end,
	Fire = fireSilentAim,
	Toggle = function(state)
		if state ~= nil then silentEnabled = state else silentEnabled = not silentEnabled end
		return silentEnabled
	end
}




local ESP_CONFIG = {
	Enabled      = true,
	Chams        = true,
	Boxes        = true,
	Names        = true,
	Distance     = true,
	HealthBar    = true,
	Skeleton     = true,
	Rainbow      = true,
	TeamCheck    = false,
	MaxDistance  = 5000,
	EnemyColor   = Color3.fromRGB(255, 60, 60),
	TeamColor    = Color3.fromRGB(60, 220, 120),
	BoxThickness = 1,
	TextSize     = 13,
}

local function getEspAnchor(char)
	if not char then return nil end
	return char:FindFirstChild("HumanoidRootPart")
		or char:FindFirstChild("Torso")
		or char:FindFirstChild("UpperTorso")
		or char:FindFirstChild("Head")
		or char:FindFirstChildWhichIsA("BasePart")
end

local function rainbowEspColor()
	return Color3.fromHSV((tick() * 0.35) % 1, 1, 1)
end

local BonePairs = {
	{ "Head", "Torso" }, { "Head", "UpperTorso" },
	{ "Torso", "Left Arm" }, { "Torso", "Right Arm" },
	{ "Torso", "Left Leg" }, { "Torso", "Right Leg" },
	{ "UpperTorso", "LowerTorso" },
	{ "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
	{ "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
	{ "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
	{ "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
}
local BoneCount = #BonePairs

local EspPlayerEntries = {}

local function updatePlayerChams(char, color, enabled)
	if not char then return end
	local hl = char:FindFirstChild("NexusChams")
	if not enabled or not ESP_CONFIG.Chams or not ESP_CONFIG.Enabled then
		if hl then hl.Enabled = false end
		return
	end
	if not hl then
		hl = Instance.new("Highlight")
		hl.Name = "NexusChams"
		hl.Adornee = char
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.FillTransparency = 0.55
		hl.OutlineTransparency = 0.05
		pcall(function() hl.Parent = char end)
	end
	hl.Enabled = true
	hl.FillColor = color or Color3.fromRGB(255, 60, 60)
	hl.OutlineColor = Color3.fromRGB(255, 255, 255)
end

local function createEspVisual()
	if not Drawing or type(Drawing.new) ~= "function" then return nil end
	local ok, v = pcall(function()
		local entry = {
			Box           = Drawing.new("Square"),
			Name          = Drawing.new("Text"),
			Dist          = Drawing.new("Text"),
			HpBg          = Drawing.new("Square"),
			HpFill        = Drawing.new("Square"),
			SkeletonLines = {},
		}
		entry.Name.Center       = true
		entry.Name.Size         = ESP_CONFIG.TextSize
		entry.Name.Font         = 2
		entry.Name.Outline      = true
		entry.Name.OutlineColor = Color3.new(0, 0, 0)

		entry.Dist.Center       = true
		entry.Dist.Size         = ESP_CONFIG.TextSize - 2
		entry.Dist.Font         = 2
		entry.Dist.Outline      = true
		entry.Dist.OutlineColor = Color3.new(0, 0, 0)

		entry.HpBg.Filled   = true
		entry.HpFill.Filled = true

		for i = 1, BoneCount do
			local ln = Drawing.new("Line")
			ln.Thickness    = 1
			ln.Transparency = 1
			ln.Visible      = false
			entry.SkeletonLines[i] = ln
		end
		return entry
	end)
	return ok and v or nil
end

local function removeEspVisual(v)
	if not v then return end
	pcall(function()
		if v.Box then v.Box:Remove() end
		if v.Name then v.Name:Remove() end
		if v.Dist then v.Dist:Remove() end
		if v.HpBg then v.HpBg:Remove() end
		if v.HpFill then v.HpFill:Remove() end
		if v.SkeletonLines then
			for _, ln in ipairs(v.SkeletonLines) do pcall(function() ln:Remove() end) end
		end
	end)
end

local function hideEspVisual(v)
	if not v then return end
	pcall(function()
		if v.Box then v.Box.Visible = false end
		if v.Name then v.Name.Visible = false end
		if v.Dist then v.Dist.Visible = false end
		if v.HpBg then v.HpBg.Visible = false end
		if v.HpFill then v.HpFill.Visible = false end
		if v.SkeletonLines then
			for _, ln in ipairs(v.SkeletonLines) do ln.Visible = false end
		end
	end)
end

RunService.RenderStepped:Connect(function()
	if not ESP_CONFIG.Enabled then
		for _, v in pairs(EspPlayerEntries) do
			hideEspVisual(v)
		end
		for _, p in ipairs(Players:GetPlayers()) do
			if p.Character then
				local hl = p.Character:FindFirstChild("NexusChams")
				if hl then hl.Enabled = false end
			end
		end
		return
	end

	pcall(function()
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= k then
				if not EspPlayerEntries[p] then
					EspPlayerEntries[p] = createEspVisual()
				end
				local v = EspPlayerEntries[p]
				local isAlive = isPlayerAliveRaw(p)
				if isAlive and p.Character then
					local char = p.Character
					local isEnemy = not isTeammate(p)
					if ESP_CONFIG.TeamCheck and not isEnemy then
						hideEspVisual(v)
						updatePlayerChams(char, nil, false)
					else
						local root = getEspAnchor(char)
						local hum  = char:FindFirstChildOfClass("Humanoid")
						local color = isEnemy and (ESP_CONFIG.Rainbow and rainbowEspColor() or ESP_CONFIG.EnemyColor) or ESP_CONFIG.TeamColor
						
						updatePlayerChams(char, color, true)

						if root and hum and v then
							local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
							local dist = (root.Position - Camera.CFrame.Position).Magnitude

							if onScreen and pos.Z > 0.5 and dist <= ESP_CONFIG.MaxDistance then
								local z = math.max(pos.Z, 1)
								local sx = math.clamp(1800 / z, 10, 400)
								local sy = math.clamp(2800 / z, 14, 620)

								local topX, topY = pos.X - sx / 2, pos.Y - sy / 2

								if v.Box then
									v.Box.Size      = Vector2.new(sx, sy)
									v.Box.Position  = Vector2.new(topX, topY)
									v.Box.Color     = color
									v.Box.Thickness = ESP_CONFIG.BoxThickness
									v.Box.Visible   = ESP_CONFIG.Boxes
								end

								if v.Name then
									v.Name.Text     = p.Name .. (isEnemy and "" or " [TEAM]")
									v.Name.Position = Vector2.new(pos.X, topY - 26)
									v.Name.Color    = color
									v.Name.Visible  = ESP_CONFIG.Names
								end

								if v.Dist then
									v.Dist.Text     = "[" .. math.floor(dist) .. "m]"
									v.Dist.Position = Vector2.new(pos.X, topY - 12)
									v.Dist.Color    = color
									v.Dist.Visible  = ESP_CONFIG.Distance
								end

								if ESP_CONFIG.HealthBar and v.HpBg and v.HpFill then
									local maxHp = math.max(1, hum.MaxHealth)
									local hpPct = math.clamp(hum.Health / maxHp, 0, 1)
									local barW  = 3
									local barX  = topX - 7
									local barY  = topY
									local barH  = sy

									local hpColor
									if hpPct > 0.5 then
										hpColor = Color3.fromRGB(74, 222, 128)
									elseif hpPct > 0.25 then
										hpColor = Color3.fromRGB(255, 200, 87)
									else
										hpColor = Color3.fromRGB(255, 85, 102)
									end

									v.HpBg.Size     = Vector2.new(barW + 2, barH + 2)
									v.HpBg.Position = Vector2.new(barX - 1, barY - 1)
									v.HpBg.Color    = Color3.fromRGB(0, 0, 0)
									v.HpBg.Visible  = true

									local fillH = barH * hpPct
									v.HpFill.Size     = Vector2.new(barW, math.max(0, fillH))
									v.HpFill.Position = Vector2.new(barX, barY + (barH - fillH))
									v.HpFill.Color    = hpColor
									v.HpFill.Visible  = true
								elseif v.HpBg and v.HpFill then
									v.HpBg.Visible   = false
									v.HpFill.Visible = false
								end

								if ESP_CONFIG.Skeleton and v.SkeletonLines then
									for i, pair in ipairs(BonePairs) do
										local ln = v.SkeletonLines[i]
										local partA = char:FindFirstChild(pair[1])
										local partB = char:FindFirstChild(pair[2])
										if partA and partB then
											local a2, aOn = Camera:WorldToViewportPoint(partA.Position)
											local b2, bOn = Camera:WorldToViewportPoint(partB.Position)
											if aOn and bOn and a2.Z > 0.5 and b2.Z > 0.5 then
												ln.From    = Vector2.new(a2.X, a2.Y)
												ln.To      = Vector2.new(b2.X, b2.Y)
												ln.Color   = color
												ln.Visible = true
											else
												ln.Visible = false
											end
										else
											ln.Visible = false
										end
									end
								elseif v.SkeletonLines then
									for _, ln in ipairs(v.SkeletonLines) do ln.Visible = false end
								end
							else
								hideEspVisual(v)
							end
						else
							hideEspVisual(v)
						end
					end
				else
					hideEspVisual(v)
					if p.Character then
						updatePlayerChams(p.Character, nil, false)
					end
				end
			end
		end
	end)
end)

Players.PlayerRemoving:Connect(function(p)
	if EspPlayerEntries[p] then
		removeEspVisual(EspPlayerEntries[p])
		EspPlayerEntries[p] = nil
	end
	if p.Character then
		local hl = p.Character:FindFirstChild("NexusChams")
		if hl then hl:Destroy() end
	end
end)

_G.NexusESP = {
	Config = ESP_CONFIG,
	Toggle = function(state)
		if state ~= nil then ESP_CONFIG.Enabled = state else ESP_CONFIG.Enabled = not ESP_CONFIG.Enabled end
		return ESP_CONFIG.Enabled
	end,
	SetRainbow = function(state) ESP_CONFIG.Rainbow = state end,
	SetColor = function(r, g, b) ESP_CONFIG.EnemyColor = Color3.fromRGB(r, g, b); ESP_CONFIG.Rainbow = false end,
	SetMaxDistance = function(m) ESP_CONFIG.MaxDistance = m or 5000 end,
}
	return {
		FireSilent = fireSilentAim,
		ClosestSilent = getClosestSilentTarget,
		TargetPart = getTargetPart,
		IsAlive = isPlayerAlive,
		IsTeammate = isTeammate,
		IsEnemy = isEnemy,
		Config = ESP_CONFIG,
		EspEntries = EspPlayerEntries,
		HasDrawing = Drawing ~= nil,
		Stop = function()
			pcall(function() if __espConn then __espConn:Disconnect() end end)
		end,
		SetSilentEnabled = function(v) silentEnabled = v end,
		SetSilentFOV = function(v) silentMaxFOV = (v and v > 0) and v or math.huge end,
		SetAimPart = function(v) aimbonePart = v or "Head" end,
		SetTeamCheck = function(v) teamCheckEnabled = v end,
		SetDelay = function(v) silentAimDelay = v or 0.02 end,
		Refresh = refreshCamera,
	}
end)()

-- ══════════════════════════════════════════════════════════════════════════
-- NEXUS SKIN CORE · copy of: RIVALS ULTRA RAGE v3.5
-- Source: fixed/Nexus_RivalsUltra_v3.5.lua
--   · 45 weapons x 300+ skin database (ao) + skin images (af)
--   · ViewModel scan, Lighting/SC_DefaultBackups backup, PrimaryPart repair
--   · the 46 premium pack  ·  animations and sounds apply AUTOMATICALLY
-- ══════════════════════════════════════════════════════════════════════════
local UltraSkin = (function()
	local Players = game:GetService("Players")
	local Lighting = game:GetService("Lighting")
	local k = Players.LocalPlayer
	local ai = { AutoLoadConfig = false, LastLoadedConfig = "default", ActiveSkins = {}, CurrentMaterial = "SmoothPlastic", MaterialEnabled = false, Transparency = 0 }
	local al = nil                     -- ViewModels folder
	local go = function() end          -- config save (Legit keeps its own Cfg)
	local bk = nil                     -- no external applier
	local nexusHarvestedAnims = {}     -- "weapon|skin|baseAnimId" -> skinAnimId
	local ag = {}                      -- skin -> { [baseSoundId] = skinSoundId }
	local nexusHarvestSkinSounds       -- Ultra's harvester (below)
	local nexusNotify = function() end
	local function dk() return nil end -- in-game GUI hooks (optional in Ultra)
	local function bf() end
	local function hy() end
	local function hz() end
	local function hw() end
	local function hx() end
	local nexusHideBlockParts, nexusFixPrimary, bj
local ao = {
["Assault Rifle"] = {"AK-47", "AUG", "Tommy Gun", "Phoenix Rifle", "Boneclaw Rifle", "10B Visits", "AKEY-47", "Gingerbread AUG", "Glorious Assault Rifle"},
["Bow"] = {"Compound Bow", "Raven Bow", "Dream Bow", "Bat Bow", "Frostbite Bow", "Key Bow", "Balloon Bow", "Beloved Bow", "Glorious Bow"},
["Burst Rifle"] = {"Aqua Burst", "Electro Rifle", "FAMAS", "Pine Burst", "Spectral Burst", "Pixel Burst", "Keyst Rifle", "Glorious Burst Rifle"},
["Chainsaw"] = {"Blobsaw", "Handsaws", "Mega Drill", "Buzzsaw", "Festive Buzzsaw", "Glorious Chainsaw"},
["RPG"] = {"Nuke Launcher", "RPKEY", "Spaceship Launcher", "Pencil Launcher", "Squid Launcher", "Pumpkin Launcher", "Firework Launcher", "Rocket Launcher", "Glorious RPG"},
["Exogun"] = {"Singularity", "Wondergun", "Exogourd", "Ray Gun", "Repulsor", "Midnight Festive Exogun", "Glorious Exogun"},
["Fists"] = {"Boxing Gloves", "Brass Knuckles", "Fists of Hurt", "Festive Fists", "Pumpkin Claws", "Glorious Fists", "Fist"},
["Flamethrower"] = {"Lamethrower", "Pixel Flamethrower", "Glitterthrower", "Jack O' Thrower", "Snowblower", "Keythrower", "Glorious Flamethrower", "Rainbowthrower", "Jack O'Thrower"},
["Flare Gun"] = {"Dynamite Gun", "Firework Gun", "Banana Flare", "Wrapped Flare Gun", "Vexed Flare Gun", "Glorious Flare Gun"},
["Freeze Ray"] = {"Bubble Ray", "Temporal Ray", "Gum Ray", "Wrapped Freeze Ray", "Glorious Freeze Ray", "Spider Ray"},
["Grenade"] = {"Water Balloon", "Whoopee Cushion", "Dynamite", "Frozen Grenade", "Spooky Grenade", "Soul Grenade", "Keynade", "Cuddle Bomb", "Jingle Grenade", "Glorious Grenade"},
["Grenade Launcher"] = {"Swashbuckler", "Uranium Launcher", "Gearnade Launcher", "Skull Launcher", "Snowball Launcher", "Balloon Launcher", "Glorious Grenade Launcher"},
["Handgun"] = {"Blaster", "Gumball Handgun", "Pumpkin Handgun", "Towerstone Handgun", "Warp Handgun", "Gingerbread Handgun", "Pixel Handgun", "Stealth Handgun", "Glorious Handgun", "Hand Gun"},
["Katana"] = {"Lightning Bolt", "Saber", "Stellar Katana", "Ice Katana", "Pixel Katana", "New Years Katana", "Arch Katana", "Keytana", "Crystal Katana", "Linked Sword", "Glorious Katana", "New Year Katana", "Evil Trident"},
["Minigun"] = {"Lasergun 3000", "Pixel Minigun", "Fighter Jet", "Pumpkin Minigun", "Wrapped Minigun", "Glorious Minigun"},
["Paintball Gun"] = {"Boba Gun", "Slime Gun", "Ketchup Gun", "Paintballoon Gun", "Snowball Gun", "Glorious Paintball Gun", "Brain Gun"},
["Revolver"] = {"Sheriff", "Desert Eagle", "Peppergun", "Boneclaw Revolver", "Keyvolver", "Peppermint Sheriff", "Glorious Revolver"},
["Slingshot"] = {"Goalpost", "Stick", "Harp", "Boneshot", "Reindeer Slingshot", "Glorious Slingshot", "Lucky Horseshoe"},
["Subspace Tripmine"] = {"Don't Press", "Spring", "DIY Tripmine", "Trick or Treat", "Glorious Subspace Tripmine", "Dev-in-the-Box", "Pot o' Keys"},
["Uzi"] = {"Electro Uzi", "Water Uzi", "Money Gun", "Pine Uzi", "Keyzi", "Demon Uzi", "Glorious Uzi"},
["Sniper"] = {"Pixel Sniper", "Hyper Sniper", "Event Horizon", "Eyething Sniper", "Gingerbread Sniper", "Keyper", "Glorious Sniper"},
["Knife"] = {"Karambit", "Chancla", "Balisong", "Machete", "Keyrambit", "Keylisong", "Glorious Knife", "Candy Cane", "Armature.001", "Caladbolg"},
["Shotgun"] = {"Balloon Shotgun", "Cactus Shotgun", "Wrapped Shotgun", "Broomstick Shotgun", "Hyper Shotgun", "Shotkey", "Glorious Shotgun", "Broomstick"},
["Crossbow"] = {"Pixel Crossbow", "Violin Crossbow", "Crossbone", "Harpoon Crossbow", "Frostbite Crossbow", "Arch Crossbow", "Glorious Crossbow"},
["Daggers"] = {"Aces", "Paper Planes", "Shurikens", "Bat Daggers", "Cookies", "Keynais", "Crystal Daggers", "Broken Hearts", "Glorious Daggers"},
["Distortion"] = {"Plasma Distortion", "Cyber Distortion", "Magma Distortion", "Electropunk Distortion", "Sleighstortion", "Glorious Distortion"},
["Energy Rifle"] = {"Hacker Rifle", "Void Rifle", "New Year Energy Rifle", "Apex Rifle", "Hydro Rifle", "Soul Rifle", "Glorious Energy Rifle"},
["Energy Pistols"] = {"Void Pistols", "Hydro Pistols", "New Years Energy Pistols", "Soul Pistols", "Hacker Pistols", "Apex Pistols", "Glorious Energy Pistols", "New Year Energy Pistols", "Hyperlaser Guns"},
["Gunblade"] = {"Hyper Gunblade", "Gunsaw", "Boneblade", "Crude Gunblade", "Elf's Gunblade", "Glorious Gunblade"},
["Battle Axe"] = {"The Shred", "Ban Axe", "Cerulean Axe", "Nordic Axe", "Keytle Axe", "Balloon Axe", "Mimic Axe", "Glorious Battleaxe", "Glorious Battle Axe", "Keyttle Axe"},
["Riot Shield"] = {"Door", "Masterpiece", "Sled", "Tombstone Shield", "Glorious Riot Shield", "Energy Shield"},
["Scythe"] = {"Scythe of Death", "Sakura Scythe", "Bat Scythe", "Keythe", "Cryo Scythe", "Crystal Scythe", "Glorious Scythe", "Anchor", "Bug Net"},
["Trowel"] = {"Plastic Shovel", "Paintbrush", "Snow Shovel", "Garden Shovel", "Glorious Trowel", "Pumpkin Carver"},
["Medkit"] = {"Sandwich", "Medkitty", "Shady Chicken Sandwich", "Milk & Cookies", "Glorious Medkit", "Box of Chocolates", "Briefcase", "Bucket of Candy", "Laptop"},
["Molotov"] = {"Coffee", "Torch", "Lava Lamp", "Vexed Candle", "Glorious Molotov", "Arch Molotov", "Hot Coals"},
["Satchel"] = {"Bag O' Money", "Notebook Satchel", "Suspicious Gift", "Advanced Satchel", "Potion Satchel", "Glorious Satchel", "Bag o' Money"},
["Smoke Grenade"] = {"Emoji Cloud", "Balance", "Hourglass", "Glorious Smoke Grenade", "Snowglobe", "Eyeball"},
["War Horn"] = {"Trumpet", "Air Horn", "Megaphone", "Mammoth Horn", "Boneclaw Horn", "Glorious War Horn"},
["Warpstone"] = {"Cyber Warpstone", "Bonestone", "Electropunk Warpstone", "Warpbone", "Unstable Warpstone", "Glorious Warpstone", "Experiment W4", "Warpstar", "Teleport Disc", "Warpeye"},
["Flashbang"] = {"Pixel Flashbang", "Skullbang", "Glorious Flashbang", "Lightbulb", "Disco Ball", "Shining Star", "Camera"},
["Jump Pad"] = {"Glorious Jump Pad", "Bounce House", "Jolly Man", "Spider Web", "Trampoline"},
["Shorty"] = {"Balloon Shorty", "Demon Shorty", "Lovely Shorty", "Not So Shorty", "Too Shorty", "Wrapped Shorty", "Glorious Shorty", "Experiment D15"},
["Maul"] = {"Ice Maul", "Sleigh Maul", "Glorious Maul", "Ban Hammer"},
["Spray"] = {"Boneclaw Spray", "Key Spray", "Lovely Spray", "Pine Spray", "Glorious Spray", "Spray Bottle", "Nail Gun"},
["Permafrost"] = {"Ice Permafrost", "Snowman Permafrost", "Glorious Permafrost"},
}

local af = {
["MISSING_WEAPON"] = "rbxassetid://124519084257039",
["MISSING_SKIN"] = "rbxassetid://124519084257039",
["Medkit"] = "rbxassetid://17160800734",
["Sandwich"] = "rbxassetid://17838232333",
["Milk & Cookies"] = "rbxassetid://99156135330432",
["Medkitty"] = "rbxassetid://125732280509514",
["Glorious Medkit"] = "rbxassetid://73358160718523",
["Shady Chicken Sandwich"] = "rbxassetid://86361684164972",
["Subspace Tripmine"] = "rbxassetid://17160799418",
["Don't Press"] = "rbxassetid://17821233203",
["Spring"] = "rbxassetid://18766860615",
["Trick or Treat"] = "rbxassetid://101693036028491",
["DIY Tripmine"] = "rbxassetid://85747991601740",
["Glorious Subspace Tripmine"] = "rbxassetid://112555928142930",
["Flamethrower"] = "rbxassetid://89455038280473",
["Pixel Flamethrower"] = "rbxassetid://17771752104",
["Lamethrower"] = "rbxassetid://18766862822",
["Jack O' Thrower"] = "rbxassetid://140280020818514",
["Snowblower"] = "rbxassetid://128743586418880",
["Glitterthrower"] = "rbxassetid://88920581735649",
["Glorious Flamethrower"] = "rbxassetid://71676635953177",
["Keythrower"] = "rbxassetid://130308634220965",
["Grenade"] = "rbxassetid://17160801411",
["Whoopee Cushion"] = "rbxassetid://17672062933",
["Water Balloon"] = "rbxassetid://18766859819",
["Soul Grenade"] = "rbxassetid://85903097459179",
["Jingle Grenade"] = "rbxassetid://97646859596860",
["Dynamite"] = "rbxassetid://119066463640901",
["Keynade"] = "rbxassetid://102785971311114",
["Glorious Grenade"] = "rbxassetid://103034870490455",
["Frozen Grenade"] = "rbxassetid://96120996159611",
["Cuddle Bomb"] = "rbxassetid://116801887274189",
["Spooky Grenade"] = "rbxassetid://85903097459179",
["Molotov"] = "rbxassetid://109264750627289",
["Coffee"] = "rbxassetid://17672061538",
["Torch"] = "rbxassetid://115586189235552",
["Vexed Candle"] = "rbxassetid://78128648928195",
["Lava Lamp"] = "rbxassetid://79616583726432",
["Glorious Molotov"] = "rbxassetid://108930340066987",
["Flashbang"] = "rbxassetid://17160801529",
["Pixel Flashbang"] = "rbxassetid://132815625474597",
["Skullbang"] = "rbxassetid://73796957224972",
["Glorious Flashbang"] = "rbxassetid://96760506528185",
["Smoke Grenade"] = "rbxassetid://17160799767",
["Emoji Cloud"] = "rbxassetid://17821234077",
["Balance"] = "rbxassetid://18766866168",
["Hourglass"] = "rbxassetid://108311418974073",
["Glorious Smoke Grenade"] = "rbxassetid://139714146508398",
["Fists"] = "rbxassetid://17160801745",
["Boxing Gloves"] = "rbxassetid://17672060486",
["Brass Knuckles"] = "rbxassetid://18766866012",
["Pumpkin Claws"] = "rbxassetid://90996407819750",
["Festive Fists"] = "rbxassetid://102757458529795",
["Fists of Hurt"] = "rbxassetid://140103672289959",
["Glorious Fists"] = "rbxassetid://82492165200104",
["Knife"] = "rbxassetid://17160800983",
["Chancla"] = "rbxassetid://17672060795",
["Karambit"] = "rbxassetid://18766863586",
["Machete"] = "rbxassetid://84364955819899",
["Balisong"] = "rbxassetid://93303458333011",
["Glorious Knife"] = "rbxassetid://77448895595314",
["Keyrambit"] = "rbxassetid://108512337101248",
["Keylisong"] = "rbxassetid://100084654831857",
["Chainsaw"] = "rbxassetid://17160801873",
["Blobsaw"] = "rbxassetid://17825963589",
["Handsaws"] = "rbxassetid://18766864583",
["Buzzsaw"] = "rbxassetid://74057448201836",
["Festive Buzzsaw"] = "rbxassetid://80811854818775",
["Mega Drill"] = "rbxassetid://76663867023998",
["Glorious Chainsaw"] = "rbxassetid://122622447397834",
["Katana"] = "rbxassetid://17160801158",
["Saber"] = "rbxassetid://17672062341",
["Lightning Bolt"] = "rbxassetid://18768968241",
["Pixel Katana"] = "rbxassetid://127922483074145",
["New Years Katana"] = "rbxassetid://102866488046710",
["Keytana"] = "rbxassetid://118899310989170",
["Stellar Katana"] = "rbxassetid://72617738655198",
["Glorious Katana"] = "rbxassetid://75588958786035",
["Arch Katana"] = "rbxassetid://94679283541658",
["Crystal Katana"] = "rbxassetid://88872493010693",
["Linked Sword"] = "rbxassetid://83575725004177",
["Ice Katana"] = "rbxassetid://72617738655198",
["Scythe"] = "rbxassetid://17160800186",
["Scythe of Death"] = "rbxassetid://17825996537",
["Keythe"] = "rbxassetid://114560926055433",
["Bat Scythe"] = "rbxassetid://131711174838548",
["Cryo Scythe"] = "rbxassetid://119930754357379",
["Sakura Scythe"] = "rbxassetid://133811689655966",
["Glorious Scythe"] = "rbxassetid://115811939422419",
["Crystal Scythe"] = "rbxassetid://73971549402646",
["Trowel"] = "rbxassetid://17160799172",
["Plastic Shovel"] = "rbxassetid://17672062201",
["Garden Shovel"] = "rbxassetid://18766864873",
["Snow Shovel"] = "rbxassetid://78271338778848",
["Paintbrush"] = "rbxassetid://84687920829755",
["Glorious Trowel"] = "rbxassetid://100888500368219",
["Flare Gun"] = "rbxassetid://17160801627",
["Firework Gun"] = "rbxassetid://17691132917",
["Dynamite Gun"] = "rbxassetid://18766865384",
["Vexed Flare Gun"] = "rbxassetid://116287930550049",
["Wrapped Flare Gun"] = "rbxassetid://135638020129378",
["Banana Flare"] = "rbxassetid://123589213761955",
["Glorious Flare Gun"] = "rbxassetid://115324763672074",
["Assault Rifle"] = "rbxassetid://17160682738",
["AK-47"] = "rbxassetid://17691132793",
["AUG"] = "rbxassetid://18770192853",
["Boneclaw Rifle"] = "rbxassetid://100015754284323",
["AKEY-47"] = "rbxassetid://80017496220683",
["Gingerbread AUG"] = "rbxassetid://85584922619813",
["Phoenix Rifle"] = "rbxassetid://140228738718621",
["Tommy Gun"] = "rbxassetid://111251887761435",
["10B Visits"] = "rbxassetid://122165086598560",
["Soul Rifle"] = "rbxassetid://129351366788323",
["Glorious Assault Rifle"] = "rbxassetid://130669996688265",
["Handgun"] = "rbxassetid://17160801282",
["Blaster"] = "rbxassetid://17821234554",
["Pixel Handgun"] = "rbxassetid://82199841278177",
["Pumpkin Handgun"] = "rbxassetid://88495685924653",
["Gingerbread Handgun"] = "rbxassetid://95881238590412",
["Gumball Handgun"] = "rbxassetid://106890990556815",
["Stealth Handgun"] = "rbxassetid://124919185835138",
["Glorious Handgun"] = "rbxassetid://85129427786041",
["Warp Handgun"] = "rbxassetid://102974911528828",
["Towerstone Handgun"] = "rbxassetid://88654252790032",
["Snowball Gun"] = "rbxassetid://113685354916533",
["Burst Rifle"] = "rbxassetid://17160801983",
["Electro Rifle"] = "rbxassetid://132227459821018",
["Aqua Burst"] = "rbxassetid://18837670807",
["Pixel Burst"] = "rbxassetid://102648809593259",
["Spectral Burst"] = "rbxassetid://135012309412679",
["Pine Burst"] = "rbxassetid://132753732294083",
["FAMAS"] = "rbxassetid://74974560606812",
["Glorious Burst Rifle"] = "rbxassetid://78517330608597",
["Keyst Rifle"] = "rbxassetid://78377522426003",
["Sniper"] = "rbxassetid://17160799574",
["Pixel Sniper"] = "rbxassetid://17676081196",
["Hyper Sniper"] = "rbxassetid://18766864081",
["Keyper"] = "rbxassetid://85472935605264",
["Eyething Sniper"] = "rbxassetid://103915302076013",
["Gingerbread Sniper"] = "rbxassetid://99943841952995",
["Event Horizon"] = "rbxassetid://80749667426815",
["Glorious Sniper"] = "rbxassetid://118012090175286",
["RPG"] = "rbxassetid://17160802243",
["Nuke Launcher"] = "rbxassetid://17672061995",
["RPKEY"] = "rbxassetid://108438721125410",
["Spaceship Launcher"] = "rbxassetid://18766860860",
["Pumpkin Launcher"] = "rbxassetid://94648176067808",
["Firework Launcher"] = "rbxassetid://75233372670156",
["Squid Launcher"] = "rbxassetid://130764310743404",
["Pencil Launcher"] = "rbxassetid://106934516693548",
["Glorious RPG"] = "rbxassetid://130506879885802",
["Rocket Launcher"] = "rbxassetid://116931956715309",
["Shorty"] = "rbxassetid://17160800091",
["Not So Shorty"] = "rbxassetid://17672062572",
["Too Shorty"] = "rbxassetid://18129531276",
["Lovely Shorty"] = "rbxassetid://18766862000",
["Demon Shorty"] = "rbxassetid://116443498278384",
["Wrapped Shorty"] = "rbxassetid://136522183669611",
["Balloon Shorty"] = "rbxassetid://75590262133322",
["Glorious Shorty"] = "rbxassetid://105834197552222",
["Shotgun"] = "rbxassetid://17160800007",
["Balloon Shotgun"] = "rbxassetid://17821234823",
["Hyper Shotgun"] = "rbxassetid://18768968419",
["Broomstick Shotgun"] = "rbxassetid://118061559757082",
["Wrapped Shotgun"] = "rbxassetid://74894345245237",
["Cactus Shotgun"] = "rbxassetid://131606483507460",
["Shotkey"] = "rbxassetid://93004214983981",
["Glorious Shotgun"] = "rbxassetid://71704618059601",
["Bow"] = "rbxassetid://17160802080",
["Compound Bow"] = "rbxassetid://17672234242",
["Raven Bow"] = "rbxassetid://18766861627",
["Bat Bow"] = "rbxassetid://108984987378619",
["Frostbite Bow"] = "rbxassetid://121895626623160",
["Dream Bow"] = "rbxassetid://101089313144218",
["Key Bow"] = "rbxassetid://122525140091212",
["Glorious Bow"] = "rbxassetid://84201415206621",
["Balloon Bow"] = "rbxassetid://128957010941029",
["Beloved Bow"] = "rbxassetid://110219131386799",
["Uzi"] = "rbxassetid://17160798908",
["Water Uzi"] = "rbxassetid://17821233590",
["Electro Uzi"] = "rbxassetid://96806694653207",
["Demon Uzi"] = "rbxassetid://132973040482576",
["Pine Uzi"] = "rbxassetid://82545206964916",
["Money Gun"] = "rbxassetid://100705725115757",
["Keyzi"] = "rbxassetid://100392703246534",
["Glorious Uzi"] = "rbxassetid://120045334159124",
["Revolver"] = "rbxassetid://17160800299",
["Desert Eagle"] = "rbxassetid://17821234372",
["Sheriff"] = "rbxassetid://18770192507",
["Boneclaw Revolver"] = "rbxassetid://119174697609264",
["Peppermint Sheriff"] = "rbxassetid://95859403750768",
["Keyvolver"] = "rbxassetid://87974031410344",
["Peppergun"] = "rbxassetid://124178691056979",
["Glorious Revolver"] = "rbxassetid://118135542031794",
["Paintball Gun"] = "rbxassetid://17160853798",
["Slime Gun"] = "rbxassetid://17672062472",
["Boba Gun"] = "rbxassetid://18768830660",
["Ketchup Gun"] = "rbxassetid://76083615050939",
["Glorious Paintball Gun"] = "rbxassetid://86297318955856",
["Paintballoon Gun"] = "rbxassetid://100129918948246",
["Slingshot"] = "rbxassetid://17160799888",
["Goalpost"] = "rbxassetid://17672063165",
["Stick"] = "rbxassetid://17672063048",
["Boneshot"] = "rbxassetid://86606957688341",
["Reindeer Slingshot"] = "rbxassetid://121612921203624",
["Harp"] = "rbxassetid://80850043664453",
["Glorious Slingshot"] = "rbxassetid://101195664167288",
["Grenade Launcher"] = "rbxassetid://17250453814",
["Swashbuckler"] = "rbxassetid://17821233828",
["Uranium Launcher"] = "rbxassetid://18766860114",
["Gearnade Launcher"] = "rbxassetid://133756750612042",
["Skull Launcher"] = "rbxassetid://103257281022910",
["Snowball Launcher"] = "rbxassetid://112349955391111",
["Balloon Launcher"] = "rbxassetid://137862701599991",
["Glorious Grenade Launcher"] = "rbxassetid://134130354519919",
["Minigun"] = "rbxassetid://17250458611",
["Lasergun 3000"] = "rbxassetid://103437974285778",
["Pixel Minigun"] = "rbxassetid://18766861798",
["Pumpkin Minigun"] = "rbxassetid://77388785880854",
["Wrapped Minigun"] = "rbxassetid://127077702465909",
["Fighter Jet"] = "rbxassetid://70780739230558",
["Glorious Minigun"] = "rbxassetid://84246894288637",
["Exogun"] = "rbxassetid://17344796376",
["Wondergun"] = "rbxassetid://17672060360",
["Singularity"] = "rbxassetid://17676876756",
["Ray Gun"] = "rbxassetid://18766861454",
["Exogourd"] = "rbxassetid://137140750597688",
["Midnight Festive Exogun"] = "rbxassetid://127612442529810",
["Repulsor"] = "rbxassetid://109263387714628",
["Glorious Exogun"] = "rbxassetid://129125201034206",
["Freeze Ray"] = "rbxassetid://18429552328",
["Temporal Ray"] = "rbxassetid://18429552503",
["Bubble Ray"] = "rbxassetid://18766865819",
["Wrapped Freeze Ray"] = "rbxassetid://76183738050112",
["Gum Ray"] = "rbxassetid://121504417727123",
["Glorious Freeze Ray"] = "rbxassetid://120211873831101",
["War Horn"] = "rbxassetid://104600246515190",
["Trumpet"] = "rbxassetid://88975601634708",
["Mammoth Horn"] = "rbxassetid://93076834584542",
["Megaphone"] = "rbxassetid://107074211847347",
["Air Horn"] = "rbxassetid://111168146142976",
["Glorious War Horn"] = "rbxassetid://96293355496772",
["Boneclaw Horn"] = "rbxassetid://138360812591331",
["Satchel"] = "rbxassetid://82237471151891",
["Advanced Satchel"] = "rbxassetid://113860326910548",
["Suspicious Gift"] = "rbxassetid://76209303162814",
["Notebook Satchel"] = "rbxassetid://124817464748150",
["Bag O' Money"] = "rbxassetid://129192426700659",
["Glorious Satchel"] = "rbxassetid://100521994805910",
["Potion Satchel"] = "rbxassetid://76787046046890",
["Battle Axe"] = "rbxassetid://93390542043222",
["The Shred"] = "rbxassetid://71234381808727",
["Nordic Axe"] = "rbxassetid://80052264197135",
["Ban Axe"] = "rbxassetid://111046431576859",
["Cerulean Axe"] = "rbxassetid://76353832683350",
["Glorious Battleaxe"] = "rbxassetid://87227212476138",
["Mimic Axe"] = "rbxassetid://111717370450373",
["Keytle Axe"] = "rbxassetid://122117068984402",
["Balloon Axe"] = "rbxassetid://102429983628211",
["Riot Shield"] = "rbxassetid://121172272442833",
["Door"] = "rbxassetid://79242603995428",
["Sled"] = "rbxassetid://73881731607231",
["Masterpiece"] = "rbxassetid://79914271483818",
["Glorious Riot Shield"] = "rbxassetid://132866851386509",
["Tombstone Shield"] = "rbxassetid://125895528641243",
["Daggers"] = "rbxassetid://91885384580845",
["Aces"] = "rbxassetid://139089881483398",
["Cookies"] = "rbxassetid://114482325531769",
["Crystal Daggers"] = "rbxassetid://126221748659600",
["Paper Planes"] = "rbxassetid://84003122595879",
["Shurikens"] = "rbxassetid://135574097643275",
["Glorious Daggers"] = "rbxassetid://76023189104485",
["Bat Daggers"] = "rbxassetid://92001964015225",
["Keynais"] = "rbxassetid://84562761142610",
["Broken Hearts"] = "rbxassetid://74156924296351",
["Energy Pistols"] = "rbxassetid://79471670126710",
["Hacker Pistols"] = "rbxassetid://140621407555872",
["Apex Pistols"] = "rbxassetid://136156057859453",
["New Years Energy Pistols"] = "rbxassetid://126589959779039",
["Void Pistols"] = "rbxassetid://111278471262300",
["Hydro Pistols"] = "rbxassetid://115281889984097",
["Glorious Energy Pistols"] = "rbxassetid://114418789647547",
["Soul Pistols"] = "rbxassetid://72213738067158",
["Energy Rifle"] = "rbxassetid://110259279810005",
["Hacker Rifle"] = "rbxassetid://122816271917525",
["Apex Rifle"] = "rbxassetid://88144772234151",
["New Year Energy Rifle"] = "rbxassetid://111446782522703",
["Hydro Rifle"] = "rbxassetid://73690448730060",
["Void Rifle"] = "rbxassetid://95985016411441",
["Glorious Energy Rifle"] = "rbxassetid://72632815443247",
["Spray"] = "rbxassetid://92882887485248",
["Lovely Spray"] = "rbxassetid://131203015026683",
["Pine Spray"] = "rbxassetid://128285758736343",
["Glorious Spray"] = "rbxassetid://138246745001490",
["Boneclaw Spray"] = "rbxassetid://114078818081911",
["Key Spray"] = "rbxassetid://94061940442700",
["Crossbow"] = "rbxassetid://140211832612284",
["Pixel Crossbow"] = "rbxassetid://115931961841903",
["Frostbite Crossbow"] = "rbxassetid://101536997945363",
["Harpoon Crossbow"] = "rbxassetid://107460405492001",
["Violin Crossbow"] = "rbxassetid://74401302514014",
["Glorious Crossbow"] = "rbxassetid://70875146419725",
["Crossbone"] = "rbxassetid://103469183638638",
["Arch Crossbow"] = "rbxassetid://94981733362451",
["Gunblade"] = "rbxassetid://131231034374465",
["Hyper Gunblade"] = "rbxassetid://134415898983004",
["Elf's Gunblade"] = "rbxassetid://114103306647123",
["Crude Gunblade"] = "rbxassetid://126996645502136",
["Gunsaw"] = "rbxassetid://102700915422689",
["Glorious Gunblade"] = "rbxassetid://88003799126136",
["Boneblade"] = "rbxassetid://126327381608481",
["Jump Pad"] = "rbxassetid://79459600453621",
["Glorious Jump Pad"] = "rbxassetid://71803398862947",
["Distortion"] = "rbxassetid://115712150398379",
["Glorious Distortion"] = "rbxassetid://134722661973710",
["Electropunk Distortion"] = "rbxassetid://109544539643046",
["Plasma Distortion"] = "rbxassetid://126813935337091",
["Magma Distortion"] = "rbxassetid://81103807698156",
["Cyber Distortion"] = "rbxassetid://88995062151276",
["Sleighstortion"] = "rbxassetid://111242141481650",
["Warper"] = "rbxassetid://88033795039891",
["Glorious Warper"] = "rbxassetid://95823647035211",
["Electropunk Warper"] = "rbxassetid://75386728379756",
["Glitter Warper"] = "rbxassetid://94607497565715",
["Arcane Warper"] = "rbxassetid://83632373572638",
["Frost Warper"] = "rbxassetid://70539216094396",
["Warpstone"] = "rbxassetid://94035693279005",
["Glorious Warpstone"] = "rbxassetid://137583560042806",
["Unstable Warpstone"] = "rbxassetid://110083777654388",
["Warpbone"] = "rbxassetid://96452209607150",
["Cyber Warpstone"] = "rbxassetid://133002984228937",
["Electropunk Warpstone"] = "rbxassetid://75299042976369",
["Bonestone"] = "rbxassetid://96452209607150",
["Maul"] = "rbxassetid://81478141693597",
["Sleigh Maul"] = "rbxassetid://114892026951995",
["Ice Maul"] = "rbxassetid://100001888078290",
["Glorious Maul"] = "rbxassetid://125917253783002",
["Permafrost"] = "rbxassetid://74353733133888",
["Snowman Permafrost"] = "rbxassetid://100890626643184",
["Ice Permafrost"] = "rbxassetid://83722160119335",
["Glorious Permafrost"] = "rbxassetid://119977291442329",
["Briefcase"] = "rbxassetid://18142172067",
["Laptop"] = "rbxassetid://18770164868",
["Bucket of Candy"] = "rbxassetid://93791981490691",
["Box of Chocolates"] = "rbxassetid://132421415091712",
["Dev-in-the-Box"] = "rbxassetid://125056115146240",
["Pot o' Keys"] = "rbxassetid://125355191847719",
["Jack O'Thrower"] = "rbxassetid://140280020818514",
["Rainbowthrower"] = "rbxassetid://102070206928252",
["Hot Coals"] = "rbxassetid://110423024723304",
["Arch Molotov"] = "rbxassetid://96589300342777",
["Disco Ball"] = "rbxassetid://17672061796",
["Camera"] = "rbxassetid://18766865640",
["Shining Star"] = "rbxassetid://108392227354212",
["Lightbulb"] = "rbxassetid://125489177573287",
["Eyeball"] = "rbxassetid://135911399763146",
["Snowglobe"] = "rbxassetid://119390465944051",
["Fist"] = "rbxassetid://109585706680035",
["Candy Cane"] = "rbxassetid://124021545052910",
["Armature.001"] = "rbxassetid://104026327618871",
["Caladbolg"] = "rbxassetid://101180142582964",
["Evil Trident"] = "rbxassetid://101234805269080",
["New Year Katana"] = "rbxassetid://102866488046710",
["Anchor"] = "rbxassetid://18766866743",
["Bug Net"] = "rbxassetid://115620701626004",
["Pumpkin Carver"] = "rbxassetid://78827307308671",
["Hand Gun"] = "rbxassetid://18837670624",
["Broomstick"] = "rbxassetid://118061559757082",
["Brain Gun"] = "rbxassetid://85970592668118",
["Lucky Horseshoe"] = "rbxassetid://131242126669282",
["Spider Ray"] = "rbxassetid://136838810668332",
["Bag o' Money"] = "rbxassetid://129192426700659",
["Glorious Battle Axe"] = "rbxassetid://87227212476138",
["Keyttle Axe"] = "rbxassetid://122117068984402",
["Energy Shield"] = "rbxassetid://90215439337413",
["New Year Energy Pistols"] = "rbxassetid://126589959779039",
["Hyperlaser Guns"] = "rbxassetid://106947526362970",
["Nail Gun"] = "rbxassetid://110577809934251",
["Spray Bottle"] = "rbxassetid://137955019285700",
["Trampoline"] = "rbxassetid://103567857194140",
["Bounce House"] = "rbxassetid://71226436012588",
["Spider Web"] = "rbxassetid://84204578032332",
["Jolly Man"] = "rbxassetid://97375473537804",
["Scepter"] = "rbxassetid://99183402177823",
["Elixir"] = "rbxassetid://123677194704684",
["Glass Cannon"] = "rbxassetid://138882843694218",
["Glast Shard"] = "rbxassetid://102980815872652",
["RNG Dice"] = "rbxassetid://98372867049331",
["Experiment D15"] = "rbxassetid://103446773933340",
["Experiment W4"] = "rbxassetid://126884960764998",
["Hotel Bell"] = "rbxassetid://117742703173821",
["Warpeye"] = "rbxassetid://127023603234857",
["Teleport Disc"] = "rbxassetid://104608154111107",
["Warpstar"] = "rbxassetid://102652397897598",
["Ban Hammer"] = "rbxassetid://126491383967029"
}

local q = Lighting:FindFirstChild("SC_DefaultBackups")
or Instance.new("Folder", Lighting)
nexusHarvestedAnims = {}
nexusHarvestSkinSounds = function(it, gx, iu, hc)
	if not it or not gx or not iu or not hc then return end
	pcall(function()
		local function relPath(root, inst)
			local names = {}
			local cur = inst
			while cur and cur ~= root do
				table.insert(names, 1, cur.Name)
				cur = cur.Parent
			end
			return table.concat(names, "/")
		end
		local function leafName(path)
			return string.match(path, "([^/]+)$") or path
		end
		local function collect(root, className, prop)
			local map = {}
			if not root then return map end
			for _, d in ipairs(root:GetDescendants()) do
				if d.ClassName == className and d[prop] ~= "" then
					map[relPath(root, d)] = d[prop]
				end
			end
			return map
		end
		local function pairUp(baseMap, skinMap, apply)
			for path, skinId in pairs(skinMap) do
				local baseId = baseMap[path]
				if baseId and skinId and baseId ~= skinId then apply(baseId, skinId) end
			end
			local baseByName, skinByName = {}, {}
			for path, id in pairs(baseMap) do
				local n = leafName(path)
				if not baseByName[n] then baseByName[n] = id end
			end
			for path, id in pairs(skinMap) do
				local n = leafName(path)
				if not skinByName[n] then skinByName[n] = id end
			end
			for name, skinId in pairs(skinByName) do
				local baseId = baseByName[name]
				if baseId and skinId and baseId ~= skinId then apply(baseId, skinId) end
			end
		end
		local baseRoot = iu
		if q then
			local bo = q:FindFirstChild(it)
			if bo then baseRoot = bo end
		end
		pairUp(collect(baseRoot, "Sound", "SoundId"), collect(hc, "Sound", "SoundId"), function(baseId, skinId)
			if not ag[gx] then ag[gx] = {} end
			if ag[gx][baseId] == nil then ag[gx][baseId] = skinId end
		end)
		pairUp(collect(baseRoot, "Animation", "AnimationId"), collect(hc, "Animation", "AnimationId"), function(baseId, skinId)
			nexusHarvestedAnims[it .. "|" .. gx .. "|" .. baseId] = skinId
		end)
	end)
end

q.Name = "SC_DefaultBackups"
local function nexusSkinParentPath(root, inst)
	local names = {}
	local cur = inst and inst.Parent
	while cur and cur ~= root do
		table.insert(names, 1, cur.Name)
		cur = cur.Parent
	end
	return names
end
local function nexusSkinResolveParent(root, path)
	local cur = root
	for _, name in ipairs(path) do
		local nxt = cur and cur:FindFirstChild(name)
		if not nxt then return root end
		cur = nxt
	end
	return cur
end
local function bp(ey, ew)
if not ew then return end
if q:FindFirstChild(ey) then return end
local bo = Instance.new("Folder")
bo.Name = ey
for _, item in ipairs(ew:GetChildren()) do
local cf = item:Clone()
if cf then
cf.Parent = bo
end
end
bo.Parent = q
end
local function bl(hn, hc)
	if not hn or not hc then return end
	pcall(function()
		local oldPivot = nil
		pcall(function() oldPivot = hn:GetPivot() end)

		local savedAnim = nil
		pcall(function()
			local ax = hn:FindFirstChildOfClass("AnimationController")
				or hn:FindFirstChildWhichIsA("AnimationController", true)
			if ax then
				local animator = ax:FindFirstChildOfClass("Animator") or ax:FindFirstChild("Animator")
				if animator then
					for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
						pcall(function() tr:Stop(0) end)
					end
				end
				savedAnim = ax:Clone()
			end
		end)

		local template = hc:Clone()
		if not template then return end

		hn:ClearAllChildren()

		local intactMelee = (hn.Name == "Knife") -- v3.1: only the Knife keeps its own animation set
		for _, item in ipairs(template:GetChildren()) do
			if intactMelee then
				item.Parent = hn
			elseif item:IsA("AnimationController") or item:IsA("Animation") then
				item:Destroy()
			else
				for _, d in ipairs(item:GetDescendants()) do
					if d:IsA("Animation") then pcall(function() d:Destroy() end) end
				end
				item.Parent = hn
			end
		end
		template:Destroy()

		if savedAnim then
			if intactMelee and hn:FindFirstChildWhichIsA("AnimationController", true) then
				savedAnim:Destroy()
			else
				for _, c in ipairs(hn:GetChildren()) do
					if c:IsA("AnimationController") then pcall(function() c:Destroy() end) end
				end
				savedAnim.Parent = hn
			end
		end

		-- PrimaryPart fix (stops "Primary is not a valid member")
		pcall(function()
			local prim = hn:FindFirstChild("Primary", true)
				or hn:FindFirstChild("Handle", true)
				or hn:FindFirstChildWhichIsA("BasePart", true)
			if prim and prim:IsA("BasePart") then
				hn.PrimaryPart = prim
			end
			for _, ch in ipairs(hn:GetDescendants()) do
				if ch:IsA("Model") and not ch.PrimaryPart then
					local p = ch:FindFirstChild("Primary", true)
						or ch:FindFirstChild("Handle", true)
						or ch:FindFirstChildWhichIsA("BasePart", true)
					if p and p:IsA("BasePart") then
						ch.PrimaryPart = p
					end
				end
			end
		end)

		-- Ensure visible (some skins ship with Transparency=1 on extras)
		pcall(function()
			for _, p in ipairs(hn:GetDescendants()) do
				if p:IsA("BasePart") then
					-- do not force all to 0 (scopes/sights may be intentional)
					if p.Transparency >= 1 and (p.Name == "Primary" or p.Name == "Handle" or p.Name:lower():find("blade") or p.Name:lower():find("knife")) then
						p.Transparency = 0
					end
					p.LocalTransparencyModifier = 0
				elseif p:IsA("MeshPart") then
					p.LocalTransparencyModifier = 0
				end
			end
		end)

		nexusHideBlockParts(hn)
		if oldPivot then pcall(function() hn:PivotTo(oldPivot) end) end
	end)
end

local function gb(hn, bq, gp)
	local bo = q:FindFirstChild(bq)
	if not bo or not hn then return end
	pcall(function()
		hn:ClearAllChildren()
		for _, item in ipairs(bo:GetChildren()) do
			local ok, cf = pcall(function() return item:Clone() end)
			if ok and cf then pcall(function() cf.Parent = hn end) end
		end
		pcall(function()
			local prim = hn:FindFirstChild("Primary", true)
				or hn:FindFirstChild("Handle", true)
				or hn:FindFirstChildWhichIsA("BasePart", true)
			if prim and prim:IsA("BasePart") then hn.PrimaryPart = prim end
		end)
		if gp then pcall(function() hn:PivotTo(gp) end) end
	end)
end



nexusHideBlockParts = function(model)
	if not model then return end
	pcall(function()
		for _, p in ipairs(model:GetDescendants()) do
			if p:IsA("BasePart") then
				local n = string.lower(p.Name)
				local hasSpecial = p:FindFirstChildOfClass("SpecialMesh") or p:FindFirstChildOfClass("BlockMesh") or p:FindFirstChildOfClass("CylinderMesh")
				local isMeshPart = p:IsA("MeshPart")
				local meshOk = isMeshPart and p.MeshId ~= nil and p.MeshId ~= "" and p.MeshId ~= "rbxassetid://0"
				local looksHitbox = n:find("hitbox") or n:find("collide") or n:find("hurt")
					or n:find("damage") or n == "part" or n == "block" or n == "cube"
					or n:find("bladebox") or n:find("proxy")
				local size = p.Size
				local isBlocky = (not isMeshPart and not hasSpecial) or (isMeshPart and not meshOk)
				-- white/grey default material blocks at tip
				if looksHitbox or isBlocky then
					-- keep Primary/Handle if it has a real mesh
					if meshOk and (n == "primary" or n == "handle" or n:find("blade") or n:find("knife") or n:find("weapon")) then
						-- keep visible
					else
						if isBlocky or looksHitbox then
							p.Transparency = 1
							p.LocalTransparencyModifier = 1
							p.CanCollide = false
							p.CastShadow = false
						end
					end
				end
				if isMeshPart and not meshOk then
					p.Transparency = 1
					p.LocalTransparencyModifier = 1
				end
			end
		end
	end)
end

nexusFixPrimary = function(model)
	if not model then return end
	pcall(function()
		if model:IsA("Model") then
			local prim = model.PrimaryPart
				or model:FindFirstChild("Primary", true)
				or model:FindFirstChild("Handle", true)
				or model:FindFirstChildWhichIsA("BasePart", true)
			if prim and prim:IsA("BasePart") then
				model.PrimaryPart = prim
			end
			for _, ch in ipairs(model:GetDescendants()) do
				if ch:IsA("Model") and not ch.PrimaryPart then
					local p = ch:FindFirstChild("Primary", true)
						or ch:FindFirstChild("Handle", true)
						or ch:FindFirstChildWhichIsA("BasePart", true)
					if p and p:IsA("BasePart") then ch.PrimaryPart = p end
				end
			end
		end
	end)
end

local nexusSkinApplied = {}
local nexusSkinLock = {}

-- Weapons that break the game if fully replaced (complex constraints / multi-part)
local NEXUS_UNSAFE_REPLACE = {
	["Bow"] = true,
	["Crossbow"] = true,
	["Compound Bow"] = true,
	["Tactical Bow"] = true,
	["Arcade Bow"] = true,
	["Pixel Bow"] = true,
	["Wrapped Bow"] = true,
	["War Horn"] = true,
	["Jump Pad"] = true,
	["Satchel"] = true,
	["Medkit"] = true,
	["Spray"] = true,
	["Knife"] = true,
	["Daggers"] = true,
	["Katana"] = true,
	["Scythe"] = true,
	["Battle Axe"] = true,
	["Maul"] = true,
	["Fists"] = true,
}

-- Soft skin: only swap MeshId / TextureID / SurfaceAppearance (keeps joints)
local function nexusSoftSkin(target, source)
	if not target or not source then return false end
	local ok = pcall(function()
		local srcParts = {}
		for _, d in ipairs(source:GetDescendants()) do
			if d:IsA("MeshPart") or d:IsA("BasePart") then
				srcParts[#srcParts+1] = d
			end
		end
		local ti = 1
		for _, d in ipairs(target:GetDescendants()) do
			if d:IsA("MeshPart") or d:IsA("BasePart") then
				local s = srcParts[ti]
				if s then
					pcall(function()
						if d:IsA("MeshPart") and s:IsA("MeshPart") then
							d.MeshId = s.MeshId
							d.TextureID = s.TextureID
						end
						if s:IsA("BasePart") then
							d.Color = s.Color
							d.Material = s.Material
							d.Reflectance = s.Reflectance
						end
						-- SurfaceAppearance
						local sa = s:FindFirstChildOfClass("SurfaceAppearance")
						if sa then
							local old = d:FindFirstChildOfClass("SurfaceAppearance")
							if old then old:Destroy() end
							sa:Clone().Parent = d
						end
					end)
					ti = ti + 1
				end
			end
		end
		-- copy extra particle emitters from source that target lacks
		for _, d in ipairs(source:GetDescendants()) do
			if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") then
				-- skip if already many
			end
		end
	end)
	return ok
end

bj = function(it, gx, cy)
if not it then return end
if not al then return end
if nexusSkinLock[it] then return end
-- skip identical re-apply (stops knife flicker)
if cy and gx and nexusSkinApplied[it] == gx then
	-- still refresh primary/fx lightly
	return
end
nexusSkinLock[it] = true
local iu
for _, v in ipairs(al:GetDescendants()) do
if v.Name == it then
iu = v
break
end
end
if not iu then return end
if cy and gx then
local hc
for _, v in ipairs(al:GetDescendants()) do
if v.Name == gx then
hc = v
break
end
end
if not hc then return end
bp(it, iu)
if nexusHarvestSkinSounds then pcall(nexusHarvestSkinSounds, it, gx, iu, hc) end
-- Bow / Crossbow / gadgets: soft mesh swap only (full replace breaks game)
if NEXUS_UNSAFE_REPLACE[it] or string.lower(tostring(it or "")):find("bow", 1, true) or string.lower(tostring(it or "")):find("crossbow", 1, true) then
	bl(iu, hc)
	nexusFixPrimary(iu)
	nexusHideBlockParts(iu)
	pcall(function() nexusSoftSkin(iu, hc) end)
	local iy = workspace:FindFirstChild(it)
	if iy then
		bp(it .. "_ws", iy)
		nexusSoftSkin(iy, hc)
		nexusHideBlockParts(iy)
		nexusFixPrimary(iy)
	end
else
	bl(iu, hc)
	nexusFixPrimary(iu)
nexusHideBlockParts(iu)
	local iy = workspace:FindFirstChild(it)
	if iy then
		bp(it .. "_ws", iy)
		local gp = iy:GetPivot()
		bl(iy, hc)
		nexusFixPrimary(iy)
nexusHideBlockParts(iy)
		iy:PivotTo(gp)
	end
end
ai.ActiveSkins[it] = gx
hy(it, gx)
hz(it, gx)
hw(it, gx)
hx(it, gx)
local cb = dk()
if cb then
for _, hf in ipairs(cb:GetChildren()) do
bf(hf)
end
end
else
gb(iu, it, nil)
local iy = workspace:FindFirstChild(it)
if iy then
gb(iy, it .. "_ws", iy:GetPivot())
end
ai.ActiveSkins[it] = nil
hy(it, it)
hz(it, it)
hw(it, nil)
hx(it, it)
local cb = dk()
if cb then
for _, hf in ipairs(cb:GetChildren()) do
bf(hf)
end
end
end
if cy and gx then
	nexusSkinApplied[it] = gx
else
	nexusSkinApplied[it] = nil
end
nexusSkinLock[it] = nil
go()
pcall(function() if bk then bk(it, gx, cy) end end)
end
-- ==========================================================================
-- v3.1 · INSTANT 46 SKIN PACK
-- ==========================================================================
local __bjCore = bj
bj = function(it, gx, cy)
	__bjCore(it, gx, cy)
	if cy and gx then
		return ai.ActiveSkins[it] == gx
	end
	return ai.ActiveSkins[it] == nil
end

NEXUS_PACK_46 = {
	{"Permafrost", "Ice Permafrost"}, {"Grappler", "Genie Lamp"}, {"Freeze Ray", "Temporal Ray"},
	{"Slingshot", "Boneshot"}, {"Exogun", "Repulsor"}, {"Flare Gun", "Firework Gun"},
	{"Warper", "Frost Warper"}, {"Trowel", "Paintbrush"}, {"Scythe", "Crystal Scythe"},
	{"Shorty", "Demon Shorty"}, {"Bow", "Bat Bow"}, {"Crossbow", "Frostbite Crossbow"},
	{"Wildcat", "Plasma Wildcat"}, {"Daggers", "Aces"}, {"Spray", "Spray Bottle"},
	{"Katana", "Crystal Katana"}, {"Spear", "Thunderpike"}, {"Minigun", "Fighter Jet"},
	{"Burst Rifle", "Keyst Rifle"}, {"Gunblade", "Boneblade"}, {"RPG", "Nuke Launcher"},
	{"Shotgun", "Broomstick"}, {"Maul", "Ban Hammer"}, {"Warpstone", "Warpeye"},
	{"Smoke Grenade", "Hourglass"}, {"Jump Pad", "Spider Web"}, {"Grenade", "Soul Grenade"},
	{"Molotov", "Torch"}, {"Riot Shield", "Energy Shield"}, {"Medkit", "Laptop"},
	{"Paintball Gun", "Boba Gun"}, {"Energy Pistols", "Void Pistols"},
	{"Energy Rifle", "Hacker Rifle"}, {"Distortion", "Magma Distortion"},
	{"Knife", "Caladbolg"}, {"Assault Rifle", "AKEY-47"}, {"Sniper", "Event Horizon"},
	{"Handgun", "Pixel Handgun"}, {"Uzi", "Keyzi"}, {"Fists", "Brass Knuckles"},
	{"War Horn", "Megaphone"}, {"Battle Axe", "Ban Axe"}, {"Flamethrower", "Pixel Flamethrower"},
	{"Flashbang", "Camera"}, {"Grenade Launcher", "Swashbuckler"}, {"Subspace Tripmine", "Don't Press"},
}

local function nexusRefreshViewModels()
	pcall(function()
		if al and al.Parent then return end
		local ps = k:FindFirstChild("PlayerScripts")
		local assets = ps and ps:FindFirstChild("Assets")
		local vm = assets and assets:FindFirstChild("ViewModels")
		if vm then al = vm end
	end)
	return al
end

-- Applies all 46 skins in a single pass. Returns: applied, total, missingList
nexusApplyPack46 = function()
	local vm = nexusRefreshViewModels()
	if not vm then
		return 0, #NEXUS_PACK_46, { "ViewModels missing - join a match first" }
	end
	-- clear the applied-cache so pressing the button again re-applies the same skin
	if type(nexusSkinApplied) == "table" then
		for key in pairs(nexusSkinApplied) do nexusSkinApplied[key] = nil end
	end
	local applied, missing = 0, {}
	for _, pair in ipairs(NEXUS_PACK_46) do
		local ok, result = pcall(function() return bj(pair[1], pair[2], true) end)
		if ok and result then
			applied = applied + 1
		else
		table.insert(missing, pair[1])
		end
	end
	if type(go) == "function" then pcall(go) end
	if type(bk) == "function" then
		for _, pair in ipairs(NEXUS_PACK_46) do
			if ai.ActiveSkins[pair[1]] then pcall(function() bk(pair[1], pair[2], true) end) end
		end
	end
	return applied, #NEXUS_PACK_46, missing
end

getgenv().NexusUltraApplyPack = nexusApplyPack46
getgenv().NexusUltraSkinResult = function()
	local n = 0
	for _ in pairs(ai.ActiveSkins) do n = n + 1 end
	return n
end
-- v4.0 · skin animation + sound are applied AUTOMATICALLY (no prompt)
local function nexusApplySkinMedia(weapon, skin)
	if not weapon or not skin then return 0 end
	local changed = 0
	local wname = type(weapon) == "string" and weapon or weapon.Name
	local sname = type(skin) == "string" and skin or skin.Name
	if not wname or not sname then return 0 end
	local prefix = wname .. "|" .. sname .. "|"
	local soundMap = ag[skin]
	local soundRev = nil
	if type(soundMap) == "table" then
		soundRev = {}
		for base, sk in pairs(soundMap) do soundRev[base] = sk end
	end
	for _, d in ipairs(weapon:GetDescendants()) do
		local cls = d.ClassName
		if cls == "Animation" then
			local id = d.AnimationId
			if type(id) == "string" then
				local newId = nexusHarvestedAnims[prefix .. id]
				if newId and newId ~= "" and newId ~= id then
					d.AnimationId = newId
					changed = changed + 1
				end
			end
		elseif cls == "Sound" and soundRev then
			local sid = d.SoundId
			if type(sid) == "string" then
				local newId = soundRev[sid]
				if newId and newId ~= "" and newId ~= sid then
					d.SoundId = newId
					changed = changed + 1
				end
			end
		end
	end
	return changed
end

local __bjMedia = bj
bj = function(it, gx, cy)
	local ok = __bjMedia(it, gx, cy)
	if cy and gx then
		pcall(function()
			local vm = nexusRefreshViewModels()
			local weapon = vm and vm:FindFirstChild(it, true)
			if weapon then nexusApplySkinMedia(weapon, gx) end
		end)
	end
	return ok
end

-- if the game resets the animations they are written back once a second (invisible)
local __coreAlive = true
task.spawn(function()
	while __coreAlive do
		task.wait(1)
		pcall(function()
			local vm = al
			if not vm or not vm.Parent then return end
			for weapon, skin in pairs(ai.ActiveSkins) do
				local w = vm:FindFirstChild(weapon, true)
				if w then nexusApplySkinMedia(w, skin) end
			end
		end)
	end
end)

	return {
		Data = ao,                       -- weapon -> { skin, ... }
		Images = af,                     -- skin/weapon -> rbxassetid thumb
		Apply = function(weapon, skin, cy)
			nexusRefreshViewModels()
			return bj(weapon, skin, cy)
		end,
		Pack = NEXUS_PACK_46,
		ApplyPack = nexusApplyPack46,
		Refresh = nexusRefreshViewModels,
		Active = ai.ActiveSkins,
		ApplyMedia = nexusApplySkinMedia,
		ActiveCount = function()
			local n = 0
			for _ in pairs(ai.ActiveSkins) do n = n + 1 end
			return n
		end,
		IsApplied = function(weapon) return ai.ActiveSkins[weapon] ~= nil end,
		SkinOf = function(weapon) return ai.ActiveSkins[weapon] end,
		Clear = function(weapon) return bj(weapon, nil, false) end,
		ViewModels = function() return nexusRefreshViewModels() end,
		Weapons = function()
			local list = {}
			for name in pairs(ao) do list[#list + 1] = name end
			table.sort(list)
			return list
		end,
		SkinsOf = function(weapon)
			local list = {}
			for _, s in ipairs(ao[weapon] or {}) do list[#list + 1] = s end
			table.sort(list)
			return list
		end,
		Stop = function() __coreAlive = false end,
		ClearAll = function()
			local n = 0
			for weapon in pairs(ai.ActiveSkins) do
				pcall(function() bj(weapon, nil, false) end)
				n = n + 1
			end
			return n
		end,
	}
end)()

local aimHeld = false
local aimToggle = false
local lastTarget = nil

local function aimWanted()
	-- v4.0: hotkeys removed, the panel key is the single source
	return Cfg.Aimbot == true
end

-- ░░ normal aimbot core (Apex "aimbot" · not the WRD one) ░░
-- Picks the target closest to the CURSOR inside the FOV circle; speed
-- divisor:  delta = (target - cursor) / max(1, smooth / 10)
local function pickByMouse(fovPx, partName, visibleOnly, maxRange)
	local cam = workspace.CurrentCamera
	if not cam then return nil end
	local mouse = UIS:GetMouseLocation()
	local best, bestDist = nil, math.huge
	local myRoot = rootOf(LocalPlayer.Character)
	local myPos = myRoot and myRoot.Position or cam.CFrame.Position

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and not teammateBlocked(plr) then
			local head = targetPosition(plr, partName, 0)
			if head then
				local screenPos, onScreen = cam:WorldToViewportPoint(head)
				if onScreen and screenPos.Z > 0 then
					local distance = (Vector2.new(screenPos.X, screenPos.Y) - mouse).Magnitude
					local inRange = (myPos - head).Magnitude <= (maxRange or 900)
					if inRange and distance < fovPx and distance < bestDist then
						local visibleOk = true
						if visibleOnly then
							local part = resolvePart(plr, partName)
							visibleOk = part ~= nil and visibleFromCamera(part)
						end
						if visibleOk then
							bestDist = distance
							best = plr
						end
					end
			end
		end
	end
	end
	return best
end

local function moveMouse(dx, dy)
	if type(mousemoverel) == "function" then
		local ok = pcall(mousemoverel, dx, dy)
		if ok then return true end
	end
	if type(mousemoveabs) == "function" then
		local mouse = UIS:GetMouseLocation()
		local ok = pcall(mousemoveabs, mouse.X + dx, mouse.Y + dy)
		if ok then return true end
	end
	return false
end

-- ░░ v4.3 · scope (right mouse) tracking · the aimbot ONLY runs while the scope is held ░░
local scopeHeld = false
pcall(function()
	UIS.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton2 then scopeHeld = true end
	end)
	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton2 then scopeHeld = false end
	end)
end)

local function isScoped()
	if scopeHeld then return true end
	local ok, pressed = pcall(function()
		return UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
	end)
	return (ok and pressed) and true or false
end

-- ░░ v4.3 · NEXUS AIM CORE ░░
-- The aimbot logic exactly as the user supplied it:
--   · the red FOV circle follows the CURSOR (not the centre of the screen)
--   · of the targets inside the circle the one CLOSEST to the cursor is picked
--   · every frame the cursor is pulled by (target - cursor) / max(1, smooth / 10)
--   · if the right mouse (scope) is not held the mouse is never touched
local AIM_DIV_MIN = 1
local function aimStep()
	local active = Cfg.Aimbot and aimWanted()
	if FovCircle then
		if active then
			local mouse = UIS:GetMouseLocation()
			FovCircle.Position = Vector2.new(mouse.X, mouse.Y)
			FovCircle.Radius = math.max(8, Cfg.AimFOV)
			FovCircle.Thickness = 1.5
			FovCircle.Color = Color3.fromRGB(255, 80, 80)
			FovCircle.Transparency = 0.2
			FovCircle.NumSides = 72
		end
		FovCircle.Visible = active and Cfg.ShowFOV or false
	end
	if not active then
		lastTarget = nil
		return
	end
	-- the mouse is pulled only while the scope (right mouse) is held
	if not isScoped() then
		lastTarget = nil
		return
	end
	if UIS:GetFocusedTextBox() then return end

	local cam = workspace.CurrentCamera
	if not cam then return end

	local target = pickByMouse(Cfg.AimFOV, Cfg.AimPart, Cfg.AimVisible, Cfg.AimRange)
	lastTarget = target
	if not target then return end

	local worldPos = targetPosition(target, Cfg.AimPart, Cfg.AimPredict)
	if not worldPos then return end

	local screenPos, onScreen = cam:WorldToViewportPoint(worldPos)
	if not onScreen or screenPos.Z <= 0 then return end

	local goal = Vector2.new(screenPos.X, screenPos.Y)
	local current = UIS:GetMouseLocation()
	-- 1 = instant lock · 100 = slow glide
	local divisor = math.max(AIM_DIV_MIN, (Cfg.AimSmooth or 65) / 10)
	moveMouse((goal.X - current.X) / divisor, (goal.Y - current.Y) / divisor)
end

local lastSilentAt = 0

local function clickNow()
	if mouse1click then
		pcall(function() mouse1click() end)
		return
	end
	pcall(function()
		local vm = game:GetService("VirtualInputManager")
		vm:SendMouseButtonEvent(0, 0, 0, true, game, 1)
		vm:SendMouseButtonEvent(0, 0, 0, false, game, 1)
	end)
end

-- ══════════════════════════════════════════════════════════════════════════
--  INTERFACE
-- ══════════════════════════════════════════════════════════════════════════
local Gui = mk("ScreenGui", PlayerGui, {
	Name = "NexusLegitGui",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 60,
})

local Window = mk("Frame", Gui, {
	Name = "Window",
	Size = UDim2.fromOffset(650, 470),
	Position = UDim2.fromScale(0.5, 0.5),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = C.Bg,
	BorderSizePixel = 0,
	ClipsDescendants = true,
})
corner(Window, 16)
stroke(Window, C.Stroke, 1, 0.1)

local glow = mk("Frame", Window, {
	Size = UDim2.fromOffset(320, 320),
	Position = UDim2.fromOffset(-100, -160),
	BackgroundColor3 = C.Accent,
	BackgroundTransparency = 0.9,
	BorderSizePixel = 0,
	ZIndex = 0,
})
corner(glow, 200)

local Header = mk("Frame", Window, {
	Name = "Header",
	Size = UDim2.new(1, 0, 0, 52),
	BackgroundColor3 = C.Panel,
	BorderSizePixel = 0,
	ZIndex = 3,
})
mk("Frame", Header, {
	Size = UDim2.new(1, 0, 0, 1),
	Position = UDim2.new(0, 0, 1, -1),
	BackgroundColor3 = C.Stroke,
	BorderSizePixel = 0,
})

local brand = txt(Header, "NEXUS", 20, C.Text, Enum.Font.GothamBold)
brand.Position = UDim2.fromOffset(18, 8)
brand.Size = UDim2.fromOffset(160, 22)

local brandSub = txt(Header, "RIVALS · LEGIT SUITE · v4.4", 10, C.Muted, Enum.Font.GothamSemibold)
brandSub.Position = UDim2.fromOffset(19, 30)
brandSub.Size = UDim2.fromOffset(240, 12)

local Pill = mk("Frame", Header, {
	Size = UDim2.fromOffset(66, 20),
	Position = UDim2.new(1, -166, 0, 16),
	BackgroundColor3 = C.CardHi,
	BorderSizePixel = 0,
})
corner(Pill, 10)
local pillText = txt(Pill, "46 SKIN", 9, C.Accent2, Enum.Font.GothamBold)
pillText.Size = UDim2.fromScale(1, 1)
pillText.TextXAlignment = Enum.TextXAlignment.Center

local function headerButton(xoff, glyph, color, cb)
	local b = mk("TextButton", Header, {
		Size = UDim2.fromOffset(26, 26),
		Position = UDim2.new(1, xoff, 0, 13),
		BackgroundColor3 = C.CardHi,
		BorderSizePixel = 0,
		Text = glyph,
		TextColor3 = color,
		TextSize = 14,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = false,
	})
	corner(b, 8)
	b.MouseEnter:Connect(function() tween(b, 0.12, { BackgroundColor3 = C.Card }) end)
	b.MouseLeave:Connect(function() tween(b, 0.12, { BackgroundColor3 = C.CardHi }) end)
	b.MouseButton1Click:Connect(cb)
	return b
end

local Rail = mk("Frame", Window, {
	Name = "Rail",
	Size = UDim2.new(0, 160, 1, -52),
	Position = UDim2.fromOffset(0, 52),
	BackgroundColor3 = C.Rail,
	BorderSizePixel = 0,
	ZIndex = 2,
})
mk("Frame", Rail, {
	Size = UDim2.new(0, 1, 1, 0),
	Position = UDim2.new(1, -1, 0, 0),
	BackgroundColor3 = C.Stroke,
	BorderSizePixel = 0,
})

local Pages, TabButtons, currentPage = {}, {}, nil
-- Roblox Instances cannot take arbitrary fields (side table for bar/label refs)
local TabMeta = {}

local function showPage(name)
	currentPage = name
	for pageName, page in pairs(Pages) do
		page.Visible = (pageName == name)
	end
	for tabName, btn in pairs(TabButtons) do
		local active = (tabName == name)
		local meta = TabMeta[btn] or {}
		tween(btn, 0.16, {
			BackgroundColor3 = active and C.Card or C.Rail,
			BackgroundTransparency = active and 0 or 1,
		})
		if meta.Bar then meta.Bar.Visible = active end
		if meta.Label then meta.Label.TextColor3 = active and C.Text or C.Muted end
		if meta.Icon then meta.Icon.TextColor3 = active and C.Accent2 or C.Dim end
	end
end

local __tabIndex = 0
local function makeTab(name, icon, label)
	-- v4.1 fix: TabButtons is keyed by name, so #TabButtons was always 0
	-- and every tab was drawn at the same y, stacked on top of each other.
	__tabIndex = __tabIndex + 1
	local index = __tabIndex
	local btn = mk("TextButton", Rail, {
		Name = name .. "Tab",
		Size = UDim2.new(1, -16, 0, 38),
		Position = UDim2.fromOffset(8, 14 + index * 44 - 44),
		BackgroundColor3 = C.Rail,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
	})
	corner(btn, 10)

	local bar = mk("Frame", btn, {
		Size = UDim2.new(0, 3, 0, 18),
		Position = UDim2.fromOffset(0, 10),
		BackgroundColor3 = C.Accent,
		BorderSizePixel = 0,
		Visible = false,
	})
	corner(bar, 2)
	TabMeta[btn] = { Bar = bar }

	local ico = txt(btn, icon, 13, C.Dim, Enum.Font.GothamBold)
	ico.Position = UDim2.fromOffset(14, 0)
	ico.Size = UDim2.fromOffset(20, 38)
	TabMeta[btn].Icon = ico

	local lbl = txt(btn, label, 12, C.Muted, Enum.Font.GothamSemibold)
	lbl.Position = UDim2.fromOffset(38, 0)
	lbl.Size = UDim2.new(1, -46, 1, 0)
	TabMeta[btn].Label = lbl

	btn.MouseEnter:Connect(function()
		if currentPage ~= name then tween(btn, 0.12, { BackgroundTransparency = 0.6 }) end
	end)
	btn.MouseLeave:Connect(function()
		if currentPage ~= name then tween(btn, 0.12, { BackgroundTransparency = 1 }) end
	end)
	btn.MouseButton1Click:Connect(function() showPage(name) end)

	TabButtons[name] = btn

	local page = mk("ScrollingFrame", Window, {
		Name = name .. "Page",
		Size = UDim2.new(1, -160, 1, -78),
		Position = UDim2.fromOffset(160, 52),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.Accent,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false,
	})
	mk("UIPadding", page, {
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 14),
	})
	mk("UIListLayout", page, {
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	Pages[name] = page
	return page
end

local Footer = mk("Frame", Window, {
	Size = UDim2.new(1, 0, 0, 26),
	Position = UDim2.new(0, 0, 1, -26),
	BackgroundColor3 = C.Panel,
	BorderSizePixel = 0,
	ZIndex = 3,
})
mk("Frame", Footer, {
	Size = UDim2.new(1, 0, 0, 1),
	BackgroundColor3 = C.Stroke,
	BorderSizePixel = 0,
})
local footerLeft = txt(Footer, "● ready", 10, C.Muted, Enum.Font.Gotham)
footerLeft.Position = UDim2.fromOffset(12, 0)
footerLeft.Size = UDim2.new(0, 330, 1, 0)
local footerRight = txt(Footer, "", 10, C.Dim, Enum.Font.Gotham)
footerRight.Position = UDim2.new(1, -222, 0, 0)
footerRight.Size = UDim2.fromOffset(210, 26)
footerRight.TextXAlignment = Enum.TextXAlignment.Right

local function setStatus(text, color)
	footerLeft.Text = text
	footerLeft.TextColor3 = color or C.Muted
end

-- ░░ widgets ░░
local order = 0
local repainters = {}
local function nextOrder()
	order = order + 1
	return order
end

local function card(page, title, subtitle)
	local frame = mk("Frame", page, {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.Card,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(),
	})
	corner(frame, 12)
	stroke(frame, C.Stroke, 1, 0.4)

	local t = txt(frame, title, 13, C.Text, Enum.Font.GothamBold)
	t.Position = UDim2.fromOffset(14, 9)
	t.Size = UDim2.new(0, 260, 0, 16)
	if subtitle then
		local s = txt(frame, subtitle, 9, C.Dim, Enum.Font.Gotham)
		s.Position = UDim2.fromOffset(14, 24)
		s.Size = UDim2.new(1, -28, 0, 10)
	end

	local body = mk("Frame", frame, {
		Size = UDim2.new(1, -28, 0, 0),
		Position = UDim2.fromOffset(14, 40),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	mk("UIPadding", body, { PaddingBottom = UDim.new(0, 14) })
	mk("UIListLayout", body, {
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	return frame, body
end

local function switchRow(parent, text, getter, setter)
	local row = mk("Frame", parent, {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = C.Input,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(),
	})
	corner(row, 8)

	local lbl = txt(row, text, 12, C.Text, Enum.Font.GothamMedium)
	lbl.Position = UDim2.fromOffset(10, 0)
	lbl.Size = UDim2.new(1, -66, 1, 0)

	local track = mk("Frame", row, {
		Size = UDim2.fromOffset(34, 18),
		Position = UDim2.new(1, -44, 0.5, -9),
		BackgroundColor3 = C.CardHi,
		BorderSizePixel = 0,
	})
	corner(track, 9)

	local knob = mk("Frame", track, {
		Size = UDim2.fromOffset(12, 12),
		Position = UDim2.fromOffset(3, 3),
		BackgroundColor3 = C.Muted,
		BorderSizePixel = 0,
	})
	corner(knob, 7)

	local function paint()
		local on = getter()
		tween(track, 0.16, { BackgroundColor3 = on and C.Accent or C.CardHi })
		tween(knob, 0.16, {
			Position = on and UDim2.fromOffset(19, 3) or UDim2.fromOffset(3, 3),
			BackgroundColor3 = on and C.Text or C.Muted,
		})
	end

	local btn = mk("TextButton", row, {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
	})
	btn.MouseButton1Click:Connect(function()
		setter(not getter())
		paint()
	end)

	paint()
	table.insert(repainters, paint)
	return row
end

local function sliderRow(parent, text, min, max, getter, setter, suffix)
	local row = mk("Frame", parent, {
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundColor3 = C.Input,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(),
	})
	corner(row, 8)

	local lbl = txt(row, text, 11, C.Text, Enum.Font.GothamMedium)
	lbl.Position = UDim2.fromOffset(10, 4)
	lbl.Size = UDim2.new(1, -80, 13, 0)

	local value = txt(row, "", 11, C.Accent2, Enum.Font.GothamBold)
	value.Position = UDim2.new(1, -78, 0, 4)
	value.Size = UDim2.fromOffset(68, 13)
	value.TextXAlignment = Enum.TextXAlignment.Right

	local track = mk("Frame", row, {
		Size = UDim2.new(1, -20, 0, 5),
		Position = UDim2.fromOffset(10, 28),
		BackgroundColor3 = C.CardHi,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	})
	corner(track, 3)

	local fill = mk("Frame", track, {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = C.Accent,
		BorderSizePixel = 0,
	})
	corner(fill, 3)

	local knob = mk("Frame", row, {
		Size = UDim2.fromOffset(10, 10),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(10, 30.5),
		BackgroundColor3 = C.Text,
		BorderSizePixel = 0,
		ZIndex = 4,
	})
	corner(knob, 5)

	local function refresh()
		local v = getter()
		local pct = math.clamp((v - min) / math.max(max - min, 0.0001), 0, 1)
		fill.Size = UDim2.fromScale(pct, 1)
		local w = track.AbsoluteSize.X
		if w > 0 then
			knob.Position = UDim2.fromOffset(10 + pct * w, 30.5)
		end
		value.Text = tostring(round1(v)) .. (suffix or "")
	end

	track:GetPropertyChangedSignal("AbsoluteSize"):Connect(refresh)

	local function setFromX(px)
		local w = track.AbsoluteSize.X
		if w <= 0 then return end
		local pct = math.clamp(px / w, 0, 1)
		setter(min + (max - min) * pct)
		refresh()
	end

	local dragging = false
	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			setFromX(input.Position.X - track.AbsolutePosition.X)
		end
	end)
	UIS.InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			setFromX(input.Position.X - track.AbsolutePosition.X)
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)

	refresh()
	table.insert(repainters, refresh)
	return row
end

local function cycleRow(parent, text, options, getter, setter)
	local row = mk("Frame", parent, {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = C.Input,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(),
	})
	corner(row, 8)

	local lbl = txt(row, text, 12, C.Text, Enum.Font.GothamMedium)
	lbl.Position = UDim2.fromOffset(10, 0)
	lbl.Size = UDim2.new(1, -128, 1, 0)

	local pill = mk("TextButton", row, {
		Size = UDim2.fromOffset(96, 22),
		Position = UDim2.new(1, -106, 0.5, -11),
		BackgroundColor3 = C.CardHi,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
	})
	corner(pill, 8)
	local pillLabel = txt(pill, "", 10, C.Accent2, Enum.Font.GothamBold)
	pillLabel.Size = UDim2.fromScale(1, 1)
	pillLabel.TextXAlignment = Enum.TextXAlignment.Center

	local function refresh()
		pillLabel.Text = tostring(getter())
	end

	pill.MouseButton1Click:Connect(function()
		local current = getter()
		local index = 1
		for i, option in ipairs(options) do
			if tostring(option) == tostring(current) then
				index = i
				break
			end
		end
		index = index % #options + 1
		setter(options[index])
		refresh()
	end)

	refresh()
	table.insert(repainters, refresh)
	return row
end

local function actionButton(parent, text, subtitle, height, color, cb)
	height = height or 44
	local btn = mk("TextButton", parent, {
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = color or C.Accent,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = nextOrder(),
		ClipsDescendants = true,
	})
	corner(btn, 11)
	mk("UIGradient", btn, {
		Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, color or C.Accent), ColorSequenceKeypoint.new(1, C.Pink) }),
		Rotation = 25,
	})

	local main = txt(btn, text, 14, Color3.new(1, 1, 1), Enum.Font.GothamBold)
	main.Size = UDim2.new(1, 0, 0, subtitle and 20 or height)
	main.Position = subtitle and UDim2.fromOffset(0, 8) or UDim2.new()
	main.TextXAlignment = Enum.TextXAlignment.Center
	if subtitle then
		local sub = txt(btn, subtitle, 9, Color3.fromRGB(255, 236, 255), Enum.Font.Gotham)
		sub.Position = UDim2.fromOffset(0, 27)
		sub.Size = UDim2.new(1, 0, 0, 10)
		sub.TextXAlignment = Enum.TextXAlignment.Center
	end

	local busy = false
	btn.MouseButton1Click:Connect(function()
		if busy then return end
		busy = true
		local original = main.Text
		main.Text = "● working..."
		task.spawn(function()
			local ok, err = pcall(cb)
			task.wait(0.5)
			if not ok then
				main.Text = "× " .. tostring(err):sub(1, 32)
			else
				main.Text = original
			end
			busy = false
		end)
	end)
	return btn, main
end

-- ══════════════ AIM ══════════════


-- ══════════════════════════════════════════════════════════════════════════
--  v4.0 · HELPER PARTS
-- ══════════════════════════════════════════════════════════════════════════
local function hint(parent, text)
	local lbl = txt(parent, text, 9, C.Dim, Enum.Font.Gotham)
	lbl.Size = UDim2.new(1, -4, 0, 0)
	lbl.AutomaticSize = Enum.AutomaticSize.Y
	lbl.TextWrapped = true
	lbl.TextYAlignment = Enum.TextYAlignment.Top
	lbl.LayoutOrder = nextOrder()
	return lbl
end

local function repaintAll()
	for _, fn in ipairs(repainters) do pcall(fn) end
end

-- ══════════════════════════════════════════════════════════════════════════
--  ACTIVE TOOLS (copied from Ultra Rage)
-- ══════════════════════════════════════════════════════════════════════════
local ESPCfg = UltraCombat.Config
local Skin   = UltraSkin

local function pushSilent()
	UltraCombat.SetSilentEnabled(Cfg.Silent)
	UltraCombat.SetSilentFOV(Cfg.SilentFOV)
	UltraCombat.SetAimPart(Cfg.SilentPart)
	UltraCombat.SetDelay(Cfg.SilentDelay)
end

local function pushTeamCheck()
	UltraCombat.SetTeamCheck(Cfg.TeamCheck)
end

local function pushESP()
	ESPCfg.Enabled     = Cfg.ESP
	ESPCfg.Boxes       = Cfg.ESPBoxes
	ESPCfg.Names       = Cfg.ESPName
	ESPCfg.Distance    = Cfg.ESPDist
	ESPCfg.HealthBar   = Cfg.ESPHealth
	ESPCfg.Skeleton    = Cfg.ESPSkeleton
	ESPCfg.Rainbow     = Cfg.ESPRainbow
	ESPCfg.MaxDistance = Cfg.ESPRange
	ESPCfg.TextSize    = Cfg.ESPTextSize
end

pcall(function()
	pushSilent()
	pushTeamCheck()
	pushESP()
end)

-- ══════════════════════════════════════════════════════════════════════════
--  TAB 1 · AIM
-- ══════════════════════════════════════════════════════════════════════════
local aimPage = makeTab("Aim", "◎", "AIM")
pcall(function()
	local _, body = card(aimPage, "AIMBOT", "cursor FOV · right mouse button")


	-- ── 1 · master switch
	switchRow(body, "Aimbot", function() return Cfg.Aimbot end, function(v)
		Cfg.Aimbot = v
		if FovCircle then
			FovCircle.Visible = v and Cfg.ShowFOV
			FovCircle.Color = Color3.fromRGB(255, 80, 80)
			FovCircle.Thickness = 1.5
			FovCircle.Transparency = 0.2
		end
		touchConfig()
	end)

	-- ── 2 · FOV
	sliderRow(body, "FOV", 20, 1500, function() return Cfg.AimFOV end, function(v)
		Cfg.AimFOV = math.floor(v)
		if FovCircle then FovCircle.Radius = math.max(8, Cfg.AimFOV) end
		touchConfig()
	end, " px")

	-- ── 3 · smoothness
	sliderRow(body, "Smoothness", 1, 100, function() return Cfg.AimSmooth end, function(v)
		Cfg.AimSmooth = math.floor(v)
		touchConfig()
	end)

	-- ── 4 · range
	sliderRow(body, "Range", 50, 3000, function() return Cfg.AimRange end, function(v)
		Cfg.AimRange = math.floor(v)
		touchConfig()
	end, " studs")

	-- ── 5 · prediction
	sliderRow(body, "Prediction", 0, 0.4, function() return Cfg.AimPredict end, function(v)
		Cfg.AimPredict = v
		touchConfig()
	end, " s")

	-- ── 6 · bone
	cycleRow(body, "Aim bone", { "Head", "UpperTorso", "HumanoidRootPart" },
		function() return Cfg.AimPart end,
		function(v) Cfg.AimPart = v; touchConfig() end)

	-- ── 7 · circle
	switchRow(body, "FOV circle", function() return Cfg.ShowFOV end, function(v)
		Cfg.ShowFOV = v
		if FovCircle then FovCircle.Visible = v and Cfg.Aimbot end
		touchConfig()
	end)

	-- ── 8 · wall check
	switchRow(body, "Visible only", function() return Cfg.AimVisible end, function(v)
		Cfg.AimVisible = v
		touchConfig()
	end)

	-- ── 9 · team check
	switchRow(body, "Team Check", function() return Cfg.TeamCheck end, function(v)
		Cfg.TeamCheck = v
		pushTeamCheck()
		repaintAll()
		touchConfig()
	end)

	cycleRow(body, "Team source", { "Auto", "Roblox", "Friends" },
		function() return NexusTeam.Mode end,
		function(v)
			NexusTeam.SetMode(v)
			repaintAll()
			touchConfig()
		end)

	local teamInfoLabel = hint(body, NexusTeam.Info())
	task.spawn(function()
		while true do
			task.wait(1)
			pcall(function() teamInfoLabel.Text = NexusTeam.Info() end)
		end
	end)

	actionButton(body, "MARK NEAREST AS TEAMMATE", "manual list · for free-for-all modes", 30, C.CardHi, function()
		local best, bestDist = nil, math.huge
		local myChar = LocalPlayer.Character
		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer and p.Character then
				local root = p.Character:FindFirstChild("HumanoidRootPart")
				if root then
					local d = 0
					if myRoot then d = (root.Position - myRoot.Position).Magnitude end
					if d < bestDist then bestDist, best = d, p end
				end
			end
		end
		if best and NexusTeam.AddManual(best) then
			setStatus("● teammate marked · " .. best.Name, C.Good)
		else
			setStatus("● nobody to mark", C.Bad)
		end
	end)
	actionButton(body, "CLEAR MANUAL LIST", "forget every manually marked player", 28, C.CardHi, function()
		NexusTeam.ClearManual()
		setStatus("● manual teammate list cleared", C.Good)
	end)
end)

-- ══════════════════════════════════════════════════════════════════════════
--  AUTO CONFIG  (v4.3 · every aimbot setting is saved automatically)
-- ══════════════════════════════════════════════════════════════════════════
pcall(function()
	local cfgPage = aimPage
	local _, body = card(cfgPage, "AUTO CONFIG", CONFIG_PATH)

	switchRow(body, "Auto Config", function() return Cfg.AutoConfig end, function(v)
		Cfg.AutoConfig = v
		if v then touchConfig() end
	end)

	actionButton(body, "SAVE NOW", CONFIG_PATH, 30, C.CardHi, function()
		if pcall(saveConfig) then
			setStatus("● aim settings saved · " .. CONFIG_PATH, C.Good)
		else
			setStatus("● could not save (executor has no writefile)", C.Bad)
		end
	end)
	actionButton(body, "LOAD SAVED", "apply the file to every setting", 30, C.CardHi, function()
		if pcall(loadConfig) then
			repaintAll()
			setStatus("● aim settings loaded", C.Good)
		else
			setStatus("● could not load (executor has no readfile)", C.Bad)
		end
	end)
	actionButton(body, "RESET SAVED", "delete the config file · double click", 28, C.CardHi, function()
		if resetConfig() then
			setStatus("● config file deleted", C.Good)
		else
			setStatus("● this executor cannot delete files", C.Bad)
		end
	end)
end)

-- ══════════════════════════════════════════════════════════════════════════
--  TAB 2 · SILENT AIM  (Ultra Rage copy)
-- ══════════════════════════════════════════════════════════════════════════
local silentPage = makeTab("Silent", "✦", "SILENT AIM")
pcall(function()
	local _, body = card(silentPage, "SILENT AIM", "Ultra Rage engine · camera snap, zero flicker")

	switchRow(body, "Silent Aim", function() return Cfg.Silent end, function(v)
		Cfg.Silent = v
		pushSilent()
	end)

	cycleRow(body, "Target bone", { "Head", "UpperTorso", "HumanoidRootPart" },
		function() return Cfg.SilentPart end,
		function(v) Cfg.SilentPart = v; pushSilent() end)

	sliderRow(body, "FOV", 20, 1200, function() return Cfg.SilentFOV end, function(v)
		Cfg.SilentFOV = math.floor(v)
		pushSilent()
	end, " px")

	sliderRow(body, "Delay", 0, 0.1, function() return Cfg.SilentDelay end, function(v)
		Cfg.SilentDelay = v
		pushSilent()
	end, " s")

	switchRow(body, "Team Check", function() return Cfg.TeamCheck end, function(v)
		Cfg.TeamCheck = v
		pushTeamCheck()
		repaintAll()
	end)

end)

-- ══════════════════════════════════════════════════════════════════════════
--  TAB 3 · VISUALS  (Ultra Rage ESP)
-- ══════════════════════════════════════════════════════════════════════════
local visualsPage = makeTab("Visuals", "▣", "VISUALS")
pcall(function()
	local _, body = card(visualsPage, "ESP", "Ultra Rage ESP · box · name · distance · health · skeleton")

	switchRow(body, "ESP", function() return Cfg.ESP end, function(v)
		Cfg.ESP = v
		pushESP()
	end)

	switchRow(body, "Box", function() return Cfg.ESPBoxes end, function(v) Cfg.ESPBoxes = v; pushESP() end)

	switchRow(body, "Name", function() return Cfg.ESPName end, function(v) Cfg.ESPName = v; pushESP() end)

	switchRow(body, "Distance", function() return Cfg.ESPDist end, function(v) Cfg.ESPDist = v; pushESP() end)

	switchRow(body, "Health bar", function() return Cfg.ESPHealth end, function(v) Cfg.ESPHealth = v; pushESP() end)

	switchRow(body, "Skeleton", function() return Cfg.ESPSkeleton end, function(v) Cfg.ESPSkeleton = v; pushESP() end)

	switchRow(body, "Rainbow colours", function() return Cfg.ESPRainbow end, function(v) Cfg.ESPRainbow = v; pushESP() end)

	sliderRow(body, "Max distance", 100, 8000, function() return Cfg.ESPRange end, function(v)
		Cfg.ESPRange = math.floor(v)
		pushESP()
	end, " studs")

	sliderRow(body, "Text size", 8, 20, function() return Cfg.ESPTextSize end, function(v)
		Cfg.ESPTextSize = math.floor(v)
		pushESP()
	end)

	if not UltraCombat.HasDrawing then
	end
end)

-- v4.1 · SKINS: one button. 46 skins + animations + sounds in a single pass.
pcall(function()
	local _, body = card(visualsPage, "SKINS", "46 premium skins · animations and sounds come with them")

	local function applyEverything()
		local applied, total, missing = Skin.ApplyPack()

		-- Second pass: if the game rebuilds the ViewModel right away, the
		-- animation/sound remap is written again immediately.
		task.spawn(function()
			task.wait(0.3)
			pcall(function()
				local vm = Skin.ViewModels()
				if not vm then return end
				for _, pair in ipairs(Skin.Pack) do
					local weapon = vm:FindFirstChild(pair[1], true)
					if weapon and Skin.Active[pair[1]] == pair[2] then
						pcall(Skin.ApplyMedia, weapon, pair[2])
					end
				end
			end)
		end)

		if applied > 0 then
			setStatus(string.format("✓ %d/%d skins applied · animations + sounds", applied, total), C.Good)
		else
			local reason = missing[1] or "no weapon found"
			setStatus("× " .. tostring(reason) .. " · join a match first", C.Bad)
		end
		repaintAll()
		return applied, total, missing
	end

	actionButton(body, "APPLY 46 SKINS", "instant · skins + animations + sounds", 54, C.Accent, applyEverything)

end)

--  v4.0 · QUEUE (keys · loop · export)
-- ══════════════════════════════════════════════════════════════════════════
local function syncUI()
	repaintAll()
	pcall(pushSilent)
	pcall(pushTeamCheck)
	pcall(pushESP)
end

function NexusTogglePanel()
	Gui.Enabled = not Gui.Enabled
end

-- ░░ no hotkeys besides the panel key (removed on request) ░░
UIS.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.RightShift
		or input.KeyCode == Enum.KeyCode.Insert
		or input.KeyCode == Enum.KeyCode.RightControl then
		NexusTogglePanel()
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
		-- Ultra Rage silent: the camera snaps to the target in one frame, the game fires
		if Cfg.Silent then
			pcall(UltraCombat.FireSilent)
		end
	end
end)

-- ░░ minimize / drag ░░
local minimized = false
headerButton(-42, "—", C.Muted, function()
	minimized = not minimized
	Rail.Visible = not minimized
	for _, page in pairs(Pages) do page.Visible = (not minimized) and (currentPage == page.Name:gsub("Page", "")) end
	tween(Window, 0.2, { Size = minimized and UDim2.fromOffset(650, 52) or UDim2.fromOffset(650, 470) })
end)

headerButton(-12, "×", C.Bad, function()
	Gui.Enabled = false
	pcall(saveConfig)
end)

pcall(function()
	local dragging, dragStart, startPos = false, nil, nil
	Header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = input.Position
			startPos = Window.Position
		end
	end)
	UIS.InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			local delta = input.Position - dragStart
			Window.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)
end)

showPage("Aim")

-- ░░ when the character respawns: camera + (optional) skin pack ░░
pcall(function()
	LocalPlayer.CharacterAdded:Connect(function()
		task.wait(0.5)
		pcall(UltraCombat.Refresh)
		-- v4.1: once APPLY 46 has been pressed it comes back by itself after a respawn
		if Cfg.SkinAutoApply or Skin.ActiveCount() > 0 then
			task.wait(1.5)
			pcall(function() Skin.ApplyPack() end)
		end
	end)
end)

-- ░░ main loop ░░
local fpsAccum, fpsFrames, footerClock = 0, 0, 0
local statusLock = 0

RunService.RenderStepped:Connect(function(dt)
	pcall(aimStep)
	if FovCircle then
		FovCircle.Visible = Cfg.ShowFOV and Cfg.Aimbot
	end

	fpsAccum = fpsAccum + dt
	fpsFrames = fpsFrames + 1
	footerClock = footerClock + dt

	if footerClock >= 0.5 then
		footerClock = 0
		local fps = 0
		if fpsAccum > 0 then fps = math.floor(fpsFrames / fpsAccum + 0.5) end
		local ping = 0
		pcall(function() ping = math.floor(LocalPlayer:GetNetworkPing() * 1000) end)
		footerRight.Text = string.format("%d FPS · %d ms · %d players", fps, ping, #Players:GetPlayers())
		fpsAccum, fpsFrames = 0, 0
	end

	if os.clock() > statusLock then
		local live = Skin.ActiveCount()
		if Cfg.Silent then
			setStatus("● silent aim active · " .. (lastTarget and lastTarget.Name or "waiting for target"), C.Accent2)
		elseif Cfg.Aimbot then
			setStatus("◎ aimbot · " .. (lastTarget and lastTarget.Name or "no target"), lastTarget and C.Good or C.Muted)
		elseif Cfg.ESP then
			setStatus("▣ ESP active · " .. tostring(live) .. " skins live", C.Accent2)
		elseif not footerLeft.Text:find("applied") and not footerLeft.Text:find("→") then
			setStatus("○ idle · RightShift opens the panel", C.Dim)
		end
		statusLock = os.clock() + 0.5
	end
end)

-- ░░ export ░░
local function applyAllSkins()
	local applied, total, missing = Skin.ApplyPack()
	return applied > 0, string.format("%d/%d skins applied (%d skipped)", applied, total, #missing)
end

local function restoreSkins()
	return Skin.ClearAll()
end

local function applySingleSkin(weaponName)
	local skinName = (Skin.Data[weaponName] or {})[1]
	if not skinName then return false, "no skin list for " .. tostring(weaponName) end
	local ok = Skin.Apply(weaponName, skinName, true)
	return ok, tostring(weaponName) .. " -> " .. tostring(skinName)
end

Env.NexusLegit = {
	Config = Cfg,
	ApplySkins = applyAllSkins,
	RestoreSkins = restoreSkins,
	SkinResult = function() return tostring(Skin.ActiveCount()) .. " skins live" end,
	SkinApplyOne = applySingleSkin,
	Toggle = NexusTogglePanel,
	SetAim = function(part, fov, smooth)
		if part then Cfg.AimPart = part end
		if fov then Cfg.AimFOV = fov end
		if smooth then Cfg.AimSmooth = smooth end
	end,
	Version = "4.4",
	-- v4.3 · auto config exposed externally
	ConfigPath = CONFIG_PATH,
	SaveConfig = function() return saveConfig() end,
	LoadConfig = function() return loadConfig() end,
	ResetConfig = function() return resetConfig() end,
	AutoSave = function() return touchConfig() end,
}

-- The Ultra Rage "premium pack" button tries this first (shared code path)
Env.NexusLegitSkinChanger = applyAllSkins

Env.NexusESP = {
	Config = ESPCfg,
	Toggle = function(state)
		if state ~= nil then Cfg.ESP = state else Cfg.ESP = not Cfg.ESP end
		pushESP()
		repaintAll()
		return Cfg.ESP
	end,
}

Env.NexusScoped = function() return isScoped() end

Env.SilentAim = {
	Toggle = function(state)
		if state ~= nil then Cfg.Silent = state else Cfg.Silent = not Cfg.Silent end
		pushSilent()
		repaintAll()
		return Cfg.Silent
	end,
	Fire = function() return UltraCombat.FireSilent() end,
	SetPart = function(part) Cfg.SilentPart = part; pushSilent() end,
	SetFOV = function(px) Cfg.SilentFOV = px or 200; pushSilent() end,
}

Env.NexusTeamCheck = {
	Set = function(v)
		Cfg.TeamCheck = v and true or false
		pushTeamCheck()
		repaintAll()
		return Cfg.TeamCheck
	end,
	Get = function() return Cfg.TeamCheck and true or false end,
	Blocked = function(plr) return Cfg.TeamCheck and isTeammate(plr) and true or false end,
	IsTeammate = function(plr) return isTeammate(plr) and true or false end,
	Alive = function(plr) return UltraCombat.IsAlive(plr) and true or false end,
	Mode = function() return NexusTeam.Mode end,
	SetMode = function(v) return NexusTeam.SetMode(v) end,
	Info = function() return NexusTeam.Info() end,
	Mark = function(plr) return NexusTeam.AddManual(plr) end,
	Clear = function() return NexusTeam.ClearManual() end,
	Manual = function() return NexusTeam.ManualNames() end,
}

local function Unload()
	pcall(saveConfig)
	pcall(function()
		pcall(function() Skin.Stop() end)
		pcall(function() UltraCombat.Stop() end)
		Cfg.ESP, Cfg.Silent, Cfg.Aimbot = false, false, false
		pcall(pushESP)
		pcall(pushSilent)
		for _, entry in pairs(UltraCombat.EspEntries) do
			pcall(function()
				if entry.Box then entry.Box:Remove() end
				if entry.Name then entry.Name:Remove() end
				if entry.Dist then entry.Dist:Remove() end
				if entry.HpBg then entry.HpBg:Remove() end
				if entry.HpFill then entry.HpFill:Remove() end
				for _, ln in ipairs(entry.SkeletonLines or {}) do pcall(function() ln:Remove() end) end
			end)
		end
		if FovCircle then pcall(function() FovCircle:Remove() end) end
		if Gui then Gui:Destroy() end
		if BootGui then pcall(function() BootGui:Destroy() end) end
		if Env.NexusLegitSkinChanger == applyAllSkins then Env.NexusLegitSkinChanger = nil end
		Env.NexusLegit = nil
		if Env.NexusLegitUnload == Unload then Env.NexusLegitUnload = nil end
		if Env.NexusUnload == Unload then Env.NexusUnload = nil end
	end)
end

Env.NexusLegitUnload = Unload
Env.NexusUnload = Unload

pcall(function()
	BootLabel.Text = "◈ NEXUS LEGIT v4.4 · ready"
	BootLabel.TextColor3 = C.Good
	if BootChip then BootChip.BackgroundTransparency = 0.25 end
end)

print("[Nexus Legit] v4.4 ready")
setStatus("● ready · RightShift panel", C.Good)
