local addonName, Trades = ...
local isRetail = (WOW_PROJECT_ID == WOW_PROJECT_MAINLINE)
local CYR_FONT = "Fonts\\FRIZQT___CYR.TTF"
local ADDON_ICON = "Interface\\AddOns\\TradesBar\\Media\\icon"
local ADDON_LOGO = "Interface\\AddOns\\TradesBar\\Media\\logo"
local ADDON_VERSION = (C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(addonName, "Version"))
	or (GetAddOnMetadata and GetAddOnMetadata(addonName, "Version"))
	or "2026.12.11"

local GetSpellInfoCompat = function(id)
	if C_Spell and C_Spell.GetSpellInfo then
		local info = C_Spell.GetSpellInfo(id)
		if info then return info.name, nil, info.iconID, info.spellID end
	elseif GetSpellInfo then
		local name, _, icon, _, _, _, spellID = GetSpellInfo(id)
		return name, nil, icon, spellID or id
	end
end

local GetSpellCooldownCompat = function(id)
	if C_Spell and C_Spell.GetSpellCooldown then
		local info = C_Spell.GetSpellCooldown(id)
		if info then return info.startTime, info.duration, info.isEnabled and 1 or 0 end
	elseif GetSpellCooldown then
		return GetSpellCooldown(id)
	end
	return 0, 0, 1
end

local GetItemInfoCompat = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local GetItemIconCompat = (C_Item and C_Item.GetItemIconByID) or GetItemIcon
local GetItemCountCompat = (C_Item and C_Item.GetItemCount) or GetItemCount
local GetItemCooldownCompat = (C_Container and C_Container.GetItemCooldown) or GetItemCooldown
local GetItemInfoInstantCompat = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant


TradesBarData = TradesBarData or {}
TradesBarCustomSpells = TradesBarCustomSpells or {}
local AdminPanels = { [4] = {}, [5] = {} }
local SpellToID = {}
local SkillLineToEntry = {}
local isMoveMode = false

local function PrintStudio(msg)
	DEFAULT_CHAT_FRAME:AddMessage("|cffffd700[T.H.U.G.]|r |cff00ccff[TB]:|r " .. tostring(msg))
end

local function AddDefaultSpell(spellID, skillLineID)
	local name, _, icon = GetSpellInfoCompat(spellID)
	if name then
		SpellToID[name] = spellID
		local entry = { title = name, type = "spell", spellID = spellID, skillLineID = skillLineID, icon = icon, panel = 4 }
		table.insert(Trades, entry)
		if skillLineID then
			SkillLineToEntry[skillLineID] = entry
		end
	end
	return name
end
TRADES_ALCHEMY = AddDefaultSpell(2259, 171)
TRADES_BLACKSMITHING = AddDefaultSpell(3100, 164)
TRADES_COOKING = AddDefaultSpell(2550, 185)
TRADES_BASIC_CAMPFIRE = AddDefaultSpell(818)
TRADES_ENCHANTING = AddDefaultSpell(7411, 333)
TRADES_DISENCHANT = AddDefaultSpell(13262)
TRADES_ENGINEERING = AddDefaultSpell(4036, 202)
TRADES_FIRST_AID = AddDefaultSpell(3273, 129) or AddDefaultSpell(7162, 129)
TRADES_FISHING = AddDefaultSpell(7620, 356)
TRADES_HERBALISM = AddDefaultSpell(2366, 182) or AddDefaultSpell(9134, 182)
TRADES_FIND_HERBS = AddDefaultSpell(2383)
TRADES_MINING = AddDefaultSpell(2575, 186)
TRADES_SMELTING = AddDefaultSpell(2656)
TRADES_FIND_MINERALS = AddDefaultSpell(2580)
TRADES_LEATHERWORKING = AddDefaultSpell(2108, 165) or AddDefaultSpell(3104, 165)
TRADES_SKINNING = AddDefaultSpell(8613, 393)
TRADES_TAILORING = AddDefaultSpell(3908, 197)
TRADES_JEWELCRAFTING = AddDefaultSpell(25229, 755)
TRADES_PROSPECTING = AddDefaultSpell(31252)
TRADES_INSCRIPTION = AddDefaultSpell(45358, 773)
TRADES_MILLING = AddDefaultSpell(51005)
TRADES_ARCHAEOLOGY = AddDefaultSpell(78670, 794)
TRADES_SURVEY = AddDefaultSpell(80451)
TRADES_PICK_LOCK = AddDefaultSpell(1804)
TRADES_PICK_POCKET = AddDefaultSpell(921)
TRADES_RUNEFORGING = AddDefaultSpell(53424)
TRADES_DEATHGATE = AddDefaultSpell(50977)
TRADES_ARECALL = AddDefaultSpell(556)
TRADES_FEEDPET = AddDefaultSpell(6991)
TRADES_DISMISSPET = AddDefaultSpell(2641)
TRADES_RUNNING_WILD = AddDefaultSpell(87840)
TRADES_TWO_FORMS = AddDefaultSpell(68996)

table.insert(Trades, { title = "item:6948", type = "item", panel = 4 })
table.insert(Trades, { title = "item:64488", type = "item", panel = 4 })

if Trades_LoadLocale then Trades_LoadLocale(GetLocale()) end

