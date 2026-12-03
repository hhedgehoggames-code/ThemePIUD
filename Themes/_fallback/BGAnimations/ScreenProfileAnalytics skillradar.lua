local args    = ...
local Theme   = args.Theme
local NewText = args.NewText
local profile = args.profile
local panelX, panelY, panelWidth, panelHeight = args.x, args.y, args.w, args.h

local PADDING      = 10
local TITLE_HEIGHT = 20

local Scale = {
	minRating  = 300,
	maxRating  = 3000,
	rings      = { 1000, 1500, 2000, 2500, 3000 },
	ringLabels = { 1000, 2000, 3000 },
	minRadius  = 0.04,
}

local AXES = {
	{ key = "accuracy", label = "ACCURACY", angle = math.pi / 2 },
	{ key = "skill",    label = "SKILL",    angle = -math.pi / 6 },
	{ key = "stamina",  label = "STAMINA",  angle = math.pi * 7 / 6 },
}

local STYLES = {
	{ name = "Single",     label = "SINGLE",      color = {1.00,0.55,0.15,1} },
	{ name = "Double",     label = "DOUBLE",      color = {0.30,1.00,0.45,1} },
	{ name = "HalfDouble", label = "HALF-DOUBLE", color = {0.20,0.90,1.00,1} },
}

local LEVEL_COLORS = {
	{ level = 0,  color = {0.20,0.90,1.00} },
	{ level = 10, color = {0.25,1.00,0.60} },
	{ level = 15, color = {1.00,0.95,0.25} },
	{ level = 20, color = {1.00,0.55,0.15} },
	{ level = 24, color = {1.00,0.20,0.25} },
	{ level = 28, color = {0.85,0.30,1.00} },
}

local Fill = {
	placedAlpha      = 0.30,
	calibratingAlpha = 0.10,
	glowWidth        = 6,
	glowAlpha        = 0.18,
	edgeWidth        = 2,
}

local Legend = {
	headerStep = 19,
	rowStep    = 15,
	styleGap   = 12,
	compact    = { headerStep = 18, rowStep = 12, styleGap = 12 },
}


local function withAlpha(color, alpha)
	return { color[1], color[2], color[3], alpha }
end

local function mix(from, to, t)
	return {
		from[1] + (to[1] - from[1]) * t,
		from[2] + (to[2] - from[2]) * t,
		from[3] + (to[3] - from[3]) * t,
	}
end

