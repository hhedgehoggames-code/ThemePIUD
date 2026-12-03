local ProfileUI = dofile(THEME:GetPathB("", "ProfileUI"))
local Colors = ProfileUI.Colors

local Layout = {
	window = {
		radius = 16,
		title_offset = 40,
		separator_offset = 70,
		content_offset = 100,
		bottom_padding = 20,
	},
	card = {
		size = 112,
		gap = 44,
		radius = 12,
		avatar_inset = 10,
		label_space = 74,
		columns = 5,
		visible_rows = 2,
	},
	menu = {
		width = 680,
		visible_actions = 8,
		action_height = 42,
		action_text_zoom = 1.0,
		header_height = 56,
		footer_height = 14,
		scrollbar_width = 4,
		drag_threshold = 6,
		wheel_step = 2,
		drag_speed = 1.5,
	},
}

Layout.card.row_height = Layout.card.size + Layout.card.label_space
Layout.card.slot_count = Layout.card.columns * Layout.card.visible_rows
Layout.window.width = Layout.card.columns * (Layout.card.size + Layout.card.gap) + Layout.card.gap
Layout.window.height = Layout.window.content_offset + Layout.card.visible_rows * Layout.card.row_height + Layout.window.bottom_padding

local ProfileScreen = nil

local Grid = {
	items = {},
	focus_index = 1,
	first_row = 0,
	card_actors = {},
}

local Menu = {
	is_open = false,
	profile_id = nil,
	actions = {},
	focus_index = 1,
	first_index = 0,
	frame = nil,
	title = nil,
	row_actors = {},
	drag = {
		pressed_slot = nil,
		start_y = 0,
		start_first_index = 0,
		is_dragging = false,
	},
}

local function clamp(value, minimum, maximum)
	return math.max(minimum, math.min(value, maximum))
end


function Grid.item_count()
	return #Grid.items
end

function Grid.row_count()
	return math.ceil(Grid.item_count() / Layout.card.columns)
end

function Grid.last_first_row()
	return math.max(0, Grid.row_count() - Layout.card.visible_rows)
end

function Grid.item_index_for_slot(slot)
	return Grid.first_row * Layout.card.columns + slot
end

function Grid.slot_position(slot)
	local column = (slot - 1) % Layout.card.columns
	local row = math.floor((slot - 1) / Layout.card.columns)
	local left = -Layout.window.width / 2 + Layout.card.gap + Layout.card.size / 2
	local top = -Layout.window.height / 2 + Layout.window.content_offset + Layout.card.size / 2
	return left + column * (Layout.card.size + Layout.card.gap), top + row * Layout.card.row_height
end

function Grid.load_items()
	Grid.items = {}
	for _, profile_id in ipairs(ProfileScreen:GetProfileIDs()) do
		table.insert(Grid.items, { kind = "profile", id = profile_id })
	end
	if ProfileScreen:CanCreateProfile() then
		table.insert(Grid.items, { kind = "add" })
	end

	Grid.focus_index = 1
	local selected_id = ProfileScreen:GetSelectedProfileID()
	for index, item in ipairs(Grid.items) do
		if item.kind == "profile" and item.id == selected_id then
			Grid.focus_index = index
		end
	end
end

function Grid.keep_focus_visible()
	local focus_row = math.floor((Grid.focus_index - 1) / Layout.card.columns)
	if focus_row < Grid.first_row then
		Grid.first_row = focus_row
	elseif focus_row >= Grid.first_row + Layout.card.visible_rows then
		Grid.first_row = focus_row - Layout.card.visible_rows + 1
	end
	Grid.first_row = clamp(Grid.first_row, 0, Grid.last_first_row())
end

function Grid.status_text(profile_id)
	local profile = ProfileScreen:GetProfile(profile_id)
	if not profile or profile:GetSaninetKey() == "" then
		return ""
	end
	if profile:GetSaninetPlayerType() == "SaniNetPlayerType_Arcade" then
		return ProfileUI.Text("StatusArcade", "SaniNet · Arcade")
	end
	return ProfileUI.Text("StatusKeyboard", "SaniNet · Keyboard")
