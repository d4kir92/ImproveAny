local _, ImproveAny = ...
function ImproveAny:InitSlash()
	ImproveAny:AddSlash("IMPROVE", ImproveAny.ToggleSettings)
	ImproveAny:AddSlash("IMPROVEANY", ImproveAny.ToggleSettings)
	ImproveAny:AddSlashAlias("RL", "reload")
	ImproveAny:AddSlashAlias("REL", "reload")
end

IAHIDDEN = CreateFrame("FRAME", "IAHIDDEN")
IAHIDDEN:Hide()
local IAMaxZoom = 5
function ImproveAny:GetMaxZoom()
	return IAMaxZoom
end

if ImproveAny:GetCVar("cameraDistanceMaxZoomFactor") ~= nil then
	for i = 2.6, 5.0, 0.1 do
		ConsoleExec("cameraDistanceMaxZoomFactor " .. i)
	end
end

IAMaxZoom = tonumber(ImproveAny:GetCVar("cameraDistanceMaxZoomFactor")) or 4
function ImproveAny:UpdateMaxZoom()
	if ImproveAny:GetCVar("cameraDistanceMaxZoomFactor") == nil then return end
	ConsoleExec("cameraDistanceMaxZoomFactor " .. ImproveAny:IAGV("MAXZOOM", ImproveAny:GetMaxZoom()))
end

function ImproveAny:UpdateWorldTextScale()
	if ImproveAny:GetCVar("WorldTextScale") == nil then return end
	ConsoleExec("WorldTextScale " .. ImproveAny:IAGV("WORLDTEXTSCALE", 1.0))
end

function ImproveAny:CheckCVars()
	local curZoom = ImproveAny:GetCVar("cameraDistanceMaxZoomFactor")
	if curZoom ~= nil and ImproveAny:IAGV("MAXZOOM", ImproveAny:GetMaxZoom()) ~= tonumber(curZoom) then ImproveAny:UpdateMaxZoom() end
	local curScale = ImproveAny:GetCVar("WorldTextScale")
	if curScale ~= nil and ImproveAny:IAGV("WORLDTEXTSCALE", 1.0) ~= tonumber(curScale) then ImproveAny:UpdateWorldTextScale() end
	if curZoom == nil and curScale == nil then return end
	ImproveAny:Debug("CHECK CVARS", "retry")
	ImproveAny:After(5, ImproveAny.CheckCVars, "CheckCVars")
end

function ImproveAny:AddRightClick()
	if not InCombatLockdown() then
		local bars = {"MainMenuBarArtFrame", "MultiBarBottomLeft", "MultiBarBottomRight", "MultiBarRight", "MultiBarLeft", "PossessBarFrame", "MAActionBar1", "MAActionBar2", "MAActionBar3", "MAActionBar4", "MAActionBar5", "MAActionBar6", "MAActionBar7", "MAActionBar8", "MAActionBar9", "MAActionBar10"}
		for i, v in ipairs(bars) do
			local bar = _G[v]
			if bar ~= nil then bar:SetAttribute("unit2", "player") end
		end
	else
		ImproveAny:Debug("AdddRightClick")
		ImproveAny:After(0.1, ImproveAny.AddRightClick, "AddRightClick 1")
	end
end

ImproveAny.mainBarSpells = {}
function ImproveAny:GetActionSpell(slot)
	local actionType, id, _ = GetActionInfo(slot)
	if actionType == "macro" then id = GetMacroSpell(id) end
	return id
end

function ImproveAny:IsOnActionbar(spellID)
	local inForm = GetBonusBarOffset and GetBonusBarOffset() > 0
	if not inForm then
		for i = 1, 12 do
			ImproveAny.mainBarSpells[i] = ImproveAny:GetActionSpell(i)
		end
	end

	for i = 1, 12 do
		if ImproveAny.mainBarSpells[i] == spellID then return true end
	end

	for i = 1, 200 do
		if ImproveAny:GetActionSpell(i) == spellID then return true end
	end

	if GetShapeshiftFormInfo then
		for i = 1, 10 do
			local _, _, _, id = GetShapeshiftFormInfo(i)
			if id == spellID then return true end
		end
	end
	return false
end

local setChecked = false
local hookedSpellBookButtons = {}
function ImproveAny:UpdateSpellBookButton(sel)
	local slot, slotType = SpellBook_GetSpellBookSlot(sel)
	if slot and slotType ~= "FUTURESPELL" then
		local texture = GetSpellTexture(slot, SpellBookFrame.bookType)
		local spellName, _, spellID = GetSpellBookItemName(slot, SpellBookFrame.bookType)
		local isPassive = IsPassiveSpell(slot, SpellBookFrame.bookType)
		if isPassive or not spellName or texture == 134419 then
			sel:SetChecked(false)
		else
			if spellID and not ImproveAny:IsOnActionbar(spellID) then
				sel:SetChecked(true)
			else
				sel:SetChecked(false)
			end
		end
	else
		sel:SetChecked(false)
	end
end

function ImproveAny:InitSpellBookFix()
	local function UpdateSpellbook(from)
		if not SpellBookFrame:IsShown() then return end
		for i = 1, SPELLS_PER_PAGE do
			local sel = _G["SpellButton" .. i]
			if sel and sel:IsShown() then
				if hookedSpellBookButtons[sel] == nil then
					hookedSpellBookButtons[sel] = true
					hooksecurefunc(sel, "SetChecked", function()
						if setChecked then return end
						setChecked = true
						ImproveAny:UpdateSpellBookButton(sel)
						setChecked = false
					end)
				end

				ImproveAny:UpdateSpellBookButton(sel)
			end
		end
	end

	if SpellBookFrame then
		SpellBookFrame:HookScript("OnEvent", function(selfi) UpdateSpellbook("SpellBookFrame.OnEvent") end)
		if SpellBookFrame.Update then hooksecurefunc(SpellBookFrame, "Update", function(selfi) UpdateSpellbook("SpellBookFrame.Update") end) end
	end

	if SpellBookFrame_UpdateSpells then hooksecurefunc("SpellBookFrame_UpdateSpells", function() UpdateSpellbook("SpellBookFrame_UpdateSpells") end) end
end

