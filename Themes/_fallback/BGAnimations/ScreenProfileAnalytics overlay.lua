local player  = GAMESTATE:GetMasterPlayerNumber() or PLAYER_1
local profile = PROFILEMAN:GetProfile(player)

local Theme = {
	colors = {
		screen       = {0,0,0,0.70},
		panel        = {0.04,0.06,0.10,0.65},
		card         = {0.06,0.09,0.14,0.92},
		header       = {0.10,0.60,1.00,1},
		label        = {0.62,0.66,0.74,1},
		value        = {1,1,1,1},
		warn         = {1.00,0.55,0.20,1},
		good         = {0.35,0.92,0.55,1},
		gold         = {1.00,0.84,0.25,1},
		blue         = {0.30,0.72,1.00,1},
		red          = {1.00,0.36,0.42,1},
		purple       = {0.78,0.45,1.00,1},
		bar          = {0.20,0.70,1.00,0.90},
		barBack      = {1,1,1,0.10},
		rowHighlight = {0.30,0.45,0.80,0.22},
		faint        = {0.45,0.48,0.55,0.85},
		divider      = {1,1,1,0.1},
	},
	fonts = {
		normal = THEME:GetPathF("", "_gsans flex medium"),
		bold   = THEME:GetPathF("", "_gsans flex medium"),
		large  = THEME:GetPathF("", "_gsans flex medium"),
	},
	fontScale = 1.7,
}

local Config = {
	minLevel          = 1,
	maxLevel          = 35,
	lastListedLevel   = 24,
	comfortScore       = 0.90,
	struggleScore      = 0.65,
	ratingIgnoresBelow = 2,
	warmUpSpan         = 2,
	tooHardAbove       = 5,
	growthSpan         = 3,
	fatigueWarning     = 0.60,
	chartDays         = 7,
	recentSongsToScan = 50,
	maxTableRows      = 24,
	maxRecentRows     = 9,
	maxMostPlayedRows = 9,
	statusTiers = {
		{ minScore = 0.92, label = "Dominated",   color = "good" },
		{ minScore = 0.82, label = "Good",        color = "blue" },
		{ minScore = 0.75, label = "In progress", color = "gold" },
		{ minScore = 0.65, label = "Learning",    color = "warn" },
		{ minScore = 0.00, label = "Difficult",   color = "red"  },
	},
}

local SKILL_STYLES = {
	{ name = "Single",     label = "SINGLE",      short = "S" },
	{ name = "Double",     label = "DOUBLE",      short = "D" },
	{ name = "HalfDouble", label = "HALF-DOUBLE", short = "HD" },
}

local SKILL_AXES = {
	{ key = "accuracy", label = "ACCURACY" },
	{ key = "skill",    label = "SKILL" },
	{ key = "stamina",  label = "STAMINA" },
}

local Sounds = {
	enter = "Common Value",
	back  = "Common Cancel",
}


local Format = {}

function Format.compactNumber(n)
	if n >= 1000000 then return string.format("%.2fM", n / 1000000) end
	if n >= 10000 then return string.format("%.1fk", n / 1000) end
	return string.format("%d", n)
end

function Format.calories(value)     return Format.compactNumber(value) end
function Format.percent(value)      return string.format("%.1f%%", value * 100) end
function Format.percentRound(value) return string.format("%.0f%%", value * 100) end
function Format.dayMonth(date)      return date and date:sub(6, 10) or "?" end

function Format.duration(totalSeconds)
	local hours   = math.floor(totalSeconds / 3600)
	local minutes = math.floor((totalSeconds % 3600) / 60)
	if hours > 0 then return string.format("%dh %dm", hours, minutes) end
	return string.format("%dm", minutes)
end


local function themeColor(name)
	return Theme.colors[name] or Theme.colors.value
end

local function statusForScore(score)
	for _, tier in ipairs(Config.statusTiers) do
		if score >= tier.minScore then
			return tier.label, themeColor(tier.color)
		end
	end
	return "Hard", themeColor("red")
end

