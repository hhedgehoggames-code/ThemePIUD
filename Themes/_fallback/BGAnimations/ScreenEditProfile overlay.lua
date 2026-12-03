local ProfileUI = dofile(THEME:GetPathB("", "ProfileUI"))
local Colors = ProfileUI.Colors

local Layout = {
	window = {
		width = 920,
		height = 520,
		radius = 16,
		title_offset = 40,
		separator_offset = 70,
	},
	rows = {
		first_offset = 110,
		spacing = 48,
		radius = 8,
		label_x = -150,
		value_x = 210,
		value_width = 320,
		text_zoom = 0.75,
		arrow_margin = 14,
	},
	preview = {
		x_offset = 150,
		y = -40,
		border = 8,
		avatar_size = 160,
		avatar_radius = 16,
		avatar_inset = 10,
		skin_width = 220,
		skin_height = 56,
		skin_radius = 10,
		skin_inset = 10,
		skin_gap = 60,
	},
}

local rows_layout = Layout.rows
rows_layout.highlight_left = rows_layout.label_x - 20
rows_layout.highlight_right = rows_layout.value_x + rows_layout.value_width / 2 + 20
rows_layout.highlight_width = rows_layout.highlight_right - rows_layout.highlight_left
rows_layout.highlight_center = (rows_layout.highlight_left + rows_layout.highlight_right) / 2
rows_layout.value_left = rows_layout.value_x - rows_layout.value_width / 2
rows_layout.value_right = rows_layout.value_x + rows_layout.value_width / 2

local preview_layout = Layout.preview
preview_layout.skin_y = preview_layout.avatar_size / 2 + preview_layout.skin_gap

local MAX_WEIGHT = 999

local profile = GAMESTATE:GetEditLocalProfile()
local profile_id = GAMESTATE:GetEditLocalProfileID()


local function clamp(value, minimum, maximum)
	return math.max(minimum, math.min(value, maximum))
end

local function label(key, fallback)
	if THEME:HasString("ScreenCustomizeProfile", key) then
		return THEME:GetString("ScreenCustomizeProfile", key)
	end
	return fallback
end

local function text(key, fallback)
	if THEME:HasString("ScreenEditProfile", key) then
		return THEME:GetString("ScreenEditProfile", key)
	end
	return fallback
end

local function file_options(files, name_format)
	local options = {}
	for index, file in ipairs(files) do
		table.insert(options, {
			setting = ProfileUI.FileName(file),
			text = string.format(name_format, index),
		})
	end
	return options
end

local function find_file_index(options, current_file)
	local current_name = ProfileUI.FileName(current_file):lower()
	for index, option in ipairs(options) do
		if option.setting:lower() == current_name then
			return index
		end
	end
	return 1
end

local function avatar_image_path(file_name)
	local path = ProfileUI.AvatarFolder .. file_name
	if FILEMAN:DoesFileExist(path) then
		return path
	end
	return nil
end

local function title_color_options()
	local options = {}
	for _, entry in ipairs(ProfileUI.TitleColors) do
		table.insert(options, { setting = entry.setting, text = text("Color" .. entry.name, entry.name) })
	end
	return options
end


local avatar_options = file_options(GAMESTATE:GetAvatarFolder(), text("AvatarItem", "Avatar %d"))
local skin_options = file_options(GAMESTATE:GetSkinUsbFolder(), text("SkinItem", "Skin %d"))
local color_options = title_color_options()
local gender_options = {
	{ text = label("male", "Male") },
	{ text = label("female", "Female") },
}


local function ChoiceRow(name, options, get, set)
	return { name = name, kind = "choice", options = options, get = get, set = set }
end

local function PickerRow(name, options, image_path, grid, get, set)
	local row = ChoiceRow(name, options, get, set)
	row.image_path = image_path
	row.grid = grid
	return row
end

local function NumberRow(name, minimum, maximum, unit, get, set)
	return { name = name, kind = "number", min = minimum, max = maximum, unit = unit, get = get, set = set }
end

local function ActionRow(name, activate)
	return { name = name, kind = "action", activate = activate }
end


local Editor = {
	focus_row = 1,
	is_editing = false,
	value_before_edit = nil,
	active_picker_row = nil,
	row_actors = {},
	avatar_sprite = nil,
	skin_sprite = nil,
}

