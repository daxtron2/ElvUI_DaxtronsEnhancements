local E, L, V, P, G = unpack(ElvUI)
local _, addonTable = ...
local DE = addonTable and addonTable.DE

local CreateFrame = CreateFrame
local UIPanelWindows = UIPanelWindows
local hooksecurefunc = hooksecurefunc
local IsShiftKeyDown = IsShiftKeyDown
local IsControlKeyDown = IsControlKeyDown
local GameTooltip = GameTooltip

-- ============================================================================
-- Shift+Drag temporary move (applied directly to the frame)
-- Frame type supports drag scripts but not RegisterForClicks/OnClick.
-- We use OnMouseDown for Ctrl+RightClick reset instead.
-- ============================================================================
local function EnableTempMove(frame, holder, moverName)
	frame:SetMovable(true)
	frame:RegisterForDrag("LeftButton", "RightButton")
	frame:SetScript("OnDragStart", function(f) if IsShiftKeyDown() then f:StartMoving() end end)
	frame:SetScript("OnDragStop", function(f) f:StopMovingOrSizing() end)
	frame:HookScript("OnMouseDown", function(f, button)
		if button == "RightButton" and IsControlKeyDown() then
			f:ClearAllPoints()
			f:SetPoint("TOPLEFT", holder, "TOPLEFT")
		end
	end)
	frame:HookScript("OnEnter", function(f)
		GameTooltip:SetOwner(f, "ANCHOR_TOPLEFT", 0, 4)
		GameTooltip:ClearLines()
		GameTooltip:AddDoubleLine(L["Hold Shift + Drag:"], L["Temporary Move"], 1, 1, 1)
		GameTooltip:AddDoubleLine(L["Hold Control + Right Click:"], L["Reset Position"], 1, 1, 1)
		GameTooltip:Show()
	end)
	frame:HookScript("OnLeave", function() GameTooltip_Hide() end)
end

-- ============================================================================
-- Panel Mover Factory
-- Creates a movable holder, nils UIPanelWindows, hooks SetPoint.
-- extraSetup is called once after anchoring for any one-off fixups.
-- ============================================================================
local function CreatePanelMover(frame, moverName, displayName, width, height, extraSetup)
	local frameName = frame:GetName()
	UIPanelWindows[frameName] = nil

	local holder = CreateFrame("Frame", "DE_"..moverName.."Holder", E.UIParent)
	holder:Size(width, height)
	holder:Point("CENTER", E.UIParent, "CENTER", 0, 0)

	E:CreateMover(holder, "DE_"..moverName.."Mover", displayName, nil, nil, nil, nil, nil, "general,blizzUIImprovements")
	holder:SetAllPoints(_G["DE_"..moverName.."Mover"])

	frame:ClearAllPoints()
	frame:SetPoint("TOPLEFT", holder, "TOPLEFT")

	EnableTempMove(frame, holder, moverName)

	hooksecurefunc(frame, "SetPoint", function(_, _, parent)
		if parent ~= holder then
			frame:ClearAllPoints()
			frame:SetPoint("TOPLEFT", holder, "TOPLEFT")
		end
	end)

	if extraSetup then extraSetup() end
end

-- ============================================================================
-- Panel Movers (one-shot guarded wrappers)
-- ============================================================================
function DE:SetupQuestFrameMover()
	if DE.questFrameDone then return end
	DE.questFrameDone = true
	CreatePanelMover(QuestFrame, "QuestFrame", "Quest Frame", 384, 512)
end

function DE:SetupGossipFrameMover()
	if DE.gossipFrameDone then return end
	DE.gossipFrameDone = true
	CreatePanelMover(GossipFrame, "GossipFrame", "Gossip Frame", 384, 512, function()
		QuestGreetingScrollFrame:ClearAllPoints()
		QuestGreetingScrollFrame:Point("TOPLEFT", QuestFrame, "TOPLEFT", 19, -73)
	end)
