local receptUp   = THEME:GetMetric("Player", "ReceptorArrowsYStandard") - 87
local receptDown = THEME:GetMetric("Player", "ReceptorArrowsYReverse")
local yoffset    = receptDown - receptUp

local STALL_SECONDS = 5.0

local MAX_REMOTE = 3


local SPEC_MARGIN       = 8
local SPEC_2P_INSET     = 0.05
local SPEC_2P_DROP      = 30
local SPEC_2P_ZOOM      = 1.20
local MIRROR_GAP        = 0.90
local LABEL_BG_ZOOM     = 0.40
local BAR_DIST          = 52
local LABEL_DIST        = 64
local LABEL_EXTRA       = 26
local LABEL_TOP_SAFE    = 20
-- Single con 1 solo layout (espejo, no espectador) px que el nombre baja por debajo del lifebar
-- Mas grande = mas abajo negativo = por encima del lifebar
local MIRROR_LABEL_DROP = 26
-- Single con 1 solo layout (espejo) tamaño del nombre y su fondo (1 = normal)
local MIRROR_LABEL_ZOOM = 0.7
-- Single con 2 o 3 layouts: nombre y fondo un poco mas chicos (1 = normal)
local MULTI_LABEL_ZOOM  = 0.75
local SPEC_FIT_BOOST    = 1.00
local SPEC_FIT_BOOST_D  = 1.18
local SPEC_ZOOM_MAX     = { 1.60, 1.35, 1.05 }
local SPEC_ZOOM_MAX_D   = { 1.10, 1.10, 0.75 }


local LAYOUT_DEBUG        = false
local LAYOUT_DEBUG_COUNT  = 3
local LAYOUT_DEBUG_SPEC   = false
local LAYOUT_DEBUG_DOUBLE = nil
local LAYOUT_DEBUG_STYLEW = nil


local function GetActivePlayer()
	local humans = GAMESTATE:GetEnabledPlayers()
	if #humans == 0 then return nil end

	local master = GAMESTATE:GetMasterPlayerNumber()
	for _, pn in ipairs(humans) do
		if pn == master then return pn end
	end
	return humans[1]
end


--local function SaniNetFieldsEnabled()
--	if not PREFSMAN:PreferenceExists("SaniNetNoteField") then return true end
--	return PREFSMAN:GetPreference("SaniNetNoteField") == true
--end


local function AmISpectator(pn)
	if LAYOUT_DEBUG then return LAYOUT_DEBUG_SPEC end

	local ps = GAMESTATE:GetPlayerState(pn)
	if not ps then return false end

	for _, lvl in ipairs({ "ModsLevel_Current", "ModsLevel_Song", "ModsLevel_Stage", "ModsLevel_Preferred" }) do
		local po = ps:GetPlayerOptions(lvl)
		if po and po:Spectator() then return true end
	end
	return false
end


local t = Def.ActorFrame{}

--if not SaniNetFieldsEnabled() then
--	Trace("[SaniNet] SaniNetNoteField off")
--	return t
--end

local human = GetActivePlayer()
if not human then
	return t
end

local style = GAMESTATE:GetCurrentStyle(human)
if not style then
	Trace("[SaniNet] no style")
	return t
end

local iCols = style:ColumnsPerPlayer()
if iCols ~= 5 and iCols ~= 10 then
	Trace(("[SaniNet] estilo no soportado (%d columnas)"):format(iCols))
	return t
end

local bDouble    = (iCols == 10)
local bSpectator = AmISpectator(human)

local bFakeDouble = false
if LAYOUT_DEBUG and LAYOUT_DEBUG_DOUBLE ~= nil and LAYOUT_DEBUG_DOUBLE ~= bDouble then
	bFakeDouble = true
	bDouble = LAYOUT_DEBUG_DOUBLE
end

if bDouble and not bSpectator then
	Trace("[SaniNet] double jugando: sin espacio para campos remotos")
	return t
end

-- La barra double usa arte propio (SG-*DOUBLE*) con un ancho nativo distinto.
local useDoubleBar = bDouble


local side = (human == PLAYER_1) and 1 or -1
local midX = SCREEN_CENTER_X + side * (SCREEN_WIDTH * 0.25)

--1v1
local midXVs = SCREEN_CENTER_X + side * (SCREEN_WIDTH * 0.182)