BINDING_HEADER_TRADES = "TradesBar"
BINDING_NAME_TRADES_CONFIG = "[TB] " .. (TRADES_BINDING_CONFIG or "Open Settings")
BINDING_NAME_TRADES_TOGGLE = "[TB] " .. (TradesBar_Hide_Bar or "Toggle Bar")
BINDING_NAME_TRADES_ALCHEMY = TRADES_ALCHEMY and ("[TB] " .. TRADES_ALCHEMY)
BINDING_NAME_TRADES_BLACKSMITHING = TRADES_BLACKSMITHING and ("[TB] " .. TRADES_BLACKSMITHING)
BINDING_NAME_TRADES_COOKING = TRADES_COOKING and ("[TB] " .. TRADES_COOKING)
BINDING_NAME_TRADES_ENCHANTING = TRADES_ENCHANTING and ("[TB] " .. TRADES_ENCHANTING)
BINDING_NAME_TRADES_ENGINEERING = TRADES_ENGINEERING and ("[TB] " .. TRADES_ENGINEERING)
BINDING_NAME_TRADES_FIRST_AID = TRADES_FIRST_AID and ("[TB] " .. TRADES_FIRST_AID)
BINDING_NAME_TRADES_LEATHERWORKING = TRADES_LEATHERWORKING and ("[TB] " .. TRADES_LEATHERWORKING)
BINDING_NAME_TRADES_SMELTING = TRADES_SMELTING and ("[TB] " .. TRADES_SMELTING)
BINDING_NAME_TRADES_TAILORING = TRADES_TAILORING and ("[TB] " .. TRADES_TAILORING)
BINDING_NAME_TRADES_JEWELCRAFTING = TRADES_JEWELCRAFTING and ("[TB] " .. TRADES_JEWELCRAFTING)
BINDING_NAME_TRADES_ARCHAEOLOGY = TRADES_ARCHAEOLOGY and ("[TB] " .. TRADES_ARCHAEOLOGY)
BINDING_NAME_TRADES_INSCRIPTION = TRADES_INSCRIPTION and ("[TB] " .. TRADES_INSCRIPTION)

local LearnedSkillLines = {}
local LearnedProfNames = {}

local function RefreshLearnedProfessions()
	wipe(LearnedSkillLines)
	wipe(LearnedProfNames)
	if GetProfessions and GetProfessionInfo then
		for _, profIndex in pairs({ GetProfessions() }) do
			if profIndex then
				local name, _, _, _, _, _, skillLine = GetProfessionInfo(profIndex)
				if name then LearnedProfNames[name] = true end
				if skillLine then LearnedSkillLines[skillLine] = true end
			end
		end
	end
end

function TradesBar_HasSkill(title, entry)
	if not title then return false end
	if entry and entry.skillLineID and LearnedSkillLines[entry.skillLineID] then
		return true
	end
	if LearnedProfNames[title] then
		return true
	end
	local id = (entry and entry.spellID) or SpellToID[title]
	if id then
		if IsPlayerSpell and IsPlayerSpell(id) then return true end
		if IsSpellKnown and IsSpellKnown(id) then return true end
		if C_SpellBook and C_SpellBook.IsSpellInSpellBook and C_SpellBook.IsSpellInSpellBook(id) then return true end
	end
	if GetSpellInfoCompat(title) and not isRetail then
		return true
	end
	if entry and entry.panel == 5 then
		return true
	end
	return false
end

local function IsEntryAvailable(v)
	if v.type == "item" then
		if (GetItemCountCompat(v.title) or 0) > 0 then
			return true
		end
		local itemID = tonumber(v.title:match("item:(%d+)"))
		if itemID and PlayerHasToy and PlayerHasToy(itemID) then
			return true
		end
		return false
	end
	return TradesBar_HasSkill(v.title, v)
end

local function ResolveEntryIcon(v)
	if v.icon and v.icon ~= 0 then return v.icon end
	if v.type == "item" then
		local itemID = tonumber(v.title:match("item:(%d+)"))
		if itemID then
			if GetItemInfoInstantCompat then
				local _, _, _, _, tex = GetItemInfoInstantCompat(itemID)
				if tex and tex ~= 0 then v.icon = tex; return tex end
			end
			if GetItemIconCompat then
				local tex = GetItemIconCompat(itemID)
				if tex and tex ~= 0 then v.icon = tex; return tex end
			end
		end
		local tex = select(10, GetItemInfoCompat(v.title))
		if tex and tex ~= 0 then v.icon = tex; return tex end
	else
		local tex = select(3, GetSpellInfoCompat(v.spellID or v.title))
		if tex and tex ~= 0 then v.icon = tex; return tex end
	end
	return "Interface\\Icons\\INV_Misc_QuestionMark"
end

function TradesBar_Scale()
	if InCombatLockdown() then return end
	TradesBar:SetScale(TradesBarData.settings.scale or 1)
end

function TradesBar_O()
	if InCombatLockdown() then return end
	local horiz = (TradesBarData.settings.horizontal == "true")
	local rev = (TradesBarData.settings.order == "za")
	local count = 0

	for _, v in ipairs(Trades) do
		if v.button then
			v.button:ClearAllPoints()
			local vis = not (TradesBarData.skills[v.title] and TradesBarData.skills[v.title].visible == "false")
			if vis and IsEntryAvailable(v) then
				local offset = count * 28
				if horiz then
					v.button:SetPoint(rev and "TOPRIGHT" or "TOPLEFT", TradesBar, rev and "TOPRIGHT" or "TOPLEFT", rev and -offset or offset, 0)
				else
					v.button:SetPoint(rev and "BOTTOMLEFT" or "TOPLEFT", TradesBar, rev and "BOTTOMLEFT" or "TOPLEFT", 0, rev and offset or -offset)
				end
				v.button:Show()
				count = count + 1
			else
				v.button:Hide()
			end
		end
	end

	if isMoveMode then
		TradesBar:SetSize(math.max(count, 1) * 28, 28)
		TradesBar:Show()
	elseif count == 0 or TradesBarData.settings.hidebar == "true" then
		TradesBar:Hide()
	else
		TradesBar:SetSize(horiz and (count * 28) or 28, horiz and 28 or (count * 28))
		TradesBar:Show()
	end
