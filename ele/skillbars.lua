local _, ImproveAny = ...
local sw = 180
local sh = 18
local textc = "|cFF00FF00"
local textw = "|r"
local skillMax = -1
local skillIds = {}
local jobs = {}
local subTypes = {}
local GetNumSkillLines = _G["GetNumSkillLines"]
local GetSkillLineInfo = _G["GetSkillLineInfo"]
local ReadSkillLine = nil
if GetSkillLineInfo ~= nil then
	ReadSkillLine = function(index)
		local skillName, isHeader, _, skillRank, _, _, skillMaxRank, isAbandonable = GetSkillLineInfo(index)

		return skillName, isHeader, skillRank, skillMaxRank, isAbandonable, false
	end
elseif C_SkillInfo and C_SkillInfo.GetSkillLineInfo and C_SkillInfo.GetNumSkillLines then
	GetNumSkillLines = C_SkillInfo.GetNumSkillLines
	ReadSkillLine = function(index)
		if type(index) ~= "number" or index < 1 or index > C_SkillInfo.GetNumSkillLines() then return nil end
		local info = C_SkillInfo.GetSkillLineInfo(index)
		if info == nil then return nil end

		return info.name, info.isHeader, info.rank, info.maxRank, info.isAbandonable, info.parentSkillLineID ~= nil and info.parentSkillLineID ~= 0
	end
end

function ImproveAny:HasSkillLines()
	return ReadSkillLine ~= nil and GetNumSkillLines ~= nil
end

function ImproveAny:GetSkillData(name)
	local itemcur = nil
	local itemmax = nil
	local itemname = nil
	if ReadSkillLine then
		local id = skillIds[name]
		if id then
			if id > 0 then
				local skillName, isHeader, skillRank, skillMaxRank, _, isChild = ReadSkillLine(id)
				if skillName and not isHeader and not isChild and string.lower(skillName) == name then
					itemcur = skillRank
					itemmax = skillMaxRank
					itemname = skillName
				end
			end
		else
			local numSkillLines = 999
			if GetNumSkillLines then
				numSkillLines = GetNumSkillLines()
			end

			for i = 1, numSkillLines do
				local skillName, isHeader, skillRank, skillMaxRank, _, isChild = ReadSkillLine(i)
				if skillName then
					if not isHeader and not isChild and name == string.lower(skillName) then
						skillIds[name] = i
						itemcur = skillRank
						itemmax = skillMaxRank
						itemname = skillName

						return itemname, itemcur, itemmax
					end
				else
					break
				end
			end

			if name then
				skillIds[name] = -1
			end
		end
	end

	return itemname, itemcur, itemmax
end

local function GetUnarmedSkillName()
	if GetLocale() == "enGB" or GetLocale() == "enUS" then
		return "unarmed"
	elseif GetLocale() == "deDE" then
		return "unbewaffnet"
	end

	return nil
end

local function IsFistWeapon(item)
	local getItemInfoInstant = C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
	if getItemInfoInstant == nil then return false end
	local _, _, _, _, _, classID, subClassID = getItemInfoInstant(item)

	return classID == 2 and subClassID == 13
end

