GridPicker = {}
GridPicker.__index = GridPicker

local DEFAULT_COLORS = {
	Window = color("0.10,0.07,0.15,0.97"),
	WindowBorder = color("1,1,1,0.08"),
	Popup = color("0.12,0.09,0.18,0.98"),
	Card = color("0.16,0.12,0.24,1"),
	Accent = color("0.58,0.40,0.95,1"),
	Text = color("0.95,0.94,0.98,1"),
	TextDim = color("0.68,0.64,0.76,1"),
	Line = color("1,1,1,0.20"),
	Dim = color("0,0,0,0.55"),
}

local DEFAULT_OPTIONS = {
	name = "GridPicker",
	title = "",
	font = "Common Normal",
	colors = DEFAULT_COLORS,

	columns = 5,
	visible_rows = 3,
	cell_width = 110,
	cell_height = 110,
	cell_radius = 10,
	image_inset = 8,
	image_crop = 0,
	image_edge_softness = 2,
	gap = 14,
	padding = 24,
	header_height = 60,
	window_radius = 16,
	scrollbar_width = 4,
	drag_threshold = 6,

	on_focus = function() end,
	on_select = function() end,
	on_cancel = function() end,
}

local function clamp(value, minimum, maximum)
	return math.max(minimum, math.min(value, maximum))
end


function GridPicker.new(options)
	local picker = setmetatable({}, GridPicker)

	for key, default_value in pairs(DEFAULT_OPTIONS) do
		if options[key] ~= nil then
			picker[key] = options[key]
		else
			picker[key] = default_value
		end
	end

	picker.width = picker.columns * (picker.cell_width + picker.gap) - picker.gap + picker.padding * 2
	picker.height = picker.header_height + picker.visible_rows * (picker.cell_height + picker.gap) - picker.gap + picker.padding
	picker.image_width = picker.cell_width - picker.image_inset
	picker.image_height = picker.cell_height - picker.image_inset

	picker.items = {}
	picker.is_open = false
	picker.focus_index = 1
	picker.selected_index = nil
	picker.first_row = 0

	picker.frame = nil
	picker.cell_actors = {}
	picker.loaded_images = {}

	picker.drag = {
		pressed_slot = nil,
		start_y = 0,
		start_first_row = 0,
		is_dragging = false,
	}

	return picker
end


function GridPicker:IsOpen()
	return self.is_open
end