local Rows = {
	PickerRow("avatar_id", avatar_options, avatar_image_path,
		{ columns = 6, visible_rows = 4, cell_width = 100, cell_height = 100, image_crop = ProfileUI.AvatarFrameCrop },
		function() return find_file_index(avatar_options, profile:GetAvatarFile()) end,
		function(index) profile:SetAvatarFile(avatar_options[index].setting) end),

	PickerRow("skin_id", skin_options, ProfileUI.SkinPath,
		{ columns = 3, visible_rows = 6, cell_width = 240, cell_height = 48 },
		function() return find_file_index(skin_options, profile:GetSkinUsbFile()) end,
		function(index) profile:SetSkinUsbFile(skin_options[index].setting) end),

	ChoiceRow("color_id", color_options,
		function() return (ProfileUI.FindTitleColor(profile:GetColorTitle())) end,
		function(index) profile:SetColorTitle(color_options[index].setting) end),

	ChoiceRow("gender", gender_options,
		function() return profile:GetIsMale() and 1 or 2 end,
		function(index) profile:SetIsMale(index == 1) end),

	NumberRow("weight", 0, MAX_WEIGHT, " " .. text("WeightUnit", "lbs"),
		function() return profile:GetWeightPounds() end,
		function(value) profile:SetWeightPounds(value) end),

	ActionRow("title", function() GAMESTATE:ShowCustomTitlePrompt() end),

	ActionRow("exit", function() Editor.save_and_exit() end),
}


function Editor.value_text(row)
	if row.kind == "choice" then
		local option = row.options[row.get()]
		return option and option.text or text("NoneAvailable", "None available")
	elseif row.kind == "number" then
		return tostring(row.get()) .. row.unit
	elseif row.name == "title" then
		return profile:GetCustomTitle()
	end
	return ""
end

function Editor.can_change(row)
	if row.kind == "number" then
		return true
	end
	return row.kind == "choice" and #row.options > 1
end

function Editor.refresh_previews()
	local avatar_path = ProfileUI.AvatarPath(profile)
	Editor.avatar_sprite:visible(avatar_path ~= nil)
	if avatar_path then
		local size = preview_layout.avatar_size - preview_layout.avatar_inset
		ProfileUI.LoadImage(Editor.avatar_sprite, avatar_path, size, size, ProfileUI.AvatarFrameCrop)
	end

	local skin_path = ProfileUI.SkinPath(profile:GetSkinUsbFile())
	Editor.skin_sprite:visible(skin_path ~= nil)
	if skin_path then
		local width = preview_layout.skin_width - preview_layout.skin_inset
		local height = preview_layout.skin_height - preview_layout.skin_inset
		Editor.skin_sprite:Load(skin_path):scaletoclipped(width, height)
	end
end

function Editor.refresh_row(index)
	local row = Rows[index]
	local parts = Editor.row_actors[index]:GetChildren()
	local is_focused = index == Editor.focus_row

	parts.Highlight:stoptweening():linear(0.08):diffusealpha(is_focused and 1 or 0)
	parts.EditBorder:visible(is_focused and Editor.is_editing)
	parts.Label:diffuse(is_focused and Colors.Text or Colors.TextDim)

	if parts.Value then
		parts.Value:settext(Editor.value_text(row))
	end

	if parts.Previous then
		local show_arrows = is_focused and Editor.can_change(row)
		parts.Previous:visible(show_arrows)
		parts.Next:visible(show_arrows)
	end
end

function Editor.refresh_all()
	for index = 1, #Rows do
		Editor.refresh_row(index)
	end
	Editor.refresh_previews()
end

function Editor.show_new_value(index)
	ProfileUI.PlaySound("value")
	Editor.refresh_row(index)
	Editor.refresh_previews()
end

function Editor.change_value(index, step)
	local row = Rows[index]
	if not Editor.can_change(row) then return end

	if row.kind == "number" then
		local new_value = clamp(row.get() + step, row.min, row.max)
		if new_value == row.get() then return end
		row.set(new_value)
	else
		local option_count = #row.options
		local new_index = (row.get() - 1 + step) % option_count + 1
		row.set(new_index)
	end

	Editor.show_new_value(index)
end

function Editor.set_focus(index)
	if index < 1 or index > #Rows or index == Editor.focus_row then return end

	local previous_row = Editor.focus_row
	Editor.focus_row = index
	Editor.is_editing = false

	ProfileUI.PlaySound("value")
	Editor.refresh_row(previous_row)
	Editor.refresh_row(index)
end


function Editor.start_edit()
	local row = Rows[Editor.focus_row]
	if not Editor.can_change(row) then return end

	Editor.is_editing = true
	Editor.value_before_edit = row.get()
	ProfileUI.PlaySound("start")
	Editor.refresh_row(Editor.focus_row)
end

