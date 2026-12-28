local _, ImproveAny = ...
local font = "Interface\\AddOns\\ImproveAny\\media\\Prototype.ttf"
local IAOldFonts = {}
local BlizDefaultFonts = {"STANDARD_TEXT_FONT", "UNIT_NAME_FONT", "DAMAGE_TEXT_FONT", "NAMEPLATE_FONT", "NAMEPLATE_SPELLCAST_FONT"}
local BlizFontObjects = {"SystemFont_NamePlateCastBar", "SystemFont_NamePlateFixed", "SystemFont_LargeNamePlateFixed", "SystemFont_World", "SystemFont_World_ThickOutline", "SystemFont_Outline_Small", "SystemFont_Outline", "SystemFont_InverseShadow_Small", "SystemFont_Med2", "SystemFont_Med3", "SystemFont_Shadow_Med3", "SystemFont_Huge1", "SystemFont_Huge1_Outline", "SystemFont_OutlineThick_Huge2", "SystemFont_OutlineThick_Huge4", "SystemFont_OutlineThick_WTF", "NumberFont_GameNormal", "NumberFont_Shadow_Small", "NumberFont_OutlineThick_Mono_Small", "NumberFont_Shadow_Med", "NumberFont_Normal_Med", "NumberFont_Outline_Med", "NumberFont_Outline_Large", "NumberFont_Outline_Huge", "Fancy22Font", "QuestFont_Huge", "QuestFont_Outline_Huge", "QuestFont_Super_Huge", "QuestFont_Super_Huge_Outline", "SplashHeaderFont", "Game11Font", "Game12Font", "Game13Font", "Game13FontShadow", "Game15Font", "Game18Font", "Game20Font", "Game24Font", "Game27Font", "Game30Font", "Game32Font", "Game36Font", "Game48Font", "Game48FontShadow", "Game60Font", "Game72Font", "Game11Font_o1", "Game12Font_o1", "Game13Font_o1", "Game15Font_o1", "QuestFont_Enormous", "DestinyFontLarge", "CoreAbilityFont", "DestinyFontHuge", "QuestFont_Shadow_Small", "MailFont_Large", "SpellFont_Small", "InvoiceFont_Med", "InvoiceFont_Small", "Tooltip_Med", "Tooltip_Small", "AchievementFont_Small", "ReputationDetailFont", "FriendsFont_Normal", "FriendsFont_Small", "FriendsFont_Large", "FriendsFont_UserText", "GameFont_Gigantic", "ChatBubbleFont", "Fancy16Font", "Fancy18Font", "Fancy20Font", "Fancy24Font", "Fancy27Font", "Fancy30Font", "Fancy32Font", "Fancy48Font", "SystemFont_NamePlate", "SystemFont_LargeNamePlate", "GameFontNormal", "SystemFont_Tiny2", "SystemFont_Tiny", "SystemFont_Shadow_Small", "SystemFont_Small", "SystemFont_Small2", "SystemFont_Shadow_Small2", "SystemFont_Shadow_Med1_Outline", "SystemFont_Shadow_Med1", "QuestFont_Large", "SystemFont_Large", "SystemFont_Shadow_Large_Outline", "SystemFont_Shadow_Med2", "SystemFont_Shadow_Large", "SystemFont_Shadow_Large2", "SystemFont_Shadow_Huge1", "SystemFont_Huge2", "SystemFont_Shadow_Huge2", "SystemFont_Shadow_Huge3", "SystemFont_Shadow_Outline_Huge3", "SystemFont_Shadow_Outline_Huge2", "SystemFont_Med1", "SystemFont_WTF2", "SystemFont_Outline_WTF2", "GameTooltipHeader", "System_IME", "CombatTextFont", "DamageNumberFont", "WorldFont",}
local IAFONTS = {"Default", "Prototype"}
function ImproveAny:Fonts()
	local index = ImproveAny:IAGV("UIFONTINDEX", 1)
	local val = IAFONTS[index]
	ImproveAny:IASV("fontName", val)
	local useDefault = ImproveAny:IAGV("fontName", "Default") == "Default"
	for i, fontName in ipairs(BlizDefaultFonts) do
		if IAOldFonts[fontName] == nil then IAOldFonts[fontName] = _G[fontName] end
		if useDefault then
			_G[fontName] = IAOldFonts[fontName]
		else
			_G[fontName] = font
		end
	end

	local ForcedFontSize = {
		["SystemFont_NamePlateCastBar"] = 10,
		["SystemFont_NamePlateFixed"] = 14,
		["SystemFont_LargeNamePlateFixed"] = 20,
		["SystemFont_World"] = 64,
		["SystemFont_World_ThickOutline"] = 64
	}

	for i, fontName in ipairs(BlizFontObjects) do
		local fontObject = _G[fontName]
		if fontObject and fontObject.GetFont then
			local oldFont, oldSize, oldStyle = fontObject:GetFont()
			if IAOldFonts[i] == nil then IAOldFonts[i] = oldFont end
			oldSize = ForcedFontSize[fontName] or oldSize
			if useDefault then
				fontObject:SetFont(IAOldFonts[i], oldSize, oldStyle)
			else
				fontObject:SetFont(font, oldSize, oldStyle)
			end
		end
	end

	if ImproveAny.UpdateNameplateFonts then ImproveAny:UpdateNameplateFonts() end