local function firstItems(list, count)
	local items = {}
	for i = 1, math.min(count, #list) do
		items[i] = list[i]
	end
	return items
end


local function isLeapYear(year)
	return (year % 4 == 0 and year % 100 ~= 0) or year % 400 == 0
end

local function daysInMonth(year, month)
	if month == 2 and isLeapYear(year) then return 29 end
	return ({31,28,31,30,31,30,31,31,30,31,30,31})[month]
end

local function dateDaysAgo(daysBack)
	local year, month, day = Year(), MonthOfYear() + 1, DayOfMonth() - daysBack
	while day <= 0 do
		month = month - 1
		if month <= 0 then
			month, year = 12, year - 1
		end
		day = day + daysInMonth(year, month)
	end
	return string.format("%04d-%02d-%02d", year, month, day)
end


local function loadRecentDays()
	return profile:GetRecentDayStats(Config.chartDays)
end

local function keepLastCalendarDays(days)
	local firstDate = dateDaysAgo(Config.chartDays - 1)
	local kept = {}
	for _, day in ipairs(days) do
		if day.date and day.date >= firstDate then
			kept[#kept + 1] = day
		end
	end
	return kept
end

local function loadLevels()
	local levels = {}
	for level, data in pairs(profile:GetGradeByMeter()) do
		if data.plays >= 1 and level >= Config.minLevel and level <= Config.maxLevel then
			levels[#levels + 1] = {
				level = level,
				plays = data.plays,
				score = data.avgPercent,
			}
		end
	end
	table.sort(levels, function(a, b) return a.level < b.level end)
	return levels
end

local function groupHighLevels(levels)
	local grouped = {}
	local high, highCount = nil, 0

	for _, entry in ipairs(levels) do
		if entry.level <= Config.lastListedLevel then
			grouped[#grouped + 1] = entry
		else
			high = high or {
				level        = Config.lastListedLevel + 1,
				displayLevel = Config.lastListedLevel .. "+",
				plays        = 0,
				score        = 0,
			}
			high.plays = high.plays + entry.plays
			high.score = high.score + entry.score
			highCount  = highCount + 1
		end
	end

	if high then
		high.score = high.score / highCount
		grouped[#grouped + 1] = high
	end
	return grouped
end


local function playedSkillStyles()
	local ratings = profile.GetSkillRatings and profile:GetSkillRatings() or {}
	local played = {}
	for _, style in ipairs(SKILL_STYLES) do
		local rating = ratings[style.name]
		if rating and (rating.plays or 0) > 0 then
			played[#played + 1] = { style = style, rating = rating }
		end
	end
	return played
end

local function mostPlayedSkillStyle()
	local best = nil
	for _, entry in ipairs(playedSkillStyles()) do
		if not best or entry.rating.plays > best.rating.plays then
			best = entry
		end
	end
	return best
end

local function weakestPlacedAxis(rating)
	local weakest = nil
	for _, axis in ipairs(SKILL_AXES) do
		local placed = rating.placed and rating.placed[axis.key]
		if placed and (not weakest or rating[axis.key] < weakest.value) then
			weakest = { label = axis.label, value = rating[axis.key] }
		end
	end
	return weakest
end

local function calibrationProgress(rating)
	local songsDone = 0
	for _, plays in pairs(rating.axisPlays or {}) do
		songsDone = math.max(songsDone, plays)
	end
	return songsDone, rating.placementPlays or 10
end

local function currentSkillLevel()
	local played = mostPlayedSkillStyle()
	if not played then return nil end

	local overall = played.rating.overall or 0
	return {
		style = played.style,
		level = overall > 0 and overall / 100 or nil,
	}
end

local function tableRowForLevel(level)
	if not level then return nil end
	return math.min(math.floor(level), Config.lastListedLevel + 1)
end

local function calibrationGoalCard(style, rating)
	local songsDone, placementPlays = calibrationProgress(rating)

	return {
		title  = "MAIN GOAL",
		accent = "blue",
		lines  = {
			{ text = string.format("Calibrating your %s rating.", style.label), color = "value" },
			{ text = string.format("Play %d more song(s) to unlock it.", math.max(0, placementPlays - songsDone)), color = "value" },
		},
		progress = {
			value   = songsDone,
			maximum = placementPlays,
			caption = string.format("%d / %d songs", songsDone, placementPlays),
		},
	}
end

local function levelGoalCard(style, rating)
	local currentLevel = math.floor(rating.overall / 100)
	local nextRating   = (currentLevel + 1) * 100

	local lines = {
		{ text = string.format("Your %s level is %.1f.", style.label, rating.overall / 100), color = "value" },
		{ text = string.format("Clear level %d-%d charts to reach %d.", currentLevel, currentLevel + 1, nextRating), color = "value" },
	}

	local weakest = weakestPlacedAxis(rating)
	if weakest then
		lines[#lines + 1] = {
			text  = string.format("Weakest pillar: %s (%d).", weakest.label, math.floor(weakest.value + 0.5)),
			color = "warn",
		}
	end

	return {
		title  = "MAIN GOAL",
		accent = "blue",
		lines  = lines,
		progress = {
			value   = rating.overall - currentLevel * 100,
			maximum = 100,
			caption = string.format("%d / %d", math.floor(rating.overall + 0.5), nextRating),
		},
	}
end

local function firstRatingGoalCard()
	return {
		title  = "MAIN GOAL",
		accent = "blue",
		lines  = {
			{ text = "Get your skill rating:", color = "value" },
			{ text = "play songs in Full or Rank mode", color = "value" },
			{ text = "with NJ judge or harder.", color = "value" },
		},
	}
end

local function mainGoalCard()
	local played = mostPlayedSkillStyle()
	if not played then return firstRatingGoalCard() end

	if (played.rating.overall or 0) <= 0 then
		return calibrationGoalCard(played.style, played.rating)
	end
	return levelGoalCard(played.style, played.rating)
end

local function warmUpCard(skillLevel)
	if not (skillLevel and skillLevel.level) then return nil end

	local highest = math.ceil(skillLevel.level - Config.ratingIgnoresBelow) - 1
	if highest < 1 then return nil end
	local lowest = math.max(1, highest - Config.warmUpSpan)

	return {
		title  = "WARM UP",
		accent = "gold",
		lines  = {
			{ text = string.format("Warm up with level %d-%d charts.", lowest, highest), color = "value" },
			{ text = "They won't change your rating.", color = "value" },
		},
	}
end

local function keepStreakCard(streakDays)
	if streakDays <= 0 then return nil end

	return {
		title  = "KEEP STREAK",
		accent = "good",
		lines  = {
			{ text = "Play any song today to keep", color = "value" },
			{ text = string.format("your %d day(s) streak.", streakDays), color = "good" },
		},
	}
end

local function hasPlayedLevel(levels, minimumLevel)
	for _, entry in ipairs(levels) do
		if entry.level >= minimumLevel then return true end
	end
	return false
end

local function tooHardCard(skillLevel, levels)
	if not (skillLevel and skillLevel.level) then return nil end

	local currentLevel = math.floor(skillLevel.level)
	local tooHardFrom = currentLevel + Config.tooHardAbove
	if not hasPlayedLevel(levels, tooHardFrom) then return nil end

	return {
		title  = "TOO HARD",
		accent = "red",
		lines  = {
			{ text = string.format("Level %d+ is far above you for now.", tooHardFrom), color = "red" },
			{ text = string.format("You'll grow faster at level %d-%d.", currentLevel, currentLevel + Config.growthSpan), color = "value" },
		},
	}
end

local function fatigueCard(fatigueToday)
	if fatigueToday <= 0 then return nil end

	local isTired = fatigueToday >= Config.fatigueWarning
	return {
		title  = "FATIGUE TODAY",
		accent = isTired and "warn" or "good",
		lines  = {
			{ text = string.format("At %s -", Format.percentRound(fatigueToday)), color = isTired and "warn" or "value" },
			isTired
				and { text = "Consider stopping after 1-2 more songs.", color = "warn" }
				or  { text = "You're in good shape. Keep it up.", color = "good" },
		},
	}
end

local function buildCoachingCards(skillLevel, levels, streakDays, fatigueToday)
	local candidates = {
		mainGoalCard(),
		warmUpCard(skillLevel),
		keepStreakCard(streakDays),
		tooHardCard(skillLevel, levels),
		fatigueCard(fatigueToday),
	}

	local cards = {}
	for i = 1, 5 do
		if candidates[i] then
			cards[#cards + 1] = candidates[i]
		end
	end
	return cards
end


local function styleLevelText(entry)
	local overall = entry.rating.overall or 0
	if overall > 0 then
		return string.format("%s %d", entry.style.short, math.floor(overall / 100))
	end
	local songsDone, placementPlays = calibrationProgress(entry.rating)
	return string.format("%s %d/%d", entry.style.short, songsDone, placementPlays)
end

local function levelSummaryItem()
	local parts = {}
	for _, entry in ipairs(playedSkillStyles()) do
		parts[#parts + 1] = styleLevelText(entry)
	end
	local value = #parts > 0 and table.concat(parts, " | ") or "-"
	return { label = "LEVEL", value = value, color = Theme.colors.gold }
end

local function buildSummary(streakDays, fatigueToday)
	return {
		levelSummaryItem(),
		{ label = "KCAL BURNED TODAY", value = Format.calories(profile:GetCaloriesBurnedToday()) .. " kcal" },
		{ label = "TOTAL KCAL",        value = Format.calories(profile:GetTotalCaloriesBurned()) .. " kcal" },
		{ label = "TOTAL PLAY TIME",   value = Format.duration(profile:GetTotalGameplaySeconds()) },
		{ label = "SESSIONS",          value = Format.compactNumber(profile:GetTotalSessions()) },
		{ label = "SONGS",             value = Format.compactNumber(profile:GetTotalNumSongsPlayed()) },
		{ label = "STREAK",            value = streakDays .. "d",
		  color = streakDays >= 7 and Theme.colors.gold or Theme.colors.value },
		{ label = "FATIGUE",           value = Format.percentRound(fatigueToday),
		  color = fatigueToday >= Config.fatigueWarning and Theme.colors.warn or Theme.colors.value },
	}
end

local function loadStats()
	local recentDays   = loadRecentDays()
	local streakDays   = math.max(0, profile:GetPlayStreakDays())
	local fatigueToday = recentDays[1] and recentDays[1].avgFatigue or 0

	local levels     = groupHighLevels(loadLevels())
	local skillLevel = currentSkillLevel()

	local recentSongs = profile:GetRecentlyPlayedSongs(Config.recentSongsToScan)
	local songsByPlays = firstItems(recentSongs, #recentSongs)
	table.sort(songsByPlays, function(a, b) return a.timesPlayed > b.timesPlayed end)

	return {
		name       = profile:GetDisplayName(),
		days       = keepLastCalendarDays(recentDays),
		levels       = levels,
		currentLevel = tableRowForLevel(skillLevel and skillLevel.level),
		cards        = buildCoachingCards(skillLevel, levels, streakDays, fatigueToday),
		recent       = firstItems(recentSongs, Config.maxRecentRows),
		mostPlayed   = firstItems(songsByPlays, Config.maxMostPlayedRows),
		summary      = buildSummary(streakDays, fatigueToday),
	}
end

local Stats = loadStats()


local function NewText(font, text, x, y, size, color, horizontalAlign, maxWidth, textAlign)
	color = color or Theme.colors.value
	local zoom = size * (Theme.fontScale or 1)

	return Def.BitmapText {
		Font = font,
		Text = text,
		InitCommand = function(self)
			self:xy(x, y)
			self:zoom(zoom)
			self:halign(horizontalAlign or 0)
			self:horizalign(textAlign or 'HorizAlign_Left')
			self:valign(0)
			self:diffuse(color[1], color[2], color[3], color[4])
			if maxWidth then
				self:maxwidth(maxWidth / zoom)
			end
		end,
	}
end

local function NewBox(x, y, width, height, color)
	return Def.Quad {
		InitCommand = function(self)
			self:xy(x + width * 0.5, y + height * 0.5):zoomto(width, height)
			self:diffuse(color[1], color[2], color[3], color[4])
		end,
	}
end

local function NewDot(x, y, size, color)
	return Def.Quad {
		InitCommand = function(self)
			self:xy(x, y):zoomto(size, size)
			self:diffuse(color[1], color[2], color[3], 1)
		end,
	}
end


local PANEL_PADDING      = 10
local PANEL_TITLE_HEIGHT = 20

local Components = {}

function Components.Panel(x, y, width, height, title)
	return Def.ActorFrame {
		NewBox(x, y, width, height, Theme.colors.panel),
		NewBox(x, y, 4, PANEL_TITLE_HEIGHT + 5, Theme.colors.header),
		NewText(Theme.fonts.bold, title, x + PANEL_PADDING + 4, y + PANEL_PADDING - 1, 0.46, Theme.colors.header),
	}
end

local function EmptyMessage(frame, text, x, y, size)
	frame[#frame + 1] = NewText(Theme.fonts.normal, text, x, y, size, Theme.colors.label)
	return frame
end

function Components.SummaryStrip(x, y, width, height, items)
	local frame = Def.ActorFrame { NewBox(x, y, width, height, Theme.colors.panel) }
	local cellWidth = width / #items

	for index, item in ipairs(items) do
		local cellLeft = x + (index - 1) * cellWidth
		local cellCenter = cellLeft + cellWidth * 0.5
		if index > 1 then
			frame[#frame + 1] = NewBox(cellLeft, y + 5, 1, height - 10, Theme.colors.divider)
		end
		frame[#frame + 1] = NewText(Theme.fonts.normal, item.label, cellCenter, y + 5, 0.32, Theme.colors.label, 0.5, 0, 'HorizAlign_Center')
		frame[#frame + 1] = NewText(Theme.fonts.bold, item.value, cellCenter, y + 26, 0.52, item.color or Theme.colors.value, 0.5, cellWidth - 12, 'HorizAlign_Center')
	end
	return frame
end

function Components.LevelTable(x, y, width, height, levels, currentLevel)
	local frame      = Components.Panel(x, y, width, height, "PERFORMANCE PER LEVEL")
	local innerX     = x + PANEL_PADDING
	local innerWidth = width - PANEL_PADDING * 2
	local headerY    = y + PANEL_PADDING + PANEL_TITLE_HEIGHT + 10

	local columns = {
		{ key = "level",  title = "LV",     at = 0.00 },
		{ key = "songs",  title = "SONGS",  at = 0.15 },
		{ key = "grade",  title = "TOP GRADE", at = 0.34 },
		{ key = "status", title = "STATUS",    at = 0.66 },
	}
	local columnX = {}
	for _, column in ipairs(columns) do
		columnX[column.key] = innerX + innerWidth * column.at
		frame[#frame + 1] = NewText(Theme.fonts.normal, column.title, columnX[column.key], headerY, 0.32, Theme.colors.label)
	end

	if #levels == 0 then
		return EmptyMessage(frame, "No data available", innerX, headerY + 18, 0.40)
	end

	local firstRowY  = headerY + 20
	local rowsShown  = math.min(Config.maxTableRows, #levels)
	local rowHeight  = math.min(26, ((y + height - PANEL_PADDING) - firstRowY) / rowsShown)
	local firstIndex = math.max(1, #levels - Config.maxTableRows + 1)
	local TEXT_DROP  = 3

	for index = firstIndex, #levels do
		local entry = levels[index]
		local rowY  = firstRowY + (index - firstIndex) * rowHeight
		local textY = rowY + TEXT_DROP

		local isCurrentLevel = entry.level == currentLevel
		if isCurrentLevel then
			frame[#frame + 1] = NewBox(x + 2, rowY - 4, width - 4, rowHeight, Theme.colors.rowHighlight)
		end

		local gradeColor = Theme.colors.warn
		if entry.score >= Config.comfortScore then gradeColor = Theme.colors.blue end
		if entry.score < Config.struggleScore then gradeColor = Theme.colors.red end

		local statusLabel, statusColor = statusForScore(entry.score)
		local levelColor = Theme.colors.value
		if isCurrentLevel then
			statusLabel, statusColor = "Current", Theme.colors.purple
			levelColor = Theme.colors.purple
		end

		frame[#frame + 1] = NewText(Theme.fonts.bold,   tostring(entry.displayLevel or entry.level), columnX.level, textY, 0.44, levelColor)
		frame[#frame + 1] = NewText(Theme.fonts.normal, tostring(entry.plays), columnX.songs, textY, 0.40, Theme.colors.label)
		frame[#frame + 1] = NewText(Theme.fonts.bold,   Format.percent(entry.score), columnX.grade, textY, 0.40, gradeColor)
		frame[#frame + 1] = NewDot(columnX.status, textY + 6, 6, statusColor)
		frame[#frame + 1] = NewText(Theme.fonts.normal, statusLabel, columnX.status + 7, textY + 1, 0.37, statusColor)
	end
	return frame
end

function Components.SongList(x, y, width, height, title, songs, rightColumn)
	local frame      = Components.Panel(x, y, width, height, title)
	local innerX     = x + PANEL_PADDING
	local innerWidth = width - PANEL_PADDING * 5
	local firstRowY  = y + PANEL_PADDING + PANEL_TITLE_HEIGHT

	if #songs == 0 then
		return EmptyMessage(frame, "No data available", innerX, firstRowY, 0.38)
	end

	local rowHeight = math.min(18, ((y + height - PANEL_PADDING) - firstRowY) / #songs)
	for index, song in ipairs(songs) do
		local rowY = firstRowY + 2 + (index - 1) * rowHeight
		local songTitle = song.song and song.song:GetDisplayMainTitle() or "???"

		local rightText, rightColor = "x " .. song.timesPlayed, Theme.colors.bar
		if rightColumn == "date" then
			rightText, rightColor = Format.dayMonth(song.lastPlayed), Theme.colors.label
		end

		frame[#frame + 1] = NewText(Theme.fonts.normal, index .. ".", innerX, rowY, 0.36, Theme.colors.label)
		frame[#frame + 1] = NewText(Theme.fonts.normal, songTitle, innerX + 15, rowY, 0.36, Theme.colors.value, 0, innerWidth - 50)
		frame[#frame + 1] = NewText(Theme.fonts.normal, rightText, innerX + innerWidth, rowY + 1, 0.32, rightColor, 1)
	end
	return frame
end

function Components.DailyChart(x, y, width, height, days)
	local frame      = Components.Panel(x, y, width, height, "LAST 7 DAYS (KCAL)")
	local innerX     = x + PANEL_PADDING
	local innerWidth = width - PANEL_PADDING * 2
	local topY       = y + PANEL_PADDING + PANEL_TITLE_HEIGHT + 3

	if #days == 0 then
		return EmptyMessage(frame, "No data available", innerX, topY, 0.38)
	end

	local maxCalories = 1
	for _, day in ipairs(days) do
		maxCalories = math.max(maxCalories, day.calories)
	end

	local DATE_LABEL_HEIGHT = 5
	local baselineY    = y + height - PANEL_PADDING - DATE_LABEL_HEIGHT
	local maxBarHeight = baselineY - topY - 8
	local slotWidth    = innerWidth / #days
	local barWidth     = math.min(22, slotWidth - 3)
	local barColor     = Theme.colors.bar

	for index, day in ipairs(days) do
		local barHeight = math.max(2, (day.calories / maxCalories) * maxBarHeight)
		local barX      = innerX + (index - 0.5) * slotWidth

		frame[#frame + 1] = Def.Quad {
			InitCommand = function(self)
				self:xy(barX, baselineY - barHeight * 0.5):zoomto(barWidth, barHeight - 10)
				self:diffuse(barColor[1], barColor[2], barColor[3], barColor[4])
			end,
		}
		frame[#frame + 1] = NewText(Theme.fonts.normal, string.format("%.0f", day.calories), barX, baselineY - barHeight - 8, 0.28, Theme.colors.value, 0.5, 0, 'HorizAlign_Center')
		frame[#frame + 1] = NewText(Theme.fonts.normal, Format.dayMonth(day.date), barX, baselineY + 2, 0.28, Theme.colors.label, 0.5, 0, 'HorizAlign_Center')
	end
	return frame
end

local Card = {
	gap         = 10,
	titleHeight = 26,
	lineHeight  = 17,
	barHeight   = 22,
	bottom      = 4,
}

local function cardHeight(card)
	return Card.titleHeight + Card.lineHeight * #card.lines + (card.progress and Card.barHeight or 0) + Card.bottom
end

local function cardsThatFit(cards, availableHeight)
	local kept, usedHeight = {}, 0
	for _, card in ipairs(cards) do
		local needed = cardHeight(card) + (#kept > 0 and Card.gap or 0)
		if usedHeight + needed > availableHeight and #kept > 0 then break end
		kept[#kept + 1] = card
		usedHeight = usedHeight + needed
	end
	return kept
end

local function CoachingCard(card, x, y, width)
	local height = cardHeight(card)
	local accent = themeColor(card.accent)
	local frame = Def.ActorFrame {
		NewBox(x, y, width, height, Theme.colors.card),
		NewBox(x, y, 3, height, accent),
		NewText(Theme.fonts.bold, card.title, x + 9, y + 7, 0.4, accent),
	}

	local lineY = y + Card.titleHeight
	for _, line in ipairs(card.lines) do
		frame[#frame + 1] = NewText(Theme.fonts.normal, line.text, x + 9, lineY, 0.38, themeColor(line.color), 0, width - 16)
		lineY = lineY + Card.lineHeight
	end

	if card.progress then
		local barWidth = width - 18
		local barY     = lineY + 4
		local filled   = math.min(1, card.progress.value / card.progress.maximum)
		frame[#frame + 1] = NewBox(x + 9, barY, barWidth, 4, Theme.colors.barBack)
		frame[#frame + 1] = NewBox(x + 9, barY, math.max(2, filled * barWidth), 4, Theme.colors.bar)
		if card.progress.caption then
			frame[#frame + 1] = NewText(Theme.fonts.normal, card.progress.caption, x + 9, barY + 8, 0.3, Theme.colors.faint)
		end
	end

	return frame, height
end

function Components.CoachingCards(x, y, width, height, cards)
	local frame = Components.Panel(x, y, width, height, "HOW TO IMPROVE")
	local cardX = x + PANEL_PADDING
	local cardY = y + PANEL_PADDING + PANEL_TITLE_HEIGHT + 6

	if #cards == 0 then
		return EmptyMessage(frame, "Play to generate tips", cardX, y + PANEL_PADDING + PANEL_TITLE_HEIGHT + 4, 0.40)
	end

	local cardWidth = width - PANEL_PADDING * 2
	local availableHeight = (y + height - PANEL_PADDING) - cardY
	for _, card in ipairs(cardsThatFit(cards, availableHeight)) do
		local cardActor, usedHeight = CoachingCard(card, cardX, cardY, cardWidth)
		frame[#frame + 1] = cardActor
		cardY = cardY + usedHeight + Card.gap
	end
	return frame
end


local Layout = {}
do
	local OUTER_PADDING = 6
	local SPACING       = 10

	Layout.summary = { x = OUTER_PADDING, y = 45, width = SCREEN_WIDTH - OUTER_PADDING * 2, height = 50 }

	local bodyTop    = 100
	local bodyHeight = (SCREEN_HEIGHT - 25) - bodyTop

	local contentWidth = SCREEN_WIDTH - OUTER_PADDING * 2 - SPACING * 2
	local tableWidth   = contentWidth * 0.38
	local middleWidth  = contentWidth * 0.27
	local rightWidth   = contentWidth - tableWidth - middleWidth

	local tableX  = OUTER_PADDING
	local middleX = tableX + tableWidth + SPACING
	local rightX  = middleX + middleWidth + SPACING

	local middleHeight = (bodyHeight - SPACING * 2) / 3
	local radarHeight  = math.floor(bodyHeight * 0.40)

	Layout.levelTable = { x = tableX, y = bodyTop, width = tableWidth, height = bodyHeight }
	Layout.recent     = { x = middleX, y = bodyTop, width = middleWidth, height = middleHeight }
	Layout.mostPlayed = { x = middleX, y = bodyTop + middleHeight + SPACING, width = middleWidth, height = middleHeight }
	Layout.daily      = { x = middleX, y = bodyTop + (middleHeight + SPACING) * 2, width = middleWidth, height = middleHeight }
	Layout.radar      = { x = rightX, y = bodyTop, width = rightWidth, height = radarHeight }
	Layout.tips       = { x = rightX, y = bodyTop + radarHeight + SPACING, width = rightWidth, height = bodyHeight - radarHeight - SPACING }
end

local function SkillRadar(area)
	return LoadActor(THEME:GetPathB("ScreenProfileAnalytics", "skillradar"), {
		x = area.x, y = area.y, w = area.width, h = area.height,
		Theme = Theme, NewText = NewText, Panel = Components.Panel, profile = profile,
	})
end


local soundHost

local function playSound(name)
	if not (soundHost and Sounds[name]) then return end
	local sound = soundHost:GetChild(name)
	if sound then sound:play() end
end

local function SoundHost()
	local host = Def.ActorFrame {
		InitCommand = function(self) soundHost = self end,
	}
	for name, soundFile in pairs(Sounds) do
		host[#host + 1] = Def.Sound { Name = name, File = THEME:GetPathS("", soundFile), SupportPan = false }
	end
	return host
end

local EXIT_BUTTONS = { Center = true, Start = true }
local EXIT_KEYS    = { DeviceButton_escape = true, DeviceButton_F8 = true }

local function ExitOnInput()
	return Def.ActorFrame {
		OnCommand = function()
			local screen = SCREENMAN:GetTopScreen()
			screen:AddInputCallback(function(event)
				if not event.PlayerNumber or not event.button then return false end
				if EXIT_BUTTONS[event.button] or EXIT_KEYS[event.DeviceInput.button] then
					screen:StartTransitioningScreen("SM_GoToNextScreen")
				end
				return false
			end)
		end,
	}
end


local function place(component, areaName, ...)
	local a = Layout[areaName]
	return component(a.x, a.y, a.width, a.height, ...)
end

return Def.ActorFrame {
	OnCommand = function() playSound("enter") end,

	LoadActor(THEME:GetPathG("", "Service/bbluesm"))..{
		InitCommand = function(self)
			self:FullScreen();
		end,
	},
	LoadActor(THEME:GetPathG("", "Service/back3"))..{
		InitCommand = function(self)
			self:FullScreen():diffuse(1,1,1,.7);
		end,
	},

	NewText(Theme.fonts.large, "STATS", SCREEN_CENTER_X, 15, 0.5, Theme.colors.header, 0.5),
	NewText(Theme.fonts.bold, Stats.name, SCREEN_WIDTH - 20, 15, 0.5, Theme.colors.value, 0.5, 0, 'HorizAlign_Right'),

	SoundHost(),
	ExitOnInput(),

	place(Components.SummaryStrip, "summary", Stats.summary),
	place(Components.LevelTable, "levelTable", Stats.levels, Stats.currentLevel),
	place(Components.SongList, "recent", "RECENT PLAYED", Stats.recent, "date"),
	place(Components.SongList, "mostPlayed", "MOST PLAYED", Stats.mostPlayed, "plays"),
	place(Components.DailyChart, "daily", Stats.days),
	SkillRadar(Layout.radar),
	place(Components.CoachingCards, "tips", Stats.cards),
}
