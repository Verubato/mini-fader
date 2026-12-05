-- The buffs fade: what hovering brings them back, and how it sits beside the buffs button
-- fade on the arrow that lives inside the same frame.

local fw = require("TestFramework")
local harness = require("AddonHarness")
local WowMock = require("WowMock")

---The mock has no retail aura container or arrow.
local function BuildBuffFrame()
	BuffFrame.AuraContainer = CreateFrame("Frame", nil, BuffFrame)
	BuffFrame.CollapseAndExpandButton = CreateFrame("Button", nil, BuffFrame)
	BuffFrame.CollapseAndExpandButton:EnableMouse(true)

	local aura = CreateFrame("Button", nil, BuffFrame.AuraContainer)
	aura:EnableMouse(true)

	return aura
end

---Loads the addon with the buff frame built and the given frame settings saved, then logs in.
local function LoginWith(frames)
	local context = harness.Load("MiniFader")
	local aura = BuildBuffFrame()

	_G.MiniFaderDB = { Frames = frames }

	harness.Login(context)

	return context, aura
end

fw.describe("MiniFader - buffs", function()
	fw.it("fades the buffs and brings them back when an aura is hovered", function()
		local _, aura = LoginWith({ BuffFrame = true })

		fw.eq(BuffFrame:GetAlpha(), 0, "buffs alpha")

		aura:GetScript("OnEnter")(aura)

		fw.truthy(BuffFrame.VuiFadeIn:IsPlaying(), "buffs fading in")
	end)

	fw.it("leaves the buffs alone when the setting is off", function()
		LoginWith({ BuffFrame = false })

		fw.eq(BuffFrame:GetAlpha(), 1, "buffs alpha")
	end)

	fw.it("leaves the buffs alone on a client that parents debuffs to them", function()
		local context = harness.Load("MiniFader")
		local debuffs = DebuffFrame

		_G.DebuffFrame = nil
		_G.MiniFaderDB = { Frames = { BuffFrame = true } }

		harness.Login(context)
		_G.DebuffFrame = debuffs

		fw.eq(BuffFrame:GetAlpha(), 1, "buffs alpha")
	end)

	fw.it("brings the buffs back from an aura the client builds after login", function()
		LoginWith({ BuffFrame = true })

		local late = CreateFrame("Button", nil, BuffFrame.AuraContainer)
		late:EnableMouse(true)

		WowMock.FireEvent("UNIT_AURA", "player")

		fw.not_nil(late:GetScript("OnEnter"), "late aura hooked")

		late:GetScript("OnEnter")(late)

		fw.truthy(BuffFrame.VuiFadeIn:IsPlaying(), "buffs fading in")
	end)

	fw.it("keeps the arrow in its own fade while it also wakes the buffs", function()
		LoginWith({ BuffFrame = true, CollapseAndExpandButton = true })

		local button = BuffFrame.CollapseAndExpandButton

		fw.eq(button:GetAlpha(), 0, "arrow alpha")
		fw.eq(BuffFrame:GetAlpha(), 0, "buffs alpha")
		fw.truthy(button.VuiFadeGroup ~= BuffFrame.VuiFadeGroup, "arrow fades apart from the buffs")
		fw.truthy(button.VuiFocusGroups[BuffFrame.VuiFadeGroup], "arrow wakes the buffs")
		fw.truthy(button.VuiFocusGroups[button.VuiFadeGroup], "arrow wakes itself")
	end)
end)