local warningEnhanceDressup = false
local warningEnhanceQuestLog = false
local warningEnhanceTrainers = false
function ImproveAny:Event(event, ...)
	if ImproveAny.Setup == nil then
		ImproveAny.Setup = true
		if ImproveAny:IsAddOnLoaded("D4KiR MoveAndImprove") then ImproveAny:MSG("DON'T use MoveAndImprove, when you use ImproveAny") end
		ImproveAny:InitSlash()
		ImproveAny:InitDB()
		ImproveAny:InitIASettings()
		if ImproveAny:IAGV("fontName", "Default") ~= "Default" and ImproveAny.Fonts then ImproveAny:Fonts() end
		if ImproveAny:IsEnabled("CASTBAR", false) and ImproveAny.InitCastBar then ImproveAny:InitCastBar() end
		if ImproveAny:IsEnabled("DURABILITY", false) and ImproveAny.InitDurabilityFrame then ImproveAny:InitDurabilityFrame() end
		local f = CreateFrame("Frame")
		ImproveAny:RegisterEvent(f, "MERCHANT_SHOW")
		ImproveAny:OnEvent(f, function(sel)
			if ImproveAny:IsEnabled("AUTOSELLJUNK", true) then
				if C_MerchantFrame and C_MerchantFrame.SellAllJunkItems then
					C_MerchantFrame.SellAllJunkItems()
				else
					for bag = 0, 4 do
						for slot = 1, C_Container.GetContainerNumSlots(bag) do
							local itemLink = C_Container.GetContainerItemLink(bag, slot)
							if itemLink then
								local _, _, itemRarity, _, _, _, _, _, _, _, itemSellPrice = ImproveAny:GetItemInfo(itemLink)
								if itemRarity == 0 and itemSellPrice > 0 then
									C_Container.UseContainerItem(bag, slot) -- Sell the item
								end
							end
						end
					end
				end
			end

			if ImproveAny:IsEnabled("AUTOREPAIR", true) and CanMerchantRepair() then
				local repairCost, canRepair = GetRepairAllCost()
				if canRepair and repairCost > 0 then RepairAllItems() end
			end
		end, "AUTOSELLJUNK")

		if ImproveAny.InitMinimap then ImproveAny:InitMinimap() end
		if ImproveAny.InitNameplateFonts then ImproveAny:InitNameplateFonts() end
		if ImproveAny.InitMoneyBar then ImproveAny:InitMoneyBar() end
		if ImproveAny.InitTokenBar then ImproveAny:InitTokenBar() end
		if ImproveAny.InitIAILVLBar then ImproveAny:InitIAILVLBar() end
		if ImproveAny.InitSkillBars then ImproveAny:InitSkillBars() end
		if ImproveAny.InitBags then ImproveAny:InitBags() end
		if ImproveAny:IsEnabled("WORLDMAP", false) and ImproveAny.InitWorldMapFrame then ImproveAny:InitWorldMapFrame() end
		if (ImproveAny:IsEnabled("AUTOACCEPTQUESTS", false) or ImproveAny:IsEnabled("AUTOCHECKINQUESTS", false)) and ImproveAny.InitAutoAcceptQuests then ImproveAny:InitAutoAcceptQuests() end
		if ImproveAny.InitCombatText then ImproveAny:InitCombatText() end
		if ImproveAny.InitXPBar then ImproveAny:After(1, function() ImproveAny:InitXPBar() end, "InitXPBar") end
		if ImproveAny.InitSuperTrackedFrame then ImproveAny:InitSuperTrackedFrame() end
		if ImproveAny.InitMicroMenu then ImproveAny:InitMicroMenu() end
		if ImproveAny.InitPartyFrames then ImproveAny:InitPartyFrames() end
		if ImproveAny.UpdateUIParentAttribute then ImproveAny:UpdateUIParentAttribute() end
		if ImproveAny.InitIAPingFrame then ImproveAny:InitIAPingFrame() end
		if ImproveAny.InitIACoordsFrame then ImproveAny:InitIACoordsFrame() end
		if ImproveAny:GetWoWBuild() ~= "RETAIL" then ImproveAny:InitSpellBookFix() end
		IATAB["VERSION"] = IATAB["VERSION"] or 0
		if IATAB["VERSION"] < 1 then
			IATAB["VERSION"] = 1
			ImproveAny:MSG(ImproveAny:Trans("LID_NEW") .. ":", ImproveAny:Trans("LID_AUTOSELLJUNK"))
			ImproveAny:MSG(ImproveAny:Trans("LID_NEW") .. ":", ImproveAny:Trans("LID_AUTOREPAIR"))
		end

		if CharacterFrameExpandButton and ImproveAny:IsEnabled("CHARACTERFRAMEAUTOEXPAND", true) then
			if CharacterFrame then CharacterFrame:HookScript("OnShow", function() CharacterFrameExpandButton:Click() end) end
			if CharacterFrameTab1 then CharacterFrameTab1:HookScript("OnClick", function() CharacterFrameExpandButton:Click() end) end
		end

		if ImproveAny:IsEnabled("RIGHTCLICKSELFCAST", false) then
			ImproveAny:Debug("RIGHTCLICKSELFCAST")
			ImproveAny:After(2, function() ImproveAny:AddRightClick() end, "AddRightClick 2")
		end

		function ImproveAny:UpdateMinimapButton()
			if ImproveAny:IsEnabled("SHOWMINIMAPBUTTON", ImproveAny:GetWoWBuild() ~= "RETAIL") then
				ImproveAny:ShowMMBtn("ImproveAny")
			else
				ImproveAny:HideMMBtn("ImproveAny")
			end
		end

		if ExtraActionButton1 and ExtraActionButton1.style and ImproveAny:IsEnabled("HIDEEXTRAACTIONBUTTONARTWORK", false) then
			hooksecurefunc(ExtraActionButton1.style, "Show", function(sel, ...) sel:Hide() end)
			ExtraActionButton1.style:Hide()
		end

		local mmbtn = nil
		ImproveAny:CreateMinimapButton({
			["name"] = "ImproveAny",
			["icon"] = ImproveAny:GetAddonIcon(),
			["var"] = mmbtn,
			["dbtab"] = IATAB,
			["vTT"] = {{format("|T%s:16:16:0:0|t ImproveAny", ImproveAny:GetAddonIcon()),"v" .. ImproveAny:GetVersion()}, {ImproveAny:Trans("LID_LEFTCLICK"), ImproveAny:Trans("LID_OPENSETTINGS")}, {ImproveAny:Trans("LID_RIGHTCLICK"), ImproveAny:Trans("LID_OPENSETTINGS")}, {ImproveAny:Trans("LID_SHIFTRIGHTCLICK"), ImproveAny:Trans("LID_HIDEMINIMAPBUTTON")}},
			["funcL"] = function() ImproveAny:ToggleSettings() end,
			["funcR"] = function() ImproveAny:ToggleSettings() end,
			["funcSR"] = function()
				ImproveAny:MSG("Minimap Button is now hidden.")
				ImproveAny:SetEnabled("SHOWMINIMAPBUTTON", false)
				ImproveAny:HideMMBtn("ImproveAny")
			end,
			["addoncompEnabled"] = ImproveAny:IsEnabled("ADDONCOMPARTMENT", true),
			["dbkey"] = "SHOWMINIMAPBUTTON"
		})

		ImproveAny:UpdateMaxZoom()
		ImproveAny:UpdateWorldTextScale()
		ImproveAny:CheckCVars()
		if ImproveAny:IsEnabled("HIDEPVPBADGE", false) then
			if PlayerFrame and PlayerFrame.PlayerFrameContent and PlayerFrame.PlayerFrameContent.PlayerFrameContentContextual then
				hooksecurefunc(PlayerFrame.PlayerFrameContent.PlayerFrameContentContextual.PrestigePortrait, "Show", function(sel) sel:Hide() end)
				PlayerFrame.PlayerFrameContent.PlayerFrameContentContextual.PrestigePortrait:Hide()
				hooksecurefunc(PlayerFrame.PlayerFrameContent.PlayerFrameContentContextual.PrestigeBadge, "Show", function(sel) sel:Hide() end)
				PlayerFrame.PlayerFrameContent.PlayerFrameContentContextual.PrestigeBadge:Hide()
			end

			if TargetFrame and TargetFrame.TargetFrameContent and TargetFrame.TargetFrameContent.TargetFrameContentContextual then
				hooksecurefunc(TargetFrame.TargetFrameContent.TargetFrameContentContextual.PrestigePortrait, "Show", function(sel) sel:Hide() end)
				TargetFrame.TargetFrameContent.TargetFrameContentContextual.PrestigePortrait:Hide()
				hooksecurefunc(TargetFrame.TargetFrameContent.TargetFrameContentContextual.PrestigeBadge, "Show", function(sel) sel:Hide() end)
				TargetFrame.TargetFrameContent.TargetFrameContentContextual.PrestigeBadge:Hide()
			end

			if FocusFrame and FocusFrame.TargetFrameContent and FocusFrame.TargetFrameContent.TargetFrameContentContextual then
				hooksecurefunc(FocusFrame.TargetFrameContent.TargetFrameContentContextual.PrestigePortrait, "Show", function(sel) sel:Hide() end)
				FocusFrame.TargetFrameContent.TargetFrameContentContextual.PrestigePortrait:Hide()
				hooksecurefunc(FocusFrame.TargetFrameContent.TargetFrameContentContextual.PrestigeBadge, "Show", function(sel) sel:Hide() end)
				FocusFrame.TargetFrameContent.TargetFrameContentContextual.PrestigeBadge:Hide()
			end

			if PlayerPVPIcon then
				hooksecurefunc(PlayerPVPIcon, "Show", function(sel) sel:Hide() end)
				PlayerPVPIcon:Hide()
			end

			if TargetFrameTextureFramePVPIcon then
				hooksecurefunc(TargetFrameTextureFramePVPIcon, "Show", function(sel) sel:Hide() end)
				TargetFrameTextureFramePVPIcon:Hide()
			end

			if FocusFrameTextureFramePVPIcon then
				hooksecurefunc(FocusFrameTextureFramePVPIcon, "Show", function(sel) sel:Hide() end)
				FocusFrameTextureFramePVPIcon:Hide()
			end
		end

		local tts = {GameTooltip, ItemRefTooltip, ItemRefShoppingTooltip1, ItemRefShoppingTooltip2, ShoppingTooltip1, ShoppingTooltip2, EmbeddedItemTooltip,}
		local function OnTooltipSetItem(tt, data)
			if not tContains(tts, tt) then return end
			local spellID = nil
			local itemId = nil
			if tt.GetTooltipData then
				local tooltipData = tt:GetTooltipData()
				if tooltipData and tooltipData.id then
					if tooltipData.type == 0 then
						itemId = tooltipData.id
					elseif tooltipData.type == 1 then
						spellID = tooltipData.id
					end
				end
			else
				if tt.GetSpell then
					_, spellID = tt:GetSpell()
				else
					local _, itemLink = tt:GetItem()
					if itemLink then itemId = string.match(itemLink, "item:(%d*)") end
				end
			end

			if spellID and ImproveAny:IsEnabled("SETTINGS", false) then tt:AddDoubleLine("SpellID" .. ":", "|cFFFFFFFF" .. spellID) end
			if itemId then
				local _, _, _, _, _, _, _, itemStackCount, _, _, price, _, _, _, expacID, _, _ = ImproveAny:GetItemInfo(itemId)
				if expacID and ImproveAny:IsEnabled("TOOLTIPEXPANSION", false) then
					local textcolor = "|cFFFF1111"
					if expacID >= GetExpansionLevel() then textcolor = "|cFF11FF11" end
					if ImproveAny:GetWoWBuild() == "RETAIL" and expacID < GetExpansionLevel() then tt:AddDoubleLine(ImproveAny:Trans("LID_ADDEDIN"), format(ImproveAny:Trans("LID_EXPANSION"), textcolor, _G["EXPANSION_NAME" .. expacID])) end
				end

				if price and tt.shownMoneyFrames == nil and price > 0 then
					local count = ImproveAny:GetItemCount(itemId)
					if ImproveAny:IsEnabled("TOOLTIPSELLPRICE", false) then
						if count and count > 1 and itemStackCount and AUCTION_BROWSE_UNIT_PRICE_SORT then
							tt:AddDoubleLine(AUCTION_BROWSE_UNIT_PRICE_SORT .. "", ImproveAny:GetCoinTextureString(price))
							tt:AddDoubleLine(SELL_PRICE .. " (" .. count .. "/" .. itemStackCount .. ")", ImproveAny:GetCoinTextureString(price * count))
						else
							tt:AddDoubleLine(SELL_PRICE .. ":", ImproveAny:GetCoinTextureString(price))
						end
					end
				end
			end
		end

		if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall then
			TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, OnTooltipSetItem)
			TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Spell, OnTooltipSetItem)
		else
			for _, frame in pairs{GameTooltip, ItemRefTooltip, WhatevahTooltip} do
				if frame then
					frame:HookScript("OnTooltipSetSpell", function(tt)
						local _, spellID = tt:GetSpell()
						if spellID and ImproveAny:IsEnabled("SETTINGS", false) then tt:AddDoubleLine("SpellID" .. ":", "|cFFFFFFFF" .. spellID) end
					end)
				end
			end

			for _, frame in pairs{GameTooltip, ItemRefTooltip, WhatevahTooltip} do
				if frame then
					frame:HookScript("OnTooltipSetItem", function(tt)
						local _, itemLink = tt:GetItem()
						if itemLink then
							local itemId = tonumber(strmatch(itemLink, "item:(%d*)"))
							if itemId then
								local _, _, _, _, _, _, _, itemStackCount, _, _, price, _, _, _, _, _, _ = ImproveAny:GetItemInfo(itemId)
								if price and tt.shownMoneyFrames == nil and price > 0 then
									local count = ImproveAny:GetItemCount(itemId)
									if ImproveAny:IsEnabled("TOOLTIPSELLPRICE", false) then
										if count and count > 1 and itemStackCount and AUCTION_BROWSE_UNIT_PRICE_SORT then
											tt:AddDoubleLine(AUCTION_BROWSE_UNIT_PRICE_SORT .. "", ImproveAny:GetCoinTextureString(price))
											tt:AddDoubleLine(SELL_PRICE .. " (" .. count .. "/" .. itemStackCount .. ")", ImproveAny:GetCoinTextureString(price * count))
										else
											tt:AddDoubleLine(SELL_PRICE .. ":", ImproveAny:GetCoinTextureString(price))
										end
									end
								end
							end
						end
					end)
				end
			end
		end

		local ids = {}
		ids[138019] = 1 -- Mythic Legion				Added in patch 7.1.5.23360
		ids[158923] = 1 -- Mythic BFA 					Added in patch 8.0.1.26903
		ids[180653] = 1 -- Mythic SL, DF 				Added in patch 9.0.1.36216
		ids[151086] = 1 -- Mythic Invitational Keystone	Added in patch 9.2.0.42698
		ids[186159] = 1 -- Mythic DF? 					Added in patch 10.0.0.44592
		local MythicAuto = CreateFrame("Frame")
		ImproveAny:RegisterEvent(MythicAuto, "ADDON_LOADED")
		ImproveAny:OnEvent(MythicAuto, function(sel, event2, addon)
			if addon ~= "Blizzard_ChallengesUI" then return end
			if ChallengesKeystoneFrame then
				ChallengesKeystoneFrame:HookScript("OnShow", function()
					for bagId = 0, Constants.InventoryConstants.NumBagSlots do
						for slotId = 1, C_Container.GetContainerNumSlots(bagId) do
							local id = C_Container.GetContainerItemID(bagId, slotId)
							if id and ids[id] then return C_Container.UseContainerItem(bagId, slotId) end
						end
					end
				end)

				sel:UnregisterEvent(event2)
			end
		end, "MythicAuto")

		if ImproveAny:GetWoWBuild() ~= "RETAIL" and ImproveAny:IsEnabled("WIDEFRAMES", false) then
			if not warningEnhanceDressup and LeaPlusDB and LeaPlusDB["EnhanceDressup"] and LeaPlusDB["EnhanceDressup"] == "On" then
				ImproveAny:MSG("LeatrixPlus \"EnhanceDressup\" is enabled, may break WideFrames")
				warningEnhanceDressup = true
			end

			if not warningEnhanceQuestLog and LeaPlusDB and LeaPlusDB["EnhanceQuestLog"] and LeaPlusDB["EnhanceQuestLog"] == "On" then
				ImproveAny:MSG("LeatrixPlus \"EnhanceQuestLog\" is enabled, may break WideFrames")
				warningEnhanceQuestLog = true
			end

			if not warningEnhanceTrainers and LeaPlusDB and LeaPlusDB["EnhanceTrainers"] and LeaPlusDB["EnhanceTrainers"] == "On" then
				ImproveAny:MSG("LeatrixPlus \"EnhanceTrainers\" is enabled, may break WideFrames")
				warningEnhanceTrainers = true
			end

			if ImproveAny:GetWoWBuild() == "CLASSIC" then
				local tall, numTallQuests = 74, 22
				UIPanelWindows["QuestLogFrame"] = {
					area = "override",
					pushable = 0,
					xoffset = -16,
					yoffset = 12,
					bottomClampOverride = 140 + 12,
					width = 714,
					height = 487,
					whileDead = 1
				}

				if QuestLogFrame and QuestLogTitleText and QuestLogDetailScrollFrame and QuestLogListScrollFrame then
					QuestLogFrame:SetWidth(714)
					QuestLogFrame:SetHeight(487 + tall)
					QuestLogTitleText:ClearAllPoints()
					QuestLogTitleText:SetPoint("TOP", QuestLogFrame, "TOP", 0, -17)
					QuestLogDetailScrollFrame:ClearAllPoints()
					QuestLogDetailScrollFrame:SetPoint("TOPLEFT", QuestLogListScrollFrame, "TOPRIGHT", 31, 1)
					QuestLogDetailScrollFrame:SetHeight(336 + tall)
					QuestLogListScrollFrame:SetHeight(336 + tall)
					local oldQuestsDisplayed = QUESTS_DISPLAYED
					_G.QUESTS_DISPLAYED = _G.QUESTS_DISPLAYED + numTallQuests
					for i = oldQuestsDisplayed + 1, QUESTS_DISPLAYED do
						local button = CreateFrame("Button", "QuestLogTitle" .. i, QuestLogFrame, "QuestLogTitleButtonTemplate")
						button:SetID(i)
						button:Hide()
						button:ClearAllPoints()
						button:SetPoint("TOPLEFT", _G["QuestLogTitle" .. (i - 1)], "BOTTOMLEFT", 0, 1)
					end

					local regions = {QuestLogFrame:GetRegions()}
					regions[3]:SetSize(1024, 512)
					regions[3]:SetTexture("Interface\\AddOns\\ImproveAny\\media\\wideframe")
					regions[3]:SetTexCoord(0, 1, 0, 1)
					regions[4].Show = regions[4].Hide
					regions[4]:Hide()
					for i = 5, 6 do
						if regions[i] then regions[i]:Hide() end
					end

					QuestLogFrameAbandonButton:SetSize(110, 21)
					QuestLogFrameAbandonButton:SetText(ABANDON_QUEST_ABBREV)
					QuestLogFrameAbandonButton:ClearAllPoints()
					QuestLogFrameAbandonButton:SetPoint("BOTTOMLEFT", QuestLogFrame, "BOTTOMLEFT", 17, 54)
					QuestFramePushQuestButton:SetSize(100, 21)
					QuestFramePushQuestButton:SetText(SHARE_QUEST_ABBREV)
					QuestFramePushQuestButton:ClearAllPoints()
					QuestFramePushQuestButton:SetPoint("LEFT", QuestLogFrameAbandonButton, "RIGHT", -3, 0)
					local mapButton = CreateFrame("Button", nil, QuestLogFrame, "UIPanelButtonTemplate")
					mapButton:SetText("Map")
					mapButton:ClearAllPoints()
					mapButton:SetPoint("LEFT", QuestFramePushQuestButton, "RIGHT", -3, 0)
					mapButton:SetSize(100, 21)
					mapButton:SetScript("OnClick", ToggleWorldMap)
					if QuestFrameExitButton then
						QuestFrameExitButton:SetSize(80, 22)
						QuestFrameExitButton:SetText(CLOSE)
						QuestFrameExitButton:ClearAllPoints()
						QuestFrameExitButton:SetPoint("BOTTOMRIGHT", QuestLogFrame, "BOTTOMRIGHT", -42, 54)
					end

					QuestLogNoQuestsText:ClearAllPoints()
					QuestLogNoQuestsText:SetPoint("TOP", QuestLogListScrollFrame, 0, -50)
					hooksecurefunc(EmptyQuestLogFrame, "Show", function()
						EmptyQuestLogFrame:ClearAllPoints()
						EmptyQuestLogFrame:SetPoint("BOTTOMLEFT", QuestLogFrame, "BOTTOMLEFT", 20, -76)
						EmptyQuestLogFrame:SetHeight(487)
					end)
				end
			end

			if true then
				local tall, numTallProfs = 73, 19
				local function TradeSkillFunc(frame)
					UIPanelWindows["TradeSkillFrame"] = {
						area = "override",
						pushable = 1,
						xoffset = -16,
						yoffset = 12,
						bottomClampOverride = 140 + 12,
						width = 714,
						height = 487,
						whileDead = 1
					}

					_G["TradeSkillFrame"]:SetWidth(714)
					_G["TradeSkillFrame"]:SetHeight(487 + tall)
					_G["TradeSkillFrameTitleText"]:ClearAllPoints()
					_G["TradeSkillFrameTitleText"]:SetPoint("TOP", _G["TradeSkillFrame"], "TOP", 0, -18)
					_G["TradeSkillListScrollFrame"]:ClearAllPoints()
					_G["TradeSkillListScrollFrame"]:SetPoint("TOPLEFT", _G["TradeSkillFrame"], "TOPLEFT", 25, -75)
					_G["TradeSkillListScrollFrame"]:SetSize(295, 336 + tall)
					local oldTradeSkillsDisplayed = TRADE_SKILLS_DISPLAYED
					for i = 1 + 1, TRADE_SKILLS_DISPLAYED do
						_G["TradeSkillSkill" .. i]:ClearAllPoints()
						_G["TradeSkillSkill" .. i]:SetPoint("TOPLEFT", _G["TradeSkillSkill" .. (i - 1)], "BOTTOMLEFT", 0, 1)
					end

					_G.TRADE_SKILLS_DISPLAYED = _G.TRADE_SKILLS_DISPLAYED + numTallProfs
					for i = oldTradeSkillsDisplayed + 1, TRADE_SKILLS_DISPLAYED do
						local button = CreateFrame("Button", "TradeSkillSkill" .. i, TradeSkillFrame, "TradeSkillSkillButtonTemplate")
						button:SetID(i)
						button:Hide()
						button:ClearAllPoints()
						button:SetPoint("TOPLEFT", _G["TradeSkillSkill" .. (i - 1)], "BOTTOMLEFT", 0, 1)
					end

					hooksecurefunc(_G["TradeSkillHighlightFrame"], "Show", function() _G["TradeSkillHighlightFrame"]:SetWidth(290) end)
					_G["TradeSkillDetailScrollFrame"]:ClearAllPoints()
					_G["TradeSkillDetailScrollFrame"]:SetPoint("TOPLEFT", _G["TradeSkillFrame"], "TOPLEFT", 352, -74)
					_G["TradeSkillDetailScrollFrame"]:SetSize(298, 336 + tall)
					_G["TradeSkillDetailScrollFrameTop"]:SetAlpha(0)
					_G["TradeSkillDetailScrollFrameBottom"]:SetAlpha(0)
					local RecipeInset = _G["TradeSkillFrame"]:CreateTexture(nil, "ARTWORK")
					RecipeInset:SetSize(304, 361 + tall)
					RecipeInset:SetPoint("TOPLEFT", _G["TradeSkillFrame"], "TOPLEFT", 16, -72)
					RecipeInset:SetTexture("Interface\\RAIDFRAME\\UI-RaidFrame-GroupBg")
					local DetailsInset = _G["TradeSkillFrame"]:CreateTexture(nil, "ARTWORK")
					DetailsInset:SetSize(302, 339 + tall)
					DetailsInset:SetPoint("TOPLEFT", _G["TradeSkillFrame"], "TOPLEFT", 348, -72)
					DetailsInset:SetTexture("Interface\\ACHIEVEMENTFRAME\\UI-GuildAchievement-Parchment-Horizontal-Desaturated")
					_G["TradeSkillExpandTabLeft"]:Hide()
					ImproveAny:ForeachRegions(_G["TradeSkillFrame"], function(region, x)
						if x > 1 then
							if ImproveAny:GetWoWBuild() == "CLASSIC" then
								if x == 2 then
									region:SetSize(1024, 512)
									region:SetTexture("Interface\\AddOns\\ImproveAny\\media\\wideframe")
									region:SetTexCoord(0, 1, 0, 1)
								elseif x == 3 then
									region.Show = region.Hide
									region:Hide()
								elseif region then
									region:Hide()
								end
							else
								if x == 3 then
									region:SetSize(1024, 512)
									region:SetTexture("Interface\\AddOns\\ImproveAny\\media\\wideframe")
									region:SetTexCoord(0, 1, 0, 1)
								elseif x == 4 then
									region.Show = region.Hide
									region:Hide()
								elseif region then
									region:Hide()
								end
							end
						end
					end, "TradeSkillFrame")

					if TradeSkillRankFrame and TradeSkillLinkButton then
						TradeSkillLinkButton:ClearAllPoints()
						TradeSkillLinkButton:SetPoint("TOP", TradeSkillFrame, "TOP", 0, -15)
					end

					if TradeSkillRankFrameBorder and TradeSkillRankFrameSkillRank then
						TradeSkillRankFrameSkillRank:ClearAllPoints()
						TradeSkillRankFrameSkillRank:SetPoint("RIGHT", TradeSkillRankFrameBorder, "RIGHT", -6, 0)
						TradeSkillRankFrameSkillRank:SetJustifyH("RIGHT")
					end

					_G["TradeSkillCreateButton"]:ClearAllPoints()
					_G["TradeSkillCreateButton"]:SetPoint("RIGHT", _G["TradeSkillCancelButton"], "LEFT", -1, 0)
					_G["TradeSkillCancelButton"]:SetSize(80, 22)
					_G["TradeSkillCancelButton"]:SetText(CLOSE)
					_G["TradeSkillCancelButton"]:ClearAllPoints()
					_G["TradeSkillCancelButton"]:SetPoint("BOTTOMRIGHT", _G["TradeSkillFrame"], "BOTTOMRIGHT", -42, 54)
					_G["TradeSkillFrameCloseButton"]:ClearAllPoints()
					_G["TradeSkillFrameCloseButton"]:SetPoint("TOPRIGHT", _G["TradeSkillFrame"], "TOPRIGHT", -30, -8)
					if TradeSkillInvSlotDropDown then
						TradeSkillInvSlotDropDown:ClearAllPoints()
						TradeSkillInvSlotDropDown:SetPoint("TOPLEFT", TradeSkillFrame, "TOPLEFT", 510, -40)
					elseif TradeSkillInvSlotDropdown then
						TradeSkillInvSlotDropdown:ClearAllPoints()
						TradeSkillInvSlotDropdown:SetPoint("TOPLEFT", TradeSkillFrame, "TOPLEFT", 510, -40)
					end

					if TradeSkillSubClassDropDown then
						TradeSkillSubClassDropDown:ClearAllPoints()
						TradeSkillSubClassDropDown:SetPoint("RIGHT", TradeSkillInvSlotDropDown, "LEFT", 0, 0)
					elseif TradeSkillSubClassDropdown then
						TradeSkillSubClassDropdown:ClearAllPoints()
						TradeSkillSubClassDropdown:SetPoint("RIGHT", TradeSkillInvSlotDropdown, "LEFT", 0, -0)
					end

					if ImproveAny:IsAddOnLoaded("ClassicProfessionFilter") and TradeSkillFrame.SearchBox and TradeSkillFrame.HaveMats and TradeSkillFrame.HaveMats.text and ImproveAny:GetWoWBuild() ~= "RETAIL" and ImproveAny:GetWoWBuild() ~= "CATA" then
						TradeSkillFrame.SearchBox:ClearAllPoints()
						TradeSkillFrame.SearchBox:SetPoint("LEFT", TradeSkillRankFrame, "RIGHT", 20, -10)
						TradeSkillFrame.HaveMats:ClearAllPoints()
						TradeSkillFrame.HaveMats:SetPoint("LEFT", TradeSkillFrame.SearchBox, "RIGHT", 10, 8)
						TradeSkillFrame.HaveMats.text:SetText("Have Materials?")
						TradeSkillFrame.HaveMats:SetHitRectInsets(0, -TradeSkillFrame.HaveMats.text:GetStringWidth() + 4, 0, 0)
						TradeSkillFrame.HaveMats.text:SetJustifyH("LEFT")
						TradeSkillFrame.HaveMats.text:SetWordWrap(false)
						if TradeSkillFrame.HaveMats.text:GetWidth() > 80 then
							TradeSkillFrame.HaveMats.text:SetWidth(80)
							TradeSkillFrame.HaveMats:SetHitRectInsets(0, -80 + 4, 0, 0)
						end

						TradeSkillFrame.SearchMats:ClearAllPoints()
						TradeSkillFrame.SearchMats:SetPoint("BOTTOMLEFT", TradeSkillFrame.HaveMats, "BOTTOMLEFT", 0, -16)
						TradeSkillFrame.SearchMats.text:SetText("Search")
						TradeSkillFrame.SearchMats:SetHitRectInsets(0, -TradeSkillFrame.SearchMats.text:GetStringWidth() + 2, 0, 0)
						TradeSkillFrame.SearchMats.text:SetJustifyH("LEFT")
						TradeSkillFrame.SearchMats.text:SetWordWrap(false)
						if TradeSkillFrame.SearchMats.text:GetWidth() > 80 then
							TradeSkillFrame.SearchMats.text:SetWidth(80)
							TradeSkillFrame.SearchMats:SetHitRectInsets(0, -80 + 4, 0, 0)
						end
					end
				end

				if ImproveAny:IsAddOnLoaded("Blizzard_TradeSkillUI") then
					TradeSkillFunc("TradeSkill")
				else
					local waitFrame = CreateFrame("FRAME")
					ImproveAny:RegisterEvent(waitFrame, "ADDON_LOADED")
					ImproveAny:OnEvent(waitFrame, function(sel, even, arg1)
						if arg1 == "Blizzard_TradeSkillUI" then
							TradeSkillFunc("TradeSkill")
							waitFrame:UnregisterAllEvents()
						end
					end, "Blizzard_TradeSkillUI")
				end

				local function CraftFunc()
					UIPanelWindows["CraftFrame"] = {
						area = "override",
						pushable = 1,
						xoffset = -16,
						yoffset = 12,
						bottomClampOverride = 140 + 12,
						width = 714,
						height = 487,
						whileDead = 1
					}

					_G["CraftFrame"]:SetWidth(714)
					_G["CraftFrame"]:SetHeight(487 + tall)
					_G["CraftFrameTitleText"]:ClearAllPoints()
					_G["CraftFrameTitleText"]:SetPoint("TOP", _G["CraftFrame"], "TOP", 0, -18)
					_G["CraftListScrollFrame"]:ClearAllPoints()
					_G["CraftListScrollFrame"]:SetPoint("TOPLEFT", _G["CraftFrame"], "TOPLEFT", 25, -75)
					_G["CraftListScrollFrame"]:SetSize(295, 336 + tall)
					local oldCraftsDisplayed = CRAFTS_DISPLAYED
					_G["Craft1Cost"]:ClearAllPoints()
					_G["Craft1Cost"]:SetPoint("RIGHT", _G["Craft1"], "RIGHT", -30, 0)
					for i = 1 + 1, CRAFTS_DISPLAYED do
						_G["Craft" .. i]:ClearAllPoints()
						_G["Craft" .. i]:SetPoint("TOPLEFT", _G["Craft" .. (i - 1)], "BOTTOMLEFT", 0, 1)
						_G["Craft" .. i .. "Cost"]:ClearAllPoints()
						_G["Craft" .. i .. "Cost"]:SetPoint("RIGHT", _G["Craft" .. i], "RIGHT", -30, 0)
					end

					_G.CRAFTS_DISPLAYED = _G.CRAFTS_DISPLAYED + numTallProfs
					for i = oldCraftsDisplayed + 1, CRAFTS_DISPLAYED do
						local button = CreateFrame("Button", "Craft" .. i, CraftFrame, "CraftButtonTemplate")
						button:SetID(i)
						button:Hide()
						button:ClearAllPoints()
						button:SetPoint("TOPLEFT", _G["Craft" .. (i - 1)], "BOTTOMLEFT", 0, 1)
						_G["Craft" .. i .. "Cost"]:ClearAllPoints()
						_G["Craft" .. i .. "Cost"]:SetPoint("RIGHT", _G["Craft" .. i], "RIGHT", -30, 0)
					end

					CraftFramePointsLabel:ClearAllPoints()
					CraftFramePointsLabel:SetPoint("TOPLEFT", CraftFrame, "TOPLEFT", 100, -50)
					CraftFramePointsText:ClearAllPoints()
					CraftFramePointsText:SetPoint("LEFT", CraftFramePointsLabel, "RIGHT", 3, 0)
					hooksecurefunc("CraftFrame_Update", function()
						for i = 1, CRAFTS_DISPLAYED do
							if _G["Craft" .. i] then
								local craftButtonCost = _G["Craft" .. i .. "Cost"]
								if craftButtonCost then craftButtonCost:SetPoint("RIGHT", -30, 0) end
							end
						end
					end)

					hooksecurefunc(_G["CraftHighlightFrame"], "Show", function() _G["CraftHighlightFrame"]:SetWidth(290) end)
					_G["CraftDetailScrollFrame"]:ClearAllPoints()
					_G["CraftDetailScrollFrame"]:SetPoint("TOPLEFT", _G["CraftFrame"], "TOPLEFT", 352, -74)
					_G["CraftDetailScrollFrame"]:SetSize(298, 336 + tall)
					_G["CraftDetailScrollFrameTop"]:SetAlpha(0)
					_G["CraftDetailScrollFrameBottom"]:SetAlpha(0)
					local RecipeInset = _G["CraftFrame"]:CreateTexture(nil, "ARTWORK")
					RecipeInset:SetSize(304, 361 + tall)
					RecipeInset:SetPoint("TOPLEFT", _G["CraftFrame"], "TOPLEFT", 16, -72)
					RecipeInset:SetTexture("Interface\\RAIDFRAME\\UI-RaidFrame-GroupBg")
					local DetailsInset = _G["CraftFrame"]:CreateTexture(nil, "ARTWORK")
					DetailsInset:SetSize(302, 339 + tall)
					DetailsInset:SetPoint("TOPLEFT", _G["CraftFrame"], "TOPLEFT", 348, -72)
					DetailsInset:SetTexture("Interface\\ACHIEVEMENTFRAME\\UI-GuildAchievement-Parchment-Horizontal-Desaturated")
					_G["CraftExpandTabLeft"]:Hide()
					local regions = {_G["CraftFrame"]:GetRegions()}
					regions[2]:SetSize(1024, 512)
					regions[2]:SetTexture("Interface\\AddOns\\ImproveAny\\media\\wideframe")
					regions[2]:SetTexCoord(0, 1, 0, 1)
					regions[3].Show = regions[3].Hide
					regions[3]:Hide()
					for i = 4, 10 do
						if regions[i] then regions[i]:Hide() end
					end

					_G["CraftCreateButton"]:ClearAllPoints()
					_G["CraftCreateButton"]:SetPoint("RIGHT", _G["CraftCancelButton"], "LEFT", -1, 0)
					_G["CraftCancelButton"]:SetSize(80, 22)
					_G["CraftCancelButton"]:SetText(CLOSE)
					_G["CraftCancelButton"]:ClearAllPoints()
					_G["CraftCancelButton"]:SetPoint("BOTTOMRIGHT", _G["CraftFrame"], "BOTTOMRIGHT", -42, 54)
					_G["CraftFrameCloseButton"]:ClearAllPoints()
					_G["CraftFrameCloseButton"]:SetPoint("TOPRIGHT", _G["CraftFrame"], "TOPRIGHT", -30, -8)
					hooksecurefunc(CraftCreateButton, "SetFrameLevel", function()
						CraftCreateButton:ClearAllPoints()
						CraftCreateButton:SetPoint("RIGHT", CraftCancelButton, "LEFT", -1, 0)
					end)

					if ImproveAny:IsAddOnLoaded("ClassicProfessionFilter") and CraftFrame.SearchBox and CraftFrame.HaveMats and CraftFrame.HaveMats.text and CraftFrame.SearchMats and CraftFrame.SearchMats.text then
						CraftFrame.SearchBox:ClearAllPoints()
						CraftFrame.SearchBox:SetPoint("LEFT", CraftRankFrame, "RIGHT", 20, -10)
						CraftFrame.HaveMats:ClearAllPoints()
						CraftFrame.HaveMats:SetPoint("LEFT", CraftFrame.SearchBox, "RIGHT", 10, 8)
						CraftFrame.HaveMats.text:SetText("Have Materials?")
						CraftFrame.HaveMats:SetHitRectInsets(0, -CraftFrame.HaveMats.text:GetStringWidth() + 4, 0, 0)
						CraftFrame.HaveMats.text:SetJustifyH("LEFT")
						CraftFrame.HaveMats.text:SetWordWrap(false)
						if CraftFrame.HaveMats.text:GetWidth() > 80 then
							CraftFrame.HaveMats.text:SetWidth(80)
							CraftFrame.HaveMats:SetHitRectInsets(0, -80 + 4, 0, 0)
						end

						CraftFrame.SearchMats:ClearAllPoints()
						CraftFrame.SearchMats:SetPoint("BOTTOMLEFT", CraftFrame.HaveMats, "BOTTOMLEFT", 0, -16)
						CraftFrame.SearchMats.text:SetText("Search")
						CraftFrame.SearchMats:SetHitRectInsets(0, -CraftFrame.SearchMats.text:GetStringWidth() + 2, 0, 0)
						CraftFrame.SearchMats.text:SetJustifyH("LEFT")
						CraftFrame.SearchMats.text:SetWordWrap(false)
						if CraftFrame.SearchMats.text:GetWidth() > 80 then
							CraftFrame.SearchMats.text:SetWidth(80)
							CraftFrame.SearchMats:SetHitRectInsets(0, -80 + 4, 0, 0)
						end
					end
				end

				if ImproveAny:IsAddOnLoaded("Blizzard_CraftUI") then
					CraftFunc()
				else
					local waitFrame = CreateFrame("FRAME")
					ImproveAny:RegisterEvent(waitFrame, "ADDON_LOADED")
					ImproveAny:OnEvent(waitFrame, function(sel, even, arg1)
						if arg1 == "Blizzard_CraftUI" then
							CraftFunc()
							waitFrame:UnregisterAllEvents()
						end
					end, "Blizzard_CraftUI")
				end
			end

			if true then
				local sh = 336
				local tall, numTallTrainers = 73, 17
				local function TrainerFunc(frame)
					UIPanelWindows["ClassTrainerFrame"] = {
						area = "override",
						pushable = 1,
						xoffset = -16,
						yoffset = 12,
						bottomClampOverride = 140 + 12,
						width = 714,
						height = 487,
						whileDead = 1
					}

					_G["ClassTrainerFrame"]:SetSize(714, 487 + tall)
					_G["ClassTrainerNameText"]:ClearAllPoints()
					_G["ClassTrainerNameText"]:SetPoint("TOP", _G["ClassTrainerFrame"], "TOP", 0, -18)
					_G["ClassTrainerListScrollFrame"]:ClearAllPoints()
					_G["ClassTrainerListScrollFrame"]:SetPoint("TOPLEFT", _G["ClassTrainerFrame"], "TOPLEFT", 25, -75)
					_G["ClassTrainerListScrollFrame"]:SetSize(295, sh + tall)
					do
						local oldSkillsDisplayed = CLASS_TRAINER_SKILLS_DISPLAYED
						for i = 1 + 1, CLASS_TRAINER_SKILLS_DISPLAYED do
							_G["ClassTrainerSkill" .. i]:ClearAllPoints()
							_G["ClassTrainerSkill" .. i]:SetPoint("TOPLEFT", _G["ClassTrainerSkill" .. (i - 1)], "BOTTOMLEFT", 0, 1)
						end

						_G.CLASS_TRAINER_SKILLS_DISPLAYED = _G.CLASS_TRAINER_SKILLS_DISPLAYED + numTallTrainers
						for i = oldSkillsDisplayed + 1, CLASS_TRAINER_SKILLS_DISPLAYED do
							local button = CreateFrame("Button", "ClassTrainerSkill" .. i, ClassTrainerFrame, "ClassTrainerSkillButtonTemplate")
							button:SetID(i)
							button:Hide()
							button:ClearAllPoints()
							button:SetPoint("TOPLEFT", _G["ClassTrainerSkill" .. (i - 1)], "BOTTOMLEFT", 0, 1)
						end

						hooksecurefunc("ClassTrainer_SetToTradeSkillTrainer", function()
							_G.CLASS_TRAINER_SKILLS_DISPLAYED = _G.CLASS_TRAINER_SKILLS_DISPLAYED + numTallTrainers
							ClassTrainerListScrollFrame:SetHeight(sh + tall)
							ClassTrainerDetailScrollFrame:SetHeight(sh + tall)
						end)

						hooksecurefunc("ClassTrainer_SetToClassTrainer", function()
							_G.CLASS_TRAINER_SKILLS_DISPLAYED = _G.CLASS_TRAINER_SKILLS_DISPLAYED + numTallTrainers - 1
							ClassTrainerListScrollFrame:SetHeight(sh + tall)
							ClassTrainerDetailScrollFrame:SetHeight(sh + tall)
						end)
					end

					hooksecurefunc(_G["ClassTrainerSkillHighlightFrame"], "Show", function() ClassTrainerSkillHighlightFrame:SetWidth(290) end)
					_G["ClassTrainerDetailScrollFrame"]:ClearAllPoints()
					_G["ClassTrainerDetailScrollFrame"]:SetPoint("TOPLEFT", _G["ClassTrainerFrame"], "TOPLEFT", 352, -74)
					_G["ClassTrainerDetailScrollFrame"]:SetSize(296, sh + tall)
					_G["ClassTrainerDetailScrollFrameTop"]:SetAlpha(0)
					_G["ClassTrainerDetailScrollFrameBottom"]:SetAlpha(0)
					_G["ClassTrainerExpandTabLeft"]:Hide()
					local regions = {_G["ClassTrainerFrame"]:GetRegions()}
					regions[2]:SetSize(1024, 512)
					regions[2]:SetTexture("Interface\\AddOns\\ImproveAny\\media\\wideframe")
					regions[2]:SetTexCoord(0, 1, 0, 1)
					regions[3].Show = regions[3].Hide
					regions[3]:Hide()
					for i = 4, 9 do
						if regions[i] then regions[i]:Hide() end
					end

					ClassTrainerHorizontalBarLeft:Hide()
					local RecipeInset = _G["ClassTrainerFrame"]:CreateTexture(nil, "ARTWORK")
					RecipeInset:SetSize(304, 361 + tall)
					RecipeInset:SetPoint("TOPLEFT", _G["ClassTrainerFrame"], "TOPLEFT", 16, -72)
					RecipeInset:SetTexture("Interface\\RAIDFRAME\\UI-RaidFrame-GroupBg")
					local DetailsInset = _G["ClassTrainerFrame"]:CreateTexture(nil, "ARTWORK")
					DetailsInset:SetSize(302, 339 + tall)
					DetailsInset:SetPoint("TOPLEFT", _G["ClassTrainerFrame"], "TOPLEFT", 348, -72)
					DetailsInset:SetTexture("Interface\\ACHIEVEMENTFRAME\\UI-GuildAchievement-Parchment-Horizontal-Desaturated")
					if _G["ClassTrainerTrainButton"] and _G["ClassTrainerCancelButton"] and _G["ClassTrainerFrameCloseButton"] then
						_G["ClassTrainerTrainButton"]:ClearAllPoints()
						_G["ClassTrainerTrainButton"]:SetPoint("RIGHT", _G["ClassTrainerCancelButton"], "LEFT", -1, 0)
						_G["ClassTrainerCancelButton"]:SetSize(80, 22)
						_G["ClassTrainerCancelButton"]:SetText(CLOSE)
						_G["ClassTrainerCancelButton"]:ClearAllPoints()
						_G["ClassTrainerCancelButton"]:SetPoint("BOTTOMRIGHT", _G["ClassTrainerFrame"], "BOTTOMRIGHT", -42, 54)
						_G["ClassTrainerFrameCloseButton"]:ClearAllPoints()
						_G["ClassTrainerFrameCloseButton"]:SetPoint("TOPRIGHT", _G["ClassTrainerFrame"], "TOPRIGHT", -30, -8)
					end

					if ClassTrainerFrameFilterDropDown then
						ClassTrainerFrameFilterDropDown:ClearAllPoints()
						ClassTrainerFrameFilterDropDown:SetPoint("TOPLEFT", ClassTrainerFrame, "TOPLEFT", 501, -40)
					elseif ClassTrainerFrame.FilterDropdown then
						ClassTrainerFrame.FilterDropdown:ClearAllPoints()
						ClassTrainerFrame.FilterDropdown:SetPoint("TOPLEFT", ClassTrainerFrame, "TOPLEFT", 501, -40)
					end

					ClassTrainerMoneyFrame:ClearAllPoints()
					ClassTrainerMoneyFrame:SetPoint("TOPLEFT", ClassTrainerFrame, "TOPLEFT", 143, -49)
					if ClassTrainerGreetingText then ClassTrainerGreetingText:Hide() end
				end

				if ImproveAny:IsAddOnLoaded("Blizzard_TrainerUI") then
					TrainerFunc()
				else
					local waitFrame = CreateFrame("FRAME")
					ImproveAny:RegisterEvent(waitFrame, "ADDON_LOADED")
					ImproveAny:OnEvent(waitFrame, function(sel, even, arg1)
						if arg1 == "Blizzard_TrainerUI" then
							TrainerFunc()
							waitFrame:UnregisterAllEvents()
						end
					end, "Blizzard_TrainerUI")
				end
			end
		end

		if ImproveAny:GetWoWBuild() == "CLASSIC" and ImproveAny:IsEnabled("IMPROVETRADESKILLFRAME", true) then
			local function InitTSF()
				if ImproveAny:GetWoWBuild() == "CLASSIC" then
					TradeSkillFrame.hasMaterial = CreateFrame("CheckButton", "HasMaterial", TradeSkillFrame, "UICheckButtonTemplate")
					TradeSkillFrame.hasMaterial:SetSize(20, 20)
					TradeSkillFrame.hasMaterial:SetPoint("TOPLEFT", TradeSkillFrame, "TOPLEFT", 70, -54)
					TradeSkillFrame.hasMaterial:SetChecked(ImproveAny:IsEnabled("HASMATERIAL", false))
					TradeSkillFrame.hasMaterial:SetScript("OnClick", function(sel)
						ImproveAny:SetEnabled("HASMATERIAL", sel:GetChecked())
						TradeSkillFrame_Update()
					end)

					TradeSkillFrame.hasMaterial.f = TradeSkillFrame.hasMaterial:CreateFontString(nil, nil, "GameFontNormalSmall")
					TradeSkillFrame.hasMaterial.f:SetPoint("LEFT", TradeSkillFrame.hasMaterial, "RIGHT", 0, 0)
					TradeSkillFrame.hasMaterial.f:SetText(CRAFT_IS_MAKEABLE or "Have Materials")
				end

				TradeSkillFrame.hasSkillUp = CreateFrame("CheckButton", "HasSkillUp", TradeSkillFrame, "UICheckButtonTemplate")
				TradeSkillFrame.hasSkillUp:SetSize(20, 20)
				if ImproveAny:GetWoWBuild() == "CLASSIC" then
					TradeSkillFrame.hasSkillUp:SetPoint("TOPLEFT", TradeSkillFrame, "TOPLEFT", 210, -54)
				else
					TradeSkillFrame.hasSkillUp:SetPoint("TOPLEFT", TradeSkillFrame, "TOPLEFT", 210, -15)
				end

				TradeSkillFrame.hasSkillUp:SetChecked(ImproveAny:IsEnabled("HASSKILLUP", false))
				TradeSkillFrame.hasSkillUp:SetScript("OnClick", function(sel)
					ImproveAny:SetEnabled("HASSKILLUP", sel:GetChecked())
					TradeSkillFrame_Update()
				end)

				TradeSkillFrame.hasSkillUp.f = TradeSkillFrame.hasSkillUp:CreateFontString(nil, nil, "GameFontNormalSmall")
				TradeSkillFrame.hasSkillUp.f:SetPoint("LEFT", TradeSkillFrame.hasSkillUp, "RIGHT", 0, 0)
				TradeSkillFrame.hasSkillUp.f:SetText(TRADESKILL_FILTER_HAS_SKILL_UP or "Has Skill Up")
				hooksecurefunc("TradeSkillFrame_Update", function()
					local py = 94
					local numTradeSkills = GetNumTradeSkills()
					local skillOffset = FauxScrollFrame_GetOffset(TradeSkillListScrollFrame)
					local headers = {}
					local headerId = 0
					local skillCount = 0
					for i = 1, TRADE_SKILLS_DISPLAYED do
						local skillIndex = i + skillOffset
						local _, skillType, numAvailable, isHeader = GetTradeSkillInfo(skillIndex)
						if skillIndex <= numTradeSkills then
							if isHeader then
								if i ~= 1 then
									if skillCount == 0 then
										headers[headerId] = false
									else
										headers[headerId] = true
									end

									headerId = headerId + 1
								end

								skillCount = 0
							else
								local color = TradeSkillTypeColor[skillType]
								if not (ImproveAny:IsEnabled("HASSKILLUP", false) and color and color.r == color.g and color.r == color.b) and not (numAvailable <= 0 and ImproveAny:IsEnabled("HASMATERIAL", false)) then skillCount = skillCount + 1 end
							end
						end
					end

					if skillCount == 0 then
						headers[headerId] = false
					else
						headers[headerId] = true
					end

					headerId = 0
					for i = 1, TRADE_SKILLS_DISPLAYED do
						local skillIndex = i + skillOffset
						local _, skillType, numAvailable, isHeader = GetTradeSkillInfo(skillIndex)
						local skillButton = getglobal("TradeSkillSkill" .. i)
						if skillIndex <= numTradeSkills and i < 25 then
							local color = TradeSkillTypeColor[skillType]
							if not isHeader then
								if ImproveAny:IsEnabled("HASSKILLUP", false) and color and color.r == color.g and color.r == color.b then
									skillButton:Hide()
								else
									if numAvailable <= 0 and ImproveAny:IsEnabled("HASMATERIAL", false) then
										skillButton:Hide()
									else
										skillButton:ClearAllPoints()
										skillButton:SetPoint("TOPLEFT", ImproveAny:GetParent(skillButton), "TOPLEFT", 32, -py)
										skillButton:Show()
										py = py + 16
									end
								end
							else
								if headers[headerId] then
									skillButton:ClearAllPoints()
									skillButton:SetPoint("TOPLEFT", ImproveAny:GetParent(skillButton), "TOPLEFT", 32, -py)
									skillButton:Show()
									py = py + 16
								else
									skillButton:Hide()
								end

								headerId = headerId + 1
							end
						else
							skillButton:Hide()
						end
					end
				end)
			end

			if ImproveAny:IsAddOnLoaded("Blizzard_TradeSkillUI") then
				InitTSF()
			else
				local waitFrame = CreateFrame("FRAME")
				ImproveAny:RegisterEvent(waitFrame, "ADDON_LOADED")
				ImproveAny:OnEvent(waitFrame, function(sel, even, arg1)
					if arg1 == "Blizzard_TradeSkillUI" then
						InitTSF()
						waitFrame:UnregisterAllEvents()
					end
				end, "Blizzard_TradeSkillUI")
			end
		end
	end