end

function TradesBar_Update()
	if InCombatLockdown() then return end
	RefreshLearnedProfessions()
	AdminPanels[4], AdminPanels[5] = {}, {}

	for id, v in ipairs(Trades) do
		table.insert(AdminPanels[v.panel or 4], v)
				if not v.button then
			local btn = CreateFrame("Button", "TradesBarButton" .. id, TradesBar, "TradesBarButtonTemplate")
			btn:SetFrameLevel(TradesBar:GetFrameLevel() + 2)
			btn:RegisterForClicks("AnyUp", "AnyDown")
			btn:SetAttribute("type", v.type)
			btn:SetAttribute("shift-type*", "")
			btn:SetAttribute("ctrl-type*", "")
			if v.type == "macro" then
				btn:SetAttribute("macrotext", v.macrotext or ("/cast " .. v.title))
			else
				btn:SetAttribute(v.type, v.title)
			end
			btn.info = v
			v.button = btn
		end

		_G[v.button:GetName() .. "Icon"]:SetTexture(ResolveEntryIcon(v))
	end
	TradesBar_O()
end
function TradesBar_UpdateCooldowns()
	for _, v in ipairs(Trades) do
		if v.button and v.button:IsShown() then
			local cd = _G[v.button:GetName() .. "Cooldown"]
			if cd then
				local start, dur, enable
				if v.type == "item" then
					local itemID = tonumber(v.title:match("item:(%d+)"))
					if itemID then
						start, dur, enable = GetItemCooldownCompat(itemID)
					end
				else
					start, dur, enable = GetSpellCooldownCompat(v.spellID or v.title)
				end

				if start and dur then
					local isSecret = issecretvalue and (issecretvalue(start) or issecretvalue(dur))
					if not isSecret then
						pcall(function()
							if start > 0 and dur > 0 then
								if cd.SetCooldown then
									cd:SetCooldown(start, dur)
								elseif CooldownFrame_SetTimer then
									CooldownFrame_SetTimer(cd, start, dur, enable)
								end
							else
								cd:Clear()
							end
						end)
					end
				end
			end
		end
	end
end

function TradesBar_Toggle()
	if InCombatLockdown() then return end
	local hide = (TradesBarData.settings.hidebar ~= "true")
	TradesBarData.settings.hidebar = hide and "true" or "false"
	TradesBar_O()
end

function TradesBar_ToggleConfig()
	if not TradesBarConfig then return end
	if TradesBarConfig:IsShown() then
		TradesBarConfig:Hide()
	else
		TradesBarConfig:Show()
	end
end

local minimapButton
local function UpdateMinimapButtonPosition()
	if not minimapButton then return end
	local angle = math.rad(TradesBarData.settings.minimapAngle or 225)
	local radius = ((Minimap:GetWidth() or 140) / 2) + 5
	minimapButton:ClearAllPoints()
	minimapButton:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

function TradesBar_OpenKeybindings()
	if InCombatLockdown() then return end
	if TradesBarConfig and TradesBarConfig:IsShown() then
		TradesBarConfig:Hide()
	end
	if Settings and Settings.OpenToCategory and Settings.KEYBINDINGS_CATEGORY_ID then
		Settings.OpenToCategory(Settings.KEYBINDINGS_CATEGORY_ID)
		if C_Timer and C_Timer.After then
			C_Timer.After(0.05, function()
				local searchBox = SettingsPanel and SettingsPanel.SearchBox
				if searchBox and searchBox:IsVisible() then
					searchBox:SetText("TB")
				end
			end)
		end
	elseif KeyBindingFrame_LoadUI then
		KeyBindingFrame_LoadUI()
		if KeyBindingFrame then
			ShowUIPanel(KeyBindingFrame)
		end
	end
end