local styleW = style:GetWidth(human)
if not styleW or styleW <= 0 then
	styleW = bDouble and 500 or 250
end

if bFakeDouble then
	styleW = bDouble and (styleW * 2) or (styleW / 2)
end

if LAYOUT_DEBUG and LAYOUT_DEBUG_STYLEW then
	styleW = LAYOUT_DEBUG_STYLEW
end


-- Lifebar (mismo que ScreenGameplayPlayer1)

local function ListFiles(dir)
	if not FILEMAN then
		return nil
	end

	for _, flags in ipairs({ { false, true }, { false, false }, { true, true } }) do
		local ok, list = pcall(function()
			return FILEMAN:GetDirListing(dir, flags[1], flags[2])
		end)
		if ok and type(list) == "table" and #list > 0 then
			return list
		end
	end

	return nil
end


local function HasLifeBarArt(dir, wantDouble)
	local patterns = wantDouble
		and { "sg-backbardouble", "sg-realbarouble", "sg-glowbaroublep", "sg-tip" }
		or  { "sg-backbarone", "sg-realbarone", "sg-glowbaronep", "sg-tip" }

	local files = ListFiles(dir .. "/")
	if files then
		for _, pattern in ipairs(patterns) do
			local found = false
			for _, name in ipairs(files) do
				if string.find(string.lower(tostring(name)), pattern, 1, true) then
					found = true
					break
				end
			end
			if not found then
				return false
			end
		end

		return true
	end

	if FindFileWithPatternOnDirectory then
		local all = true
		local legacy = wantDouble
			and { "SG-BACKBARDOUBLE", "SG-REALBARDOUBLE", "SG-GLOWBARDOUBLEP", "SG-TIP" }
			or  { "SG-BACKBARONE", "SG-REALBARONE", "SG-GLOWBARONEP", "SG-TIP" }
		for _, pattern in ipairs(legacy) do
			local ok, name = pcall(FindFileWithPatternOnDirectory, dir .. "/", pattern)
			if not ok or type(name) ~= "string" or name == "-" then
				all = false
			end
		end
		if all then
			return true
		end
		return false
	end

	return nil
end


local function GetLifeBarPath(wantDouble)
	local activeTheme = THEME:GetCurThemeName()
	local defaultPath = "/Themes/" .. activeTheme .. "/Graphics/ScreenGamePlay_ui/lifebar/default"

	local skin = "none"
	if getCustomOptionValuePlayer then
		local ok, opt = pcall(getCustomOptionValuePlayer, human, "lifebarSkin")
		if ok and type(opt) == "string" and opt ~= "" then
			skin = opt
		end
	end

	local path = defaultPath
	if getPathSkinLifeBar then
		local ok, p = pcall(getPathSkinLifeBar, skin)
		if ok and type(p) == "string" and p ~= "" then
			path = p
		end
	end

	if path ~= defaultPath and HasLifeBarArt(path, wantDouble) == false then
		Trace(("[SaniNet] el skin '%s' no tiene el arte del lifebar, usando default"):format(tostring(skin)))
		path = defaultPath
	end

	if HasLifeBarArt(path, wantDouble) == false then
		local sharedPath = "/Themes/xsanity/Graphics/ScreenGamePlay_ui/lifebar/default"
		if path ~= sharedPath and HasLifeBarArt(sharedPath, wantDouble) ~= false then
			Trace(("[SaniNet] usando arte de lifebar compartido: %s"):format(sharedPath))
			path = sharedPath
		end
	end

	Trace(("[SaniNet] lifebar skin=%s path=%s art=%s double=%s"):format(
		tostring(skin), tostring(path), tostring(HasLifeBarArt(path, wantDouble)),
		tostring(wantDouble)))

	return path
end


local lifeBarPath = GetLifeBarPath(useDoubleBar)

-- Geometria de la barra segun single/double
local BAR_NATIVE_W = useDoubleBar and 736 or 370
local lifeBarScale = styleW / BAR_NATIVE_W
local dangerThreshold = tonumber(THEME:GetMetric("LifeMeterBar", "DangerThreshold")) or 0.25

-- Geometria nativa de la barra segun single/double
local PULSE_SPRITE_W = 370
local PULSE_W        = useDoubleBar and 740 or 370
local PULSE_MAX      = useDoubleBar and 736 or 369
local PULSE_X        = useDoubleBar and -3  or -1
local SWEEP          = useDoubleBar and 200 or 120
local TIP_X          = useDoubleBar and -16 or -14
local TIP_TRAVEL     = useDoubleBar and 735 or 363