end

local f = CreateFrame("Frame")
ImproveAny:OnEvent(f, ImproveAny.Event, "FastLooting")
ImproveAny:RegisterEvent(f, "PLAYER_LOGIN")
function ImproveAny:FastLooting()
	if ImproveAny:IsEnabled("FASTLOOTING", false) and GetCVarBool("autoLootDefault") ~= IsModifiedClick("AUTOLOOTTOGGLE") then
		for i = GetNumLootItems(), 1, -1 do
			LootSlot(i)
		end
	end
end

local escortQuests = {}
local function AddEQ(id)
	escortQuests[id] = true
end

AddEQ(9528) -- A Cry For Help (TBC, Azure island)
AddEQ(2904) -- A Fine Mess (Gnome Dungeon)
AddEQ(4491) -- A Little Help From My Friends (Classic, Ungoro)
AddEQ(24735) -- A Little Help From My Friends (Retail, Ungoro)
AddEQ(11930) -- Across Transborea (Wrath, Tundra)
AddEQ(4261) -- Ancient Spirit (Felwood)
AddEQ(13267) -- The Battle For The Undercity (Wrath, Undercity (Horde))
AddEQ(13377) -- The Battle For The Undercity (Wrath, Undercity (Alliance))
AddEQ(12832) -- Bitter Departure (Wrath, Storm Peaks)
AddEQ(5821) -- Bodyguard for Hire (Desolace)
AddEQ(4244) -- Chasing A-Me 01 (Ungoro)
AddEQ(34779) -- Circle the Wagon (Warlords of Draenor, Shadowmoon Valley (Alliance))
AddEQ(10406) -- Delivering the Message (TBC, Netherstorm)
AddEQ(10922) -- Digging Through Bones (TBC, Terokkar Forest)
AddEQ(12082) -- Dun-da-Dun-tah! (Wrath, Grizzly Hilly)
AddEQ(9759) -- Ending Their World (Bloodmyst Isle)
AddEQ(10451) -- Escape from Coilskar Cistern (Wrath, Shadowmoon Valley)
AddEQ(10284) -- Escape from Durnholde (TBC, Durnholde)
AddEQ(10052) -- Escape from Firewing Point! (Wrath, Terokkar Forest (Horde))
AddEQ(10051) -- Escape from Firewing Point! (Wrath, Terokkar Forest (Alliance))
AddEQ(11085) -- Escape from Skettis (Wrath, Terokkar Forest)
AddEQ(9212) -- Escape from the Catacombs (TBC, Ghostlands)
AddEQ(10425) -- Escape from the Staging Grounds (TBC, Netherstorm)
AddEQ(9752) -- Escape from Umbrafen (TBC, Zangarmarsh)
AddEQ(435) -- Escorting Erland (Silverpine Forest)
AddEQ(3525) -- Extinguishing the Idol (Razorfen Downs)
AddEQ(9729) -- Fhwoor Smash! (Zangarmarsh)
AddEQ(12570) -- Fortunate Misunderstandings (Sholazar Basin)
AddEQ(4904) -- Free at Last (Thousand Needles (Horde))
AddEQ(898) -- Free From the Hold (Barrens (Horde))
AddEQ(6482) -- Freedom to Ruul (Ashenvale (Horde))
AddEQ(1393) -- Galen's Escape (Swamp of Sorrows)
AddEQ(6132) -- Get Me Out of Here! (Desolace)
AddEQ(5943) -- Gizelton Caravan (Desolace)
AddEQ(26050) -- Goggle Boggle (Cata, Arathi Highlands)
AddEQ(4901) -- Guardians of the Altar (Winterspring)
AddEQ(658) -- Hints of a New Plague? (Arathi Highlands (Alliance))
AddEQ(4770) -- Homeward Bound (Thousand Needles (Horde))
AddEQ(13229) -- I'm Not Dead Yet! (Icecrown (Horde))
AddEQ(13221) -- I'm Not Dead Yet! (Icecrown (Alliance))
AddEQ(5944) -- In Dreams (Western Plaguelands)
AddEQ(4322) -- Jail Break! (Blackrock Depths)
AddEQ(26116) -- Kinelory Strikes (Cata, Arathi Highlands (Alliance))
AddEQ(13481) -- Let's Get Out of Here (Icecrown (Horde))
AddEQ(13482) -- Let's Get Out of Here (Icecrown (Alliance))
AddEQ(26549) -- Madness (Cata, Twilight Highlands (Horde))
AddEQ(219) -- Missing In Action (Redridge Mountains (Alliance))
AddEQ(938) -- Mist (Teldrassil (Alliance))
AddEQ(29272) -- Need... Water... Badly... (Cata, Firelands Invasion)
AddEQ(10965) -- No Mere Dream (TBC, Moonglade)
AddEQ(4121) -- Precarious Predicament (Burning Steppes (Horde))
AddEQ(6523) -- Protect Kaya (Stonetalon Mountain (Horde))
AddEQ(5203) -- Rescue From Jaedenar (Felwood)
AddEQ(836) -- Rescue OOX-09/HL! (The Hinterlands)
AddEQ(648) -- Rescue OOX-17/TN! (Tanaris)
AddEQ(2767) -- Rescue OOX-22/FE! (Feralas)
AddEQ(1440) -- Return to Vahlarriel (Desolace)
AddEQ(31091) -- Reunited (Dread Wastes) (Mist of Pandaria, Dread Wastes)
AddEQ(2742) -- Rin'ji is Trapped! (The Hinterlands (Horde))
AddEQ(10310) -- Sabotage the Warp-Gate! (TBC, Netherstorm)
AddEQ(10898) -- Skywing (TBC, Terokkar Forest)
AddEQ(10218) -- Someone Else's Hard Work Pays Off (TBC, Mana-Tombs)
AddEQ(1270) -- Stinky's Escape (Dustwallow Marsh (Horde))
AddEQ(1222) -- Stinky's Escape (Dustwallow Marsh (Alliance))
AddEQ(665) -- Sunken Treasure (Arathi Highlands)
AddEQ(3367) -- Suntara Stones (Searing Gorge)
AddEQ(976) -- Supplies to Auberdine (Ashenvale)
AddEQ(731) -- The Absent Minded Prospector (Darkshore)
AddEQ(155) -- The Defias Brotherhood (Westfall)
AddEQ(863) -- The Escape (Barrens)
AddEQ(6403) -- The Great Masquerade (Stormwind (Alliance))
AddEQ(9375) -- The Road to Falcon Watch (TBC, Hellfire Peninsula)
AddEQ(5321) -- The Sleeper Has Awakened (Ashenvale (Alliance))
AddEQ(9868) -- The Totem of Kar'dash (TBC, (Horde))
AddEQ(9879) -- The Totem of Kar'dash (TBC, Nagrand)
AddEQ(945) -- Therylune's Escape (Darkshore (Alliance))
AddEQ(9446) -- Tomb of the Lightbringer (TBC, Western Plaguelands (Alliance))
AddEQ(1560) -- Tooga's Quest (Tanaris)
AddEQ(30269) -- Unsafe Passage (Mist of Pandaria, Krasarang Wilds)
AddEQ(2845) -- Wandering Shay (Feralas (Alliance))
AddEQ(10337) -- When the Cows Come Home (TBC, Netherstorm)
AddEQ(1144) -- Willix the Importer  (Razorfen Kraul)
AddEQ(9165) -- Writ of Safe Passage (Eastern Plaguelands)
AddEQ(78714) -- TWW SKIP QUEST 1
AddEQ(84365) -- TWW SKIP QUEST 2
local decisionQuests = {}
local function AddDQ(id)
	decisionQuests[id] = true