local function CreateMinimapButton()
	if minimapButton then return end
	local btn = CreateFrame("Button", "TradesBarMinimapButton", Minimap)
	btn:SetSize(31, 31)
	btn:SetFrameStrata("MEDIUM")
	btn:SetFrameLevel(8)
	btn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
	btn:RegisterForClicks("LeftButtonUp", "RightButtonUp", "MiddleButtonUp")
	btn:RegisterForDrag("LeftButton")

	local overlay = btn:CreateTexture(nil, "OVERLAY")
	overlay:SetSize(53, 53)
	overlay:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
	overlay:SetPoint("TOPLEFT")

	local maskTex = (C_Texture and C_Texture.GetAtlasInfo)
		and "Interface\\Masks\\CircleMaskScalable"
		or "Interface\\CharacterFrame\\TempPortraitAlphaMask"

	local mask = btn:CreateMaskTexture()
	mask:SetTexture(maskTex, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
	mask:SetSize(21, 21)
	mask:SetPoint("TOPLEFT", 6, -5)

	local bg = btn:CreateTexture(nil, "BACKGROUND")
	bg:SetSize(21, 21)
	bg:SetColorTexture(0, 0, 0, 1)
	bg:SetPoint("TOPLEFT", 6, -5)
	bg:AddMaskTexture(mask)

	local icon = btn:CreateTexture(nil, "ARTWORK")
	icon:SetSize(20, 20)
	icon:SetTexture(ADDON_ICON)
	if not icon:GetTexture() then
		icon:SetTexture("Interface\\Icons\\Trade_Engineering")
	end
	icon:SetPoint("TOPLEFT", 6, -5)
	icon:SetTexCoord(0, 1, 0, 1)
	icon:AddMaskTexture(mask)

	btn:SetScript("OnClick", function(_, mouseBtn)
		if mouseBtn == "RightButton" then
			TradesBar_ToggleConfig()
		elseif mouseBtn == "MiddleButton" then
			TradesBar_OpenKeybindings()
		else
			TradesBar_Toggle()
		end
	end)

	btn:SetScript("OnDragStart", function(self)
		self:SetScript("OnUpdate", function()
			local mx, my = Minimap:GetCenter()
			local cx, cy = GetCursorPosition()
			local scale = Minimap:GetEffectiveScale()
			cx, cy = cx / scale, cy / scale
			TradesBarData.settings.minimapAngle = math.deg(math.atan2(cy - my, cx - mx))
			UpdateMinimapButtonPosition()
		end)
	end)

	btn:SetScript("OnDragStop", function(self)
		self:SetScript("OnUpdate", nil)
	end)

	btn:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:SetText(TRADES_MINIMAP_TITLE)
		GameTooltip:AddLine(TRADES_MINIMAP_LMB, 1, 1, 1)
		GameTooltip:AddLine(TRADES_MINIMAP_RMB, 1, 1, 1)
		GameTooltip:AddLine(TRADES_MINIMAP_MMB, 1, 1, 1)
		GameTooltip:Show()
	end)

	btn:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)

	minimapButton = btn
	UpdateMinimapButtonPosition()
	if TradesBarData.settings.minimapHide then
		minimapButton:Hide()
	end
end

function TradesBar_OnAddonCompartmentClick(_, mouseButton)
	if mouseButton == "RightButton" then
		TradesBar_ToggleConfig()
	elseif mouseButton == "MiddleButton" then
		TradesBar_OpenKeybindings()
	else
		TradesBar_Toggle()
	end
end

function TradesBar_OnAddonCompartmentEnter(_, menuButton)
	GameTooltip:SetOwner(menuButton or UIParent, "ANCHOR_LEFT")
	GameTooltip:SetText(TRADES_MINIMAP_TITLE)
	GameTooltip:AddLine(TRADES_MINIMAP_LMB, 1, 1, 1)
	GameTooltip:AddLine(TRADES_MINIMAP_RMB, 1, 1, 1)
	GameTooltip:AddLine(TRADES_MINIMAP_MMB, 1, 1, 1)
	GameTooltip:Show()
end

function TradesBar_OnAddonCompartmentLeave()
	GameTooltip:Hide()
end

local function RegisterBlizzardOptionsCategory()
	local panel = CreateFrame("Frame")
	panel.name = "TradesBar Re:IncarnateD"

	local title = panel:CreateFontString(nil, "ARTWORK")
	title:SetFont(CYR_FONT, 16, "")
	title:SetPoint("TOPLEFT", 16, -16)
	title:SetTextColor(1, 0.82, 0)
	title:SetText(TradesBar_Config)

	local openBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
	openBtn:SetSize(240, 28)
	openBtn:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -16)
	openBtn:GetFontString():SetFont(CYR_FONT, 12, "")
	openBtn:SetText(TRADES_OPEN_SETTINGS_BTN)
	openBtn:SetScript("OnClick", function()
		if SettingsPanel and SettingsPanel:IsShown() then
			HideUIPanel(SettingsPanel)
		elseif InterfaceOptionsFrame and InterfaceOptionsFrame:IsShown() then
			InterfaceOptionsFrame:Hide()
		end
		TradesBar_ToggleConfig()
	end)

	local footerText = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	footerText:SetFont(CYR_FONT, 12, "")
	footerText:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 16, 48)
	footerText:SetWidth(480)
	footerText:SetJustifyH("LEFT")
	footerText:SetText(FOOTER_FEEDBACK)

	local cfProjectBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
	cfProjectBtn:SetSize(160, 24)
	cfProjectBtn:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 16, 16)
	cfProjectBtn:GetFontString():SetFont(CYR_FONT, 12, "")
	cfProjectBtn:SetText(BTN_CF_PROJECT)
	cfProjectBtn:SetScript("OnClick", function()
		StaticPopup_Show("TB_COPY_URL", nil, nil, "https://www.curseforge.com/wow/addons/tradesbar-reincarnated")
	end)

	local cfStudioBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
	cfStudioBtn:SetSize(175, 24)
	cfStudioBtn:SetPoint("LEFT", cfProjectBtn, "RIGHT", 8, 0)
	cfStudioBtn:GetFontString():SetFont(CYR_FONT, 12, "")
	cfStudioBtn:SetText(BTN_CF_STUDIO)
	cfStudioBtn:SetScript("OnClick", function()
		StaticPopup_Show("TB_COPY_URL", nil, nil, "https://www.curseforge.com/members/the_notorious_thug/projects")
	end)

	local logo = CreateFrame("Frame", nil, panel)
	logo:SetSize(64, 64)
	logo:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -16, 14)

	local logoTex = logo:CreateTexture(nil, "ARTWORK")
	logoTex:SetAllPoints()
	logoTex:SetTexture(ADDON_LOGO)

	logo:SetScript("OnEnter", function(btn)
		GameTooltip:SetOwner(btn, "ANCHOR_TOPLEFT")
		GameTooltip:AddLine("|cffffd700The Notorious T.H.U.G. [R:ID]|r")
		GameTooltip:AddLine("|cff00ccffThe Notorious Tech Hustler of UI & Gear [R:ID]|r")
		GameTooltip:Show()
	end)
	logo:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)

	if Settings and Settings.RegisterCanvasLayoutCategory then
		local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
		Settings.RegisterAddOnCategory(category)
	elseif InterfaceOptions_AddCategory then
		InterfaceOptions_AddCategory(panel)
	end