local function LB(v)
	return v * lifeBarScale
end


local function UpdateRemoteLife(life, v)
	v = math.max(0, math.min(1, v))

	local danger = v < dangerThreshold
	local dead   = v <= 0.001

	-- Beat para el pulso (SG-PULSE) y el glow rojo
	local beat, part = 0, 0
	local songpos = nil
	local ps = GAMESTATE:GetPlayerState(human)
	if ps then
		songpos = ps:GetSongPosition()
	end
	if songpos then
		local scroll = songpos:GetCurScroll(human) or 1
		beat = songpos:GetSongBeat() * scroll
		part = clamp(beat % 1, 0, 1)
	end

	local pulse = life:GetChild("Pulse")
	if pulse then
		-- Igual que el Beat del tema, pero recortado al borde izq de la barra
		local scroll = 1
		if songpos then
			scroll = songpos:GetCurScroll(human) or 1
		end

		local moved     = math.max(0, part - 0.1) * SWEEP * scroll
		local rightEdge = math.min(PULSE_MAX, PULSE_X + PULSE_W * v - moved)

		if rightEdge <= 0 then
			pulse:visible(false)
		else
			pulse:visible(true)
			pulse:x(0)
			pulse:zoomx(rightEdge * lifeBarScale / PULSE_SPRITE_W)
		end
	end

	local back = life:GetChild("Back")
	if back then
		back:setstate(danger and 1 or 0)
	end

	local fill = life:GetChild("Fill")
	if fill then
		fill:setstate(dead and 2 or (danger and 1 or 0))
		local aux = v >= 0.99 and 0 or 0.1
		fill:cropright(1 - v + aux)
	end

	local tip = life:GetChild("Tip")
	if tip then
		tip:setstate((danger and not dead) and 1 or 0)
		tip:x(LB(TIP_X + TIP_TRAVEL * v))
	end

	local red = life:GetChild("RedGlow")
	if red then
		red:visible(danger and not dead)
		if songpos then
			local eff = scale(part, 0, 0.7, 1, 0)
			if (songpos:GetDelay() or false) and part == 0 then eff = 0 end
			if beat < 0 then eff = 0 end
			red:diffusealpha(eff)
		end
	end

	local rainbow = life:GetChild("RainbowGlow")
	if rainbow then
		rainbow:visible(v >= 0.999)
	end
end


