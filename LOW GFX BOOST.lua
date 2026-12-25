
--[[ ═══ APEX · LOW GFX BOOST · v1 ═══ embedded · offline
      Global shadows off, fog cleared, rendering quality to minimum.
      Re-run to restore the original graphics settings. ]]
local Lighting = game:GetService("Lighting")
local G = (type(getgenv) == "function" and getgenv()) or _G
local KEY = "ApexUniversalLowGFX"

if type(G[KEY]) == "table" and G[KEY].Enabled then
	pcall(function() G[KEY].Stop() end)
	G[KEY] = nil
	print("[APEX LOW GFX] restored")
	return
end

local store = {
	GlobalShadows = Lighting.GlobalShadows,
	FogEnd = Lighting.FogEnd,
	FogStart = Lighting.FogStart,
	ShadowSoftness = Lighting.ShadowSoftness,
}
local qOk, qBefore = pcall(function()
	return settings().Rendering.QualityLevel
end)

local function apply()
	Lighting.GlobalShadows = false
	Lighting.FogEnd = 100000
	Lighting.FogStart = 0
	pcall(function() Lighting.ShadowSoftness = 0 end)
	pcall(function()
		settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
	end)
	-- Do not destroy terrain children: this mode promises reversible changes.
end

local function restore()
	Lighting.GlobalShadows = store.GlobalShadows
	Lighting.FogEnd = store.FogEnd
	Lighting.FogStart = store.FogStart
	pcall(function() Lighting.ShadowSoftness = store.ShadowSoftness end)
	if qOk then
		pcall(function()
			settings().Rendering.QualityLevel = qBefore
		end)
	end
end

apply()
G[KEY] = {
	Enabled = true,
	Stop = restore,
}
print("[APEX LOW GFX] enabled · re-run to restore")