end


function TradesBar_SlashHandler(msg, mode)
	msg = (msg or ""):lower()
	if msg:find("toggle") then
		TradesBar_Toggle()
	elseif msg:find("config") or msg:find("options") or msg:find("admin") then
		TradesBar_ToggleConfig()
	elseif msg:find("minimap") then
		TradesBarData.settings.minimapHide = not TradesBarData.settings.minimapHide
		if minimapButton then
			if TradesBarData.settings.minimapHide then minimapButton:Hide() else minimapButton:Show() end
		end
	elseif msg:find("move") then
		if InCombatLockdown() then return end
		if TradesBarData.settings.locked == "true" and mode ~= "Enable" then
			return
		end
		TradesBar:StopMovingOrSizing()
		if mode == "Enable" then
			isMoveMode = false
		elseif mode == "Disable" then
			isMoveMode = true
		else
			isMoveMode = not isMoveMode
		end
		TradesBar:EnableMouse(isMoveMode)
		if isMoveMode and not TradesBar:IsShown() then
			TradesBar:ClearAllPoints()
			TradesBar:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
		end
		for _, v in ipairs(Trades) do
			if v.button then
				v.button:EnableMouse(not isMoveMode)
				v.button:SetAlpha(isMoveMode and 0.35 or 1)
			end
		end
		TradesBar_O()
		if mode ~= "Enable" then
			PrintStudio(isMoveMode and TRADES_MOVE_ENABLED or TRADES_MOVE_DISABLED)
		end
	elseif msg:find("keys") then
		TradesBar_OpenKeybindings()

	elseif msg:find("default") or msg:find("reset") then
		StaticPopup_Show("TradesBar_LoadDefault")
	else
		PrintStudio(TRADES_CMD_HEADER)
		DEFAULT_CHAT_FRAME:AddMessage(TRADES_CMD_CONFIG)
		DEFAULT_CHAT_FRAME:AddMessage(TRADES_CMD_MOVE)
		DEFAULT_CHAT_FRAME:AddMessage(TRADES_CMD_TOGGLE)
		DEFAULT_CHAT_FRAME:AddMessage(TRADES_CMD_MINIMAP)
		DEFAULT_CHAT_FRAME:AddMessage(TRADES_CMD_KEYS)
		DEFAULT_CHAT_FRAME:AddMessage(TRADES_CMD_RESET)
	end
end

StaticPopupDialogs["TradesBar_LoadDefault"] = {
	text = TRADES_TEXT_LOAD_DEFAULT,
	button1 = YES, button2 = CANCEL,
	OnAccept = function() TradesBarData = nil; TradesBarCustomSpells = {}; ReloadUI() end,
	timeout = 0, whileDead = 1, hideOnEscape = 1,
}

StaticPopupDialogs["TB_COPY_URL"] = {
	text = COPY_URL_PROMPT,
	button1 = OKAY,
	hasEditBox = true,
	editBoxWidth = 320,
	OnShow = function(self, data)
		local eb = self.EditBox or self.editBox or _G[self:GetName() .. "EditBox"]
		if eb then
			eb:SetText(data or "")
			eb:SetFocus()
			eb:HighlightText()
		end
	end,
	EditBoxOnEscapePressed = function(self)
		self:GetParent():Hide()
	end,
	timeout = 0,
	whileDead = true,
	hideOnEscape = true,
}

function TradesBar_OnLoad(self)
	self:RegisterEvent("ADDON_LOADED")
	self:RegisterEvent("PLAYER_LOGIN")
	self:RegisterEvent("SPELLS_CHANGED")
	self:RegisterEvent("BAG_UPDATE_DELAYED")
	self:RegisterEvent("SPELL_UPDATE_COOLDOWN")
	self:RegisterEvent("GET_ITEM_INFO_RECEIVED")
	pcall(function() self:RegisterEvent("SKILL_LINES_CHANGED") end)
	self:EnableMouse(false)

	SLASH_TRADESBAR1, SLASH_TRADESBAR2, SLASH_TRADESBAR3, SLASH_TRADESBAR4 = "/tb", "/tbr", "/tradesbar", "/tbar"
	SlashCmdList["TRADESBAR"] = TradesBar_SlashHandler
	tinsert(UISpecialFrames, "TradesBarConfig")
