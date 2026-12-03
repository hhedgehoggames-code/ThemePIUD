local ProfileUI = dofile(THEME:GetPathB("", "ProfileUI"))
local Colors = ProfileUI.Colors

local SOURCE_SONG_FOLDER = "SongFolder"
local SOURCE_SONG_MOVIES = "SongMovies"
local SOURCE_SONG_MOVIES_ALTERNATIVE = "SongMoviesAlternative"

local Layout = {
	window = {
		width = 920,
		max_height = 620,
		corner_radius = 16,
		side_margin = 40,
	},
	header = {
		height = 124,
		title_y = 40,
		title_zoom = 1.1,
		subtitle_y = 66,
		subtitle_zoom = 0.6,
		separator_y = 88,
	},
	footer = {
		height = 110,
		note_from_bottom = 72,
		note_zoom = 0.55,
		hint_from_bottom = 28,
		hint_zoom = 0.6,
	},
	row = {
		width = 840,
		min_height = 34,
		max_height = 52,
		corner_radius = 8,
		text_zoom = 0.75,
		number_x = -400,
		name_x = -370,
		description_x = 400,
		description_zoom = 0.55,
		description_max_width = 420,
		held_zoom = 1.05,
	},
}


local function get_text(key, fallback)
	if THEME:HasString("ScreenBGASearchOrder", key) then
		return THEME:GetString("ScreenBGASearchOrder", key)
	end
	return fallback
end

local function clamp(value, minimum, maximum)
	return math.max(minimum, math.min(value, maximum))
end

local function copy_list(list)
	local copy = {}
	for index, value in ipairs(list) do
		copy[index] = value
	end
	return copy
end

local function find_index(list, wanted_value)
	for index, value in ipairs(list) do
		if value == wanted_value then
			return index
		end
	end
	return 1
end


local function get_source_name(source)
	if source == SOURCE_SONG_FOLDER
		or source == SOURCE_SONG_MOVIES
		or source == SOURCE_SONG_MOVIES_ALTERNATIVE then
		return get_text(source, source)
	end
	return get_text("SongMoviesPath", "SongMoviesPath")
end

local function get_source_folder(source)
	if source == SOURCE_SONG_MOVIES then
		return "SongMovies/"
	end
	if source == SOURCE_SONG_MOVIES_ALTERNATIVE then
		return "SongMovies/Alternative/"
	end
	return source .. "/"
end

local function get_source_description(source)
	if source == SOURCE_SONG_FOLDER then
		return get_text("SongFolderDetail", "Songs/<Group>/<Song>/")
	end

	local folder = get_source_folder(source)
	local description_format = get_text("FolderDetail", "%s<Group>/  then  %s")
	return string.format(description_format, folder, folder)
end


local Menu = {
	sources = GetBGASearchOrder(),
	sources_before_holding = nil,
	focused_row = 1,
	is_holding_row = false,
	is_dragging_with_mouse = false,
	row_actors = {},
}

local row_count = #Menu.sources


local function calculate_row_height()
	local space_for_rows = Layout.window.max_height - Layout.header.height - Layout.footer.height
	local height_per_row = math.floor(space_for_rows / row_count)
	return clamp(height_per_row, Layout.row.min_height, Layout.row.max_height)
end

local row_height = calculate_row_height()
local window_height = Layout.header.height + row_count * row_height + Layout.footer.height
local window_top = -window_height / 2
local window_bottom = window_height / 2
local window_left = -Layout.window.width / 2
local content_left = window_left + Layout.window.side_margin
local content_width = Layout.window.width - Layout.window.side_margin * 2
local first_row_y = window_top + Layout.header.height + row_height / 2

local function get_row_y(row)
	return first_row_y + (row - 1) * row_height
end

local function get_row_under_cursor(cursor_y)
	local distance_from_first_row = cursor_y - first_row_y
	local row = math.floor(distance_from_first_row / row_height + 0.5) + 1
	return clamp(row, 1, row_count)
end


local function get_row_colors(is_focused, is_held)
	if is_held then
		return {
			background = Colors.Selected,
			name = Colors.SelectedText,
			details = Colors.SelectedText,
		}
	end

	if is_focused then
		return {
			background = Colors.Focus,
			name = Colors.Text,
			details = Colors.TextDim,
		}
	end

	return {
		background = Colors.Focus,
		name = Colors.TextDim,
		details = Colors.TextDim,
	}
end