function GridPicker:Open(items, selected_index)
	self.items = items
	self.selected_index = selected_index
	self.focus_index = clamp(selected_index or 1, 1, math.max(1, #items))
	self.first_row = 0
	self.is_open = true

	self:reset_drag()
	self:keep_focus_visible()
	self:refresh()
end

function GridPicker:Close()
	self.is_open = false
	self:reset_drag()
	self:refresh()
end

function GridPicker:HandleAction(action)
	if not self.is_open then return false end

	if action == "Left" or action == "Prev" then
		self:set_focus(self.focus_index - 1)
	elseif action == "Right" or action == "Next" then
		self:set_focus(self.focus_index + 1)
	elseif action == "Up" then
		self:set_focus(self.focus_index - self.columns)
	elseif action == "Down" then
		self:set_focus(math.min(self.focus_index + self.columns, #self.items))
	elseif action == "Accept" then
		self:confirm()
	elseif action == "Back" then
		self:cancel()
	end
	return true
end


function GridPicker:slot_count()
	return self.columns * self.visible_rows
end

function GridPicker:row_count()
	return math.ceil(#self.items / self.columns)
end

function GridPicker:last_first_row()
	return math.max(0, self:row_count() - self.visible_rows)
end

function GridPicker:is_scrollable()
	return self:row_count() > self.visible_rows
end

function GridPicker:item_index_for_slot(slot)
	return self.first_row * self.columns + slot
end

function GridPicker:slot_position(slot)
	local column = (slot - 1) % self.columns
	local row = math.floor((slot - 1) / self.columns)

	local first_x = -self.width / 2 + self.padding + self.cell_width / 2
	local first_y = -self.height / 2 + self.header_height + self.cell_height / 2

	return first_x + column * (self.cell_width + self.gap),
		first_y + row * (self.cell_height + self.gap)
end


function GridPicker:keep_focus_visible()
	local focus_row = math.floor((self.focus_index - 1) / self.columns)

	if focus_row < self.first_row then
		self.first_row = focus_row
	elseif focus_row >= self.first_row + self.visible_rows then
		self.first_row = focus_row - self.visible_rows + 1
	end

	self.first_row = clamp(self.first_row, 0, self:last_first_row())
end

function GridPicker:set_focus(index)
	if index < 1 or index > #self.items or index == self.focus_index then return end

	self.focus_index = index
	self:keep_focus_visible()
	self:refresh()
	self.on_focus(index)
end

function GridPicker:scroll(step)
	local new_first_row = clamp(self.first_row + step, 0, self:last_first_row())
	if new_first_row == self.first_row then return end

	self.first_row = new_first_row
	self:refresh()
end

function GridPicker:confirm()
	local index = self.focus_index
	if not self.items[index] then return end

	self:Close()
	self.on_select(index)
end

function GridPicker:cancel()
	self:Close()
	self.on_cancel()
end


function GridPicker:refresh_cell(slot)
	local cell = self.cell_actors[slot]
	local item_index = self:item_index_for_slot(slot)
	local item = self.items[item_index]

	cell:visible(item ~= nil)
	if not item then return end

	local parts = cell:GetChildren()
	parts.Focus:diffusealpha(item_index == self.focus_index and 1 or 0)
	parts.Selected:visible(item_index == self.selected_index)

	local has_image = item.image ~= nil
	parts.Image:visible(has_image)
	parts.Label:settext(has_image and "" or (item.text or ""))

	if has_image and self.loaded_images[slot] ~= item.image then
		parts.Image:Load(item.image)
		if self.image_crop > 0 then
			local crop = self.image_crop
			parts.Image:SetCustomImageRect(crop, crop, 1 - crop, 1 - crop)
			parts.Image:zoomto(self.image_width, self.image_height)
		else
			parts.Image:scaletoclipped(self.image_width, self.image_height)
		end
		self.loaded_images[slot] = item.image
	end
end

function GridPicker:refresh_scrollbar()
	local track = self.frame:GetChild("ScrollTrack")
	local thumb = self.frame:GetChild("ScrollThumb")

	track:visible(self:is_scrollable())
	thumb:visible(self:is_scrollable())
	if not self:is_scrollable() then return end

	local track_height = self.height - self.header_height - self.padding
	local track_top = -self.height / 2 + self.header_height
	local thumb_height = track_height * self.visible_rows / self:row_count()
	local thumb_travel = track_height - thumb_height
	local scroll_progress = self.first_row / self:last_first_row()
	local scrollbar_x = self.width / 2 - self.padding / 2

	track:xy(scrollbar_x, track_top + track_height / 2)
	track:setsize(self.scrollbar_width, track_height)

	thumb:xy(scrollbar_x, track_top + thumb_height / 2 + thumb_travel * scroll_progress)
	thumb:setsize(self.scrollbar_width, thumb_height)
end

function GridPicker:refresh()
	self.frame:visible(self.is_open)
	if not self.is_open then return end

	for slot = 1, self:slot_count() do
		self:refresh_cell(slot)
	end
	self:refresh_scrollbar()
end


function GridPicker:reset_drag()
	self.drag.pressed_slot = nil
	self.drag.is_dragging = false
end

function GridPicker:cursor_y()
	local _, cursor_y = self.frame:GetLocalMousePos()
	return cursor_y or self.drag.start_y
end

function GridPicker:start_drag(slot)
	self.drag.pressed_slot = slot
	self.drag.start_y = self:cursor_y()
	self.drag.start_first_row = self.first_row
	self.drag.is_dragging = false
end

function GridPicker:update_drag()
	if not self.drag.pressed_slot then return end

	local drag_distance = self.drag.start_y - self:cursor_y()
	local barely_moved = math.abs(drag_distance) < self.drag_threshold
	if not self.drag.is_dragging and barely_moved then return end

	self.drag.is_dragging = true

	local rows_dragged = math.floor(drag_distance / (self.cell_height + self.gap) + 0.5)
	local new_first_row = clamp(self.drag.start_first_row + rows_dragged, 0, self:last_first_row())
	if new_first_row ~= self.first_row then
		self.first_row = new_first_row
		self:refresh()
	end
end

function GridPicker:finish_drag(slot, cursor_still_on_cell)
	local was_simple_click = not self.drag.is_dragging and cursor_still_on_cell
	self:reset_drag()

	if self.is_open and was_simple_click then
		self:set_focus(self:item_index_for_slot(slot))
		self:confirm()
	end
end


function GridPicker:CellActor(slot)
	local picker = self
	local colors = self.colors

	return Def.ActorFrame{
		Name = "Cell" .. slot,
		InitCommand = function(self)
			picker.cell_actors[slot] = self
			self:xy(picker:slot_position(slot))
			self:mouse(true)
		end,
		MouseEnterCommand = function(self)
			if not picker.is_open or picker.drag.is_dragging then return end
			picker:set_focus(picker:item_index_for_slot(slot))
		end,
		MouseClickCommand = function(self, params)
			if not picker.is_open or params.Button ~= "Left" then return end
			picker:start_drag(slot)
		end,
		MouseReleaseCommand = function(self, params)
			if params.Button ~= "Left" or picker.drag.pressed_slot ~= slot then return end
			picker:finish_drag(slot, self:IsOver())
		end,
		MouseWheelCommand = function(self, params)
			if picker.is_open then
				picker:scroll(params.Direction)
			end
		end,

		Def.RoundedQuad{
			Name = "Back",
			InitCommand = function(self)
				self:setsize(picker.cell_width, picker.cell_height)
				self:radius(picker.cell_radius)
				self:diffuse(colors.Card)
			end,
		},
		Def.RoundedMask{
			Name = "ImageMask",
			InitCommand = function(self)
				self:setsize(picker.image_width, picker.image_height)
				self:radius(math.max(0, picker.cell_radius - picker.image_inset / 2))
			end,
		},
		Def.Sprite{
			Name = "Image",
			InitCommand = function(self)
				self:ztestmode("ZTestMode_WriteOnPass")
				self:visible(false)
			end,
		},
		Def.RoundedQuad{
			Name = "ImageEdge",
			InitCommand = function(self)
				self:setsize(picker.image_width + 2, picker.image_height + 2)
				self:radius(math.max(0, picker.cell_radius - picker.image_inset / 2) + 1)
				self:outline(picker.image_edge_softness)
				self:diffuse(colors.Card)
			end,
		},
		Def.BitmapText{
			Name = "Label",
			Font = picker.font,
			InitCommand = function(self)
				self:zoom(0.6):diffuse(colors.TextDim)
				self:maxwidth((picker.cell_width - 8) / 0.6)
			end,
		},
		Def.RoundedQuad{
			Name = "Selected",
			InitCommand = function(self)
				self:setsize(picker.cell_width, picker.cell_height)
				self:radius(picker.cell_radius):outline(2)
				self:diffuse(colors.Text):visible(false)
			end,
		},
		Def.RoundedQuad{
			Name = "Focus",
			InitCommand = function(self)
				self:setsize(picker.cell_width + 8, picker.cell_height + 8)
				self:radius(picker.cell_radius + 4):outline(3)
				self:diffuse(colors.Accent):diffusealpha(0)
			end,
		},
	}
end

function GridPicker:Actor()
	local picker = self
	local colors = self.colors

	local frame = Def.ActorFrame{
		Name = self.name,
		InitCommand = function(self)
			picker.frame = self
			self:visible(false)
			self:SetUpdateFunction(function() picker:update_drag() end)
		end,

		Def.Quad{
			Name = "Dim",
			InitCommand = function(self)
				self:zoomto(SCREEN_WIDTH * 2, SCREEN_HEIGHT * 2):diffuse(colors.Dim)
				self:mouse(true)
			end,
			MouseClickCommand = function(self, params)
				if not picker.is_open or params.Button ~= "Left" then return end

				local clicked_inside_panel = picker.frame:GetChild("Panel"):IsOver()
				if clicked_inside_panel then return end

				picker:cancel()
			end,
		},
		Def.RoundedQuad{
			Name = "Panel",
			InitCommand = function(self)
				self:setsize(picker.width, picker.height)
				self:radius(picker.window_radius)
				self:diffuse(colors.Popup or colors.Window)
				self:mouse(true)
			end,
			MouseWheelCommand = function(self, params)
				if picker.is_open then
					picker:scroll(params.Direction)
				end
			end,
		},
		Def.RoundedQuad{
			Name = "PanelBorder",
			InitCommand = function(self)
				self:setsize(picker.width, picker.height)
				self:radius(picker.window_radius):outline(1)
				self:diffuse(colors.WindowBorder)
			end,
		},
		Def.BitmapText{
			Name = "Title",
			Font = picker.font,
			Text = picker.title,
			InitCommand = function(self)
				self:y(-picker.height / 2 + picker.header_height / 2)
				self:zoom(0.9):diffuse(colors.Text)
			end,
		},
		Def.RoundedQuad{
			Name = "ScrollTrack",
			InitCommand = function(self)
				self:radius(2):diffuse(colors.Line):visible(false)
			end,
		},
		Def.RoundedQuad{
			Name = "ScrollThumb",
			InitCommand = function(self)
				self:radius(2):diffuse(colors.Accent):visible(false)
			end,
		},
	}

	for slot = 1, self:slot_count() do
		table.insert(frame, self:CellActor(slot))
	end
	return frame
end