local function colorForRating(rating, alpha)
	local level = rating / 100
	local first, last = LEVEL_COLORS[1], LEVEL_COLORS[#LEVEL_COLORS]

	if level <= first.level then return withAlpha(first.color, alpha or 1) end
	if level >= last.level then return withAlpha(last.color, alpha or 1) end

	for i = 1, #LEVEL_COLORS - 1 do
		local low, high = LEVEL_COLORS[i], LEVEL_COLORS[i + 1]
		if level <= high.level then
			local t = (level - low.level) / (high.level - low.level)
			return withAlpha(mix(low.color, high.color, t), alpha or 1)
		end
	end
	return withAlpha(last.color, alpha or 1)
end

local function roundedRating(value)
	return string.format("%d", math.floor(value + 0.5))
end

local function isPlaced(rating, axisKey)
	return (rating.placed or {})[axisKey] == true
end

local function isFullyPlaced(rating)
	for _, axis in ipairs(AXES) do
		if not isPlaced(rating, axis.key) then return false end
	end
	return true
end

local function loadPlayedStyles()
	local ratings = profile.GetSkillRatings and profile:GetSkillRatings() or {}
	local played = {}
	for _, style in ipairs(STYLES) do
		local rating = ratings[style.name]
		if rating and (rating.plays or 0) > 0 then
			played[#played + 1] = { style = style, rating = rating }
		end
	end
	table.sort(played, function(a, b) return a.rating.plays > b.rating.plays end)
	return played
end


local played = loadPlayedStyles()

local contentTop    = panelY + PADDING + TITLE_HEIGHT + 6
local contentHeight = (panelY + panelHeight - PADDING) - contentTop
local radius        = math.max(30, math.min(panelWidth * 0.18, (contentHeight - 52) / 2))
local centerX       = panelX + PADDING + 62 + radius
local centerY       = contentTop + 18 + radius

local function ratingToRadius(rating)
	local fraction = (rating - Scale.minRating) / (Scale.maxRating - Scale.minRating)
	return math.max(Scale.minRadius, math.min(1, fraction))
end

local function pointOnAxis(fraction, angle)
	local distance = fraction * radius
	return math.cos(angle) * distance, -math.sin(angle) * distance
end

local function ringPoints(fraction)
	local points = {}
	for i, axis in ipairs(AXES) do
		local px, py = pointOnAxis(fraction, axis.angle)
		points[i] = { px, py }
	end
	return points
end


local function Line(x1, y1, x2, y2, thickness, color)
	local dx, dy = x2 - x1, y2 - y1
	return Def.Quad {
		InitCommand = function(self)
			self:xy((x1 + x2) * 0.5, (y1 + y2) * 0.5)
			self:zoomto(math.sqrt(dx * dx + dy * dy), thickness)
			self:rotationz(math.deg(math.atan2(dy, dx)))
			self:diffuse(color[1], color[2], color[3], color[4])
		end,
	}
end

local function Outline(points, thickness, color)
	local frame = Def.ActorFrame {}
	for i = 1, #points do
		local nextPoint = points[i % #points + 1]
		frame[#frame + 1] = Line(points[i][1], points[i][2], nextPoint[1], nextPoint[2], thickness, color)
	end
	return frame
end

local function FilledPolygon(points, color)
	return Def.ActorMultiVertex {
		InitCommand = function(self)
			local vertices = {}
			for i, point in ipairs(points) do
				vertices[i] = { { point[1], point[2], 0 }, color, { 0, 0 } }
			end
			self:SetDrawState { Mode = "DrawMode_Triangles" }
			self:SetVertices(vertices)
			self:SetNumVertices(#vertices)
		end,
	}
end

local function VertexGlow(px, py, color)
	return Def.ActorFrame {
		Def.Quad {
			InitCommand = function(self)
				self:xy(px, py):zoomto(11, 11):rotationz(45)
				self:diffuseshift():effectperiod(1.6)
				self:effectcolor1(color[1], color[2], color[3], 0.10)
				self:effectcolor2(color[1], color[2], color[3], 0.55)
			end,
		},
		Def.Quad {
			InitCommand = function(self)
				self:xy(px, py):zoomto(5, 5):rotationz(45)
				self:diffuse(color[1], color[2], color[3], 1)
			end,
		},
	}
end


local function Grid()
	local grid = Def.ActorFrame {
		InitCommand = function(self) self:xy(centerX, centerY) end,
	}
	for _, ring in ipairs(Scale.rings) do
		grid[#grid + 1] = Outline(ringPoints(ratingToRadius(ring)), 1, Theme.colors.divider)
	end
	for _, axis in ipairs(AXES) do
		local px, py = pointOnAxis(1, axis.angle)
		grid[#grid + 1] = Line(0, 0, px, py, 1, Theme.colors.divider)
	end
	return grid
end

local function RingLabels()
	local labels = Def.ActorFrame {}
	local topAxis = AXES[1]
	for _, ring in ipairs(Scale.ringLabels) do
		local px, py = pointOnAxis(ratingToRadius(ring), topAxis.angle)
		labels[#labels + 1] = NewText(Theme.fonts.normal, tostring(ring), centerX + px + 4, centerY + py - 5, 0.22, Theme.colors.faint)
	end
	return labels
end

local function AxisLabels()
	local labels = Def.ActorFrame {}
	for _, axis in ipairs(AXES) do
		local tipX, tipY = pointOnAxis(1, axis.angle)
		tipX, tipY = centerX + tipX, centerY + tipY

		local pushX = math.cos(axis.angle) * 8
		local pushY = -math.sin(axis.angle) * 8

		local align = 'HorizAlign_Center'
		if pushX > 4 then align = 'HorizAlign_Left' end
		if pushX < -4 then align = 'HorizAlign_Right' end

		local textY = tipY - 5
		if pushY < -1 then textY = tipY + pushY - 12 end
		if pushY > 1 then textY = tipY + pushY end

		labels[#labels + 1] = NewText(Theme.fonts.bold, axis.label, tipX + pushX, textY, 0.28, Theme.colors.label, 0.5, 0, align)
	end
	return labels
end

local function SkillShape(entry, appearDelay)
	local color = entry.style.color
	local fillAlpha = isFullyPlaced(entry.rating) and Fill.placedAlpha or Fill.calibratingAlpha

	local points, tipColors = {}, {}
	for i, axis in ipairs(AXES) do
		local value = entry.rating[axis.key] or 1000
		local px, py = pointOnAxis(ratingToRadius(value), axis.angle)
		points[i] = { px, py }
		tipColors[i] = colorForRating(value)
	end

	local shape = Def.ActorFrame {
		InitCommand = function(self) self:xy(centerX, centerY):zoom(0) end,
		OnCommand = function(self) self:sleep(appearDelay):decelerate(0.45):zoom(1) end,
		FilledPolygon(points, withAlpha(color, fillAlpha)),
		Outline(points, Fill.glowWidth, withAlpha(color, Fill.glowAlpha)),
		Outline(points, Fill.edgeWidth, color),
	}
	for i, point in ipairs(points) do
		shape[#shape + 1] = VertexGlow(point[1], point[2], tipColors[i])
	end
	return shape
end

local function StyleLegend(entry, x, y, right, spacing)
	local frame = Def.ActorFrame {}
	local style, rating = entry.style, entry.rating

	frame[#frame + 1] = Def.Quad {
		InitCommand = function(self)
			self:xy(x + 4, y + 7):zoomto(8, 8)
			self:diffuse(style.color[1], style.color[2], style.color[3], 1)
		end,
	}
	frame[#frame + 1] = NewText(Theme.fonts.bold, style.label, x + 13, y, 0.32, style.color)

	local overall = rating.overall or 0
	if overall > 0 then
		frame[#frame + 1] = NewText(Theme.fonts.bold, roundedRating(overall), right, y - 2, 0.40, colorForRating(overall), 1, 0, 'HorizAlign_Right')
	else
		frame[#frame + 1] = NewText(Theme.fonts.bold, "CALIBRATING", right, y, 0.26, style.color, 1, 0, 'HorizAlign_Right')
	end

	local rowY = y + spacing.headerStep
	local placementPlays = rating.placementPlays or 10
	for _, axis in ipairs(AXES) do
		frame[#frame + 1] = NewText(Theme.fonts.normal, axis.label, x + 13, rowY, 0.26, Theme.colors.label)
		if isPlaced(rating, axis.key) then
			local value = rating[axis.key] or 1000
			frame[#frame + 1] = NewText(Theme.fonts.bold, roundedRating(value), right, rowY - 1, 0.32, colorForRating(value), 1, 0, 'HorizAlign_Right')
		else
			local axisPlays = (rating.axisPlays or {})[axis.key] or 0
			local progress = string.format("%d/%d", axisPlays, placementPlays)
			frame[#frame + 1] = NewText(Theme.fonts.normal, progress, right, rowY, 0.26, Theme.colors.faint, 1, 0, 'HorizAlign_Right')
		end
		rowY = rowY + spacing.rowStep
	end

	return frame, rowY + spacing.styleGap
end

local function LegendList()
	local list = Def.ActorFrame {}
	local x = centerX + radius + 62
	local right = panelX + panelWidth - PADDING
	local y = contentTop + 2

	if #played == 0 then
		list[#list + 1] = NewText(Theme.fonts.normal, "Play songs to get", x, y + 20, 0.34, Theme.colors.label)
		list[#list + 1] = NewText(Theme.fonts.normal, "your rating.", x, y + 37, 0.34, Theme.colors.label)
		return list
	end

	local spacing = #played >= 3 and Legend.compact or Legend
	for _, entry in ipairs(played) do
		local block, nextY = StyleLegend(entry, x, y, right, spacing)
		list[#list + 1] = block
		y = nextY
	end
	return list
end


local frame = args.Panel(panelX, panelY, panelWidth, panelHeight, "SKILL RATING")
frame[#frame + 1] = Grid()
frame[#frame + 1] = RingLabels()

for i = #played, 1, -1 do
	frame[#frame + 1] = SkillShape(played[i], 0.15 * (#played - i))
end

frame[#frame + 1] = AxisLabels()
frame[#frame + 1] = LegendList()

return frame