end

function DE:SetupTradeSkillFrameMover()
	if DE.tradeSkillDone then return end
	DE.tradeSkillDone = true
	CreatePanelMover(TradeSkillFrame, "TradeSkillFrame", "Profession Frame", 713, 512)
end

function DE:SetupVendorFrameMover()
	if DE.vendorFrameDone then return end
	DE.vendorFrameDone = true
	CreatePanelMover(MerchantFrame, "MerchantFrame", "Vendor Frame", 384, 512)
end

function DE:SetupSpellbookFrameMover()
	if DE.spellbookDone then return end
	DE.spellbookDone = true

	E:CreateMover(AscensionSpellbookFrame, "DE_SpellbookFrameMover", "Spellbook Frame", nil, nil, nil, nil, nil, "general,blizzUIImprovements")
	AscensionSpellbookFrame:ClearAllPoints()
	AscensionSpellbookFrame:Point("TOPLEFT", DE_SpellbookFrameMover, "TOPLEFT")

	EnableTempMove(AscensionSpellbookFrame, DE_SpellbookFrameMover, "SpellbookFrame")

	hooksecurefunc(AscensionSpellbookFrame, "SetPoint", function(_, _, parent)
		if parent ~= DE_SpellbookFrameMover then
			AscensionSpellbookFrame:ClearAllPoints()
			AscensionSpellbookFrame:Point("TOPLEFT", DE_SpellbookFrameMover, "TOPLEFT")
		end
	end)
end

function DE:SetupCharacterFrameMover()
	if DE.characterFrameDone then return end
	DE.characterFrameDone = true
	CreatePanelMover(AscensionCharacterFrame, "AscensionCharacterFrame", "Character Frame", 384, 512)
end

function DE:SetupClassTrainerFrameMover()
	if DE.classTrainerDone then return end
	DE.classTrainerDone = true
	CreatePanelMover(ClassTrainerFrame, "ClassTrainerFrame", "Class Trainer Frame", 384, 512)
end

function DE:SetupAuctionFrameMover()
	if DE.auctionDone then return end
	DE.auctionDone = true
	CreatePanelMover(AuctionFrame, "AuctionFrame", "Auction Frame", 737, 512)
end

function DE:SetupTaxiFrameMover()
	if DE.taxiDone then return end
	DE.taxiDone = true
	CreatePanelMover(TaxiFrame, "TaxiFrame", "Taxi Frame", 384, 512)
end

function DE:PLAYER_ENTERING_WORLD()
	if self.SetupQuestFrameMover then self:SetupQuestFrameMover() end
	if self.SetupGossipFrameMover then self:SetupGossipFrameMover() end
	if self.SetupVendorFrameMover then self:SetupVendorFrameMover() end
	if self.SetupSpellbookFrameMover then self:SetupSpellbookFrameMover() end
	if self.SetupCharacterFrameMover then self:SetupCharacterFrameMover() end
	if self.SetupTaxiFrameMover then self:SetupTaxiFrameMover() end
end

function DE:ADDON_LOADED(_, addon)
	if addon == "Blizzard_TradeSkillUI" then
		self:SetupTradeSkillFrameMover()
	elseif addon == "Blizzard_TrainerUI" then
		self:SetupClassTrainerFrameMover()
	elseif addon == "Blizzard_AuctionUI" then
		self:SetupAuctionFrameMover()
	end
end

if DE then
	DE:SetupQuestFrameMover()
	DE:SetupGossipFrameMover()
	DE:SetupVendorFrameMover()
	DE:SetupSpellbookFrameMover()
	DE:SetupCharacterFrameMover()
	DE:SetupTaxiFrameMover()

	DE:RegisterEvent("PLAYER_ENTERING_WORLD", "PLAYER_ENTERING_WORLD")
	DE:RegisterEvent("ADDON_LOADED", "ADDON_LOADED")
end