end

local fontFrame = CreateFrame("Frame", "IAFonts")
ImproveAny:RegisterEvent(fontFrame, "ADDON_LOADED")
ImproveAny:RegisterEvent(fontFrame, "PLAYER_ENTERING_WORLD")
ImproveAny:OnEvent(fontFrame, function(sel, event, arg1)
	if event == "ADDON_LOADED" and arg1 ~= "ImproveAny" then return end
	if ImproveAny:IAGV("fontName", "Default") ~= "Default" then ImproveAny:Fonts() end
end, "Fonts")

local IABAGMODES = {"RETAIL", "CLASSIC", "ONEBAG", "DISABLED"}
function ImproveAny:UpdateBagMode()
	local index = ImproveAny:IAGV("BAGMODEINDEX", 1)
	local val = IABAGMODES[index]
	ImproveAny:IASV("BAGMODE", val)
end

function ImproveAny:GetBagMode()
	if ImproveAny:IsAddOnLoaded("DragonflightUI", "BagMode") then return "DISABLED" end
	return ImproveAny:IAGV("BAGMODE", "RETAIL")
end

local UI = ImproveAny.UI
local whatsNew = nil
local whatsNewPending = false
local function EnableSave()
	if IASettings and IASettings.save then IASettings.save:Enable() end
end

local function TryShowWhatsNew()
	if whatsNew == nil then return end
	if InCombatLockdown and ImproveAny:CanAccessValue(InCombatLockdown()) and InCombatLockdown() == true then
		whatsNewPending = true
		return
	end

	whatsNewPending = false
	whatsNew:ShowIfNew()
end

local function GetCollapsed(key)
	IATAB = IATAB or {}
	IATAB["COLLAPSED"] = IATAB["COLLAPSED"] or {}
	return IATAB["COLLAPSED"][key]
end

local function SetCollapsed(key, collapsed)
	IATAB = IATAB or {}
	IATAB["COLLAPSED"] = IATAB["COLLAPSED"] or {}
	IATAB["COLLAPSED"][key] = collapsed
end

local function Call(name)
	return function() if ImproveAny[name] then ImproveAny[name](ImproveAny) end end
end

local function AddCategory(key, level, navIcon, navSection)
	return IASettings:AddCategory({
		["label"] = "LID_" .. key,
		["key"] = key,
		["search"] = key,
		["level"] = level,
		["navIcon"] = navIcon,
		["navSection"] = navSection
	})