end
function TradesBar_OnEvent(self, event, arg1)
	if event == "ADDON_LOADED" and arg1 == "TradesBar" then
		TradesBarData = TradesBarData or {}
		TradesBarData.skills = TradesBarData.skills or {}
		TradesBarData.settings = TradesBarData.settings or {
			hidebar = "false",
			horizontal = "true",
			order = "az",
			scale = 1,
			locked = "false",
			minimapAngle = 225,
			minimapHide = false,
		}
		CreateMinimapButton()
		RegisterBlizzardOptionsCategory()
		PrintStudio(format(TRADES_LOADED_MSG, ADDON_VERSION))
	elseif event == "PLAYER_LOGIN" then
		for _, custom in ipairs(TradesBarCustomSpells) do
			if custom.spellID and custom.title then
				SpellToID[custom.title] = custom.spellID
			end
			table.insert(Trades, {
				title = custom.title,
				type = custom.type or "spell",
				spellID = custom.spellID,
				icon = custom.icon,
				macrotext = custom.macrotext,
				panel = 5,
			})
		end
		TradesBar_Scale()
		TradesBar_Update()
		TradesBar_UpdateCooldowns()
	elseif event == "SPELL_UPDATE_COOLDOWN" then
		TradesBar_UpdateCooldowns()
	elseif event == "SPELLS_CHANGED" or event == "SKILL_LINES_CHANGED" or event == "BAG_UPDATE_DELAYED" or event == "GET_ITEM_INFO_RECEIVED" then
		TradesBar_Update()
	end
end

function TradesBarButtonTemplate_OnEnter(self)
	local v = self.info
	if not v then return end
	GameTooltip:SetOwner(self, (self:GetRight() or 0) >= (GetScreenWidth() / 2) and "ANCHOR_LEFT" or "ANCHOR_RIGHT")
	if v.type == "item" then
		GameTooltip:SetHyperlink(v.title)
	elseif v.spellID and GameTooltip.SetSpellByID then
		GameTooltip:SetSpellByID(v.spellID)
	else
		GameTooltip:SetText(v.title)
	end
	GameTooltip:AddLine(" ")
	GameTooltip:AddLine(TRADES_HELP_MESSAGE2, 0.7, 0.7, 0.7)
	GameTooltip:AddLine(TRADES_HELP_MESSAGE1, 0.7, 0.7, 0.7)
	GameTooltip:Show()
end

function TradesBarButtonTemplate_OnLeave() GameTooltip:Hide() end

function TradesBar_OnEnter(self)
	GameTooltip:SetOwner(self, "ANCHOR_TOP")
	GameTooltip:SetText(TRADES_MOVE_ENABLED)
	GameTooltip:Show()
end

function TradesBar_OnMouseDown(self)
	if InCombatLockdown() then return end
	if IsControlKeyDown() then
		TradesBar_SlashHandler("move")
	elseif TradesBarData.settings.locked ~= "true" then
		self:StartMoving()
	end
end

function TradesBarButtonTemplate_PostClick(self, btn, down)
	if down then return end
	if btn == "RightButton" then
		if IsControlKeyDown() then
			TradesBar_SlashHandler("move")
		elseif IsShiftKeyDown() then
			TradesBar_ToggleConfig()
		end
	end
end

function TradesBarButtonTemplate_OnMouseUp(self)
	if not InCombatLockdown() and self:GetParent() then
		self:GetParent():StopMovingOrSizing()
	end
end