end

AddDQ(10551) -- Allegiance to the Aldor
AddDQ(10552) -- Allegiance to the Scryers
local f2 = CreateFrame("Frame")
ImproveAny:RegisterEvent(f2, "LOOT_READY")
ImproveAny:OnEvent(f2, ImproveAny.FastLooting, "FastLooting 2")
function ImproveAny:TracksLowLevelQuests()
	local filterID = Enum and Enum.MinimapTrackingFilter and Enum.MinimapTrackingFilter.TrivialQuests
	if C_Minimap then
		if filterID and C_Minimap.IsFilteredOut then return not C_Minimap.IsFilteredOut(filterID) end
		if C_Minimap.GetNumTrackingTypes and C_Minimap.GetTrackingInfo then
			for index = 1, C_Minimap.GetNumTrackingTypes() do
				local info = C_Minimap.GetTrackingInfo(index)
				if info and info.active then
					local filter = filterID and C_Minimap.GetTrackingFilter and C_Minimap.GetTrackingFilter(index)
					if (filter and filter.filterID == filterID) or (MINIMAP_TRACKING_TRIVIAL_QUESTS and info.name == MINIMAP_TRACKING_TRIVIAL_QUESTS) then return true end
				end
			end

			return false
		end
	end

	if GetNumTrackingTypes and GetTrackingInfo and MINIMAP_TRACKING_TRIVIAL_QUESTS then
		for index = 1, GetNumTrackingTypes() do
			local name, _, active = GetTrackingInfo(index)
			if active and name == MINIMAP_TRACKING_TRIVIAL_QUESTS then return true end
		end
	end

	return false