end

local defaults = {}
local dependents = {}
local checkboxes = {}
local function IsKeyEnabled(key)
	return ImproveAny:IsEnabled(key, defaults[key] == true)
end

local function IsRequirementMet(req)
	if type(req) ~= "table" then return IsKeyEnabled(req) end
	for _, key in ipairs(req) do
		if IsKeyEnabled(key) then return true end
	end
	return false
end

local function SetControlEnabled(control, enabled)
	if control.slider then
		control.slider:SetEnabled(enabled)
	else
		control:SetEnabled(enabled)
	end

	local holder = control.holder or control
	holder:SetAlpha(enabled and 1 or 0.5)
end

local function UpdateDependents()
	for _, dep in ipairs(dependents) do
		local enabled = true
		for _, req in ipairs(dep.requires) do
			if not IsRequirementMet(req) then
				enabled = false
				break
			end
		end

		SetControlEnabled(dep.control, enabled)
	end
end

local function Requires(control, ...)
	if control == nil then return end
	local requires = {...}
	control.uiElement.depth = control.uiElement.depth + #requires
	for _, req in ipairs(requires) do
		for _, key in ipairs(type(req) == "table" and req or {req}) do
			if checkboxes[key] then IASettings:AddRequirement(control, checkboxes[key]) end
		end
	end

	tinsert(dependents, {
		["control"] = control,
		["requires"] = requires
	})
	return control
end

local function AddCheckBox(key, val, func)
	if val == nil then val = true end
	defaults[key] = val
	checkboxes[key] = IASettings:AddCheckbox({
		["label"] = "LID_" .. key,
		["search"] = key,
		["value"] = ImproveAny:IsEnabled(key, val),
		["func"] = function(value)
			ImproveAny:SetEnabled(key, value)
			if func then func() end
			UpdateDependents()
			EnableSave()
		end
	})
	return checkboxes[key]
end

local function AddSlider(key, val, func, vmin, vmax, step, decimals, extra)
	local search = key
	if extra then search = key .. " " .. extra end
	return IASettings:AddSlider({
		["label"] = "LID_" .. key,
		["search"] = search,
		["value"] = ImproveAny:IAGV(key, val),
		["min"] = vmin,
		["max"] = vmax,
		["step"] = step,
		["decimals"] = decimals,
		["func"] = function(value)
			if value == ImproveAny:IAGV(key) then return end
			ImproveAny:IASV(key, value)
			if func then func() end
			EnableSave()
		end
	})
end

local function AddDropdown(key, val, func, tab)
	local cur = ImproveAny:IAGV(key, val)
	return IASettings:AddDropdown({
		["label"] = "LID_" .. key,
		["search"] = key,
		["value"] = cur,
		["choices"] = UI:ChoicesFromMap(tab, cur),
		["func"] = function(value)
			if value == ImproveAny:IAGV(key) then return end
			ImproveAny:IASV(key, value)
			if func then func() end
			EnableSave()
		end
	})
end

function ImproveAny:UpdateILVLIcons()
	ImproveAny:PDUpdateItemInfos()
	if ImproveAny.IFUpdateItemInfos then ImproveAny:IFUpdateItemInfos() end
	if ImproveAny.UpdateBagsIlvl then ImproveAny:UpdateBagsIlvl() end
end

local keys = {}
keys["TOP_OFFSET"] = true
keys["LEFT_OFFSET"] = true
keys["PANEl_SPACING_X"] = true
local iasetattribute = false
hooksecurefunc(UIParent, "SetAttribute", function(self, key, value)
	if keys[key] == nil then return end
	if iasetattribute then return end
	iasetattribute = true
	if key == "TOP_OFFSET" then
		local topOffset = ImproveAny:IAGV("TOP_OFFSET", 116)
		self:SetAttribute("TOP_OFFSET", -topOffset)
	elseif key == "LEFT_OFFSET" then
		local leftOffset = ImproveAny:IAGV("LEFT_OFFSET", 16)
		self:SetAttribute("LEFT_OFFSET", leftOffset)
	elseif key == "PANEl_SPACING_X" then
		local panelSpacingX = ImproveAny:IAGV("PANEl_SPACING_X", 32)
		self:SetAttribute("PANEl_SPACING_X", panelSpacingX)
	end

	iasetattribute = false
end)