end

function Grid.badge_text(profile_id)
	local player = ProfileScreen:GetDefaultPlayer(profile_id)
	if player == PLAYER_1 then return "P1" end
	if player == PLAYER_2 then return "P2" end
	return nil
end

function Grid.show_add_card(parts, is_focused)
	parts.Back:diffuse(Colors.Card):diffusealpha(0.35)
	parts.Avatar:visible(false)
	parts.AvatarEdge:visible(false)
	parts.Initial:settext("+"):diffuse(Colors.TextDim)
	parts.Name:settext(ProfileUI.Text("AddProfile", "Add Profile"))
	parts.Name:diffuse(is_focused and Colors.Text or Colors.TextDim)
	parts.Status:settext("")
	parts.Badge:visible(false)
end

function Grid.show_profile_card(parts, profile_id, is_focused)
	local profile = ProfileScreen:GetProfile(profile_id)
	local _, title_color = ProfileUI.FindTitleColor(profile:GetColorTitle())
	local avatar_path = ProfileUI.AvatarPath(profile)
	local avatar_size = Layout.card.size - Layout.card.avatar_inset

	parts.Back:diffuse(title_color.color)
	parts.AvatarEdge:diffuse(title_color.color):visible(avatar_path ~= nil)

	parts.Avatar:visible(avatar_path ~= nil)
	if avatar_path then
		ProfileUI.LoadImage(parts.Avatar, avatar_path, avatar_size, avatar_size, ProfileUI.AvatarFrameCrop)
	end

	local initial = avatar_path and "" or ProfileUI.Initial(profile:GetDisplayName())
	parts.Initial:settext(initial):diffuse(color("0.08,0.06,0.12,1"))

	parts.Name:settext(profile:GetDisplayName())
	parts.Name:diffuse(is_focused and Colors.Text or Colors.TextDim)
	parts.Status:settext(Grid.status_text(profile_id))

	local badge = Grid.badge_text(profile_id)
	parts.Badge:visible(badge ~= nil)
	if badge then
		parts.Badge:GetChild("Label"):settext(badge)
	end
end

function Grid.refresh_card(slot)
	local card = Grid.card_actors[slot]
	local item_index = Grid.item_index_for_slot(slot)
	local item = Grid.items[item_index]

	card:visible(item ~= nil)
	if not item then return end

	local parts = card:GetChildren()
	local is_focused = item_index == Grid.focus_index and not Menu.is_open
	parts.Focus:stoptweening():linear(0.08):diffusealpha(is_focused and 1 or 0)

	if item.kind == "add" then
		Grid.show_add_card(parts, is_focused)
	else
		Grid.show_profile_card(parts, item.id, is_focused)
	end
end

function Grid.refresh()
	Grid.keep_focus_visible()
	for slot = 1, Layout.card.slot_count do
		Grid.refresh_card(slot)
	end
end

function Grid.set_focus(index)
	if index < 1 or index > Grid.item_count() or index == Grid.focus_index then
		return
	end
	Grid.focus_index = index

	local item = Grid.items[index]
	if item.kind == "profile" then
		ProfileScreen:SetSelectedProfileID(item.id)
	end
	ProfileUI.PlaySound("value")
	Grid.refresh()
end

function Grid.scroll(step)
	local target = clamp(Grid.first_row + step, 0, Grid.last_first_row())
	if target == Grid.first_row then return end
	Grid.first_row = target

	local first_visible = Grid.first_row * Layout.card.columns + 1
	local last_visible = math.min(Grid.item_count(), (Grid.first_row + Layout.card.visible_rows) * Layout.card.columns)
	Grid.focus_index = clamp(Grid.focus_index, first_visible, last_visible)
	Grid.refresh()
end

function Grid.activate(index)
	local item = Grid.items[index]
	if not item then return end

	if item.kind == "add" then
		ProfileUI.PlaySound("start")
		ProfileScreen:CreateProfile()
	else
		Menu.open(item.id)
	end