local function refresh_row(row)
	local row_actor = Menu.row_actors[row]
	local parts = row_actor:GetChildren()
	local source = Menu.sources[row]
	local is_focused = row == Menu.focused_row
	local is_held = is_focused and Menu.is_holding_row
	local colors = get_row_colors(is_focused, is_held)

	local background_alpha = 0
	if is_focused then
		background_alpha = 1
	end

	local row_zoom = 1
	local row_marker = tostring(row)
	if is_held then
		row_zoom = Layout.row.held_zoom
		row_marker = ">"
	end

	row_actor:stoptweening():decelerate(0.1):zoom(row_zoom)

	parts.Background:stoptweening():linear(0.08)
	parts.Background:diffuse(colors.background):diffusealpha(background_alpha)
	parts.Number:settext(row_marker):diffuse(colors.details)
	parts.Name:settext(get_source_name(source)):diffuse(colors.name)
	parts.Description:settext(get_source_description(source)):diffuse(colors.details)
end

local function refresh_all_rows()
	for row = 1, row_count do
		refresh_row(row)
	end
end


local function focus_row(row)
	local is_outside_list = row < 1 or row > row_count
	if is_outside_list or row == Menu.focused_row then
		return
	end

	local previous_row = Menu.focused_row
	Menu.focused_row = row
	ProfileUI.PlaySound("value")
	refresh_row(previous_row)
	refresh_row(row)
end

local function hold_focused_row()
	Menu.is_holding_row = true
	Menu.sources_before_holding = copy_list(Menu.sources)
	ProfileUI.PlaySound("start")
	refresh_row(Menu.focused_row)
end

local function move_held_row_to(new_row)
	new_row = clamp(new_row, 1, row_count)
	if new_row == Menu.focused_row then
		return
	end

	local held_source = table.remove(Menu.sources, Menu.focused_row)
	table.insert(Menu.sources, new_row, held_source)
	Menu.focused_row = new_row
	ProfileUI.PlaySound("value")
	refresh_all_rows()
end

local function stop_holding_row()
	Menu.is_holding_row = false
	Menu.is_dragging_with_mouse = false
	Menu.sources_before_holding = nil
end

local function drop_held_row()
	stop_holding_row()
	ProfileUI.PlaySound("start")
	refresh_row(Menu.focused_row)
end

local function cancel_held_row()
	local held_source = Menu.sources[Menu.focused_row]
	Menu.sources = Menu.sources_before_holding
	Menu.focused_row = find_index(Menu.sources, held_source)

	stop_holding_row()
	ProfileUI.PlaySound("cancel")
	refresh_all_rows()
end

local function save_and_exit()
	local screen = SCREENMAN:GetTopScreen()
	if screen:IsTransitioning() then
		return
	end

	SetBGASearchOrder(Menu.sources)
	PREFSMAN:SavePreferences()
	ProfileUI.PlaySound("start")
	screen:StartTransitioningScreen("SM_GoToNextScreen")
end


local function is_move_up(action)
	return action == "Up" or action == "Prev" or action == "Left"
end

local function is_move_down(action)
	return action == "Down" or action == "Next" or action == "Right"
end

local function handle_action_while_holding(action)
	if is_move_up(action) then
		move_held_row_to(Menu.focused_row - 1)
	elseif is_move_down(action) then
		move_held_row_to(Menu.focused_row + 1)
	elseif action == "Accept" then
		drop_held_row()
	elseif action == "Back" then
		cancel_held_row()
	end
end

local function handle_action_while_browsing(action)
	if is_move_up(action) then
		focus_row(Menu.focused_row - 1)
	elseif is_move_down(action) then
		focus_row(Menu.focused_row + 1)
	elseif action == "Accept" then
		hold_focused_row()
	elseif action == "Back" then
		save_and_exit()
	end
end

local function handle_input(event)
	local action = ProfileUI.GetInputAction(event)
	if not action then
		return false
	end

	if Menu.is_dragging_with_mouse then
		return true
	end

	if Menu.is_holding_row then
		handle_action_while_holding(action)
	else
		handle_action_while_browsing(action)
	end
	return true
end


local function on_mouse_press(row)
	if Menu.is_holding_row then
		drop_held_row()
		return
	end

	focus_row(row)
	hold_focused_row()
	Menu.is_dragging_with_mouse = true
end

local function on_mouse_release()
	if Menu.is_dragging_with_mouse then
		drop_held_row()
	end
end

local function follow_mouse_while_dragging(rows_frame)
	if not Menu.is_dragging_with_mouse then
		return
	end

	local _, cursor_y = rows_frame:GetLocalMousePos()
	if cursor_y then
		move_held_row_to(get_row_under_cursor(cursor_y))
	end
end