end

function ImproveAny:IsGreyQuest(questID, questLevel, isTrivial)
	local validID = type(questID) == "number" and questID > 0 and not ImproveAny:IsSecret(questID)
	if validID and C_PlayerInfo and C_PlayerInfo.GetContentDifficultyQuestForPlayer and Enum and Enum.RelativeContentDifficulty and Enum.RelativeContentDifficulty.Trivial ~= nil then
		local difficulty = C_PlayerInfo.GetContentDifficultyQuestForPlayer(questID)
		if type(difficulty) == "number" and not ImproveAny:IsSecret(difficulty) then return difficulty == Enum.RelativeContentDifficulty.Trivial end
	end

	local level = questLevel
	if (type(level) ~= "number" or level <= 0 or ImproveAny:IsSecret(level)) and validID and C_QuestLog and C_QuestLog.GetQuestDifficultyLevel then
		level = C_QuestLog.GetQuestDifficultyLevel(questID)
	end

	if type(level) == "number" and level > 0 and not ImproveAny:IsSecret(level) and GetQuestDifficultyColor and QuestDifficultyColors and QuestDifficultyColors.trivial then
		return GetQuestDifficultyColor(level) == QuestDifficultyColors.trivial
	end

	if type(isTrivial) == "boolean" and not ImproveAny:IsSecret(isTrivial) then return isTrivial end
	if validID and C_QuestLog and C_QuestLog.IsQuestTrivial then
		local trivial = C_QuestLog.IsQuestTrivial(questID)
		if type(trivial) == "boolean" and not ImproveAny:IsSecret(trivial) then return trivial end
	end

	return false