end

function Grid.handle_action(action)
	if action == "Left" or action == "Prev" then
		Grid.set_focus(Grid.focus_index - 1)
	elseif action == "Right" or action == "Next" then
		Grid.set_focus(Grid.focus_index + 1)
	elseif action == "Up" then
		Grid.set_focus(Grid.focus_index - Layout.card.columns)
	elseif action == "Down" then
		Grid.set_focus(math.min(Grid.focus_index + Layout.card.columns, Grid.item_count()))
	elseif action == "Accept" then
		Grid.activate(Grid.focus_index)
	elseif action == "Back" then
		ProfileScreen:Exit()
	end
end


function Menu.last_first_index()
	return math.max(0, #Menu.actions - Layout.menu.visible_actions)
end

function Menu.visible_action_count()
	return math.min(#Menu.actions, Layout.menu.visible_actions)
end

function Menu.panel_height()
	return Layout.menu.header_height + Menu.visible_action_count() * Layout.menu.action_height + Layout.menu.footer_height
end

function Menu.is_scrollable()
	return #Menu.actions > Layout.menu.visible_actions
end

function Menu.reset_drag()
	Menu.drag.pressed_slot = nil
	Menu.drag.is_dragging = false
end

function Menu.keep_focus_visible()
	if Menu.focus_index <= Menu.first_index then
		Menu.first_index = Menu.focus_index - 1
	elseif Menu.focus_index > Menu.first_index + Layout.menu.visible_actions then
		Menu.first_index = Menu.focus_index - Layout.menu.visible_actions
	end
	Menu.first_index = clamp(Menu.first_index, 0, Menu.last_first_index())
end

function Menu.refresh_scrollbar(panel_height)
	local track = Menu.frame:GetChild("ScrollTrack")
	local thumb = Menu.frame:GetChild("ScrollThumb")
	track:visible(Menu.is_scrollable())
	thumb:visible(Menu.is_scrollable())
	if not Menu.is_scrollable() then return end

	local track_height = Layout.menu.visible_actions * Layout.menu.action_height
	local track_top = -panel_height / 2 + Layout.menu.header_height
	local thumb_height = track_height * Layout.menu.visible_actions / #Menu.actions
	local thumb_travel = track_height - thumb_height
	local scroll_progress = Menu.first_index / Menu.last_first_index()
	local scrollbar_x = Layout.menu.width / 2 - 10

	track:xy(scrollbar_x, track_top + track_height / 2)
	track:setsize(Layout.menu.scrollbar_width, track_height)
	thumb:xy(scrollbar_x, track_top + thumb_height / 2 + thumb_travel * scroll_progress)
	thumb:setsize(Layout.menu.scrollbar_width, thumb_height)
end

function Menu.refresh_rows(panel_height)
	for slot = 1, Layout.menu.visible_actions do
		local row = Menu.row_actors[slot]
		local action_index = Menu.first_index + slot
		local action = Menu.actions[action_index]

		row:visible(action ~= nil)
		if action then
			row:y(-panel_height / 2 + Layout.menu.header_height + (slot - 0.5) * Layout.menu.action_height)
			row:GetChild("Label"):settext(action.Text)
			row:GetChild("Highlight"):diffusealpha(action_index == Menu.focus_index and 1 or 0)
		end
	end
end

function Menu.refresh()
	Menu.frame:visible(Menu.is_open)
	if not Menu.is_open then return end

	local profile = ProfileScreen:GetProfile(Menu.profile_id)
	Menu.title:settext(profile and profile:GetDisplayName() or "")

	local panel_height = Menu.panel_height()
	Menu.frame:GetChild("Panel"):setsize(Layout.menu.width, panel_height)
	Menu.frame:GetChild("PanelBorder"):setsize(Layout.menu.width, panel_height)
	Menu.title:y(-panel_height / 2 + 26)

	Menu.refresh_rows(panel_height)
	Menu.refresh_scrollbar(panel_height)
end

function Menu.open(profile_id)
	Menu.actions = ProfileScreen:GetActions(profile_id)
	if #Menu.actions == 0 then return end

	Menu.profile_id = profile_id
	Menu.focus_index = 1
	Menu.first_index = 0
	Menu.reset_drag()
	Menu.is_open = true

	ProfileUI.PlaySound("start")
	Grid.refresh()
	Menu.refresh()
end

function Menu.close()
	if not Menu.is_open then return end
	Menu.is_open = false
	Menu.reset_drag()
	Grid.refresh()
	Menu.refresh()
end

function Menu.run_action(action_index)
	local action = Menu.actions[action_index]
	if not action then return end

	local profile_id = Menu.profile_id
	Menu.close()
	ProfileUI.PlaySound("start")
	ProfileScreen:RunAction(profile_id, action.Name)
end

function Menu.move_focus(step)
	local target = Menu.focus_index + step
	if target < 1 or target > #Menu.actions then return end

	Menu.focus_index = target
	Menu.keep_focus_visible()
	ProfileUI.PlaySound("value")
	Menu.refresh()
end

function Menu.scroll(step)
	local target = clamp(Menu.first_index + step, 0, Menu.last_first_index())
	if target == Menu.first_index then return end

	Menu.first_index = target
	Menu.focus_index = clamp(Menu.focus_index, Menu.first_index + 1, Menu.first_index + Layout.menu.visible_actions)
	Menu.refresh()
end

function Menu.handle_action(action)
	if action == "Up" or action == "Prev" then
		Menu.move_focus(-1)
	elseif action == "Down" or action == "Next" then
		Menu.move_focus(1)
	elseif action == "Accept" then
		Menu.run_action(Menu.focus_index)
	elseif action == "Back" then
		Menu.close()
	end
end

function Menu.cursor_y()
	local _, cursor_y = Menu.frame:GetLocalMousePos()
	return cursor_y or Menu.drag.start_y
end

function Menu.start_drag(slot)
	Menu.drag.pressed_slot = slot
	Menu.drag.start_y = Menu.cursor_y()
	Menu.drag.start_first_index = Menu.first_index
	Menu.drag.is_dragging = false
end

function Menu.update_drag()
	if not Menu.drag.pressed_slot then return end

	local drag_distance = Menu.drag.start_y - Menu.cursor_y()
	if not Menu.drag.is_dragging and math.abs(drag_distance) < Layout.menu.drag_threshold then
		return
	end
	Menu.drag.is_dragging = true

	local rows_dragged = math.floor(drag_distance * Layout.menu.drag_speed / Layout.menu.action_height + 0.5)
	local target = clamp(Menu.drag.start_first_index + rows_dragged, 0, Menu.last_first_index())
	if target ~= Menu.first_index then
		Menu.first_index = target
		Menu.refresh()
	end
end

function Menu.finish_drag(slot, cursor_still_on_row)
	local was_simple_click = not Menu.drag.is_dragging and cursor_still_on_row
	Menu.reset_drag()
	if Menu.is_open and was_simple_click then
		Menu.run_action(Menu.first_index + slot)
	end
end


local function handle_input(event)
	local action = ProfileUI.GetInputAction(event)
	if not action then return false end

	if Menu.is_open then
		Menu.handle_action(action)
	else
		Grid.handle_action(action)
	end
	return true
end


local function CardActor(slot)
	local card = Layout.card

	return Def.ActorFrame{
		Name = "Card" .. slot,
		InitCommand = function(self)
			Grid.card_actors[slot] = self
			self:xy(Grid.slot_position(slot))
			self:mouse(true)
		end,
		MouseEnterCommand = function(self)
			if Menu.is_open then return end
			Grid.set_focus(Grid.item_index_for_slot(slot))
		end,
		MouseClickCommand = function(self, params)
			if Menu.is_open or params.Button ~= "Left" then return end
			local item_index = Grid.item_index_for_slot(slot)
			Grid.set_focus(item_index)
			Grid.activate(item_index)
		end,
		MouseWheelCommand = function(self, params)
			if Menu.is_open then return end
			Grid.scroll(params.Direction)
		end,

		Def.RoundedQuad{
			Name = "Focus",
			InitCommand = function(self)
				self:setsize(card.size + 12, card.size + 12):radius(card.radius + 4):outline(3)
				self:diffuse(Colors.Accent):diffusealpha(0)
			end,
		},
		Def.RoundedQuad{
			Name = "Back",
			InitCommand = function(self)
				self:setsize(card.size, card.size):radius(card.radius):diffuse(Colors.Card)
			end,
		},
		Def.RoundedMask{
			Name = "AvatarMask",
			InitCommand = function(self)
				self:setsize(card.size - card.avatar_inset, card.size - card.avatar_inset)
				self:radius(math.max(0, card.radius - card.avatar_inset / 2))
			end,
		},
		Def.Sprite{
			Name = "Avatar",
			InitCommand = function(self)
				self:ztestmode("ZTestMode_WriteOnPass"):visible(false)
			end,
		},
		Def.RoundedQuad{
			Name = "AvatarEdge",
			InitCommand = function(self)
				self:setsize(card.size - card.avatar_inset + 2, card.size - card.avatar_inset + 2)
				self:radius(math.max(0, card.radius - card.avatar_inset / 2) + 1)
				self:outline(ProfileUI.ImageEdgeSoftness):visible(false)
			end,
		},
		Def.BitmapText{
			Name = "Initial",
			Font = "Common Normal",
			InitCommand = function(self)
				self:zoom(2.4)
			end,
		},
		Def.BitmapText{
			Name = "Name",
			Font = "Common Normal",
			InitCommand = function(self)
				self:y(card.size / 2 + 20):zoom(0.8)
				self:maxwidth((card.size + card.gap - 8) / 0.8)
			end,
		},
		Def.BitmapText{
			Name = "Status",
			Font = "Common Normal",
			InitCommand = function(self)
				self:y(card.size / 2 + 42):zoom(0.5):diffuse(Colors.Accent)
			end,
		},
		Def.ActorFrame{
			Name = "Badge",
			InitCommand = function(self)
				self:xy(card.size / 2 - 18, -card.size / 2 + 14):visible(false)
			end,
			Def.RoundedQuad{
				InitCommand = function(self)
					self:setsize(34, 20):radius(6):diffuse(Colors.Popup)
				end,
			},
			Def.BitmapText{
				Name = "Label",
				Font = "Common Normal",
				InitCommand = function(self)
					self:zoom(0.55):diffuse(Colors.Text)
				end,
			},
		},
	}
end

local function CardsActor()
	local cards = Def.ActorFrame{ Name = "Cards" }
	for slot = 1, Layout.card.slot_count do
		table.insert(cards, CardActor(slot))
	end
	return cards
end

local function MenuRowActor(slot)
	local menu = Layout.menu

	return Def.ActorFrame{
		Name = "Action" .. slot,
		InitCommand = function(self)
			Menu.row_actors[slot] = self
			self:setsize(menu.width - 28, menu.action_height)
			self:visible(false)
			self:mouse(true)
		end,
		MouseEnterCommand = function(self)
			local action_index = Menu.first_index + slot
			if not Menu.is_open or Menu.drag.is_dragging or action_index == Menu.focus_index then return end
			Menu.focus_index = action_index
			Menu.refresh()
		end,
		MouseClickCommand = function(self, params)
			if not Menu.is_open or params.Button ~= "Left" then return end
			Menu.start_drag(slot)
		end,
		MouseReleaseCommand = function(self, params)
			if params.Button ~= "Left" or Menu.drag.pressed_slot ~= slot then return end
			Menu.finish_drag(slot, self:IsOver())
		end,

		Def.RoundedQuad{
			Name = "Highlight",
			InitCommand = function(self)
				self:setsize(menu.width - 28, menu.action_height - 6):radius(8)
				self:diffuse(Colors.Focus):diffusealpha(0)
			end,
		},
		Def.BitmapText{
			Name = "Label",
			Font = "Common Normal",
			InitCommand = function(self)
				self:x(-menu.width / 2 + 24):horizalign(left):zoom(menu.action_text_zoom):diffuse(Colors.Text)
				self:maxwidth((menu.width - 56) / menu.action_text_zoom)
			end,
		},
	}
end

local function MenuActor()
	local menu = Def.ActorFrame{
		Name = "Menu",
		InitCommand = function(self)
			Menu.frame = self
			self:visible(false)
			self:SetUpdateFunction(Menu.update_drag)
		end,

		Def.Quad{
			Name = "Dim",
			InitCommand = function(self)
				self:zoomto(SCREEN_WIDTH, SCREEN_HEIGHT):diffuse(Colors.Dim)
				self:mouse(true)
			end,
			MouseClickCommand = function(self, params)
				if not Menu.is_open then return end
				if params.Button ~= "Left" then return end
				local clicked_inside_panel = Menu.frame:GetChild("Panel"):IsOver()
				if clicked_inside_panel then return end
				Menu.close()
			end,
		},
		Def.RoundedQuad{
			Name = "Panel",
			InitCommand = function(self)
				self:radius(Layout.window.radius):diffuse(Colors.Popup)
				self:mouse(true)
			end,
			MouseWheelCommand = function(self, params)
				if Menu.is_open then
					Menu.scroll(params.Direction * Layout.menu.wheel_step)
				end
			end,
		},
		Def.RoundedQuad{
			Name = "PanelBorder",
			InitCommand = function(self)
				self:radius(Layout.window.radius):outline(1):diffuse(Colors.WindowBorder)
			end,
		},
		Def.RoundedQuad{
			Name = "ScrollTrack",
			InitCommand = function(self)
				self:radius(2):diffuse(Colors.Line):visible(false)
			end,
		},
		Def.RoundedQuad{
			Name = "ScrollThumb",
			InitCommand = function(self)
				self:radius(2):diffuse(Colors.Accent):visible(false)
			end,
		},
		Def.BitmapText{
			Name = "Title",
			Font = "Common Normal",
			InitCommand = function(self)
				Menu.title = self
				self:zoom(0.8):diffuse(Colors.Text)
			end,
		},
	}

	for slot = 1, Layout.menu.visible_actions do
		table.insert(menu, MenuRowActor(slot))
	end
	return menu
end

local function WindowActor()
	local window = Layout.window

	return Def.ActorFrame{
		Name = "Window",

		Def.RoundedQuad{
			InitCommand = function(self)
				self:setsize(window.width, window.height):radius(window.radius):diffuse(Colors.Window)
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
			Text = ProfileUI.Text("Title", "Manage Profiles"),
			InitCommand = function(self)
				self:y(-window.height / 2 + window.title_offset):zoom(1.1):diffuse(Colors.Text)
			end,
		},
		Def.Quad{
			InitCommand = function(self)
				self:y(-window.height / 2 + window.separator_offset)
				self:zoomto(window.width - Layout.card.gap * 2, 1):diffuse(Colors.Line)
			end,
		},
	}
end


return Def.ActorFrame{
	InitCommand = function(self)
		self:Center()
	end,
	OnCommand = function(self)
		ProfileScreen = SCREENMAN:GetTopScreen()
		ProfileScreen:AddInputCallback(handle_input)
		Grid.load_items()
		Grid.refresh()
		Menu.refresh()
		self:diffusealpha(0):zoom(0.96):decelerate(0.2):diffusealpha(1):zoom(1)
	end,
	OffCommand = function(self)
		self:accelerate(0.15):diffusealpha(0)
	end,
	ProfilesChangedMessageCommand = function(self)
		Grid.load_items()
		Grid.refresh()
		Menu.refresh()
	end,

	WindowActor(),
	CardsActor(),
	MenuActor(),
}
