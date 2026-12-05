---@type string, table
local _, addon = ...
---@type Fader
local fader = addon.Core.Fader
---@type Registry
local registry = addon.Core.Registry

---@class BuffsModule
local M = registry:Add({
	Key = "BuffFrame",
	Title = "Buffs",
	Tooltip = "Fade the buffs at the top right of the screen.",
	Default = false,
})

addon.Modules.Buffs = M

-- retail puts the aura buttons inside a container under the buffs
local hoverDepth = 2

local function ShouldFade()
	return registry:IsEnabled(M.Key)
end

---Without a debuff frame of its own the client parents debuffs to the buffs, so fading would hide them.
local function HasSeparateDebuffs()
	return BuffFrame and DebuffFrame
end

---The fader stops at a frame it already watches, so a button added to a watched container later would be missed.
local function WatchHoverFrames(frame, depth)
	for _, child in ipairs({ frame:GetChildren() }) do
		if not child:IsForbidden() then
			fader:RegisterFade({
				Target = BuffFrame,
				MouseFrame = child,
				ShouldFade = ShouldFade,
			})

			if depth > 1 then
				WatchHoverFrames(child, depth - 1)
			end
		end
	end
end

function M:Register()
	if not HasSeparateDebuffs() then
		return
	end

	fader:RegisterFade({
		Target = BuffFrame,
		ShouldFade = ShouldFade,
	})

	WatchHoverFrames(BuffFrame, hoverDepth)
end

function M:Init()
	local eventsFrame = CreateFrame("Frame")

	-- the client only builds an aura button once the player has that many auras
	eventsFrame:RegisterUnitEvent("UNIT_AURA", "player")
	eventsFrame:SetScript("OnEvent", function()
		if BuffFrame and BuffFrame.VuiFadeGroup and registry:IsEnabled(M.Key) then
			WatchHoverFrames(BuffFrame, hoverDepth)
		end
	end)
end
