local E, L, V, P, G = unpack(ElvUI)
local EP = LibStub("LibElvUIPlugin-1.0")
local addonName, addonTable = ...

local DE = E:NewModule("DaxtronsEnhancements", "AceHook-3.0", "AceEvent-3.0")
addonTable.DE = DE

-- ============================================================================
-- Initialize
-- ============================================================================
function DE:Initialize()
	EP:RegisterPlugin(addonName, nil)

	-- Fix: WorldMapFrame captures keyboard input by default, preventing WASD
	-- movement when the map is open. Disable keyboard on the map frame so
	-- keystrokes pass through to the game engine's movement bindings.
	if WorldMapFrame then
		WorldMapFrame:HookScript("OnShow", function()
			WorldMapFrame:EnableKeyboard(false)
		end)
	end
end

E:RegisterModule(DE:GetName())