function Editor.finish_edit(keep_value)
	local row = Rows[Editor.focus_row]
	if not keep_value and Editor.value_before_edit ~= nil then
		row.set(Editor.value_before_edit)
		Editor.refresh_previews()
	end

	Editor.is_editing = false
	Editor.value_before_edit = nil
	ProfileUI.PlaySound(keep_value and "start" or "cancel")
	Editor.refresh_row(Editor.focus_row)
end


function Editor.is_picker_open()
	return Editor.active_picker_row ~= nil
end

function Editor.active_picker()
	return Rows[Editor.active_picker_row].picker
end

function Editor.open_picker(index)
	local row = Rows[index]
	if #row.options == 0 then return end

	Editor.active_picker_row = index
	Editor.value_before_edit = row.get()
	ProfileUI.PlaySound("start")
	row.picker:Open(row.picker_items, row.get())
end

function Editor.close_picker(final_index)
	local index = Editor.active_picker_row
	Editor.active_picker_row = nil
	Editor.value_before_edit = nil
	if not index or not final_index then return end

	Rows[index].set(final_index)
	Editor.refresh_row(index)
	Editor.refresh_previews()
end

function Editor.preview_picker_choice(item_index)
	local index = Editor.active_picker_row
	if not index then return end

	Rows[index].set(item_index)
	Editor.refresh_row(index)
	Editor.refresh_previews()
end

function Editor.confirm_picker_choice(item_index)
	Editor.close_picker(item_index)
end

function Editor.cancel_picker()
	Editor.close_picker(Editor.value_before_edit)
end

function Editor.create_pickers()
	for _, row in ipairs(Rows) do
		if row.grid then
			row.picker = GridPicker.new{
				name = row.name .. "_picker",
				title = label(row.name, row.name),
				colors = Colors,
				columns = row.grid.columns,
				visible_rows = row.grid.visible_rows,
				cell_width = row.grid.cell_width,
				cell_height = row.grid.cell_height,
				image_crop = row.grid.image_crop,
				on_focus = Editor.preview_picker_choice,
				on_select = Editor.confirm_picker_choice,
				on_cancel = Editor.cancel_picker,
			}

			row.picker_items = {}
			for _, option in ipairs(row.options) do
				table.insert(row.picker_items, {
					image = row.image_path(option.setting),
					text = option.text,
				})
			end
		end
	end
end


function Editor.prompt_number(index)
	local row = Rows[index]
	local range_text = string.format(text("NumberRange", "Enter a value from %d to %d"), row.min, row.max)

	SCREENMAN:AddNewScreenToTop("ScreenTextEntry")
	SCREENMAN:GetTopScreen():Load{
		Question = label(row.name, row.name),
		InitialAnswer = tostring(row.get()),
		MaxInputLength = string.len(tostring(row.max)),
		InputType = "Numeric",
		Validate = function(answer)
			local number = tonumber(answer)
			if number and number >= row.min and number <= row.max then
				return true, ""
			end
			return false, range_text
		end,
		OnOK = function(answer)
			row.set(math.floor(tonumber(answer)))
			Editor.show_new_value(index)
		end,
	}
end

function Editor.activate_row(index)
	local row = Rows[index]

	if row.kind == "action" then
		ProfileUI.PlaySound("start")
		row.activate()
	elseif row.picker then
		Editor.open_picker(index)
	elseif row.kind == "number" then
		Editor.prompt_number(index)
	else
		Editor.start_edit()
	end
end

function Editor.click_row(index, clicked_on_value)
	local row = Rows[index]
	Editor.set_focus(index)

	if row.picker then
		Editor.open_picker(index)
	elseif row.kind == "number" then
		Editor.prompt_number(index)
	elseif row.kind == "action" or not clicked_on_value then
		Editor.activate_row(index)
	end
end

function Editor.save_and_exit()
	local screen = SCREENMAN:GetTopScreen()
	if screen:IsTransitioning() then return end

	PROFILEMAN:SaveLocalProfile(profile_id)
	ProfileUI.PlaySound("start")
	screen:StartTransitioningScreen("SM_GoToNextScreen")
end


function Editor.handle_edit_action(action)
	if action == "Left" or action == "Prev" or action == "Up" then
		Editor.change_value(Editor.focus_row, -1)
	elseif action == "Right" or action == "Next" or action == "Down" then
		Editor.change_value(Editor.focus_row, 1)
	elseif action == "Accept" then
		Editor.finish_edit(true)
	elseif action == "Back" then
		Editor.finish_edit(false)
	end
end

