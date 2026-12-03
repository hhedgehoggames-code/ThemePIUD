local ProfileUI = {}

local STYLE_GROUP = "ServiceOptionsStyle"

local function style_color(metric_name, fallback)
	if THEME:HasMetric(STYLE_GROUP, metric_name) then
		return THEME:GetMetric(STYLE_GROUP, metric_name)
	end
	return color(fallback)
end

ProfileUI.Colors = {
	Window = style_color("WindowBgColor", "0.10,0.07,0.15,0.88"),
	WindowBorder = style_color("WindowBorderColor", "1,1,1,0.08"),
	Popup = style_color("ListBgColor", "0.12,0.09,0.18,0.98"),
	Card = style_color("ButtonColor", "0.19,0.15,0.27,1"),
	CardHover = style_color("ButtonHoverColor", "0.26,0.20,0.36,1"),
	Accent = style_color("AccentColor", "0.58,0.40,0.95,1"),
	Focus = style_color("RowFocusedColor", "0.58,0.40,0.95,0.35"),
	Selected = style_color("RowSelectedColor", "0.92,0.92,0.93,1"),
	SelectedText = style_color("ListSelColor", "0.24,0.40,0.60,1"),
	Text = style_color("TextColor", "0.95,0.94,0.98,1"),
	TextDim = style_color("TextDimColor", "0.68,0.64,0.76,1"),
	Line = style_color("HeaderLineColor", "1,1,1,0.20"),
	Dim = style_color("DimColor", "0,0,0,0.55"),
}

ProfileUI.TitleColors = {
	{ setting = "0", name = "White", color = color("#F2F2F2") },
	{ setting = "1", name = "Bronce", color = color("#C77C3E") },
	{ setting = "2", name = "Green", color = color("#4CB050") },
	{ setting = "3", name = "LightBlue", color = color("#4FC3F7") },
	{ setting = "4", name = "Gold", color = color("#F2C230") },
	{ setting = "5", name = "Violet", color = color("#9C6ADE") },
	{ setting = "6", name = "Purple", color = color("#6A3DB8") },
	{ setting = "7", name = "Red", color = color("#E53935") },
	{ setting = "8", name = "Blue", color = color("#1E6FE0") },
	{ setting = "9", name = "Orange", color = color("#FB8C00") },
	{ setting = "10", name = "GlowPink", color = color("#FF6EC7") },
	{ setting = "11", name = "GlowCyan", color = color("#3DF2F2") },
	{ setting = "12", name = "GlowRed", color = color("#FF4D4D") },
	{ setting = "13", name = "GlowGreen", color = color("#5CFF6E") },
	{ setting = "14", name = "GlowGold", color = color("#FFD84D") },
	{ setting = "15", name = "Rainbow", color = color("#FFFFFF") },
}

ProfileUI.AvatarFolder = "/Avatars/"
ProfileUI.AvatarFrameCrop = 0.10
ProfileUI.ImageEdgeSoftness = 2
ProfileUI.SkinFolder = "/UsbSkins/"

local pump_buttons = {
	DownLeft = "Prev",
	DownRight = "Next",
	Center = "Accept",
	UpLeft = "Back",
	UpRight = "Back",
}

local menu_buttons = {
	MenuLeft = "Left",
	MenuRight = "Right",
	MenuUp = "Up",
	MenuDown = "Down",
	Start = "Accept",
	Back = "Back",
}

local single_press_actions = { Accept = true, Back = true }

local function is_right_click(event)
	return event.DeviceInput.button == "DeviceButton_right mouse button"
		and event.type == "InputEventType_FirstPress"
end

function ProfileUI.GetInputAction(event)
	if is_right_click(event) then return "Back" end
	if event.DeviceInput.is_mouse then return nil end
	if event.type == "InputEventType_Release" then return nil end

	local action = pump_buttons[event.button] or menu_buttons[event.GameButton]
	if not action then return nil end
	if single_press_actions[action] and event.type ~= "InputEventType_FirstPress" then
		return nil
	end
	return action
end

function ProfileUI.FindTitleColor(setting)
	for index, entry in ipairs(ProfileUI.TitleColors) do
		if entry.setting == tostring(setting) then return index, entry end
	end
	return 1, ProfileUI.TitleColors[1]
end

function ProfileUI.FileName(path)
	return (path or ""):match("([^/\\]+)$") or ""
end

function ProfileUI.AvatarPath(profile)
	local file_name = ProfileUI.FileName(profile:GetAvatarFile())
	if file_name == "" then return nil end
	local path = ProfileUI.AvatarFolder .. file_name
	if FILEMAN:DoesFileExist(path) then return path end
	return nil
end

function ProfileUI.SkinPath(file_name)
	file_name = ProfileUI.FileName(file_name)
	if file_name == "" then return nil end
	local path = ProfileUI.SkinFolder .. file_name
	if file_name:find("_video%.png$") then
		local video_path = path:gsub("%.png$", ".mp4")
		if FILEMAN:DoesFileExist(video_path) then return video_path end
	end
	if FILEMAN:DoesFileExist(path) then return path end
	return nil
end

function ProfileUI.Initial(name)
	local first = (name or ""):match("^%s*(.)")
	return first and first:upper() or "?"
end

function ProfileUI.Text(key, fallback)
	if THEME:HasString("ScreenManageProfiles", key) then
		return THEME:GetString("ScreenManageProfiles", key)
	end
	return fallback
end

function ProfileUI.PlaySound(name)
	SOUND:PlayOnce(THEME:GetPathS("Common", name), true)
end

function ProfileUI.LoadImage(sprite, path, width, height, crop)
	sprite:Load(path)
	if crop and crop > 0 then
		sprite:SetCustomImageRect(crop, crop, 1 - crop, 1 - crop)
		sprite:zoomto(width, height)
	else
		sprite:scaletoclipped(width, height)
	end
end

return ProfileUI
