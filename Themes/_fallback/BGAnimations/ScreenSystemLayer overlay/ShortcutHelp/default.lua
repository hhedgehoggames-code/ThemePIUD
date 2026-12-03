local ShortcutConfig = {
	ScreenSelectMusic = {
		{ key = "F8", desc = "Stats" },
		{ key = "(Selecting Coop)", showKey = "F8", desc = "CoopAssist" },
		--{ key = "F3", desc = "OptionMenu" },
		{ key = "(Under Event Mode)\nSelecting Channel" , showKey = "F5" , desc = "NonStopMode" },
		{ key = "F10", desc = "SwitchProfile" },
		{ key = "F11", desc = "SearchSong" },
		{ key = "F12", desc = "ProfileEditor" },
		{ keys = { "CTRL", "H" }, desc = "ToggleHelp" },
	},
	ScreenEvaluation = {
		{ keys = { "CTRL", "Shift", "PrtSc" }, showKey = "PrtSc", desc = "Screenshot" },
		{ keys = { "Shift", "PrtSc" }, showKey = "PrtSc", desc = "ScreenshotCompressed" },
	},
	ScreenGameplay = {
		{ key = "F4", showKey = "F4", desc = "RevertSyncChange" },
		{ key = "F6", showKey = "F6", desc = "AutoSync" },
		{ key = "F7", showKey = "F7", desc = "Clap" },
		{ keys = { "Shift", "F8" }, showKey = "F8", desc = "AutoPlayCPU" },
		{ key = "F9/F10", showKey = "F9", desc = "BPMChange" },
		{ key = "F11/F12", showKey = "F12", desc = "MachineOffset" },
		{ keys = { "Shift", "F12" }, showKey = "F12", desc = "GlobalOffset" },
	},
}

local GlobalShortcuts = {

}

local visible = false
local ctrlHeld = false

local MAX_SLOTS = 8
local BTN_SIZE = 60
local KEY_GAP = 6
local SLOT_GAP = 76
local ROW_Y = 50
local BAR_HEIGHT = 96

local function L(key)
	local ok, str = pcall(function() return THEME:GetString("ShortcutHelp", key) end)
	if ok and str then return str end
	return key
end

local function GetCurrentScreenName()
	local scr = SCREENMAN:GetTopScreen()
	if scr then return scr:GetName() end
	return nil
end

local lastList = nil

local MAX_COMBO_KEYS = 3
local KEY_NAMES = { "KeyA", "KeyB", "KeyC" }
local PLUS_NAMES = { "PlusAB", "PlusBC" }