function Editor.handle_row_action(action)
	if action == "Up" or action == "Prev" then
		Editor.set_focus(Editor.focus_row - 1)
	elseif action == "Down" or action == "Next" then
		Editor.set_focus(Editor.focus_row + 1)
	elseif action == "Left" then
		Editor.change_value(Editor.focus_row, -1)
	elseif action == "Right" then
		Editor.change_value(Editor.focus_row, 1)
	elseif action == "Accept" then
		Editor.activate_row(Editor.focus_row)
	elseif action == "Back" then
		Editor.save_and_exit()
	end
end

local function handle_input(event)
	local action = ProfileUI.GetInputAction(event)
	if not action then return false end

	if Editor.is_picker_open() then
		Editor.active_picker():HandleAction(action)
	elseif Editor.is_editing then
		Editor.handle_edit_action(action)
	else
		Editor.handle_row_action(action)
	end
	return true
end


Editor.create_pickers()


local function ArrowActor(index, name, text, x, step)
	return Def.BitmapText{
		Name = name,
		Font = "Common Normal",
		Text = text,
		InitCommand = function(self)
			self:x(x):zoom(0.9):diffuse(Colors.Text):visible(false)
			self:mouse(true)
		end,
		MouseClickCommand = function(self, params)
			if params.Button ~= "Left" or Editor.is_picker_open() then return end
			Editor.set_focus(index)
			Editor.change_value(index, step)
		end,
	}
end

local function ValueActor()
	return Def.BitmapText{
		Name = "Value",
		Font = "Common Normal",
		InitCommand = function(self)
			self:x(rows_layout.value_x):zoom(rows_layout.text_zoom):diffuse(Colors.Text)
			self:maxwidth((rows_layout.value_width - 60) / rows_layout.text_zoom)
		end,
	}
end

local function RowActor(index)
	local row = Rows[index]

	local frame = Def.ActorFrame{
		Name = "Row" .. index,
		InitCommand = function(self)
			Editor.row_actors[index] = self
			self:y(-Layout.window.height / 2 + rows_layout.first_offset + (index - 1) * rows_layout.spacing)
			self:mouse(true)
		end,
		MouseEnterCommand = function(self)
			if Editor.is_editing or Editor.is_picker_open() then return end
			Editor.set_focus(index)
		end,
		MouseClickCommand = function(self, params)
			if params.Button ~= "Left" or Editor.is_picker_open() then return end

			local parts = self:GetChildren()
			local clicked_on_arrow = parts.Previous and (parts.Previous:IsOver() or parts.Next:IsOver())
			if clicked_on_arrow then return end

			local cursor_x = self:GetLocalMousePos()
			local clicked_on_value = cursor_x ~= nil and cursor_x > rows_layout.value_left
			Editor.click_row(index, clicked_on_value)
		end,
		MouseWheelCommand = function(self, params)
			if Editor.is_picker_open() then return end
			Editor.set_focus(index)
			Editor.change_value(index, -params.Direction)
		end,

		Def.ActorFrame{
			Name = "HitArea",
			InitCommand = function(self)
				self:x(rows_layout.highlight_center)
				self:setsize(rows_layout.highlight_width, rows_layout.spacing)
			end,
		},
		Def.RoundedQuad{
			Name = "Highlight",
			InitCommand = function(self)
				self:x(rows_layout.highlight_center)
				self:setsize(rows_layout.highlight_width, rows_layout.spacing - 8)
				self:radius(rows_layout.radius)
				self:diffuse(Colors.Focus):diffusealpha(0)
			end,
		},
		Def.RoundedQuad{
			Name = "EditBorder",
			InitCommand = function(self)
				self:x(rows_layout.value_x)
				self:setsize(rows_layout.value_width + 4, rows_layout.spacing - 12)
				self:radius(rows_layout.radius):outline(2)
				self:diffuse(Colors.Accent):visible(false)
			end,
		},
		Def.BitmapText{
			Name = "Label",
			Font = "Common Normal",
			Text = label(row.name, row.name),
			InitCommand = function(self)
				self:x(rows_layout.label_x):horizalign(left):zoom(rows_layout.text_zoom)
			end,
		},
	}

	if row.name ~= "exit" then
		table.insert(frame, ValueActor())
	end

	if row.kind == "choice" or row.kind == "number" then
		table.insert(frame, ArrowActor(index, "Previous", "<", rows_layout.value_left + rows_layout.arrow_margin, -1))
		table.insert(frame, ArrowActor(index, "Next", ">", rows_layout.value_right - rows_layout.arrow_margin, 1))
	end

	return frame
end

local function RowsActor()
	local rows = Def.ActorFrame{ Name = "Rows" }
	for index = 1, #Rows do
		table.insert(rows, RowActor(index))
	end
	return rows
