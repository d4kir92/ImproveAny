local _, ImproveAny = ...
local font = "Interface\\AddOns\\ImproveAny\\media\\Prototype.ttf"
local MAXDEPTH = 4
local oldFonts = setmetatable({}, {__mode = "k"})

local function IsForbiddenObject(obj)
	return obj ~= nil and obj.IsForbidden ~= nil and obj:IsForbidden()
end

local function ApplyFont(region, useCustom)
	if region == nil or IsForbiddenObject(region) then return end
	if region.GetObjectType == nil then return end
	if region:GetObjectType() ~= "FontString" then return end
	if region.GetFont == nil or region.SetFont == nil then return end
	local oldFont, size, flags = region:GetFont()
	if oldFont == nil or size == nil then return end
	if ImproveAny.IsSecret and (ImproveAny:IsSecret(oldFont) or ImproveAny:IsSecret(size) or ImproveAny:IsSecret(flags)) then return end
	if useCustom then
		if oldFonts[region] == nil then oldFonts[region] = oldFont end
		region:SetFont(font, size, flags)
	elseif oldFonts[region] ~= nil then
		region:SetFont(oldFonts[region], size, flags)
		oldFonts[region] = nil
	end
end

local function ApplyToFrame(frame, useCustom, depth)
	if frame == nil or IsForbiddenObject(frame) then return end
	if depth > MAXDEPTH then return end
	if frame.GetRegions then ImproveAny:ForeachRegions(frame, function(region) ApplyFont(region, useCustom) end, "UpdateNameplateFont") end
	if frame.GetChildren then ImproveAny:ForeachChildren(frame, function(child) ApplyToFrame(child, useCustom, depth + 1) end, "UpdateNameplateFont") end
end

function ImproveAny:UpdateNameplateFont(plate)
	if plate == nil or IsForbiddenObject(plate) then return end
	local useCustom = ImproveAny:IAGV("fontName", "Default") ~= "Default"
	if not useCustom and next(oldFonts) == nil then return end
	ApplyToFrame(plate.UnitFrame or plate, useCustom, 1)
end

function ImproveAny:UpdateNameplateFonts()
	if C_NamePlate == nil or C_NamePlate.GetNamePlates == nil then return end
	for i, plate in ipairs(C_NamePlate.GetNamePlates()) do
		ImproveAny:UpdateNameplateFont(plate)
	end
end

function ImproveAny:InitNameplateFonts()
	if C_NamePlate == nil or C_NamePlate.GetNamePlateForUnit == nil then return end
	local f = CreateFrame("Frame", "IANameplateFonts")
	ImproveAny:RegisterEvent(f, "NAME_PLATE_UNIT_ADDED")
	ImproveAny:OnEvent(
		f,
		function(sel, event, unit)
			if unit == nil then return end
			if ImproveAny:IAGV("fontName", "Default") == "Default" and next(oldFonts) == nil then return end
			local plate = C_NamePlate.GetNamePlateForUnit(unit)
			if plate == nil or IsForbiddenObject(plate) then return end
			ImproveAny:UpdateNameplateFont(plate)
		end, "NAME_PLATE_UNIT_ADDED"
	)

	ImproveAny:UpdateNameplateFonts()
end