local function entryWidth(entry)
	if entry.keys and #entry.keys >= 2 then
		local n = math.min(#entry.keys, MAX_COMBO_KEYS)
		return BTN_SIZE * n + KEY_GAP * (n - 1)
	end
	return BTN_SIZE
end

local function applyVisibility(self)
	local baseList = lastList or {}
	local list = {}
	for _, e in ipairs(baseList) do list[#list+1] = e end
	for _, e in ipairs(GlobalShortcuts) do list[#list+1] = e end

	local count = #list
	local bar = self:GetChild("BACKUI")
	if visible and count > 0 then
		bar:stoptweening():linear(0.2):diffusealpha(0.55)
	else
		bar:stoptweening():linear(0.2):diffusealpha(0)
	end

	local totalWidth = 0
	for i = 1, count do
		totalWidth = totalWidth + entryWidth(list[i])
		if i > 1 then totalWidth = totalWidth + SLOT_GAP end
	end

	local cursorX = SCREEN_CENTER_X - totalWidth / 2

	for i = 1, MAX_SLOTS do
		local slot = self:GetChild("Slot" .. i)
		local entry = list[i]
		if visible and entry then
			local w = entryWidth(entry)
			slot:x(cursorX + w / 2):visible(true)
			cursorX = cursorX + w + SLOT_GAP

			local combo = slot:GetChild("Combo")
			local isCombo = entry.keys and #entry.keys >= 2
			local n = isCombo and math.min(#entry.keys, MAX_COMBO_KEYS) or 1

			for k = 1, MAX_COMBO_KEYS do
				local keyFrame = slot:GetChild(KEY_NAMES[k])
				if k <= n then
					local keyX = (k - 1) * (BTN_SIZE + KEY_GAP) - (n - 1) * (BTN_SIZE + KEY_GAP) / 2
					keyFrame:x(keyX):visible(true)
					keyFrame:GetChild("Key"):settext(isCombo and entry.keys[k] or (entry.showKey or entry.key))
				else
					keyFrame:visible(false)
				end
			end

			for p = 1, #PLUS_NAMES do
				local plusFrame = slot:GetChild(PLUS_NAMES[p])
				if isCombo and p <= n - 1 then
					local plusX = (p - 0.5) * (BTN_SIZE + KEY_GAP) - (n - 1) * (BTN_SIZE + KEY_GAP) / 2
					plusFrame:x(plusX):visible(true)
				else
					plusFrame:visible(false)
				end
			end

			if not isCombo then
				local hasCombo = entry.showKey ~= nil
				combo:settext(entry.key or ""):visible(hasCombo)
			else
				combo:visible(false)
			end

			slot:GetChild("Desc"):settext(L(entry.desc))
		else
			slot:visible(false)
		end
	end
end

local t = Def.ActorFrame {}

t[#t+1] = Def.Quad {
	Name = "BACKUI",
	InitCommand = function(self)
		self:x(SCREEN_CENTER_X):y(0):vertalign(top)
		self:zoomto(SCREEN_WIDTH, BAR_HEIGHT)
		self:diffuse(0, 0, 0, 0.7):diffusealpha(0)
	end,
}

local function KeyFrame(name)
	return Def.ActorFrame {
		Name = name,

		LoadActor(THEME:GetPathG("", "btn_skey")) .. {
			Name = "Btn",
			InitCommand = function(self)
				self:zoomto(BTN_SIZE, BTN_SIZE)
			end,
		},

		LoadFont("Common Normal") .. {
			Name = "Key",
			InitCommand = function(self)
				self:y(0):zoom(0.55):shadowlength(1):diffuse(color("#000000"))
			end,
		},
	}
end

for i = 1, MAX_SLOTS do
	t[#t+1] = Def.ActorFrame {
		Name = "Slot" .. i,
		InitCommand = function(self)
			self:y(ROW_Y):visible(false)
		end,

		KeyFrame("KeyA"),
		KeyFrame("KeyB"),
		KeyFrame("KeyC"),

		LoadFont("Common Normal") .. {
			Name = "PlusAB",
			InitCommand = function(self)
				self:y(0):zoom(0.5):shadowlength(1):settext("+"):visible(false)
			end,
		},

		LoadFont("Common Normal") .. {
			Name = "PlusBC",
			InitCommand = function(self)
				self:y(0):zoom(0.5):shadowlength(1):settext("+"):visible(false)
			end,
		},

		LoadFont("Common Normal") .. {
			Name = "Combo",
			InitCommand = function(self)
				self:y(-BTN_SIZE / 2 - 3):zoom(0.5):shadowlength(1):diffusealpha(0.75):visible(false)
			end,
		},

		LoadFont("Common Normal") .. {
			Name = "Desc",
			InitCommand = function(self)
				self:y(BTN_SIZE / 2 ):zoom(0.6):shadowlength(1):diffusealpha(0.9)
			end,
		},
	}
end

t.ScreenChangedMessageCommand = function(self)
	local screen = GetCurrentScreenName()
	lastList = screen and ShortcutConfig[screen] or nil
	ctrlHeld = false
	applyVisibility(self)

	local frame = self
	local scr = SCREENMAN:GetTopScreen()
	if scr then
		scr:AddInputCallback(function(event)
			local btn = event.DeviceInput.button
			if btn == "DeviceButton_left ctrl" or btn == "DeviceButton_right ctrl" then
				ctrlHeld = (event.type ~= "InputEventType_Release")
			end
			if event.type == "InputEventType_FirstPress"
				and btn == "DeviceButton_h"
				and ctrlHeld
			then
				visible = not visible
				applyVisibility(frame)
			end
			return false
		end)
	end
end

return t