local function PopulateList(scrollFrame)
	local k = scrollFrame:GetID()
	local parentPanel = scrollFrame:GetParent()
	local list = AdminPanels[k] or {}
	FauxScrollFrame_Update(scrollFrame, #list, 17, 16)
	scrollFrame:Show()
	for i = 1, 17 do
		local idx = i + FauxScrollFrame_GetOffset(scrollFrame)
		local entry = list[idx]
		local btnName = "TradesBarListFramePanel" .. k .. "Button" .. i
		local btn = _G[btnName]
		if not btn then
			btn = CreateFrame("Button", btnName, parentPanel, "TradesBarListFrameButtonTemplate")
		end
		btn:SetID(k)
		btn:SetFrameLevel(parentPanel:GetFrameLevel() + 5)
		btn:ClearAllPoints()
		if i == 1 then
			btn:SetPoint("TOPLEFT", parentPanel, "TOPLEFT", 12, -26)
		else
			btn:SetPoint("TOPLEFT", _G["TradesBarListFramePanel" .. k .. "Button" .. (i - 1)], "BOTTOMLEFT", 0, 0)
		end
		if entry then
			local vis = not (TradesBarData.skills[entry.title] and TradesBarData.skills[entry.title].visible == "false")
			local avail = IsEntryAvailable(entry)
			local labelText = entry.type == "item" and (GetItemInfoCompat(entry.title) or entry.title) or entry.title
			btn.text.label:SetFont(CYR_FONT, 12, "")
			btn.text.label:SetText(labelText)
			btn.text.label:SetTextColor(vis and 0.1 or 0.8, vis and 1 or 0.8, vis and 0.1 or 0.8)
			btn:SetAlpha(avail and 1 or 0.45)
			btn.entry = entry
			btn:Show()
		else
			btn:Hide()
		end
	end
end

local function ApplyCyrillicFontsAndFooter(self)
	if self.studioInitialized then return end
	self.studioInitialized = true

	local fontObjects = {
		TradesBarConfigTitleString,
		TradesBarConfigPanel1Label3Label,
		TradesBarConfigPanel1CheckButton1Text,
		TradesBarConfigPanel1CheckButton2Text,
		TradesBarConfigPanel1CheckButton3Text,
		TradesBarConfigPanel1CheckButton4Text,
		TradesBarConfigPanel1AddSpellButtonText1,
		TradesBarConfigPanel1AddSpellButtonText2,
		TradesBarConfigPanel4Header,
		TradesBarConfigPanel5Header,
		_G["TradesBarConfigPanel1SliderScaleText"],
		_G["TradesBarConfigPanel1SliderScaleLow"],
		_G["TradesBarConfigPanel1SliderScaleHigh"],
	}
	for _, fs in ipairs(fontObjects) do
		if fs and fs.SetFont then
			local _, size, flags = fs:GetFont()
			fs:SetFont(CYR_FONT, size or 12, flags or "")
		end
	end

	TradesBarConfigTitleString:SetText(TradesBar_Config)
	TradesBarConfigPanel1Label3Label:SetText(TradesBar_Main_Bar_Setup)
	TradesBarConfigPanel1CheckButton1Text:SetText(TradesBar_Hide_Bar)
	TradesBarConfigPanel1CheckButton2Text:SetText(TradesBar_Direction)
	TradesBarConfigPanel1CheckButton3Text:SetText(TradesBar_Switch_Order)
	TradesBarConfigPanel1CheckButton4Text:SetText(TradesBar_Lock_Bar)
	TradesBarConfigPanel1AddSpellButtonText1:SetText(TRADES_ADD_SPELL_BUTTON1)
	TradesBarConfigPanel1AddSpellButtonText2:SetText(TRADES_ADD_SPELL_BUTTON2)
	TradesBarConfigPanel4Header:SetText(TradesBar_Built_In)
	TradesBarConfigPanel5Header:SetText(TradesBar_Custom)
	TradesBarConfigPanel2LoadDefaults:GetFontString():SetFont(CYR_FONT, 12, "")
	TradesBarConfigPanel2LoadDefaults:SetText(TradesBar_Defaults)
	TradesBarConfigPanel2Keybindings:GetFontString():SetFont(CYR_FONT, 12, "")
	TradesBarConfigPanel2Keybindings:SetText(TradesBar_Keybindings)


	local footerText = self:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	footerText:SetFont(CYR_FONT, 11, "")
	footerText:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", 16, 46)
	footerText:SetWidth(430)
	footerText:SetJustifyH("LEFT")
	footerText:SetText(FOOTER_FEEDBACK)

	local cfProjectBtn = CreateFrame("Button", nil, self, "UIPanelButtonTemplate")
	cfProjectBtn:SetSize(150, 22)
	cfProjectBtn:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", 16, 16)
	cfProjectBtn:GetFontString():SetFont(CYR_FONT, 12, "")
	cfProjectBtn:SetText(BTN_CF_PROJECT)
	cfProjectBtn:SetScript("OnClick", function()
		StaticPopup_Show("TB_COPY_URL", nil, nil, "https://www.curseforge.com/wow/addons/tradesbar-reincarnated")
	end)

	local cfStudioBtn = CreateFrame("Button", nil, self, "UIPanelButtonTemplate")
	cfStudioBtn:SetSize(165, 22)
	cfStudioBtn:SetPoint("LEFT", cfProjectBtn, "RIGHT", 8, 0)
	cfStudioBtn:GetFontString():SetFont(CYR_FONT, 12, "")
	cfStudioBtn:SetText(BTN_CF_STUDIO)
	cfStudioBtn:SetScript("OnClick", function()
		StaticPopup_Show("TB_COPY_URL", nil, nil, "https://www.curseforge.com/members/the_notorious_thug/projects")
	end)

	local logo = CreateFrame("Frame", nil, self)
	logo:SetSize(64, 64)
	logo:SetPoint("BOTTOMRIGHT", self, "BOTTOMRIGHT", -16, 14)

	local logoTex = logo:CreateTexture(nil, "ARTWORK")
	logoTex:SetAllPoints()
	logoTex:SetTexture(ADDON_LOGO)

	logo:SetScript("OnEnter", function(btn)
		GameTooltip:SetOwner(btn, "ANCHOR_TOPLEFT")
		GameTooltip:AddLine("|cffffd700The Notorious T.H.U.G. [R:ID]|r")
		GameTooltip:AddLine("|cff00ccffThe Notorious Tech Hustler of UI & Gear [R:ID]|r")
		GameTooltip:Show()
	end)
	logo:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)
end

function TradesBarConfig_OnLoad(self)
	if not self then return end
	for k = 4, 5 do
		local panel = self["panel" .. k]
		if panel and panel.scrollFrame then
			local sf = panel.scrollFrame
			sf:SetID(k)
			sf:SetScript("OnVerticalScroll", function(f, offset)
				FauxScrollFrame_OnVerticalScroll(f, offset, 16, PopulateList)
			end)
			PopulateList(sf)
		end
	end
end

function TradesBarConfig_OnShow(self)
	ApplyCyrillicFontsAndFooter(self)
	TradesBarConfigPanel1CheckButton1:SetChecked(TradesBarData.settings.hidebar == "true")
	TradesBarConfigPanel1CheckButton2:SetChecked(TradesBarData.settings.horizontal == "true")
	TradesBarConfigPanel1CheckButton3:SetChecked(TradesBarData.settings.order == "za")
	TradesBarConfigPanel1CheckButton4:SetChecked(TradesBarData.settings.locked == "true")
	TradesBarConfigPanel1SliderScale:SetValue(TradesBarData.settings.scale or 1)
	TradesBarConfig_OnLoad(self)