end

local function FramedImageActor(name, y, width, height, radius, inset, on_init)
	local border = preview_layout.border

	return Def.ActorFrame{
		Name = name,
		InitCommand = function(self)
			self:y(y)
		end,

		Def.RoundedQuad{
			Name = "Back",
			InitCommand = function(self)
				self:setsize(width, height):radius(radius):diffuse(Colors.Card)
			end,
		},
		Def.RoundedMask{
			Name = "Mask",
			InitCommand = function(self)
				self:setsize(width - inset, height - inset)
				self:radius(math.max(0, radius - inset / 2))
			end,
		},
		Def.Sprite{
			Name = "Image",
			InitCommand = function(self)
				self:ztestmode("ZTestMode_WriteOnPass")
				on_init(self)
			end,
		},
		Def.RoundedQuad{
			Name = "Edge",
			InitCommand = function(self)
				self:setsize(width - inset + 2, height - inset + 2)
				self:radius(math.max(0, radius - inset / 2) + 1)
				self:outline(ProfileUI.ImageEdgeSoftness)
				self:diffuse(Colors.Card)
			end,
		},
		Def.RoundedQuad{
			Name = "Border",
			InitCommand = function(self)
				self:setsize(width + border, height + border)
				self:radius(radius + border / 2):outline(3)
				self:diffuse(Colors.Accent):diffusealpha(0.6)
			end,
		},
	}
end

local function PreviewActor()
	local preview = preview_layout

	return Def.ActorFrame{
		Name = "Preview",
		InitCommand = function(self)
			self:xy(-Layout.window.width / 2 + preview.x_offset, preview.y)
		end,

		FramedImageActor("Avatar", 0,
			preview.avatar_size, preview.avatar_size, preview.avatar_radius, preview.avatar_inset,
			function(sprite) Editor.avatar_sprite = sprite end),

		FramedImageActor("Skin", preview.skin_y,
			preview.skin_width, preview.skin_height, preview.skin_radius, preview.skin_inset,
			function(sprite) Editor.skin_sprite = sprite end),
	}
end

local function WindowActor()
	local window = Layout.window
	local top = -window.height / 2

	return Def.ActorFrame{
		Name = "Window",

		Def.RoundedQuad{
			InitCommand = function(self)
				self:setsize(window.width, window.height):radius(window.radius)
				self:diffuse(Colors.Window)
			end,
		},
		Def.RoundedQuad{
			InitCommand = function(self)
				self:setsize(window.width, window.height):radius(window.radius):outline(1)
				self:diffuse(Colors.WindowBorder)
			end,
		},
		Def.BitmapText{
			Font = "Common Normal",
			Text = label("HeaderText", "Edit Profile"),
			InitCommand = function(self)
				self:xy(-window.width / 2 + 40, top + window.title_offset)
				self:horizalign(left):zoom(1.1):diffuse(Colors.Text)
			end,
		},
		Def.BitmapText{
			Font = "Common Normal",
			InitCommand = function(self)
				self:xy(window.width / 2 - 40, top + window.title_offset)
				self:horizalign(right):zoom(0.7):diffuse(Colors.TextDim)
				local level_text = string.format(text("Level", "Lv. %d"), profile:GetUserLevel())
				self:settext(profile:GetDisplayName() .. "   " .. level_text)
			end,
		},
		Def.Quad{
			InitCommand = function(self)
				self:y(top + window.separator_offset)
				self:zoomto(window.width - 80, 1):diffuse(Colors.Line)
			end,
		},
	}
end

local function PickersActor()
	local pickers = Def.ActorFrame{ Name = "Pickers" }
	for _, row in ipairs(Rows) do
		if row.picker then
			table.insert(pickers, row.picker:Actor())
		end
	end
	return pickers
end


return Def.ActorFrame{

	InitCommand = function(self)
		self:Center()
	end,
	OnCommand = function(self)
		SCREENMAN:GetTopScreen():AddInputCallback(handle_input)
		Editor.refresh_all()
		self:diffusealpha(0):zoom(0.96):decelerate(0.2):diffusealpha(1):zoom(1)
	end,
	OffCommand = function(self)
		self:accelerate(0.15):diffusealpha(0)
	end,
	CustomTitleEditMessageCommand = function(self, params)
		profile:SetCustomTitle(string.upper(params.Title or ""))
		for index, row in ipairs(Rows) do
			if row.name == "title" then
				Editor.refresh_row(index)
			end
		end
	end,

	
	WindowActor(),
	PreviewActor(),
	RowsActor(),
	PickersActor(),
}
