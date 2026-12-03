local ROWS_VISIBLE = 8
local ROW_H        = 26
local PANEL_W      = 560
local PANEL_H      = 360

local ENV_PATH   = "rivalReplayPath"
local ENV_NAME   = "rivalReplayName"
local ENV_PLAYER = "rivalReplayPlayer"

local TOGGLE_KEY = "DeviceButton_r"


local function GetActivePlayer()
	local humans = GAMESTATE:GetEnabledPlayers()
	if #humans == 0 then return nil end

	local master = GAMESTATE:GetMasterPlayerNumber()
	for _, pn in ipairs(humans) do
		if pn == master then return pn end
	end
	return humans[1]
end


local function IsSingle(pn)
	local style = GAMESTATE:GetCurrentStyle(pn)
	return style ~= nil and style:ColumnsPerPlayer() == 5
end


local function LinkedReplayID(pn, song, steps)
	if not steps then return "" end
	if not PROFILEMAN:IsPersistentProfile(pn) then return "" end

	local profile = PROFILEMAN:GetProfile(pn)
	if not profile then return "" end

	local list = profile:GetHighScoreListIfExists(song, steps)
	if not list then return "" end

	local scores = list:GetHighScores()
	if not scores or #scores == 0 then return "" end

	return scores[1]:GetReplayID() or ""
end


local function Short(v, fallback)
	if v == nil then return fallback end
	local s = ToEnumShortString(v)
	if s == nil or s == "" then return fallback end
	return s
end


local function RowText(e)
	local tag   = e.IsRecord and "[HS] " or ""
	local src   = e.FromProfile and "" or "  *"
	local name  = tostring(e.Name or "?")
	local date  = tostring(e.Date or "")
	local score = tonumber(e.Score) or 0

	local chart = "S" .. tostring(tonumber(e.Meter) or 0)
	if e.Difficulty then
		chart = ("%-3s %s"):format(chart, Short(e.Difficulty, ""))
	end

	return ("%s%-11s %-12s %7d %-4s %s%s"):format(
		tag, chart, name, score, Short(e.Grade, "?"),
		date:sub(1, 16), src)
end


local open     = false
local busy     = false
local noSong   = false
local entries  = {}
local sel      = 1
local top      = 1
local rows     = {}
local panel    = nil
local header   = nil
local hint     = nil