function ImproveAny:GetWeaponSkillData(id)
	local itemcur = nil
	local itemmax = nil
	local itemname = nil
	local item = GetInventoryItemLink("player", id)
	if item then
		if subTypes[item] then
			itemname, itemcur, itemmax = ImproveAny:GetSkillData(subTypes[item])
		elseif IsFistWeapon(item) and GetUnarmedSkillName() then
			subTypes[item] = GetUnarmedSkillName()
			itemname, itemcur, itemmax = ImproveAny:GetSkillData(subTypes[item])
		else
			local _, _, _, _, _, _, itemSubType = ImproveAny:GetItemInfo(item)
			if itemSubType then
				if AUCTION_SUBCATEGORY_ONE_HANDED then
					local s1, e1 = string.find(itemSubType, AUCTION_SUBCATEGORY_ONE_HANDED, 1, true)
					if s1 and e1 then
						local onehanded = string.gsub(AUCTION_SUBCATEGORY_ONE_HANDED, "%-", "_")
						itemSubType = string.gsub(itemSubType, "%-", "_")
						itemSubType = string.gsub(itemSubType, "(" .. onehanded .. ") ", "") -- english
						itemSubType = string.gsub(itemSubType, "(" .. onehanded .. ")", "") -- german
					end
				end

				itemSubType = string.lower(itemSubType)
				itemname, itemcur, itemmax = ImproveAny:GetSkillData(itemSubType)
				subTypes[item] = itemSubType
				if itemcur == nil then
					itemname, itemcur, itemmax = ImproveAny:GetSkillData(itemSubType .. "n")
					subTypes[item] = itemSubType .. "n"
				end
			end
		end
	else
		if id == 16 and GetUnarmedSkillName() then
			itemname, itemcur, itemmax = ImproveAny:GetSkillData(GetUnarmedSkillName())
		end
	end

	return itemname, itemcur, itemmax
end

function ImproveAny:SkillsThink()
	if GetNumSkillLines and GetNumSkillLines() ~= skillMax then
		skillMax = GetNumSkillLines()
		skillIds = {}
		jobs = {}
		subTypes = {}
		if ReadSkillLine then
			local numSkillLines = skillMax or 64
			for i = 1, numSkillLines do
				local skillName, isHeader, _, _, isAbandonable, isChild = ReadSkillLine(i)
				if skillName then
					if not isHeader and not isChild and isAbandonable and not tContains(jobs, skillName) then
						tinsert(jobs, skillName)
					end
				else
					break
				end
			end
		end
	end

	local id = 1
	local jobid = 1
	local oldName = ""
	for i, bar in pairs(IASkills.bars) do
		local name, cur, max = bar:func(bar.args)
		if name ~= oldName or name == nil then
			oldName = name
			if bar.args == "job" and jobs[jobid] then
				name, cur, max = bar:func(string.lower(jobs[jobid]))
				jobid = jobid + 1
			end

			if name and cur and max and cur < max then
				if not bar:IsShown() then
					bar:Show()
				end

				bar:SetPoint("TOPLEFT", IASkills, "TOPLEFT", 0, -(id - 1) * sh)
				bar.text:SetText(name .. " " .. textc .. cur .. textw .. "/" .. textc .. max)
				if bar.SetFillPercent then
					bar:SetFillPercent(cur / max)
				else
					bar.bar:SetWidth(cur / max * bar.bar.sw)
				end
				id = id + 1
			else
				if bar:IsShown() then
					bar:Hide()
				end
			end
		else
			if bar:IsShown() then
				bar:Hide()
			end
		end
	end

	if IASkills and IASkillsMover then
		IASkills:SetHeight((id - 1) * sh)
		IASkillsMover:SetHeight((id - 1) * sh)
	end

	ImproveAny:Debug("skillbars.lua: SkillsThink", "think")
	ImproveAny:After(1, ImproveAny.SkillsThink, "SkillsThink")
end

local function HasBlizzardSkillBarStyle()
	return ColoredProgressBarMixin ~= nil and C_Texture ~= nil and C_Texture.GetAtlasInfo ~= nil and C_Texture.GetAtlasInfo("common-stat-bar-BG") ~= nil and C_Texture.GetAtlasInfo("common-stat-bar-blue") ~= nil
end