local function BuildLifeBar()
	local yOffsetBase = -2;
	local bar = Def.ActorFrame{
		Name = "Life",
		InitCommand = function(self)
			self:visible(false)
			self:zoomy(1.25);
		end;
	}

	if not lifeBarPath then
		bar[#bar+1] = Def.Quad{
			Name = "Back",
			InitCommand = function(self)
				self:halign(0):zoomto(styleW, 6):diffuse(color("0,0,0,0.6"))
			end,
		}

		bar[#bar+1] = Def.Quad{
			Name = "Fill",
			InitCommand = function(self)
				self:halign(0):zoomto(0, 6):diffuse(color("0.25,1,0.45,1"))
			end,
		}

		return bar
	end

	bar[#bar+1] = LoadActor(lifeBarPath .. (useDoubleBar and "/SG-BACKBARDOUBLE" or "/SG-BACKBARONE")) .. {
		Name = "Back",
		InitCommand = function(self)
			self:halign(0):x(LB(useDoubleBar and 740 or 371)):y(yOffsetBase):rotationy(180)
			self:zoomx((useDoubleBar and 0.99 or 0.96) * lifeBarScale):zoomy((useDoubleBar and 0.7 or 0.8) * lifeBarScale)
			self:animate(false)
		end,
	}

	bar[#bar+1] = LoadActor(lifeBarPath .. "/SG-PULSE") .. {
		Name = "Pulse",
		InitCommand = function(self)
			self:halign(0):x(0):y(yOffsetBase)
			self:zoomx(0):zoomy(lifeBarScale)
			self:diffusealpha(0.9)
		end,
	}

	bar[#bar+1] = LoadActor(lifeBarPath .. (useDoubleBar and "/SG-REALBARDOUBLE" or "/SG-REALBARONE")) .. {
		Name = "Fill",
		InitCommand = function(self)
			self:halign(0):x(0):y(yOffsetBase)
			self:zoom(lifeBarScale)
			self:animate(false)
			self:cropright(1)
		end,
	}

	bar[#bar+1] = LoadActor(lifeBarPath .. (useDoubleBar and "/SG-GLOWBARDOUBLEP" or "/SG-GLOWBARONEP")) .. {
		Name = "RedGlow",
		InitCommand = function(self)
			self:halign(1):x(LB(useDoubleBar and 758 or 389)):y(yOffsetBase)
			self:zoomx((useDoubleBar and 0.99 or 1.01) * lifeBarScale):zoomy((useDoubleBar and 0.8 or 1.0) * lifeBarScale)
			self:animate(false):setstate(1)
			self:diffusealpha(0.9)
			self:visible(false)
		end,
	}

	bar[#bar+1] = LoadActor(lifeBarPath .. (useDoubleBar and "/SG-GLOWBARDOUBLEP" or "/SG-GLOWBARONEP")) .. {
		Name = "RainbowGlow",
		InitCommand = function(self)
			self:halign(1):x(LB(useDoubleBar and 758 or 384)):y(yOffsetBase)
			self:zoomx((useDoubleBar and 0.99 or 1.0) * lifeBarScale)
				:zoomy((useDoubleBar and 0.8 or 0.9) * lifeBarScale)
			self:animate(false):setstate(0)
			self:visible(false)
		end,
		OnCommand = function(self)
			self:diffuseblink():effectperiod(0.05):effectcolor1(1,1,1,1):effectcolor2(1,1,1,0)
		end,
	}

	bar[#bar+1] = LoadActor(lifeBarPath .. (useDoubleBar and "/SG-GLOWBARDOUBLEP" or "/SG-GLOWBARONEP")) .. {
		Name = "LeftGlow",
		InitCommand = function(self)
			self:halign(0):x(LB(useDoubleBar and 762 or 384)):y(yOffsetBase):rotationy(180)
			self:zoom(lifeBarScale)
			self:animate(false):setstate(2)
		end,
	}

	bar[#bar+1] = LoadActor(lifeBarPath .. "/SG-TIP") .. {
		Name = "Tip",
		InitCommand = function(self)
			self:halign(0):x(LB(TIP_X)):y(yOffsetBase)
			self:zoom(lifeBarScale)
			self:animate(false):setstate(0)
			self:draworder(4)
		end,
		OnCommand = function(self)
			self:diffuseblink():effectperiod(0.05):effectcolor1(1,1,1,1):effectcolor2(1,1,1,0)
		end,
	}

	return bar
end