end

function ImproveAny:InitAutoAcceptQuests()
	local default = 1
	local offeredQuestInfo = {}
	local function AutoAcceptGossip()
		local allowGrey = ImproveAny:TracksLowLevelQuests()
		local availableQuests = C_GossipInfo.GetAvailableQuests() or {}
		offeredQuestInfo = {}
		for _, quest in ipairs(availableQuests) do
			if quest.questID then
				offeredQuestInfo[quest.questID] = {quest.questLevel, quest.isTrivial}
			end
		end

		for _, quest in ipairs(availableQuests) do
			if (#availableQuests == 1 or quest.repeatable == false) and (allowGrey or not ImproveAny:IsGreyQuest(quest.questID, quest.questLevel, quest.isTrivial)) then
				C_GossipInfo.SelectAvailableQuest(quest.questID)

				return
			end
		end
	end

	local function AutoAcceptGreeting()
		local allowGrey = ImproveAny:TracksLowLevelQuests()
		offeredQuestInfo = {}
		local selectIndex = nil
		for i = 1, GetNumAvailableQuests() do
			local isTrivial, _, _, _, questID
			if GetAvailableQuestInfo then
				isTrivial, _, _, _, questID = GetAvailableQuestInfo(i)
			end

			local questLevel = GetAvailableLevel and GetAvailableLevel(i) or nil
			if questID then
				offeredQuestInfo[questID] = {questLevel, isTrivial}
			end

			if selectIndex == nil and (allowGrey or not ImproveAny:IsGreyQuest(questID, questLevel, isTrivial)) then
				selectIndex = i
			end
		end

		if selectIndex then SelectAvailableQuest(selectIndex) end
	end

	local function Autoquests(sel, event, key, down, ...)
		if IsShiftKeyDown() or IsControlKeyDown() or IsAltKeyDown() then return end
		local autoAccept = ImproveAny:IsEnabled("AUTOACCEPTQUESTS", false)
		local autoTurnIn = ImproveAny:IsEnabled("AUTOCHECKINQUESTS", false)
		if event == "GOSSIP_SHOW" then
			if autoTurnIn then
				for _, quest in ipairs(C_GossipInfo.GetActiveQuests() or {}) do
					if quest.isComplete == true then
						C_GossipInfo.SelectActiveQuest(quest.questID)

						return
					end
				end
			end

			if autoAccept then AutoAcceptGossip() end
		elseif event == "QUEST_GREETING" then
			if autoTurnIn then
				for i = 1, GetNumActiveQuests() do
					local _, isComplete = GetActiveTitle(i)
					if isComplete == true or isComplete == 1 then
						SelectActiveQuest(i)

						return
					end
				end
			end

			if autoAccept then AutoAcceptGreeting() end
		elseif event == "QUEST_DETAIL" and autoAccept then
			local questId = GetQuestID()
			if decisionQuests[questId] then
				ImproveAny:MSG("Auto Accept Quest: This is a decision quest!")
				return
			end

			if escortQuests[questId] then
				ImproveAny:MSG("Auto Accept Quest: This is an escort quest!")
				return
			end

			local offered = questId and offeredQuestInfo[questId]
			if not ImproveAny:TracksLowLevelQuests() and ImproveAny:IsGreyQuest(questId, offered and offered[1], offered and offered[2]) then return end

			AcceptQuest()
		elseif event == "QUEST_ACCEPT_CONFIRM" and autoAccept then
			ConfirmAcceptQuest()
		elseif event == "QUEST_PROGRESS" and autoTurnIn and IsQuestCompletable() then
			CompleteQuest()
		elseif event == "QUEST_COMPLETE" and autoTurnIn then
			local npcQuestRewardsCount = GetNumQuestChoices()
			if npcQuestRewardsCount > 1 then
				PlaySound(5274, "master")
			else
				GetQuestReward(default)
			end
		end
	end

	local raaf = CreateFrame("Frame")
	ImproveAny:RegisterEvent(raaf, "MODIFIER_STATE_CHANGED")
	ImproveAny:RegisterEvent(raaf, "GOSSIP_SHOW")
	ImproveAny:RegisterEvent(raaf, "QUEST_PROGRESS")
	ImproveAny:RegisterEvent(raaf, "QUEST_DETAIL")
	ImproveAny:RegisterEvent(raaf, "QUEST_COMPLETE")
	ImproveAny:RegisterEvent(raaf, "QUEST_GREETING")
	ImproveAny:RegisterEvent(raaf, "QUEST_ACCEPT_CONFIRM")
	ImproveAny:OnEvent(raaf, Autoquests, "Autoquests")
end

if false then
	ImproveAny:After(1, function()
		ImproveAny:SetDebug(true)
		if true then
			ImproveAny:DrawDebug("ImproveAny DD 1", function()
				local text = ""
				for i, v in pairs(ImproveAny:GetCountAfter()) do
					if v > 200 then text = text .. v .. "x: " .. i .. "\n" end
				end
				return text
			end, 14, 1440, 1440, "CENTER", UIParent, "CENTER", 1200, 0)
		end

		if true then
			ImproveAny:DrawDebug("ImproveAny DD 2", function()
				local text = ""
				for i, v in pairs(ImproveAny:GetCountAfterEvents()) do
					if v > 1 then text = text .. v .. "x: " .. i .. "\n" end
				end
				return text
			end, 14, 1440, 1440, "CENTER", UIParent, "CENTER", 100, 0)
		end
	end, "DEBUG")
end