local skillid = 0
function ImproveAny:AddStatusBar(func, args)
	skillid = skillid + 1
	if HasBlizzardSkillBarStyle() then
		local ok, bar = pcall(CreateFrame, "FRAME", nil, IASkills, "ColoredProgressBarTemplate")
		if ok and bar and bar.Fill and bar.Text then
			IASkills.bars[skillid] = bar
			bar.func = func
			bar.args = args
			bar:SetSize(sw, 29)
			bar:SetPoint("TOPLEFT", IASkills, "TOPLEFT", 0, 0)
			bar:SetFillTextureByColorType(ColoredProgressBarMixin.ColorType.Blue)
			bar:SetFillPercent(0)
			bar.text = bar.Text
			bar.text:SetText("LOAD")

			return
		end
	end

	if skillid then
		IASkills.bars[skillid] = CreateFrame("FRAME", name, IASkills)
		local bar = IASkills.bars[skillid]
		bar.func = func
		bar.args = args
		bar:SetSize(sw, sh)
		bar:SetPoint("TOPLEFT", IASkills, "TOPLEFT", 0, 0)
		bar.bg = bar:CreateTexture(nil, "BACKGROUND")
		bar.bg:SetColorTexture(0.02, 0.02, 0.02, 0.4)
		bar.bg:SetDrawLayer("BACKGROUND", 0)
		bar.bar = bar:CreateTexture(nil, "BACKGROUND")
		bar.bar.sw = 0
		bar.bar:SetTexture([[Interface\TargetingFrame\UI-StatusBar]])
		bar.bar:SetVertexColor(0.2, 0.2, 1, 1)
		bar.bar:SetDrawLayer("BACKGROUND", 1)
		bar.text = bar:CreateFontString(nil, "ARTWORK")
		bar.text:SetFont(STANDARD_TEXT_FONT, 10, "")
		bar.text:SetPoint("CENTER", bar, "CENTER", 0, 0)
		bar.text:SetText("LOAD")
		bar.bar.sw = sw
		bar.bar:SetSize(sw, sh - 1.1)
		bar.bar:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
		bar.bg:SetSize(sw, sh - 1.1)
		bar.bg:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
	end
end

function ImproveAny:InitSkillBars()
	if ImproveAny:HasSkillLines() and ImproveAny:IsEnabled("SKILLBARS", false) then
		if HasBlizzardSkillBarStyle() then
			sh = 24
		end

		IASkills = CreateFrame("FRAME", "IASkills", UIParent)
		IASkills:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 520, 0)
		IASkills:SetSize(sw, 6 * sh)
		IASkills.bars = {}
		ImproveAny:RegisterEvent(IASkills, "SKILL_LINES_CHANGED")
		ImproveAny:OnEvent(
			IASkills,
			function()
				skillMax = -1
			end, "SkillLinesChanged"
		)
		if ImproveAny:GetWoWBuildNr() < 40000 then
			ImproveAny:AddStatusBar(ImproveAny.GetWeaponSkillData, 16)
			ImproveAny:AddStatusBar(ImproveAny.GetWeaponSkillData, 17)
			ImproveAny:AddStatusBar(ImproveAny.GetWeaponSkillData, 18)
			if STAT_CATEGORY_DEFENSE then ImproveAny:AddStatusBar(ImproveAny.GetSkillData, string.lower(STAT_CATEGORY_DEFENSE)) end
		end

		ImproveAny:AddStatusBar(ImproveAny.GetSkillData, "job")
		ImproveAny:AddStatusBar(ImproveAny.GetSkillData, "job")
		for _, skillName in ipairs({PROFESSIONS_FIRST_AID or false, PROFESSIONS_COOKING or false, PROFESSIONS_FISHING or false}) do
			if skillName then ImproveAny:AddStatusBar(ImproveAny.GetSkillData, string.lower(skillName)) end
		end
		if GetLocale() == "enGB" or GetLocale() == "enUS" then
			ImproveAny:AddStatusBar(ImproveAny.GetSkillData, string.lower("Lockpicking"))
		elseif GetLocale() == "deDE" then
			ImproveAny:AddStatusBar(ImproveAny.GetSkillData, string.lower("Schlossknacken"))
		end

		ImproveAny:SkillsThink()
	end
end