function ImproveAny:UpdateUIParentAttribute()
	if not InCombatLockdown() then
		local topOffset = ImproveAny:IAGV("TOP_OFFSET", 116)
		local leftOffset = ImproveAny:IAGV("LEFT_OFFSET", 16)
		local panelSpacingX = ImproveAny:IAGV("PANEl_SPACING_X", 32)
		UIParent:SetAttribute("TOP_OFFSET", -topOffset)
		UIParent:SetAttribute("LEFT_OFFSET", leftOffset)
		UIParent:SetAttribute("PANEl_SPACING_X", panelSpacingX)
	end
end

function ImproveAny:ToggleSettings()
	ImproveAny:SetEnabled("SETTINGS", not ImproveAny:IsEnabled("SETTINGS", false))
	if ImproveAny:IsEnabled("SETTINGS", false) then
		IASettings:Show()
		ImproveAny:UpdateShowErrors()
	else
		IASettings:Hide()
		ImproveAny:UpdateShowErrors()
	end
end

local function BuildElementList()
	local isRetail = ImproveAny:GetWoWBuild() == "RETAIL"
	local isClassic = ImproveAny:GetWoWBuild() == "CLASSIC"
	IASettings:SuspendLayout()
	AddCategory("QUICKGAMEPLAY", 1, "Interface\\Icons\\Ability_Rogue_Sprint", "LID_NAV_BEHAVIOR")
	AddCheckBox("AUTOSELLJUNK", true)
	AddCheckBox("AUTOREPAIR", true)
	AddCheckBox("AUTOACCEPTQUESTS", false)
	AddCheckBox("AUTOCHECKINQUESTS", false)
	AddCheckBox("FASTLOOTING", false)
	if CharacterFrameExpandButton then AddCheckBox("CHARACTERFRAMEAUTOEXPAND", true) end

	AddCategory("USERINTERFACE", 1, "Interface\\Icons\\INV_Misc_Gear_01", "LID_NAV_INTERFACE")
	AddCheckBox("CASTBAR", false)
	if ExtraActionButton1 and ExtraActionButton1.style then AddCheckBox("HIDEEXTRAACTIONBUTTONARTWORK", false) end
	AddCategory("OVERALLUI", 2)
	AddDropdown("UIFONTINDEX", 1, Call("Fonts"), IAFONTS)
	if ImproveAny:GetCVar("WorldTextScale") ~= nil then AddSlider("WORLDTEXTSCALE", 1.0, Call("UpdateWorldTextScale"), 0.1, 2.0, 0.1, 1) end
	AddCheckBox("HIDEPVPBADGE", false)
	AddCategory("FRAMEANCHOR", 2)
	AddSlider("TOP_OFFSET", 116, Call("UpdateUIParentAttribute"), 0, 1000, 5, 0, "FRAMEANCHOR")
	AddSlider("LEFT_OFFSET", 16, Call("UpdateUIParentAttribute"), 16, 1000, 5, 0, "FRAMEANCHOR")
	AddSlider("PANEl_SPACING_X", 32, Call("UpdateUIParentAttribute"), 10, 300, 1, 0, "FRAMEANCHOR")
	if not isRetail then
		AddCategory("FRAMES", 2)
		AddCheckBox("WIDEFRAMES", false)
		if isClassic then AddCheckBox("IMPROVETRADESKILLFRAME", true) end
	end

	if not isRetail or ImproveAny:HasTrackingBars() then
		AddCategory("XPBAR", 1, "Interface\\Icons\\INV_Misc_Gem_01", "LID_NAV_BARS")
		AddCheckBox("XPBAR", false)
		for _, key in ipairs({"XPNUMBERLEVEL", "XPPERCENTLEVEL", "XPNUMBER", "XPPERCENT", "XPNUMBEREXHAUSTION", "XPPERCENTEXHAUSTION", "XPNUMBERMISSING", "XPPERCENTMISSING", "XPNUMBERQUESTCOMPLETE", "XPPERCENTQUESTCOMPLETE", "XPNUMBERKILLSTOLEVELUP", "XPHIDEARTWORK", "XPHIDEUNKNOWNVALUES", "XPBARTEXTSHOWINVERTED"}) do
			Requires(AddCheckBox(key, false), "XPBAR")
		end

		AddCategory("REPBAR", 2)
		AddCheckBox("REPBAR", false)
		for _, key in ipairs({"REPNUMBER", "REPPERCENT", "REPHIDEARTWORK"}) do
			Requires(AddCheckBox(key, false), "REPBAR")
		end
	end

	AddCategory("BAGS", 1, "Interface\\Icons\\INV_Misc_Bag_08", "LID_NAV_INTERFACE")
	if not ImproveAny:IsAddOnLoaded("DragonflightUI", "BAGMODEINDEX") then AddDropdown("BAGMODEINDEX", 1, Call("UpdateBagMode"), IABAGMODES) end
	AddCheckBox("FREESPACEBAGS", false)
	AddCheckBox("BAGSAMESIZE", false)
	Requires(AddSlider("BAGSIZE", 30, function() BAGThink.UpdateItemInfos() end, 20, 80, 1, 0), "BAGSAMESIZE")

	AddCategory("MINIMAP", 1, "Interface\\Icons\\INV_Misc_Spyglass_03", "LID_NAV_WORLD")
	local function AddMinimapCheckBox(key)
		Requires(AddCheckBox(key, false, Call("UpdateMinimapSettings")), "MINIMAP")
	end

	AddCheckBox("MINIMAP", false, Call("UpdateMinimapSettings"))
	if not ImproveAny:IsAddOnLoaded("DragonflightUI", "MINIMAPHIDEBORDER") then AddMinimapCheckBox("MINIMAPHIDEBORDER") end
	AddMinimapCheckBox("MINIMAPHIDEZOOMBUTTONS")
	if not isRetail then AddMinimapCheckBox("MINIMAPSCROLLZOOM") end
	if not ImproveAny:IsAddOnLoaded("DragonflightUI", "MINIMAPSHAPESQUARE") then AddMinimapCheckBox("MINIMAPSHAPESQUARE") end
	AddMinimapCheckBox("MINIMAPMINIMAPBUTTONSMOVABLE")
	AddCategory("WORLDMAP", 2)
	AddCheckBox("WORLDMAP", false)
	if not isRetail then Requires(AddCheckBox("WORLDMAPZOOM", false), "WORLDMAP") end

	AddCategory("TOOLTIP", 1, "Interface\\Icons\\INV_Misc_Note_02", "LID_NAV_TOOLTIPS")
	AddCheckBox("TOOLTIPSELLPRICE", false)
	if isRetail then AddCheckBox("TOOLTIPEXPANSION", false) end
	AddCategory("COMBAT", 2)
	AddCheckBox("COMBATTEXTICONS", false)

	AddCategory("WIDGETS", 1, "Interface\\Icons\\INV_Misc_PocketWatch_01", "LID_NAV_DISPLAY")
	AddCheckBox("IAPingFrame", false)
	AddCheckBox("IAILVLBAR", false)
	AddCheckBox("IACoordsFrame", false)
	if ImproveAny:HasSkillLines() then AddCheckBox("SKILLBARS", false) end
	AddCategory("DURABILITYFRAME", 2)
	AddCheckBox("DURABILITY", false)
	Requires(AddSlider("SHOWDURABILITYUNDER", 100, nil, 5, 100, 5, 0), "DURABILITY")
	AddCategory("MONEYBAR", 2)
	AddCheckBox("MONEYBAR", false)
	Requires(AddCheckBox("MONEYBARPERHOUR", false), "MONEYBAR")
	AddCategory("BADGES", 2)
	AddCheckBox("TOKENBAR", false)
	AddCheckBox("TOKENBARRESTORE", true)

	AddCategory("CONSOLEVARIABLES", 1, "Interface\\Icons\\INV_Misc_Wrench_01", "LID_NAV_SYSTEM")
	if ImproveAny:GetCVar("cameraDistanceMaxZoomFactor") ~= nil then AddSlider("MAXZOOM", ImproveAny:GetMaxZoom(), Call("UpdateMaxZoom"), 1, ImproveAny:GetMaxZoom(), 0.1, 1) end
	AddCheckBox("RIGHTCLICKSELFCAST", false)

	AddCategory("GENERAL", 1, "Interface\\Icons\\Trade_Engineering", "LID_NAV_ADDON")
	IASettings:AddAddonGeneralSettings({
		["getDB"] = function() return IATAB end,
		["designAdded"] = "2026-12-28",
		["mmBtnName"] = "ImproveAny",
		["mmBtnKey"] = "SHOWMINIMAPBUTTON",
		["mmBtnDefault"] = not isRetail,
		["getMMBtn"] = function() return ImproveAny:IsEnabled("SHOWMINIMAPBUTTON", not isRetail) end,
		["setMMBtn"] = function(value)
			ImproveAny:SetEnabled("SHOWMINIMAPBUTTON", value)
			ImproveAny:UpdateMinimapButton()
		end,
		["getComp"] = function() return ImproveAny:IsEnabled("ADDONCOMPARTMENT", true) end,
		["setComp"] = function(value)
			ImproveAny:SetEnabled("ADDONCOMPARTMENT", value)
			ImproveAny:SetAddonCompartmentEnabled("ImproveAny", value)
		end,
		["compAdded"] = "2026-12-28",
		["whatsNew"] = whatsNew,
		["whatsNewAdded"] = "2026-12-28"
	})

	UpdateDependents()
	if IASettings.ApplyDesign then IASettings:ApplyDesign() end
	IASettings:ResumeLayout()