local function RowActor(row)
	return Def.ActorFrame{
		Name = "Row" .. row,
		InitCommand = function(self)
			Menu.row_actors[row] = self
			self:y(get_row_y(row))
			self:mouse(true)
		end,
		MouseEnterCommand = function(self)
			if not Menu.is_holding_row then
				focus_row(row)
			end
		end,
		MouseClickCommand = function(self, params)
			if params.Button == "Left" then
				on_mouse_press(row)
			end
		end,
		MouseReleaseCommand = function(self, params)
			if params.Button == "Left" then
				on_mouse_release()
			end
		end,

		Def.ActorFrame{
			Name = "HitArea",
			InitCommand = function(self)
				self:setsize(Layout.row.width, row_height)
			end,
		},
		Def.RoundedQuad{
			Name = "Background",
			InitCommand = function(self)
				self:setsize(Layout.row.width, row_height - 8)
				self:radius(Layout.row.corner_radius)
				self:diffusealpha(0)
			end,
		},
		Def.BitmapText{
			Name = "Number",
			Font = "Common Normal",
			InitCommand = function(self)
				self:x(Layout.row.number_x)
				self:zoom(Layout.row.text_zoom)
			end,
		},
		Def.BitmapText{
			Name = "Name",
			Font = "Common Normal",
			InitCommand = function(self)
				self:x(Layout.row.name_x)
				self:horizalign(left)
				self:zoom(Layout.row.text_zoom)
			end,
		},
		Def.BitmapText{
			Name = "Description",
			Font = "Common Normal",
			InitCommand = function(self)
				self:x(Layout.row.description_x)
				self:horizalign(right)
				self:zoom(Layout.row.description_zoom)
				self:maxwidth(Layout.row.description_max_width / Layout.row.description_zoom)
			end,
		},
	}
end

local function RowsActor()
	local rows_frame = Def.ActorFrame{
		Name = "Rows",
		InitCommand = function(self)
			self:SetUpdateFunction(follow_mouse_while_dragging)
		end,
	}

	for row = 1, row_count do
		table.insert(rows_frame, RowActor(row))
	end
	return rows_frame
end

local function WindowActor()
	return Def.ActorFrame{
		Name = "Window",

		Def.RoundedQuad{
			Name = "Background",
			InitCommand = function(self)
				self:setsize(Layout.window.width, window_height)
				self:radius(Layout.window.corner_radius)
				self:diffuse(Colors.Window)
			end,
		},
		Def.RoundedQuad{
			Name = "Border",
			InitCommand = function(self)
				self:setsize(Layout.window.width, window_height)
				self:radius(Layout.window.corner_radius)
				self:outline(1)
				self:diffuse(Colors.WindowBorder)
			end,
		},
		Def.BitmapText{
			Name = "Title",
			Font = "Common Normal",
			Text = get_text("HeaderText", "BGA Search Order"),
			InitCommand = function(self)
				self:xy(content_left, window_top + Layout.header.title_y)
				self:horizalign(left)
				self:zoom(Layout.header.title_zoom)
				self:diffuse(Colors.Text)
			end,
		},
		Def.BitmapText{
			Name = "Subtitle",
			Font = "Common Normal",
			Text = get_text("Subtitle", "Folders higher in the list are searched first."),
			InitCommand = function(self)
				self:xy(content_left, window_top + Layout.header.subtitle_y)
				self:horizalign(left)
				self:zoom(Layout.header.subtitle_zoom)
				self:diffuse(Colors.TextDim)
			end,
		},
		Def.Quad{
			Name = "Separator",
			InitCommand = function(self)
				self:y(window_top + Layout.header.separator_y)
				self:zoomto(content_width, 1)
				self:diffuse(Colors.Line)
			end,
		},
		Def.BitmapText{
			Name = "Note",
			Font = "Common Normal",
			Text = get_text("FixedNote", "Global BGAnimations and NOBGA are searched right before the first SongMovies folder. RandomMovies is always last."),
			InitCommand = function(self)
				self:xy(content_left, window_bottom - Layout.footer.note_from_bottom)
				self:horizalign(left)
				self:zoom(Layout.footer.note_zoom)
				self:wrapwidthpixels(content_width / Layout.footer.note_zoom)
				self:diffuse(Colors.TextDim)
			end,
		},
		Def.BitmapText{
			Name = "Hint",
			Font = "Common Normal",
			Text = get_text("Hint", "Select a folder and move it to change the reading order"),
			InitCommand = function(self)
				self:y(window_bottom - Layout.footer.hint_from_bottom)
				self:zoom(Layout.footer.hint_zoom)
				self:maxwidth(content_width / Layout.footer.hint_zoom)
				self:diffuse(Colors.Text)
			end,
		},
	}
end


return Def.ActorFrame{
	InitCommand = function(self)
		self:Center()
	end,
	OnCommand = function(self)
		SCREENMAN:GetTopScreen():AddInputCallback(handle_input)
		refresh_all_rows()
		self:diffusealpha(0):zoom(0.96)
		self:decelerate(0.2):diffusealpha(1):zoom(1)
	end,
	OffCommand = function(self)
		self:accelerate(0.15):diffusealpha(0)
	end,

	WindowActor(),
	RowsActor(),
}