local function Redraw()
	if header then
		if busy then
			local done, total = REPLAYDB:GetProgress()
			header:settext(("Buscando replays...  %d / %d"):format(done, total))
		elseif noSong then
			header:settext("Selecciona una cancion primero")
		elseif #entries == 0 then
			header:settext("No hay replays de esta cancion")
		else
			header:settext(("Rival  (%d/%d)"):format(sel, #entries))
		end
	end

	for i = 1, ROWS_VISIBLE do
		local row = rows[i]
		if row then
			local idx = top + i - 1
			local e = entries[idx]

			if e then
				row.text:settext(RowText(e))
				row.text:diffuse(idx == sel and color("#FFFFFF") or color("#9AA0AA"))
				row.cursor:visible(idx == sel)
				row.text:visible(true)
			else
				row.text:visible(false)
				row.cursor:visible(false)
			end
		end
	end
end


local function Reload()
	local pn = GetActivePlayer()
	if not pn then return end

	local song = GAMESTATE:GetCurrentSong()
	if not song then
		entries = {}
		noSong = true
		Redraw()
		return
	end

	noSong = false

	local steps = GAMESTATE:GetCurrentSteps(pn)

	entries = REPLAYDB:GetForSteps(song, nil, true, LinkedReplayID(pn, song, steps)) or {}

	local all = REPLAYDB:GetAll() or {}
	local sameSong = 0
	for _, e in ipairs(all) do
		if e.SongTitle == song:GetDisplayMainTitle() then sameSong = sameSong + 1 end
	end

	Trace(("[Rival] %s: %d en el indice, %d con ese titulo, %d tras filtrar")
		:format(song:GetDisplayMainTitle(), #all, sameSong, #entries))

	sel = 1
	top = 1
	Redraw()
end


local function Choose()
	local e = entries[sel]
	if not e then return end

	GAMESTATE:Env()[ENV_PATH]   = e.Path
	GAMESTATE:Env()[ENV_NAME]   = e.Name
	GAMESTATE:Env()[ENV_PLAYER] = e.PlayerIndex

	SCREENMAN:SystemMessage("Rival: " .. e.Name)
end


local function ClearRival(quiet)
	GAMESTATE:Env()[ENV_PATH]   = nil
	GAMESTATE:Env()[ENV_NAME]   = nil
	GAMESTATE:Env()[ENV_PLAYER] = nil

	if not quiet then
		SCREENMAN:SystemMessage("Sin rival")
	end
end


local function Move(delta)
	if #entries == 0 then return end

	sel = math.max(1, math.min(#entries, sel + delta))

	if sel < top then
		top = sel
	elseif sel > top + ROWS_VISIBLE - 1 then
		top = sel - ROWS_VISIBLE + 1
	end

	Redraw()
end


local function CanOpen()
	if REPLAYDB == nil then
		Trace("[Rival] este build no tiene REPLAYDB")
		return false
	end

	local pn = GetActivePlayer()
	if not pn then
		Trace("[Rival] no hay jugador activo")
		return false
	end

	if not IsSingle(pn) then
		Trace("[Rival] el style no es de 5 columnas")
		return false
	end

	return true
end


local function SetOpen(self, b)
	if b and not CanOpen() then
		return
	end

	open = b
	self:visible(b)

	if not b then return end

	REPLAYDB:Refresh()

	busy = REPLAYDB:IsScanning()
	Redraw()

	if busy then
		self:queuecommand("Poll")
	else
		Reload()
	end
end


local function InputHandler(event)
	if not open then return false end
	if event.type == "InputEventType_Release" then return false end

	local b = event.GameButton

	if b == "Start" or b == "Center" then
		Choose()
		SetOpen(panel, false)
		return true
	elseif b == "Select" then
		ClearRival()
		SetOpen(panel, false)
		return true
	elseif b == "Back" then
		SetOpen(panel, false)
		return true
	end

	return false
end


local t = Def.ActorFrame{}

local registered = false

t[#t+1] = Def.Actor{
	OnCommand = function(self)
		self:queuecommand("RegisterKey")
	end,

	RegisterKeyCommand = function(self)
		if registered then return end

		local screen = SCREENMAN:GetTopScreen()
		if not screen then
			self:sleep(0.5):queuecommand("RegisterKey")
			return
		end

		screen:AddInputCallback(function(event)
			if event.type == "InputEventType_FirstPress"
			   and event.DeviceInput.button == TOGGLE_KEY then
				MESSAGEMAN:Broadcast("OpenRivalPicker")
				return true
			end
		end)

		registered = true
	end,
}


t[#t+1] = Def.ActorFrame{
	InitCommand = function(self)
		panel = self
		self:Center():visible(false)
	end,

	OnCommand = function(self)
		self:queuecommand("RegisterNav")
	end,

	RegisterNavCommand = function(self)
		local screen = SCREENMAN:GetTopScreen()
		if not screen then
			self:sleep(0.5):queuecommand("RegisterNav")
			return
		end

		screen:AddInputCallback(InputHandler)
	end,

	PollCommand = function(self)
		if not open then return end

		busy = REPLAYDB:IsScanning()
		Redraw()

		if busy then
			self:sleep(0.1):queuecommand("Poll")
		else
			Reload()
		end
	end,

	OpenRivalPickerMessageCommand = function(self)
		SetOpen(self, not open)
	end,

	CurrentSongChangedMessageCommand = function(self)
		if GAMESTATE:Env()[ENV_PATH] then
			ClearRival(true)
		end

		if REPLAYDB == nil then return end

		if open and not busy then Reload() end
	end,

	Def.Quad{
		InitCommand = function(self)
			self:zoomto(PANEL_W, PANEL_H):diffuse(0,0,0,1)
		end,
	},

	Def.BitmapText{
		Font = "Common Normal",
		InitCommand = function(self)
			header = self
			self:xy(-PANEL_W/2 + 16, -PANEL_H/2 + 20)
				:halign(0):zoom(0.6):settext("")
		end,
	},

}

for i = 1, ROWS_VISIBLE do
	local y = -PANEL_H/2 + 52 + (i - 1) * ROW_H

	t[#t][#t[#t]+1] = Def.Quad{
		InitCommand = function(self)
			rows[i] = rows[i] or {}
			rows[i].cursor = self
			self:xy(0, y):zoomto(PANEL_W - 24, ROW_H - 4)
				:diffuse(0.1,0.1,0.1,1):visible(false)
		end,
	}

	t[#t][#t[#t]+1] = Def.BitmapText{
		Font = "Common Normal",
		InitCommand = function(self)
			rows[i] = rows[i] or {}
			rows[i].text = self
			self:xy(-PANEL_W/2 + 20, y):halign(0):zoom(0.5):settext("")
		end,
	}
end

return t