end

function ImproveAny:InitIASettings()
	IATAB = IATAB or {}
	ImproveAny:SetVersion()
	ImproveAny:InitLanguage({
		["getDB"] = function() return IATAB end,
		["onChange"] = function()
			if IASettings then
				if IASettings.save then IASettings.save:SetText(ImproveAny:Trans("LID_SAVEANDCLOSE")) end
				if IASettings.reload then IASettings.reload:SetText(ImproveAny:Trans("LID_SAVEANDREOPEN")) end
			end
		end
	})
	local design = ImproveAny:InitAddonDesign({
		["getDB"] = function() return IATAB end
	})
	local p1, _, p3, p4, p5 = ImproveAny:GetElePoint("IASettings")
	local pTab = {"CENTER", UIParent, "CENTER", 0, 0}
	if p1 and p3 then pTab = {p1, UIParent, p3, p4, p5} end
	local title = format("|T%s:16:16:0:0|t ImproveAny v%s", ImproveAny:GetAddonIcon(), ImproveAny:GetVersion())
	IASettings = ImproveAny:CreateUIWindow({
		["name"] = "IASettings",
		["title"] = title,
		["pTab"] = pTab,
		["width"] = math.max(600, ImproveAny:IAGV("SETTINGSWIDTH", 720)),
		["height"] = math.max(300, ImproveAny:IAGV("SETTINGSHEIGHT", 540)),
		["minWidth"] = 600,
		["minHeight"] = 300,
		["navigation"] = "pages",
		["navWidth"] = 192,
		["design"] = design,
		["onResize"] = function(width, height)
			ImproveAny:IASV("SETTINGSWIDTH", width)
			ImproveAny:IASV("SETTINGSHEIGHT", height)
		end,
		["onMove"] = function(mp1, mp3, mp4, mp5) ImproveAny:SetElePoint("IASettings", mp1, nil, mp3, mp4, mp5) end,
		["getCollapsed"] = function(key) return GetCollapsed(key) end,
		["setCollapsed"] = function(key, collapsed) SetCollapsed(key, collapsed) end,
		["onClose"] = function() ImproveAny:ToggleSettings() end
	})

	IATAB["WHATSNEW"] = IATAB["WHATSNEW"] or {}
	if ImproveAny.CreateUIWhatsNew then
		whatsNew = ImproveAny:CreateUIWhatsNew({
			["name"] = "ImproveAnyWhatsNew",
			["title"] = title,
			["db"] = IATAB["WHATSNEW"],
			["since"] = "2026-12-28",
			["getSettings"] = function() return IASettings end
		})
		ImproveAny.WhatsNew = whatsNew
	end

	IASettings:SetFrameLevel(999)
	IASettings.Search = IASettings:AddSearch()
	IASettings:AddFooter({
		["height"] = 24,
		["showVersion"] = true
	})

	IASettings.save = ImproveAny:CreateReloadButton("IASettings_save", IASettings.footer)
	IASettings.save:SetSize(136, 24)
	IASettings.save:SetPoint("LEFT", IASettings.footer, "LEFT", 0, 0)
	IASettings.save:SetText(ImproveAny:Trans("LID_SAVEANDCLOSE"))
	IASettings.save:SetScript("PreClick", function() ImproveAny:SetEnabled("SETTINGS", false) end)
	IASettings.save:Disable()
	if IASettings.SkinButton then IASettings:SkinButton(IASettings.save) end
	IASettings.reload = ImproveAny:CreateReloadButton("IASettings_reload", IASettings.footer)
	IASettings.reload:SetSize(136, 24)
	IASettings.reload:SetPoint("LEFT", IASettings.save, "RIGHT", 4, 0)
	IASettings.reload:SetText(ImproveAny:Trans("LID_SAVEANDREOPEN"))
	IASettings.reload:SetScript("PreClick", function() ImproveAny:SetEnabled("SETTINGS", true) end)
	if IASettings.SkinButton then IASettings:SkinButton(IASettings.reload) end
	IASettings.showerrors = ImproveAny:CreateReloadButton("IASettings_showerrors", IASettings.footer)
	IASettings.showerrors:SetSize(90, 24)
	IASettings.showerrors:SetPoint("LEFT", IASettings.reload, "RIGHT", 4, 0)
	IASettings.showerrors:SetText("Show Errors")
	IASettings.showerrors:SetScript("PreClick", function() SetCVar("ScriptErrors", 1) end)
	if IASettings.SkinButton then IASettings:SkinButton(IASettings.showerrors) end
	function ImproveAny:UpdateShowErrors()
		if GetCVar("ScriptErrors") == "0" then
			IASettings.showerrors:Show()
		else
			IASettings.showerrors:Hide()
		end
	end

	ImproveAny:UpdateShowErrors()
	BuildElementList()
	if ImproveAny.SetUIDesign then ImproveAny:SetUIDesign(design) end
	if ImproveAny:IsEnabled("SETTINGS", false) then
		IASettings:Show()
	else
		IASettings:Hide()
	end

	local wnFrame = CreateFrame("Frame")
	wnFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
	wnFrame:SetScript("OnEvent", function()
		if whatsNewPending then TryShowWhatsNew() end
	end)
	C_Timer.After(2, TryShowWhatsNew)
end