local function GetSpectatorPlacement(iSlot, iCount)
	local cellW = SCREEN_WIDTH / iCount
	local x     = cellW * (iSlot - 0.5)

	local boost   = bDouble and SPEC_FIT_BOOST_D or SPEC_FIT_BOOST
	local maxTbl  = bDouble and SPEC_ZOOM_MAX_D or SPEC_ZOOM_MAX
	local zoomMax = maxTbl[iCount] or maxTbl[#maxTbl]

	local zoom = ((cellW - SPEC_MARGIN) / styleW) * boost
	zoom = math.min(zoom, zoomMax)
	zoom = math.max(zoom, 0.20)

	-- Double espectador con un solo layout: receptor y lifebar 35% mas grandes
	if bDouble then
		if iCount == 1 then
			zoom = zoom * 1.35
		end
	elseif iCount > 2 then
		-- Single espectador con 3 layouts: mismo aumento del 50%
		zoom = zoom * 1.5
	elseif iCount == 2 then
		-- Single espectador con 2 layouts: zoom reducido respecto al 35% anterior
		zoom = zoom * SPEC_2P_ZOOM
	end

	-- Con 2 layouts single, acercar un poco cada campo al centro
	if not bDouble and iCount == 2 then
		local inset = cellW * SPEC_2P_INSET
		x = x + ((iSlot == 1) and inset or -inset)
	end

	local receptorY = SCREEN_CENTER_Y - SCREEN_HEIGHT * 0.34

	-- Con 2 layouts single, bajar un poco el layout y su lifebar
	if not bDouble and iCount == 2 then
		receptorY = receptorY + SPEC_2P_DROP
	end

	-- Evitar que el label y su fondo se recorten por arriba
	local labelOffset = LABEL_DIST * zoom + LABEL_EXTRA * lifeBarScale
	if receptorY < LABEL_TOP_SAFE + labelOffset then
		receptorY = LABEL_TOP_SAFE + labelOffset
	end

	local runway = SCREEN_HEIGHT * 0.78

	return {
		x         = x,
		receptorY = receptorY,
		zoom      = zoom,
		runway    = runway,
	}
end


local function GetPlayerPlacement(iSlot, iCount)
	if iCount <= 1 then
		midX = midXVs;		
		return {
			x = midX,
			receptorY = nil,
			zoom = nil,
			runway = nil,
		}
	end

	local iRows = math.ceil(iCount / 2)
	local iCol  = (iSlot - 1) % 2
	local iRow  = math.floor((iSlot - 1) / 2)

	local cellW = SCREEN_WIDTH * 0.25
	local cellH = (SCREEN_HEIGHT * 0.9) / iRows

	-- Con 2+ campos remotos el receptor y el lifebar crecen un 50%
	local zoom = math.min(0.55, (cellW - 20) / styleW) * 1.7

	local runway = cellH * 0.62

	local top = SCREEN_CENTER_Y - (SCREEN_HEIGHT * 0.9) / 2

	-- Si la ultima fila queda con un solo campo, se centra horizontalmente
	local x = midX + (iCol == 0 and -cellW * 0.5 or cellW * 0.5)
	if iSlot == iCount and iCount % 2 == 1 then
		x = midX
	end

	return {
		x = x,
		receptorY = top + iRow * cellH + cellH * 0.18,
		zoom = zoom,
		runway = runway,
	}
end


local function GetPlacement(iSlot, iCount)
	if bSpectator then
		return GetSpectatorPlacement(iSlot, iCount)
	end
	return GetPlayerPlacement(iSlot, iCount)
end


local fields = {}
local slotOf = {}
local nameOf = {}
local modsOf = {}
local gotLife = {}
local iActive = 0


local preRemote = {}
if not LAYOUT_DEBUG and SANINET and SANINET.GetRoomPlayers then
	local mine = SANINET:GetConnectionId()
	for _, p in ipairs(SANINET:GetRoomPlayers()) do
		local id = p.Slot or p.Position
		if id ~= nil and p.ConnectionId ~= mine and not p.Spectator and #preRemote < MAX_REMOTE then
			local skin = nil
			if p.Slot and SANINET.GetPlayerNoteSkin then
				skin = SANINET:GetPlayerNoteSkin(p.Slot)
			end
			preRemote[#preRemote+1] = {
				id   = id,
				name = p.Username or "",
				mods = p.Mods or "",
				skin = skin,
			}
		end
	end
end


for i = 1, MAX_REMOTE do
	local pre = preRemote[i]
	local screenHeightTargetDrawPlayer = SCREEN_HEIGHT;
	
	
	if bSpectator == false then
		if #preRemote == 2 then
			screenHeightTargetDrawPlayer = 500;
		elseif #preRemote > 2 then
			screenHeightTargetDrawPlayer = 300;
		end;
	end;

	if LAYOUT_DEBUG then
		if LAYOUT_DEBUG_SPEC == false then
			if LAYOUT_DEBUG_COUNT == 2 then
				screenHeightTargetDrawPlayer = 500
			elseif LAYOUT_DEBUG_COUNT > 2 then
				screenHeightTargetDrawPlayer = 300
			end;
		end;
	end;



	t[#t+1] = Def.ActorFrame{
		Name = "Remote" .. i,
		FOV = 45,

		InitCommand = function(self)
			self:visible(false)
			fields[i] = self
			self:SetUpdateFunction(function(s)
				local field = s:GetChild("Field")
				local life = s:GetChild("Life")
				if not (field and life) then return end

				local v = field:GetLife()
				if v ~= nil then
					gotLife[i] = true
				elseif not gotLife[i] then
					-- mientras carga
					v = 0.5
				end

				life:visible(v ~= nil)
				if v then
					v = math.max(0, math.min(1, v))
					if lifeBarPath then
						UpdateRemoteLife(life, v)
					else
						local fill = life:GetChild("Fill")
						if fill then
							fill:zoomto(styleW * v, 6)
						end
					end
				end
			end)
		end,

		Def.NoteField{
			Name       = "Field",
			Player     = human,
			Clock      = "Player",
			Live       = true,
			NoteSkin   = pre and pre.skin or nil,

			YReverseOffsetPixels = yoffset,
			--DrawDistanceBeforeTargetsPixels = 300 ,
			DrawDistanceBeforeTargetsPixels = screenHeightTargetDrawPlayer ,
			ShowJudgment = true,
			JudgmentY = -72 ,

			InitCommand = function(self)
				self:y(yoffset / 2)
				if pre and pre.mods ~= "" then
					self:SetMods(pre.mods)
					modsOf[i] = pre.mods
				end
			end,
		},

		BuildLifeBar(),

		LoadActor(THEME:GetPathG("", "profiles/resp_th_base_perfil")) .. {
			Name = "LabelBG",
			InitCommand = function(self)
				self:diffusealpha(1)
			end,
		},

		Def.BitmapText{
			Name = "Label",
			Font = "_gsans flex medium",
			InitCommand = function(self)
				self:zoom(1):shadowlength(1):settext("")
			end,
		},
	}
end



local function ApplyMirrorGeometry(frame)
	local screen = SCREENMAN:GetTopScreen()
	if not screen then return false end

	local p = screen:GetChild("Player" .. ToEnumShortString(human))
	if not p then return false end

	frame:xy(midX, p:GetY() + receptUp):zoom(p:GetZoom())
	return true
end


local function Layout()
	for i = 1, MAX_REMOTE do
		local frame = fields[i]
		if frame then
			if i > iActive then
				frame:visible(false)
			else
				local place = GetPlacement(i, iActive)
				local field = frame:GetChild("Field")
				local label = frame:GetChild("Label")

				if place.receptorY == nil then
					if not ApplyMirrorGeometry(frame) then
						frame:xy(midX, receptUp):zoom(1)
					end
				else
					frame:xy(place.x, place.receptorY):zoom(place.zoom)
				end

				if field and place.runway then
					local span = place.runway / (place.zoom or 1)
					field:SetDrawDistance(math.floor(-span * 0.15), math.floor(span))
				end

				local z = place.zoom
				if not z then
					local ok, fz = pcall(function() return frame:GetZoom() end)
					if ok and type(fz) == "number" and fz > 0 then
						z = fz
					end
				end
				if not z or z <= 0 then z = 1 end

				local fy = 0
				local okY, gy = pcall(function() return frame:GetY() end)
				if okY and type(gy) == "number" then fy = gy end

				Trace(("[SaniNet] layout %d/%d x=%.0f y=%.0f zoom=%.2f espectador=%s"):format(
					i, iActive, place.x or midX, fy, z, tostring(bSpectator)))

				-- Distancia barra/nombre sobre el receptor:
				-- con varios jugadores escala con el campo para quedar pegada al receptor;
				-- en single 1 layout (espejo) el nombre va pegado al lifebar.
				local gapScale = z
				if place.receptorY == nil then
					gapScale = z * MIRROR_GAP
				end

				local labelBG = frame:GetChild("LabelBG")

				local labelZoom = 1.0
				local bgZoom    = LABEL_BG_ZOOM
				local labelY

				if place.receptorY == nil then
					-- Single 1 layout (espejo): nombre mas chico y pegado debajo del lifebar.
					labelZoom = MIRROR_LABEL_ZOOM
					bgZoom    = LABEL_BG_ZOOM * MIRROR_LABEL_ZOOM

					local bgH = 0
					if labelBG then
						local okh, h = pcall(function() return labelBG:GetHeight() end)
						if okh and type(h) == "number" and h > 0 then
							bgH = h * bgZoom
						end
					end

					local labelOffset = BAR_DIST * gapScale - MIRROR_LABEL_DROP

					-- Nunca dejar que el fondo del nombre se salga por arriba:
					-- si no entra, se baja hasta el limite seguro.
					local maxOffset = fy - LABEL_TOP_SAFE - bgH * 0.5
					if labelOffset > maxOffset then
						labelOffset = maxOffset
					end

					labelY = -labelOffset / z
				else
					-- Single con 2 o 3 layouts: nombre y fondo un poco mas chicos.
					if not bDouble and iActive >= 2 then
						labelZoom = MULTI_LABEL_ZOOM
						bgZoom    = LABEL_BG_ZOOM * MULTI_LABEL_ZOOM
					end

					labelY = -(LABEL_DIST * gapScale + LABEL_EXTRA * lifeBarScale) / z
				end

				if labelBG then
					labelBG:y(labelY):zoom(bgZoom / z)
				end

				if label then
					label:y(labelY):zoom(labelZoom / z):settext(nameOf[i] or "")
				end

				local life = frame:GetChild("Life")
				if life then
					life:x(-styleW / 2):y(-(BAR_DIST * gapScale) / z)
				end

				frame:visible(true)
			end
		end
	end
end


local function SlotFor(iRemoteId, sName)
	local iSlot = slotOf[iRemoteId]

	if iSlot then
		if sName and sName ~= "" and nameOf[iSlot] ~= sName then
			nameOf[iSlot] = sName
			Layout()
		end
		return iSlot
	end

	if iActive >= MAX_REMOTE then
		return nil
	end

	iActive = iActive + 1
	slotOf[iRemoteId] = iActive
	nameOf[iActive] = (sName ~= "" and sName) or ("P" .. iRemoteId)

	Trace(("[SaniNet] rival nuevo: %s (id %d) -> hueco %d"):format(
		nameOf[iActive], iRemoteId, iActive))

	Layout()
	return iActive
end


local function PreassignFromRoom()
	for _, pre in ipairs(preRemote) do
		SlotFor(pre.id, pre.name)
	end
end


local function SetupDebugLayout()
	iActive = math.min(LAYOUT_DEBUG_COUNT, MAX_REMOTE)
	for i = 1, iActive do
		nameOf[i] = ("DEBUG %d"):format(i)
	end

	Trace(("[SaniNet] layoutDebug: %d campos, %s%s, %s, styleW %.0f"):format(
		iActive,
		bDouble and "double" or "single",
		bFakeDouble and " (simulado)" or "",
		bSpectator and "espectador" or "jugador",
		styleW))

	Layout()
end


t[#t+1] = Def.Actor{
	Name = "SaniNetRouter",

	SaniNetGameplayEventsMessageCommand = function(self, param)
		if LAYOUT_DEBUG then return end
		if not param then return end

		local iRemoteId = param.Slot or param.Position
		if iRemoteId == nil then return end

		if SANINET and param.Slot and SANINET:IsSpectator(param.Slot) then return end

		local iSlot = SlotFor(iRemoteId, param.Username)
		if not iSlot then return end

		local frame = fields[iSlot]
		if not frame then return end

		local field = frame:GetChild("Field")
		if not field then return end

		local sMods = param.Mods
		if sMods == nil and SANINET and param.Slot then
			sMods = SANINET:GetPlayerMods(param.Slot)
		end

		if sMods and sMods ~= "" and modsOf[iSlot] ~= sMods then
			modsOf[iSlot] = sMods
			field:SetMods(sMods)
		end

		if param.Ev and #param.Ev > 0 then
			field:PushEvents(param.Ev, param.T0 or 0)
		end

		if param.L and #param.L > 0 then
			field:PushLife(param.L)
		end

		if param.C and #param.C > 0 then
			field:PushCombo(param.C)
		end

		if param.V and #param.V > 0 then
			field:PushVisuals(param.V)
		end

		if param.Tn then
			field:StreamChunk(param.Tn)
		end
	end,

	OnCommand = function(self)
		if not LAYOUT_DEBUG then
			bSpectator = AmISpectator(human)
			Trace(("[SaniNet] OnCommand: espectador=%s, rivales=%d"):format(tostring(bSpectator), #preRemote))
			for i = 1, MAX_REMOTE do
				local field = fields[i] and fields[i]:GetChild("Field")
				if field then
					field:SetStreamFollowMusic(true)
				end
			end

			PreassignFromRoom()
			Layout()
		end

		if LAYOUT_DEBUG then
			SetupDebugLayout()
		end
		self:queuecommand("StallCheck")
	end,

	StallCheckCommand = function(self)
		if not LAYOUT_DEBUG then
			if iActive == 1 and not bSpectator and fields[1] then
				ApplyMirrorGeometry(fields[1])
			end

			for i = 1, iActive do
				local frame = fields[i]
				local field = frame and frame:GetChild("Field")
				if field then
					local ago = field:GetSecondsSinceLastPush()
					frame:diffusealpha((ago >= 0 and ago > STALL_SECONDS) and 0.35 or 1)
				end
			end
		end

		self:sleep(0.5):queuecommand("StallCheck")
	end,
}

return t