end

function TradesBarConfig_OnHide() end
function TradesBarConfigScale_OnClick(self) TradesBarData.settings.scale = self:GetValue(); TradesBar_Scale() end
function TradesBarConfigCheckBoxHide_OnClick() TradesBar_Toggle() end
function TradesBarConfigCheckBox_OnClick() TradesBarData.settings.horizontal = (TradesBarData.settings.horizontal == "true") and "false" or "true"; TradesBar_O() end
function TradesBarConfigCheckBoxOrder_OnClick() TradesBarData.settings.order = (TradesBarData.settings.order == "az") and "za" or "az"; TradesBar_O() end
function TradesBarConfigCheckBoxLock_OnClick()
	TradesBarData.settings.locked = (TradesBarData.settings.locked == "true") and "false" or "true"
	if TradesBarData.settings.locked == "true" and isMoveMode then
		TradesBar_SlashHandler("move", "Enable")
	end
end

function TradesBarConfigCheckBox_ToggleSkill(self, button)
	local entry = self.entry
	if not entry then return end
	if self:GetID() == 5 and button == "RightButton" then
		for i, v in ipairs(Trades) do if v == entry then table.remove(Trades, i); break end end
		for i, v in ipairs(TradesBarCustomSpells) do if v.title == entry.title then table.remove(TradesBarCustomSpells, i); break end end
		if entry.button then entry.button:Hide() end
		TradesBar_Update()
		TradesBarConfig_OnLoad(TradesBarConfig)
		return
	end
	TradesBarData.skills[entry.title] = TradesBarData.skills[entry.title] or {}
	local cur = TradesBarData.skills[entry.title].visible ~= "false"
	TradesBarData.skills[entry.title].visible = cur and "false" or "true"
	TradesBar_O()
	TradesBarConfig_OnLoad(TradesBarConfig)
end

function TradesBar_AddSpellOrItem()
	local infoType, info1, info2, info3 = GetCursorInfo()
	if not infoType then return end
	ClearCursor()

	local title, btype, spellID, icon, macrotext
	if infoType == "item" and info1 then
		title = "item:" .. info1
		btype = "item"
		icon = (GetItemInfoInstantCompat and select(5, GetItemInfoInstantCompat(info1)))
			or (GetItemIconCompat and GetItemIconCompat(info1))
			or select(10, GetItemInfoCompat(info1))
	elseif infoType == "macro" and info1 then
		local name, tex, body = GetMacroInfo(info1)
		if name and body then
			title = name
			btype = "macro"
			macrotext = body
			icon = tex
		end
	elseif infoType == "toy" and info1 then
		local itemName, _, _, _, _, _, _, _, _, tex = GetItemInfoCompat(info1)
		if (not tex or tex == 0) and GetItemInfoInstantCompat then
			tex = select(5, GetItemInfoInstantCompat(info1))
		end
		if (not tex or tex == 0) and GetItemIconCompat then
			tex = GetItemIconCompat(info1)
		end
		if (not itemName or not tex or tex == 0) and C_ToyBox and C_ToyBox.GetToyInfo then
			local _, name, toyIcon = C_ToyBox.GetToyInfo(info1)
			itemName = itemName or name
			tex = (tex and tex ~= 0) and tex or toyIcon
		end
		
if itemName then
title = itemName
btype = "macro"
macrotext = "/use " .. itemName
icon = tex
end
elseif infoType == "mount" and info1 then
if C_MountJournal and C_MountJournal.GetMountInfoByID then
local name, mSpellID, tex = C_MountJournal.GetMountInfoByID(info1)
if name then
title = name
btype = "spell"
spellID = mSpellID
icon = tex
end
end
elseif infoType == "battlepet" and info1 then
if C_PetJournal and C_PetJournal.GetPetInfoByPetID then
local _, customName, _, _, _, _, _, speciesName, tex = C_PetJournal.GetPetInfoByPetID(info1)
local petName = customName or speciesName
if petName then
title = petName
btype = "macro"
macrotext = "/summonpet " .. petName
icon = tex
end
end
elseif infoType == "spell" then
local realSpellID = info3
if not realSpellID and C_SpellBook and C_SpellBook.GetSpellBookItemInfo and info1 then
local itemInfo = C_SpellBook.GetSpellBookItemInfo(info1, Enum.SpellBookSpellBank.Player)
realSpellID = itemInfo and itemInfo.spellID
end
if not realSpellID and GetSpellBookItemName and info1 then
title = GetSpellBookItemName(info1, "spell")
end
if realSpellID then
local name, _, tex = GetSpellInfoCompat(realSpellID)
title, spellID, icon = name, realSpellID, tex
elseif not title and info1 then
local name, _, tex = GetSpellInfoCompat(info1)
title, spellID, icon = name, info1, tex
end
btype = "spell"
end
if title then
for _, v in ipairs(Trades) do
if v.title == title then return end
end
if spellID then SpellToID[title] = spellID end
table.insert(Trades, { title = title, type = btype, spellID = spellID, icon = icon, macrotext = macrotext, panel = 5 })
table.insert(TradesBarCustomSpells, { title = title, type = btype, spellID = spellID, icon = icon, macrotext = macrotext })
TradesBarData.skills[title] = { visible = "true" }
TradesBar_Update()
TradesBarConfig_OnLoad(TradesBarConfig)
PrintStudio(format(TRADES_TEXT_SPELL_ADDED, title))
end
end