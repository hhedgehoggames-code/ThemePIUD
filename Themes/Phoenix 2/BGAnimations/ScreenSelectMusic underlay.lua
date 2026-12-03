local function GetSongBannerPath(song)
    if not song then
        return THEME:GetPathG("", "_blank.png");
    end;

	--local backgroundPath = 	song:GetBackgroundPath()
    local backgroundPath = 	song:GetBannerPath()
	 
    -- Fallback to song's preview video or background
	if backgroundPath and FILEMAN:DoesFileExist(backgroundPath) then
        return backgroundPath
    end

    -- Fallback to theme defaults
    return PREFSMAN:GetPreference("GenericPreview") and THEME:GetPathG("", "GenericPreview") or THEME:GetPathG("", "Common nopreview")
end

local function GetBannerSong(song)		
	local dataBannerSong = {generic=0,bpath=""};
	if (song ~= nil) then
		local sbackground = song:GetBannerPath();
		if (sbackground ~= nil) then
			if FILEMAN:DoesFileExist( sbackground ) then
				--self:LoadFromCachedBanner( sbackground );
				dataBannerSong["generic"]=0;
				dataBannerSong["bpath"]=sbackground;
				return dataBannerSong;
			else
				dataBannerSong["generic"]=1;
				dataBannerSong["bpath"]=PREFSMAN:GetPreference("GenericPreview") and THEME:GetPathG("", "GenericPreview") or THEME:GetPathG("", "Common nopreview");
				return dataBannerSong;					
			end;
		else
				dataBannerSong["generic"]=1;
				dataBannerSong["bpath"]=PREFSMAN:GetPreference("GenericPreview") and THEME:GetPathG("", "GenericPreview") or THEME:GetPathG("", "Common nopreview");
				return dataBannerSong;					
		end;	
	end;	

    if not song then
		dataBannerSong["generic"]=1;
		dataBannerSong["bpath"]=PREFSMAN:GetPreference("GenericPreview") and THEME:GetPathG("", "GenericPreview") or THEME:GetPathG("", "Common nopreview");
		return dataBannerSong;					
    end;
end

local function GetPreviewVidOnly(song)
    local respData = {path="",novideo=true};

    if not song then
    	respData["path"] = THEME:GetPathG("", "_blank.png");
        return respData;
    end;

    local previewPath = 	song:GetPreviewVidPath()
    local sPrevFolder = "/Previews_HD/";


	if previewPath and #previewPath > 1 then
        local customPath = sPrevFolder .. previewPath
        if FILEMAN:DoesFileExist(customPath) then
        	respData["path"] = customPath;
        	respData["novideo"] = false;
            return respData;
        end
   end;

    -- Fallback to song's preview video or background
    if song:HasPreviewVid() and FILEMAN:DoesFileExist(previewPath) then
		if ActorUtil.GetFileType(previewPath) == "FileType_Movie" then
			respData["path"] = previewPath;
			respData["novideo"] = false;
			return respData;
		else
			--return THEME:GetPathG("", "_blank.png");
			respData["path"] = "";
			return respData;			
		end;
    end


    respData["path"] = PREFSMAN:GetPreference("GenericPreview") and THEME:GetPathG("", "GenericPreview") or THEME:GetPathG("", "_blank.png")
    return respData;
end

local function ResolveOptionalThemeGraphic(name)
    local ok, path = pcall(function()
        return THEME:GetPathG("", name);
    end);

    if ok and path and path ~= "" and FILEMAN:DoesFileExist(path) then
        return path;
    end;

    return nil;
end;

local function GetChannelPreviewPath()
    local custom = ResolveOptionalThemeGraphic("ScreenSelectMusic/ChannelPreview");
    if custom then return custom; end;

    local generic = PREFSMAN:GetPreference("GenericPreview")
        and ResolveOptionalThemeGraphic("GenericPreview")
        or nil;

    if generic then return generic; end;
    return THEME:GetPathG("", "Common nopreview");
end;



-- ================================================================
-- Limites visuales del preview.

local PREVIEW_TOP_MARGIN = SCREEN_HEIGHT * 0.085;
local PREVIEW_BOTTOM_FROM_CENTER = SCREEN_HEIGHT * 0.020;
local PREVIEW_TITLE_OFFSET_Y = 22;
local PREVIEW_MAX_W = SCREEN_WIDTH * 0.46;

local PREVIEW_TOP_ABS = SCREEN_TOP + PREVIEW_TOP_MARGIN;
local PREVIEW_BOTTOM_ABS = SCREEN_CENTER_Y + PREVIEW_BOTTOM_FROM_CENTER + PREVIEW_TITLE_OFFSET_Y;
local PREVIEW_AVAILABLE_H = math.max(1, PREVIEW_BOTTOM_ABS - PREVIEW_TOP_ABS);

local PREVIEW_CENTER_W = math.min(PREVIEW_MAX_W, PREVIEW_AVAILABLE_H * 16 / 9);
local PREVIEW_H = PREVIEW_CENTER_W * 9 / 16;
local PREVIEW_CENTER_ABS_Y = PREVIEW_TOP_ABS + PREVIEW_H * 0.5;
local PREVIEW_Y = PREVIEW_CENTER_ABS_Y - SCREEN_CENTER_Y;

local PREVIEW_SIDE_W   = (SCREEN_WIDTH - PREVIEW_CENTER_W) * 0.5;
local PREVIEW_LEFT_X   = -(PREVIEW_CENTER_W + PREVIEW_SIDE_W) * 0.5;
local PREVIEW_RIGHT_X  =  (PREVIEW_CENTER_W + PREVIEW_SIDE_W) * 0.5;
local PREVIEW_SEAM_X   = PREVIEW_CENTER_W * 0.5;

local PREVIEW_TITLE_Y = PREVIEW_CENTER_ABS_Y + PREVIEW_H * 0.5 + SCREEN_HEIGHT * 0.035;


-- Video inferior colocado justo debajo de title.png.
local TITLE_ZOOM_X = 1;
local TITLE_ZOOM_Y = 0.7;
local LOWER_BG_VIDEO_GAP = 0;
local LOWER_BG_VIDEO_ALPHA = 0.8;
local LOWER_BG_VIDEO_BOTTOM = SCREEN_BOTTOM;


local PHOENIX_PIXELS_IN_PERFORMANCE = true;

local PHOENIX_PIXEL_COLS = 11;
local PHOENIX_PIXEL_ROWS = 11;
local PHOENIX_PIXEL_SIZE = math.max(9, math.floor(SCREEN_WIDTH / 50) * 1.20);
--local PHOENIX_PIXEL_SIZE = math.max(7, math.floor(SCREEN_WIDTH / 50));
local PHOENIX_PIXEL_COLUMN_DELAY = 0.045;
local PHOENIX_PIXEL_TRAVEL = math.max(14, SCREEN_WIDTH * 0.012);

-- Margenes interiores 
local PHOENIX_PIXEL_MARGIN_X = PHOENIX_PIXEL_SIZE * 0.55;
local PHOENIX_PIXEL_MARGIN_Y = PHOENIX_PIXEL_SIZE * 0.55;

-- ================================================================
-- Constantes de la cuadricula LED (se crean UNA sola vez)
-- ================================================================
local LED_BASE_COLOR = color("#f36448");
local LED_GLOW_OFF   = color("1.00,0.42,0.28,0");
local LED_GLOW_ON    = color("1.00,0.42,0.28,0.14");


local LED_PALETTE = {
    color("#FFE0A3"),
    color("#FFB071"),
    color("#FF816F"),
    color("#F36F8E"),
};


local LED_PATTERN_COUNT = 8;


local LED_SWEEP_TOTAL =
    (PHOENIX_PIXEL_COLS - 1) * PHOENIX_PIXEL_COLUMN_DELAY
    + 0.030 + 0.040 + 0.355 + 0.02;



local previewMoveDir = "next";


local previewInChannelWheel = false;

local function IsChannelWheelActive()
    local ok, state = pcall(function()
        return GAMESTATE:GetSelectionState();
    end);

    if ok and state ~= nil then
        return state == "SelectingChannel";
    end;

    return previewInChannelWheel;
end;

local function IsMusicWheelActive()
    return not IsChannelWheelActive();
end;
local PREVIEW_CHANGE_NEXT_PATH = THEME:GetPathG("", "ScreenSelectMusic/preview_change/PreviewNext 5x3");
local PREVIEW_CHANGE_PREV_PATH = THEME:GetPathG("", "ScreenSelectMusic/preview_change/PreviewPrev 5x3");
local PREVIEW_CHANGE_FRAMES = 15;
local PREVIEW_CHANGE_TIME = 0.25;
local PREVIEW_CHANGE_FRAME_TIME = PREVIEW_CHANGE_TIME / PREVIEW_CHANGE_FRAMES;
local PREVIEW_MOVIE_START_DELAY = 0.08;
local PREVIEW_CHANGE_Y = -SCREEN_HEIGHT * 0.13; 
-- ================================================================
-- PERFORMANCE MODE PORTADO DEL ORIGINAL DE XSANITY
--
-- Tipo 0: modo normal.
-- Tipo 1: conserva el preview de video.
-- Tipo 2 o superior: evita decodificar el preview y usa el fondo estatico de la cancion.
-- ================================================================
local function NormalizePerformanceModeValue(value)
    if type(value) == "number" then
        return value;
    end;

    if type(value) == "boolean" then
        return value and 2 or 0;
    end;

    if type(value) == "string" then
        local numericValue = tonumber(value);
        if numericValue then
            return numericValue;
        end;

        local lowered = string.lower(value);
        if lowered == "true"
            or lowered == "on"
            or lowered == "yes"
            or lowered == "performance" then
            return 2;
        end;
    end;

    return 0;
end;

local function GetPerformanceModeTypeSafe()
    if type(getPerformanceModeType) == "function" then
        local ok, performanceType = pcall(getPerformanceModeType);
        if ok then
            return NormalizePerformanceModeValue(performanceType);
        end;
    end;


    local performanceType = 0;

    if GAMESTATE:IsHumanPlayer(PLAYER_1)
        and type(getCustomOptionValuePlayer) == "function" then
        performanceType = math.max(
            performanceType,
            NormalizePerformanceModeValue(
                getCustomOptionValuePlayer(PLAYER_1, "performance_mode")
            )
        );
    end;

    if GAMESTATE:IsHumanPlayer(PLAYER_2)
        and type(getCustomOptionValuePlayer) == "function" then
        performanceType = math.max(
            performanceType,
            NormalizePerformanceModeValue(
                getCustomOptionValuePlayer(PLAYER_2, "performance_mode")
            )
        );
    end;

    return performanceType;
end;

local function IsPerformanceModeActive()
    return GetPerformanceModeTypeSafe() > 0;
end;

local function IsMoviePath(path)
    if not path or path == "" or not FILEMAN:DoesFileExist(path) then
        return false;
    end;

    return ActorUtil.GetFileType(path) == "FileType_Movie";
end;

local function ResetPreviewActorGeometry(actor)
    actor:stoptweening();
    actor:zoom(1);
    actor:zoomx(1);
    actor:zoomy(1);
    actor:cropleft(0);
    actor:cropright(0);
    actor:croptop(0);
    actor:cropbottom(0);
end;


local function PrepareSharedMoviePreviewActor(
    actor,
    path,
    width,
    xPos,
    mirrored,
    decodeMovie
)
    if not actor or not path or path == "" then
        if actor then actor:visible(false); end;
        return false;
    end;

    ResetPreviewActorGeometry(actor);

    pcall(function()
        actor:SetDecodeMovie(decodeMovie == true);
    end);

    local needsLoad =
        actor._loadedMediaPath ~= path
        or actor._loadedMediaMode ~= "movie";

    if needsLoad then
        actor:visible(false);
        actor:LoadBackground(path);
        actor._loadedMediaPath = path;
        actor._loadedMediaMode = "movie";
        actor._loadedStaticPath = nil;

 
        if decodeMovie then
            pcall(function() actor:position(0); end);
        end;
    end;

    actor:scaletoclipped(width, PREVIEW_H);
    actor:xy(xPos, PREVIEW_Y);
    actor:visible(true);
    actor:diffusealpha(0);

    if mirrored then
        actor:zoomx(-math.abs(actor:GetZoomX()));
        actor:diffuse(0.55, 0.72, 0.82, 1);
    else
        actor:zoomx(math.abs(actor:GetZoomX()));
        actor:diffuse(1, 1, 1, 1);
    end;

    return true;
end;

local function ReleaseMovieSourceOnly(controller)
    if not controller then return; end;

    local previewNames = {
        "PreviewLeft",
        "PreviewRight",
        "PreviewCenter"
    };

    for _, name in ipairs(previewNames) do
        local actor = controller:GetChild(name);
        if actor then
            pcall(function() actor:SetDecodeMovie(false); end);
        end;
    end;
end;

local function PrepareStaticPreviewActor(actor, path, width, xPos, mirrored)
    if not actor or not path or path == "" then
        if actor then actor:visible(false); end;
        return;
    end;

    ResetPreviewActorGeometry(actor);
    pcall(function() actor:SetDecodeMovie(false); end);

    if actor._loadedMediaPath ~= path
        or actor._loadedMediaMode ~= "static" then
        actor:LoadBackground(path);
        actor._loadedMediaPath = path;
        actor._loadedMediaMode = "static";
        actor._loadedStaticPath = path;
    end;

    actor:scaletoclipped(width, PREVIEW_H);
    actor:xy(xPos, PREVIEW_Y);
    actor:visible(true);
    actor:diffusealpha(0);

    if mirrored then
        actor:zoomx(-math.abs(actor:GetZoomX()));
        actor:diffuse(0.55, 0.72, 0.82, 1);
    else
        actor:zoomx(math.abs(actor:GetZoomX()));
        actor:diffuse(1, 1, 1, 1);
    end;
end;

local function ReleasePreviewSource(controller)
    if not controller then return; end;

    local previewNames = {
        "PreviewLeft",
        "PreviewRight",
        "PreviewCenter"
    };
    local blankPath = THEME:GetPathG("", "_blank.png");

    for _, name in ipairs(previewNames) do
        local actor = controller:GetChild(name);
        if actor then
            actor:stoptweening();
            actor:diffusealpha(0);
            actor:visible(false);
            pcall(function() actor:SetDecodeMovie(false); end);

            if actor._loadedMediaPath then
                actor:LoadBackground(blankPath);
            end;

            actor._loadedMediaPath = nil;
            actor._loadedMediaMode = nil;
            actor._loadedStaticPath = nil;
        end;
    end;

    local pixelNames = { "LeftPixels", "RightPixels" };
    for _, name in ipairs(pixelNames) do
        local actor = controller:GetChild(name);
        if actor then
            actor:playcommand("ClosePreview");
            actor:visible(false);
        end;
    end;
end;

local PREVIEW_COMMAND_TARGETS = {
    "PreviewLeft",
    "PreviewRight",
    "PreviewCenter",
    "LeftPixels",
    "RightPixels"
};

local function PlayPreviewCommand(frame, commandName)
    for i = 1, #PREVIEW_COMMAND_TARGETS do
        local actor = frame:GetChild(PREVIEW_COMMAND_TARGETS[i]);
        if actor then
            actor:playcommand(commandName);
        end;
    end;
end;

local function PhoenixPreviewActor(name, xPos, width, mirrored, finalAlpha)
    return Def.Sprite{
        Name=name;
        InitCommand=function(self)
            self:xy(xPos, PREVIEW_Y);
            self:visible(false);
            self:SetTextureFiltering(true);
            pcall(function() self:SetDecodeMovie(false); end);
            self._loadedMediaPath = nil;
            self._loadedMediaMode = nil;
        end;

    
        PrepareMovieTextureCommand=function(self)
            if self._loadedMediaMode ~= "movie" then
                self:visible(false);
                return;
            end;

            ResetPreviewActorGeometry(self);
            self:scaletoclipped(width, PREVIEW_H);
            self:xy(xPos, PREVIEW_Y);
            self:visible(true);
            self:diffusealpha(0);

            if mirrored then
                self:zoomx(-math.abs(self:GetZoomX()));
                self:diffuse(0.55, 0.72, 0.82, 1);
            else
                self:zoomx(math.abs(self:GetZoomX()));
                self:diffuse(1, 1, 1, 1);
            end;
        end;

        OpenPreviewCommand=function(self)
            if not self:GetVisible() then return; end;

            self:stoptweening();

            local targetZoomX = self:GetZoomX();
            self:diffusealpha(0);

            if mirrored then
                self:zoomx(targetZoomX * 0.92);
                self:sleep(0.045);
                self:decelerate(0.20);
                self:zoomx(targetZoomX);
                self:diffusealpha(finalAlpha);
            else
                self:zoomx(targetZoomX * 0.025);
                self:decelerate(0.23);
                self:zoomx(targetZoomX);
                self:diffusealpha(finalAlpha);
            end;
        end;

        ClosePreviewCommand=function(self)
            if not self:GetVisible() then return; end;

            self:stoptweening();
            local targetZoomX = self:GetZoomX();

            if mirrored then
                self:accelerate(0.09);
                self:zoomx(targetZoomX * 0.94);
                self:diffusealpha(0);
            else
                self:accelerate(0.11);
                self:zoomx(targetZoomX * 0.04);
                self:diffusealpha(0);
            end;
        end;

        OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
    };
end;



local function PhoenixPixelField(name, side)
    local seamX = side * PREVIEW_SEAM_X;

    local gridWidth  = math.max(1, PREVIEW_SIDE_W - PHOENIX_PIXEL_MARGIN_X * 2);
    local gridHeight = math.max(1, PREVIEW_H - PHOENIX_PIXEL_MARGIN_Y * 2);

    local stepX = gridWidth  / math.max(1, PHOENIX_PIXEL_COLS - 1);
    local stepY = gridHeight / math.max(1, PHOENIX_PIXEL_ROWS - 1);

    local COLS, ROWS = PHOENIX_PIXEL_COLS, PHOENIX_PIXEL_ROWS;
    local cellCount = COLS * ROWS;

    local homeX, cellSize, colDelay, homeY = {}, {}, {}, {};

    for row = 1, ROWS do
        homeY[row] = -PREVIEW_H * 0.5 + PHOENIX_PIXEL_MARGIN_Y + (row - 1) * stepY;
    end;

    local field = Def.ActorFrame{ Name=name };
    local grid  = Def.ActorFrame{ Name="Grid" };

    for col = 1, COLS do
        local columnRatio = (col - 1) / math.max(1, COLS - 1);
        homeX[col]    = side * (PHOENIX_PIXEL_MARGIN_X + (col - 1) * stepX);
        cellSize[col] = PHOENIX_PIXEL_SIZE * (0.88 + columnRatio * 0.20);
        colDelay[col] = (col - 1) * PHOENIX_PIXEL_COLUMN_DELAY;

        local colFrame = Def.ActorFrame{
            Name = "Col" .. col;
            InitCommand = function(self)
                self:xy(homeX[col], 0);
                self:diffusealpha(0);
            end;
        };

        for row = 1, ROWS do
            colFrame[#colFrame+1] = Def.Quad{
                Name = "Cell" .. row;
                InitCommand = function(self)
                    self:xy(0, homeY[row]);
                    self:zoomto(cellSize[col], cellSize[col]);
                    self:blend("BlendMode_Add");
                    self:diffuse(LED_BASE_COLOR);
                end;
            };
        end;

        grid[#grid+1] = colFrame;
    end;

  
    local patterns = {};
    for p = 1, LED_PATTERN_COUNT do
        local peak, tint = {}, {};
        for i = 1, cellCount do
            if math.random() < 0.16 then
                peak[i] = 0.06 + math.random() * 0.12;
            else
                peak[i] = 0.38 + math.random() * 0.58;
            end;
            local c = math.random();
            if     c < 0.14 then tint[i] = 1;
            elseif c < 0.38 then tint[i] = 2;
            elseif c < 0.82 then tint[i] = 3;
            else                 tint[i] = 4; end;
        end;
        patterns[p] = { peak = peak, tint = tint };
    end;

    local cols, cells = {}, {};
    local gridActor = nil;
    local sweepActive = false;
    local lastPattern = 0;

    local function CacheChildren(frame)
        if gridActor then return; end;
        gridActor = frame:GetChild("Grid");
        for col = 1, COLS do
            local cf = gridActor:GetChild("Col" .. col);
            cols[col] = cf;
            for row = 1, ROWS do
                cells[(col - 1) * ROWS + row] = cf:GetChild("Cell" .. row);
            end;
        end;
    end;

    local function KillSweep()
        if not gridActor then return; end;
        for col = 1, COLS do
            cols[col]:stoptweening();
            cols[col]:diffusealpha(0);
        end;
        gridActor:visible(false);
        sweepActive = false;
    end;

    local function StartSweep()
        local p = math.random(LED_PATTERN_COUNT);
        if p == lastPattern then p = (p % LED_PATTERN_COUNT) + 1; end;
        lastPattern = p;

        local peakT, tintT = patterns[p].peak, patterns[p].tint;
        local travel = PHOENIX_PIXEL_TRAVEL;
        local startShift = side * stepX * 0.55;

        for col = 1, COLS do
          
            local base = (col - 1) * ROWS;
            for row = 1, ROWS do
                local i = base + row;
                local c = cells[i];
                c:diffuse(LED_PALETTE[tintT[i]]);
                c:diffusealpha(peakT[i]);
            end;

          
            local a, hx = cols[col], homeX[col];
            a:stoptweening();
            a:xy(hx - startShift, 0);
            a:diffusealpha(0);
            a:sleep(colDelay[col]);
            a:decelerate(0.070);
            a:x(hx);
            a:diffusealpha(1);
            a:linear(0.100);
            a:x(hx + side * travel * 0.38);
            a:diffusealpha(0.80);
            a:accelerate(0.185);
            a:x(hx + side * travel);
            a:diffusealpha(0);
        end;
    end;

    field.InitCommand = function(self)
        self:xy(seamX, PREVIEW_Y);
        self:diffusealpha(0);
        CacheChildren(self);
        gridActor:visible(false);
    end;

    field.OpenPreviewCommand = function(self)
        if not self:GetVisible() then return; end;
        CacheChildren(self);

        self:stoptweening();
        self:xy(seamX, PREVIEW_Y);
        self:diffusealpha(1);

        gridActor:visible(true);
        StartSweep();
        sweepActive = true;

        self:sleep(LED_SWEEP_TOTAL);
        self:queuecommand("SweepDone");
    end;

    field.SweepDoneCommand = function(self)
        if gridActor then gridActor:visible(false); end;
        sweepActive = false;
    end;

    field.ClosePreviewCommand = function(self)
        if sweepActive then KillSweep(); end;
        self:stoptweening();
        self:diffusealpha(0);
    end;

    field.OffCommand = function(self)
        if sweepActive then KillSweep(); end;
        self:stoptweening();
        self:linear(0.15);
        self:diffusealpha(0);
    end;

    field[#field+1] = grid;
    return field;
end;

-- ================================================================
-- ================================================================
local function PreviewChangeAnim(animName, path)
    local function HideAnim(self)
        self:stoptweening();
        pcall(function() self:animate(false); end);
        self:setstate(0);
        self:visible(false);
        self:diffusealpha(0);
    end;

    return LoadActor(path)..{
        Name=animName;

        InitCommand=function(self)
            self:xy(0, PREVIEW_CHANGE_Y);
            self:zoomto(SCREEN_WIDTH - 4 - 2, SCREEN_HEIGHT - 4 - 2);
            self:animate(false);
            self:setstate(0);
            self:visible(false);
            self:diffusealpha(0);
            self._frame = 0;

            self._native = pcall(function()
                self:SetAllStateDelays(PREVIEW_CHANGE_FRAME_TIME);
            end);


            pcall(function() self:loop(false); end);
        end;

        PlayOnceCommand=function(self)
            self:stoptweening();
            self:setstate(0);
            self:visible(true);
            self:diffusealpha(1);

            if self._native then
                self._frame = 0;
                self:animate(true);
                
                self:sleep(PREVIEW_CHANGE_TIME - PREVIEW_CHANGE_FRAME_TIME * 0.5);
                self:queuecommand("FinishFX");
            else
                self._frame = 0;
                self:sleep(PREVIEW_CHANGE_FRAME_TIME);
                self:queuecommand("AdvanceFrame");
            end;
        end;

        FinishFXCommand=function(self)
            HideAnim(self);
        end;

     
        AdvanceFrameCommand=function(self)
            self._frame = (self._frame or 0) + 1;

            if self._frame < PREVIEW_CHANGE_FRAMES then
                self:setstate(self._frame);
                self:sleep(PREVIEW_CHANGE_FRAME_TIME);
                self:queuecommand("AdvanceFrame");
            else
                self:visible(false);
                self:diffusealpha(0);
            end;
        end;

        SongChosenMessageCommand=function(self) HideAnim(self); end;
        FinalizedMessageCommand=function(self) HideAnim(self); end;
        OffCommand=function(self) HideAnim(self); end;
    };
end;

local t = Def.ActorFrame { };

-- PERFORMANCE MODE / PREVIEW PRINCIPAL

t[#t+1] = Def.ActorFrame{
    InitCommand=cmd(Center);
    VisibleCommand=cmd(visible,true);
    HideCommand=cmd(visible,false);

    SelectChannelMessageCommand=cmd(stoptweening;queuecommand,"Visible");
    ChannelChosenMessageCommand=cmd(stoptweening;queuecommand,"Visible");
    OffCommand=cmd(stoptweening;sleep,.15;easeinquad,.3;diffusealpha,0;queuecommand,"Hide");

    FinalizedMessageCommand=function(self)
        self:stoptweening();
        self:linear(0.15);
        self:diffusealpha(0);
    end;

    Def.ActorFrame{
        Name="PhoenixPreviewContainer";
        OnCommand=cmd(diffusealpha,0;accelerate,.15;diffusealpha,1;);
        OffCommand=cmd(stoptweening;sleep,.1;accelerate,.25;diffusealpha,0;);

        Def.ActorFrame{
            Name="PreviewController";

            UpdateCommand=function(self)
                local song = GAMESTATE:GetCurrentSong();

                
                if not song then
                    if not self._hasPreview then
                        self:queuecommand("LoadInitialChannelPreview");
                    end;
                    return;
                end;

                local previewData = GetPreviewVidOnly(song);
                local bannerPath = GetSongBannerPath(song);

                self:GetChild("gBanner")
                    :stoptweening()
                    :Load(bannerPath)
                    :scaletoclipped(SCREEN_WIDTH, SCREEN_HEIGHT)
                    :diffusealpha(0.23);

                
                
                local performanceType = GetPerformanceModeTypeSafe();
                local performanceActive = performanceType > 0;
                local disablePreviewMovie = performanceType >= 2;

                if disablePreviewMovie then
                    previewData["novideo"] = true;
                end;

                local showPixels =
                    (not performanceActive)
                    or PHOENIX_PIXELS_IN_PERFORMANCE;
                self._lastShowPixels = showPixels;
                self:GetChild("LeftPixels"):visible(showPixels);
                self:GetChild("RightPixels"):visible(showPixels);

                local mediaPath = previewData["path"];
                local useMovie = false;

                if not previewData["novideo"] and mediaPath and mediaPath ~= "" then
                    useMovie = IsMoviePath(mediaPath);
                end;

                if not useMovie then
                    mediaPath = bannerPath;
                end;

                if not mediaPath or mediaPath == "" or not FILEMAN:DoesFileExist(mediaPath) then
                    mediaPath = THEME:GetPathG("", "Common nopreview");
                    useMovie = false;
                end;

                self._pendingPreviewMode = useMovie and "movie" or "static";
                self._pendingPreviewPath = mediaPath;
                self._pendingPreviewSong = song;

                if useMovie then
                    
                    PrepareSharedMoviePreviewActor(
                        self:GetChild("PreviewCenter"),
                        mediaPath,
                        PREVIEW_CENTER_W,
                        0,
                        false,
                        true
                    );

                    PrepareSharedMoviePreviewActor(
                        self:GetChild("PreviewLeft"),
                        mediaPath,
                        PREVIEW_SIDE_W,
                        PREVIEW_LEFT_X,
                        true,
                        false
                    );

                    PrepareSharedMoviePreviewActor(
                        self:GetChild("PreviewRight"),
                        mediaPath,
                        PREVIEW_SIDE_W,
                        PREVIEW_RIGHT_X,
                        true,
                        false
                    );

                    self:stoptweening();
                    self:sleep(PREVIEW_MOVIE_START_DELAY);
                    self:queuecommand("ShowMoviePreview");
                else
                    ReleaseMovieSourceOnly(self);

                    PrepareStaticPreviewActor(
                        self:GetChild("PreviewLeft"),
                        mediaPath,
                        PREVIEW_SIDE_W,
                        PREVIEW_LEFT_X,
                        true
                    );

                    PrepareStaticPreviewActor(
                        self:GetChild("PreviewRight"),
                        mediaPath,
                        PREVIEW_SIDE_W,
                        PREVIEW_RIGHT_X,
                        true
                    );

                    PrepareStaticPreviewActor(
                        self:GetChild("PreviewCenter"),
                        mediaPath,
                        PREVIEW_CENTER_W,
                        0,
                        false
                    );

                    self._lastPreviewMode = "static";
                    self._lastPreviewPath = mediaPath;
                    self._lastPreviewSong = song;
                    self._hasPreview = true;
                    self._pendingPreviewMode = nil;
                    self._pendingPreviewPath = nil;
                    self._pendingPreviewSong = nil;

                    self:diffusealpha(1);
                    PlayPreviewCommand(self, "OpenPreview");
                end;
            end;

            
            LoadInitialChannelPreviewCommand=function(self)
                if self._hasPreview then return; end;

                local mediaPath = ResolveOptionalThemeGraphic(
                    "ScreenSelectMusic/ChannelPreview"
                );

                if not mediaPath then
                    return;
                end;

                ReleaseMovieSourceOnly(self);

                self:GetChild("gBanner")
                    :stoptweening()
                    :Load(mediaPath)
                    :scaletoclipped(SCREEN_WIDTH, SCREEN_HEIGHT)
                    :diffusealpha(0.23);

                self._lastShowPixels = true;
                self:GetChild("LeftPixels"):visible(true);
                self:GetChild("RightPixels"):visible(true);

                PrepareStaticPreviewActor(
                    self:GetChild("PreviewLeft"),
                    mediaPath,
                    PREVIEW_SIDE_W,
                    PREVIEW_LEFT_X,
                    true
                );

                PrepareStaticPreviewActor(
                    self:GetChild("PreviewRight"),
                    mediaPath,
                    PREVIEW_SIDE_W,
                    PREVIEW_RIGHT_X,
                    true
                );

                PrepareStaticPreviewActor(
                    self:GetChild("PreviewCenter"),
                    mediaPath,
                    PREVIEW_CENTER_W,
                    0,
                    false
                );

                self._lastPreviewMode = "static";
                self._lastPreviewPath = mediaPath;
                self._lastPreviewSong = nil;
                self._hasPreview = true;

                self:diffusealpha(1);
                PlayPreviewCommand(self, "OpenPreview");
            end;

            
            RestoreHeldPreviewCommand=function(self)
                local mode = self._pendingPreviewMode or self._lastPreviewMode;
                local path = self._pendingPreviewPath or self._lastPreviewPath;

                if mode == "movie" and path
                    and path ~= "" and FILEMAN:DoesFileExist(path) then

                    PrepareSharedMoviePreviewActor(
                        self:GetChild("PreviewCenter"),
                        path,
                        PREVIEW_CENTER_W,
                        0,
                        false,
                        true
                    );

                    PrepareSharedMoviePreviewActor(
                        self:GetChild("PreviewLeft"),
                        path,
                        PREVIEW_SIDE_W,
                        PREVIEW_LEFT_X,
                        true,
                        false
                    );

                    PrepareSharedMoviePreviewActor(
                        self:GetChild("PreviewRight"),
                        path,
                        PREVIEW_SIDE_W,
                        PREVIEW_RIGHT_X,
                        true,
                        false
                    );

                    self._lastPreviewMode = "movie";
                    self._lastPreviewPath = path;
                    self._lastPreviewSong =
                        self._pendingPreviewSong or self._lastPreviewSong;
                    self._hasPreview = true;
                elseif mode == "static" and path
                    and path ~= "" and FILEMAN:DoesFileExist(path) then

                    PrepareStaticPreviewActor(
                        self:GetChild("PreviewLeft"),
                        path,
                        PREVIEW_SIDE_W,
                        PREVIEW_LEFT_X,
                        true
                    );

                    PrepareStaticPreviewActor(
                        self:GetChild("PreviewRight"),
                        path,
                        PREVIEW_SIDE_W,
                        PREVIEW_RIGHT_X,
                        true
                    );

                    PrepareStaticPreviewActor(
                        self:GetChild("PreviewCenter"),
                        path,
                        PREVIEW_CENTER_W,
                        0,
                        false
                    );

                    self._hasPreview = true;
                end;

                if self._hasPreview then
                    local showPixels = self._lastShowPixels;
                    if showPixels == nil then showPixels = true; end;

                    self:GetChild("LeftPixels"):visible(showPixels);
                    self:GetChild("RightPixels"):visible(showPixels);
                    self:diffusealpha(1);
                    PlayPreviewCommand(self, "OpenPreview");
                else
                    self:queuecommand("LoadInitialChannelPreview");
                end;
            end;

            ShowMoviePreviewCommand=function(self)
                if self._pendingPreviewMode ~= "movie" then return; end;

                local center = self:GetChild("PreviewCenter");
                local movieReady = center
                    and center:GetVisible()
                    and center._loadedMediaMode == "movie"
                    and center._loadedMediaPath == self._pendingPreviewPath;

                if not movieReady then
                    -- Fallback directo al fondo de la cancion. No se vuelve a llamar Update para evitar ciclos de carga.
                    local song = self._pendingPreviewSong
                        or GAMESTATE:GetCurrentSong();
                    local mediaPath = GetSongBannerPath(song);

                    if not mediaPath or mediaPath == ""
                        or not FILEMAN:DoesFileExist(mediaPath) then
                        mediaPath = THEME:GetPathG("", "Common nopreview");
                    end;

                    ReleaseMovieSourceOnly(self);

                    PrepareStaticPreviewActor(
                        self:GetChild("PreviewLeft"),
                        mediaPath,
                        PREVIEW_SIDE_W,
                        PREVIEW_LEFT_X,
                        true
                    );

                    PrepareStaticPreviewActor(
                        self:GetChild("PreviewRight"),
                        mediaPath,
                        PREVIEW_SIDE_W,
                        PREVIEW_RIGHT_X,
                        true
                    );

                    PrepareStaticPreviewActor(
                        self:GetChild("PreviewCenter"),
                        mediaPath,
                        PREVIEW_CENTER_W,
                        0,
                        false
                    );

                    self._lastPreviewMode = "static";
                    self._lastPreviewPath = mediaPath;
                    self._lastPreviewSong = song;
                    self._hasPreview = true;
                    self._pendingPreviewMode = nil;
                    self._pendingPreviewPath = nil;
                    self._pendingPreviewSong = nil;

                    self:diffusealpha(1);
                    PlayPreviewCommand(self, "OpenPreview");
                    return;
                end;

                
                pcall(function()
                    self:GetChild("PreviewCenter"):SetDecodeMovie(true);
                    self:GetChild("PreviewLeft"):SetDecodeMovie(false);
                    self:GetChild("PreviewRight"):SetDecodeMovie(false);
                end);

                self._lastPreviewMode = "movie";
                self._lastPreviewPath = self._pendingPreviewPath;
                self._lastPreviewSong = self._pendingPreviewSong;
                self._hasPreview = true;
                self._pendingPreviewMode = nil;
                self._pendingPreviewPath = nil;
                self._pendingPreviewSong = nil;

                self:diffusealpha(1);
                PlayPreviewCommand(self, "OpenPreview");
            end;

            InitCommand=function(self)
                self._inChannelWheel = IsChannelWheelActive();
                previewInChannelWheel = self._inChannelWheel;
                self._hasPreview = false;
                self._lastPreviewMode = nil;
                self._lastPreviewPath = nil;
                self._lastPreviewSong = nil;
                self._pendingPreviewMode = nil;
                self._pendingPreviewPath = nil;
                self._pendingPreviewSong = nil;
                self:queuecommand("Update");
            end;

            CurrentSongChangedMessageCommand=function(self)
               
                
                if self._inChannelWheel or IsChannelWheelActive() then
                    return;
                end;

                local song = GAMESTATE:GetCurrentSong();

                
                if not song then
                    return;
                end;

                -- Evita reiniciar el mismo preview por mensajes duplicados.
                if self._lastPreviewSong and song == self._lastPreviewSong then
                    return;
                end;

                if self._pendingPreviewSong and song == self._pendingPreviewSong then
                    return;
                end;

                self:stoptweening();
                PlayPreviewCommand(self, "ClosePreview");
                self:sleep(PREVIEW_CHANGE_TIME);
                self:queuecommand("Update");
            end;

            NextSongMessageCommand=function(self)
                if self._inChannelWheel or IsChannelWheelActive() then return; end;
                previewMoveDir = "next";
            end;

            PreviousSongMessageCommand=function(self)
                if self._inChannelWheel or IsChannelWheelActive() then return; end;
                previewMoveDir = "prev";
            end;

          
            NextGroupMessageCommand=function(self)
            end;

            PreviousGroupMessageCommand=function(self)
            end;

            
            SelectChannelMessageCommand=function(self)
                self:stoptweening();
                self._inChannelWheel = true;
                previewInChannelWheel = true;
                self:queuecommand("RestoreHeldPreview");
            end;

        
            ChannelChosenMessageCommand=function(self)
                self:stoptweening();
                self._inChannelWheel = false;
                previewInChannelWheel = false;
            end;

            SongChosenMessageCommand=function(self)
            end;

            SongUnchosenMessageCommand=function(self)
            end;

            FinalizedMessageCommand=function(self)
               
            end;

            OffCommand=function(self)
                self:stoptweening();
                PlayPreviewCommand(self, "ClosePreview");
                ReleasePreviewSource(self);
            end;

            Def.Quad{
                Name="Glow";
                InitCommand=cmd(
                    zoomto,SCREEN_WIDTH,SCREEN_HEIGHT;
                    diffuse,color("#20262BFF")
                );
                OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
            };

            Def.Banner{
                Name="gBanner";
                InitCommand=cmd(
                    setsize,SCREEN_WIDTH,SCREEN_HEIGHT;
                    xy,0,0;
                    blend,Blend.Add;
                    diffusealpha,0.23
                );
                OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
            };

            
            Def.Quad{
                Name="bBack";
                InitCommand=cmd(
                    zoomto,SCREEN_WIDTH,SCREEN_HEIGHT;
                    diffuse,color("#000000B8")
                );
                OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
            };

            PhoenixPreviewActor(
                "PreviewLeft",
                PREVIEW_LEFT_X,
                PREVIEW_SIDE_W,
                true,
                0.48
            );

            PhoenixPreviewActor(
                "PreviewRight",
                PREVIEW_RIGHT_X,
                PREVIEW_SIDE_W,
                true,
                0.48
            );

            PhoenixPreviewActor(
                "PreviewCenter",
                0,
                PREVIEW_CENTER_W,
                false,
                1
            );

            -- Degradado oscuro hacia los extremos de la pantalla.
            Def.Quad{
                Name="LeftMirrorShade";
                InitCommand=function(self)
                    self:xy(PREVIEW_LEFT_X, PREVIEW_Y);
                    self:zoomto(PREVIEW_SIDE_W, PREVIEW_H);
                    self:diffuseleftedge(color("#000000D8"));
                    self:diffuserightedge(color("#00000018"));
                end;
                OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
            };

            Def.Quad{
                Name="RightMirrorShade";
                InitCommand=function(self)
                    self:xy(PREVIEW_RIGHT_X, PREVIEW_Y);
                    self:zoomto(PREVIEW_SIDE_W, PREVIEW_H);
                    self:diffuseleftedge(color("#00000018"));
                    self:diffuserightedge(color("#000000D8"));
                end;
                OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
            };

            -- Lineas luminosas que separan el video principal de los espejos.
            Def.Quad{
                InitCommand=cmd(
                    x,-PREVIEW_SEAM_X;
                    y,PREVIEW_Y;
                    zoomto,2,PREVIEW_H;
                    blend,Blend.Add;
                    diffuse,color("#B9FFE56E")
                );
            };

            Def.Quad{
                InitCommand=cmd(
                    x,PREVIEW_SEAM_X;
                    y,PREVIEW_Y;
                    zoomto,2,PREVIEW_H;
                    blend,Blend.Add;
                    diffuse,color("#B9FFE56E")
                );
            };

            -- Paneles verticales translucidos sobre los reflejos.
            Def.Quad{
                InitCommand=cmd(
                    x,PREVIEW_LEFT_X-PREVIEW_SIDE_W*0.20;
                    y,PREVIEW_Y;
                    zoomto,PREVIEW_SIDE_W*0.12,PREVIEW_H;
                    blend,Blend.Add;
                    diffuse,color("#89B8D018")
                );
            };

            Def.Quad{
                InitCommand=cmd(
                    x,PREVIEW_LEFT_X+PREVIEW_SIDE_W*0.23;
                    y,PREVIEW_Y;
                    zoomto,PREVIEW_SIDE_W*0.08,PREVIEW_H;
                    blend,Blend.Add;
                    diffuse,color("#B5D9E51B")
                );
            };

            Def.Quad{
                InitCommand=cmd(
                    x,PREVIEW_RIGHT_X-PREVIEW_SIDE_W*0.23;
                    y,PREVIEW_Y;
                    zoomto,PREVIEW_SIDE_W*0.08,PREVIEW_H;
                    blend,Blend.Add;
                    diffuse,color("#B5D9E51B")
                );
            };

            Def.Quad{
                InitCommand=cmd(
                    x,PREVIEW_RIGHT_X+PREVIEW_SIDE_W*0.20;
                    y,PREVIEW_Y;
                    zoomto,PREVIEW_SIDE_W*0.12,PREVIEW_H;
                    blend,Blend.Add;
                    diffuse,color("#89B8D018")
                );
            };

        
            PhoenixPixelField("LeftPixels", -1);
            PhoenixPixelField("RightPixels", 1);
        };

        
        Def.ActorFrame{
            Name="PreviewChangeFX";

            HideCommand=cmd(
                stoptweening;
                visible,false
            );

            VisibleCommand=cmd(
                visible,true
            );

            StopDirectionalFXCommand=function(self)
                self:stoptweening();

                local nextAnim = self:GetChild("NextAnim");
                local prevAnim = self:GetChild("PrevAnim");

                if nextAnim then
                    nextAnim:stoptweening():visible(false):diffusealpha(0);
                end;

                if prevAnim then
                    prevAnim:stoptweening():visible(false):diffusealpha(0);
                end;
            end;


            SelectChannelMessageCommand=function(self)
                previewInChannelWheel = true;
                self:playcommand("StopDirectionalFX");
                self:visible(false);
            end;

            
            ChannelChosenMessageCommand=function(self)
                previewInChannelWheel = false;
                self:playcommand("StopDirectionalFX");
                self:visible(true);
            end;

            channelEntryCommand=function(self)
                self:playcommand("StopDirectionalFX");
                self:visible(IsMusicWheelActive());
            end;

            InitCommand=function(self)
                previewInChannelWheel = IsChannelWheelActive();
                self:playcommand("channelEntry");
            end;


            NextSongMessageCommand=function(self)
                if previewInChannelWheel or not IsMusicWheelActive() then return; end;
                previewMoveDir = "next";
            end;

            PreviousSongMessageCommand=function(self)
                if previewInChannelWheel or not IsMusicWheelActive() then return; end;
                previewMoveDir = "prev";
            end;

            NextGroupMessageCommand=function(self)
                self:playcommand("StopDirectionalFX");
            end;

            PreviousGroupMessageCommand=function(self)
                self:playcommand("StopDirectionalFX");
            end;

            CurrentSongChangedMessageCommand=function(self)
                if previewInChannelWheel or not IsMusicWheelActive() then
                    self:playcommand("StopDirectionalFX");
                    return;
                end;

                if not self:GetVisible() then return; end;
                self:queuecommand("PlayDirectionalAnim");
            end;

            PlayDirectionalAnimCommand=function(self)
             
                if previewInChannelWheel or not IsMusicWheelActive() then
                    self:playcommand("StopDirectionalFX");
                    return;
                end;

                local nextAnim = self:GetChild("NextAnim");
                local prevAnim = self:GetChild("PrevAnim");

                nextAnim:stoptweening():visible(false):diffusealpha(0);
                prevAnim:stoptweening():visible(false):diffusealpha(0);

                if previewMoveDir == "prev" then
                    prevAnim:playcommand("PlayOnce");
                else
                    nextAnim:playcommand("PlayOnce");
                end;
            end;

            PreviewChangeAnim("NextAnim", PREVIEW_CHANGE_NEXT_PATH);
            PreviewChangeAnim("PrevAnim", PREVIEW_CHANGE_PREV_PATH);
        };
    };
};

t[#t+1] = Def.ActorFrame{
	Name="TitleAndLowerVideo";

	-- Recalcula el area del video usando el borde inferior real de title.png.
	LayoutCommand=function(self)
		local title = self:GetChild("TitleGraphic");
		local video = self:GetChild("LowerBGVideo");

		if not title or not video then return; end;

		local titleBottom =
			title:GetY()
			+ title:GetHeight() * math.abs(title:GetZoomY()) * 0.5;

		local videoTop = titleBottom + LOWER_BG_VIDEO_GAP;
		local videoHeight = math.max(1, LOWER_BG_VIDEO_BOTTOM - videoTop);

		video:stoptweening();
		video:xy(SCREEN_CENTER_X, videoTop + videoHeight * 0.5);
		video:scaletoclipped(SCREEN_WIDTH, videoHeight);
	end;

	RefreshCommand=function(self)
		local title = self:GetChild("TitleGraphic");
		local video = self:GetChild("LowerBGVideo");

		self:playcommand("Layout");

		
		if GAMESTATE:GetGameMode() == 'Basic' then
			if title then
				title:stoptweening():visible(false):diffusealpha(0);
			end;
			if video then
				video:stoptweening():visible(false):diffusealpha(0);
			end;
			return;
		end;

		if title then
			title:stoptweening():visible(true):diffusealpha(1);
		end;

		-- Excepcion intencional: BG inferior permanece activo inclusocon Performance Mode tipo 1, 2 o superior.
		if video then
			video:stoptweening();
			video:visible(true):linear(0.15):diffusealpha(LOWER_BG_VIDEO_ALPHA);
		end;
	end;

	HideCommand=function(self)
		local title = self:GetChild("TitleGraphic");
		local video = self:GetChild("LowerBGVideo");

		if title then
			title:stoptweening():linear(0.15):diffusealpha(0);
		end;

		if video then
			video:stoptweening():linear(0.15):diffusealpha(0);
		end;
	end;

	OnCommand=cmd(queuecommand,"Layout";queuecommand,"Refresh");
	CurrentSongChangedMessageCommand=cmd(queuecommand,"Refresh");
	SongChosenMessageCommand=cmd(queuecommand,"Refresh");
	SongUnchosenMessageCommand=cmd(queuecommand,"Refresh");
	FinalizedMessageCommand=cmd(queuecommand,"Refresh");
	SelectChannelMessageCommand=cmd(queuecommand,"Refresh");
	ChannelChosenMessageCommand=cmd(queuecommand,"Refresh");
	GoBackSelectingGroupMessageCommand=cmd(queuecommand,"Refresh");
	StartSelectingSongMessageCommand=cmd(queuecommand,"Refresh");
	OffCommand=cmd(queuecommand,"Hide");

	-- Se dibuja primero para quedar debajo de title.png.
	LoadActor(THEME:GetPathG("","commonBackground/BG"))..{
		Name="LowerBGVideo";
		InitCommand=cmd(
			visible,false;
			diffusealpha,1;
			SetTextureFiltering,true
		);
	};

	LoadActor(THEME:GetPathG("","ScreenSelectMusic/title.png"))..{
		Name="TitleGraphic";
		InitCommand=cmd(
			x,SCREEN_CENTER_X;
			y,PREVIEW_TITLE_Y;
			rotationz,0;
			zoomx,TITLE_ZOOM_X;
			zoomy,TITLE_ZOOM_Y;
			diffusealpha,1;
			visible,true
		);
	};
};





--FRAME
local frameSelected = "simple";
if frameSelected == nil then
	frameSelected = "simple";
end;
t[#t+1] = LoadActor(THEME:GetPathG("","ScreenSelectMusic/frames/"..frameSelected.."/underlay"))..{
};


--FILTER STEP TYPE MESSAGE (only for 1 player, because with 2 players you can't pick double............. lol)
--if GAMESTATE:GetNumSidesJoined() == 1 then
	t[#t+1] = LoadActor("ScreenSelectMusicLua/filterMessages")..{};
--end;


-- Exit message.
if PREFSMAN:GetPreference("AllowUnjoinShortcut") then
	local langMsgExit = PREFSMAN:GetPreference('Language');
	local imgExitLang = langMsgExit.."_exit";

	t[#t+1] =  Def.ActorFrame
	{
		OnCommand=cmd(x,SCREEN_CENTER_X;y,SCREEN_CENTER_Y+230;;visible,false;zoom,0.7);

		SelectChannelMessageCommand=function(self)
			self:visible(true);
		end;
		ChannelChosenMessageCommand=function(self)
			self:visible(false);
		end;
		LoadActor(THEME:GetPathG("","ScreenSelectMusic/ChannelMessage/"..imgExitLang))..{
			InitCommand=cmd();
		};
	}
end;


--because why not
t[#t+1] = LoadActor("ScreenSelectMusicLua/channelMusicHelper")..{};


t[#t+1] = LoadActor(THEME:GetPathG("","ScreenSelectMusic/artifacts/UnderGroup"))..{

    InitCommand=cmd(
        x,SCREEN_CENTER_X+2;
        y,SCREEN_CENTER_Y-47;
        rotationy,0;
        diffusealpha,0;
        visible,false;
        zoom,0.205;
        zoomx,0.205;
        blend,"BlendMode_Add";
        glow,color("1,1,1,0");
    );

    -- APARECE al entrar a canales
    SelectChannelMessageCommand=function(self)
        self:stoptweening();
        self:visible(true);
        self:linear(0.2);
        self:diffusealpha(1);
    end;

    -- DESAPARECE al entrar a canciones
    ChannelChosenMessageCommand=function(self)
        self:stoptweening();
        self:linear(0.2);
        self:diffusealpha(0);
        self:glow(color("1,1,1,0"));
        self:sleep(0.2);
        self:visible(false);
    end;

    -- REGRESA al volver a grupos
    GoBackSelectingGroupMessageCommand=function(self)
        self:stoptweening();
        self:visible(true);
        self:linear(0.2);
        self:diffusealpha(1);
    end;

    -- FADE OUT + FADE IN
     FlashCommand=function(self)
     if self:GetVisible() then

        self:stoptweening();

        -- Estado inicial: Totalmente visible y sin efectos extras
        self:diffusealpha(1);
        self:glow(color("0,0,0,0")); -- Desactiva cualquier brillo previo

        -- Primera fase: Se desvanece por completo (Fade Out)
        self:linear(0.10);
        self:diffusealpha(0.1);

        -- Segunda fase: Reaparece por completo (Fade In)
        self:linear(0.10);
        self:diffusealpha(1);

     end

    end;

    -- mover wheel
    NextSongMessageCommand=cmd(queuecommand,"Flash");
    PreviousSongMessageCommand=cmd(queuecommand,"Flash");

    NextGroupMessageCommand=cmd(queuecommand,"Flash");
    PreviousGroupMessageCommand=cmd(queuecommand,"Flash");

    OffCommand=cmd(
        stoptweening;
        linear,0.2;
        diffusealpha,0;
    );
};

-- ================================================================
-- ================================================================
-- Glow lateral
local LATERAL_ANIM_ENABLED = true;

local LATERAL_OFFSET_Y = 50;
local LATERAL_SCALE_Y = 1.04;
local LATERAL_SCALE_X = 1.15;
local LATERAL_SIDE_X = -30; 

-- Inclinacion 
local LATERAL_TILT = -3;

local LATERAL_ANIM_PATH_GREEN  = THEME:GetPathG("", "WheelLateralAnim 4x4");
local LATERAL_ANIM_PATH_YELLOW = THEME:GetPathG("", "WheelLateralAnimYellow 4x4");

local LATERAL_ANIM_TOP = 340 / 720;
local LATERAL_ANIM_H   = 300 / 720;
local LATERAL_ANIM_CYCLE = 0.557;
local LATERAL_ANIM_STATES = {
	{0, 8}, {1, 2}, {2, 1}, {3, 2}, {4, 2}, {5, 4}, {6, 2},
	{7, 2}, {8, 2}, {9, 2}, {10, 2}, {11, 3}, {12, 2},
};
local LATERAL_ANIM_TOTAL = 0;
for i = 1, #LATERAL_ANIM_STATES do
	LATERAL_ANIM_TOTAL = LATERAL_ANIM_TOTAL + LATERAL_ANIM_STATES[i][2];
end;

local LATERAL_IMG_PATH = THEME:GetPathG("", "Wheelitemlateral");
local LATERAL_PULSE_ENABLED = true;
local LATERAL_BASE_ALPHA = 1.0;
local LATERAL_PULSE_ALPHA = 0.62;
local LATERAL_PULSE_PERIOD = 0.557;
local LATERAL_PULSE_TINTED = true;

local LATERAL_COLOR_FULL = color("#09ec09");
local LATERAL_COLOR_BASIC = color("#f5fb3a");

if GAMESTATE:GetGameMode() == "Basic" and type(PhoenixSetSelectMusicFullMode) == "function" then
	PhoenixSetSelectMusicFullMode(false);
end;

local function GetLateralIsBasic()
	if GAMESTATE:GetGameMode() ~= "Basic" then
		return false;
	end;
	if type(PhoenixIsSelectMusicFullMode) == "function" and PhoenixIsSelectMusicFullMode() then
		return false;
	end;
	return true;
end;

local function GetLateralColor()
	if GetLateralIsBasic() then
		return LATERAL_COLOR_BASIC;
	end;
	return LATERAL_COLOR_FULL;
end;

local function ApplyLateralColor(self)
	local basic = GetLateralIsBasic();
	
	local names = { "AnimGL", "AnimGR", "AnimYL", "AnimYR" };
	for i = 1, #names do
		local a = self:GetChild(names[i]);
		if a then
			local isYellow = (names[i] == "AnimYL" or names[i] == "AnimYR");
			a:visible(isYellow == basic);
		end;
	end;

	local c = GetLateralColor();
	local base = self:GetChild("LateralBase");
	if base then
		base:diffuse(c);
		base:diffusealpha(LATERAL_BASE_ALPHA);
	end;
	local pulse = self:GetChild("LateralPulse");
	if pulse then
		pulse:diffuse(c);
	end;
end;

local function SetLateralActive(self, active)
	if not active then
		self:stoptweening();
		self:visible(false);
		self:playcommand("StopAnim");
		local pulse = self:GetChild("LateralPulse");
		if pulse then
			pulse:stoptweening();
			pulse:stopeffect();
			pulse:visible(false);
		end;
		return;
	end;
	self:visible(true);
	ApplyLateralColor(self);
	self:playcommand("StartAnim");
	self:playcommand("StartPulse");
end;


local function MakeLateralAnim(name, path, side)
	return LoadActor(path) .. {
		Name = name,
		InitCommand = function(self)
			self:animate(false);
			self:setstate(0);
			self:blend("BlendMode_Add");
			self:halign(0);
			self:valign(0.5);
			self:zoomto(SCREEN_CENTER_X * LATERAL_SCALE_X, SCREEN_HEIGHT * LATERAL_ANIM_H);
			if side < 0 then
				self:x(-SCREEN_CENTER_X + LATERAL_SIDE_X);
			else
				self:x(SCREEN_CENTER_X - LATERAL_SIDE_X);
				self:zoomx(-self:GetZoomX());
			end;
			self:y((LATERAL_ANIM_TOP + LATERAL_ANIM_H / 2) * SCREEN_HEIGHT - SCREEN_CENTER_Y);
			self:rotationz(side < 0 and LATERAL_TILT or -LATERAL_TILT);
			self:visible(false);

			
			local perFrame = LATERAL_ANIM_CYCLE / LATERAL_ANIM_TOTAL;
			local frames = {};
			for i = 1, #LATERAL_ANIM_STATES do
				local s = LATERAL_ANIM_STATES[i];
				frames[i] = { Frame = s[1], Delay = s[2] * perFrame };
			end;

			self._native = pcall(function()
				self:SetStateProperties(frames);
			end);
			self:animate(false);
			self:setstate(0);
		end,

		StartAnimCommand = function(self)
			self:stoptweening();

		
			if not self:GetVisible() then
				pcall(function() self:animate(false); end);
				return;
			end;

			self:setstate(0);

			if self._native then
				self:animate(true);
			else
				
				self.stepIndex = 1;
				self:playcommand("AnimStep");
			end;
		end,

	
		AnimStepCommand = function(self)
			local i = self.stepIndex or 1;
			local s = LATERAL_ANIM_STATES[i];
			self:setstate(s[1]);
			self.stepIndex = (i % #LATERAL_ANIM_STATES) + 1;
			self:sleep(s[2] * (LATERAL_ANIM_CYCLE / LATERAL_ANIM_TOTAL));
			self:queuecommand("AnimStep");
		end,

		StopAnimCommand = function(self)
			self:stoptweening();
			pcall(function() self:animate(false); end);
		end,
	};
end;

local lateralFrame = Def.ActorFrame {
	Name = "LateralFrame",
	InitCommand = function(self)
		self:x(SCREEN_CENTER_X);
        
		self:y(SCREEN_CENTER_Y + LATERAL_OFFSET_Y);
		self:zoomy(LATERAL_SCALE_Y);
		self:visible(false);
		self:draworder(1);
	end,
	OnCommand = function(self)
		SetLateralActive(self, true);
	end,


	FullModeMessageCommand = function(self)
		if type(PhoenixSetSelectMusicFullMode) == "function" then
			PhoenixSetSelectMusicFullMode(true);
		end;
		SetLateralActive(self, true);
	end,

	SelectChannelMessageCommand = function(self)
		SetLateralActive(self, false);
	end,
	ChannelChosenMessageCommand = function(self)
		SetLateralActive(self, true);
	end,

	SongChosenMessageCommand = function(self)
		SetLateralActive(self, false);
	end,
	SongUnchosenMessageCommand = function(self)
		SetLateralActive(self, true);
	end,
};

if LATERAL_ANIM_ENABLED then
	lateralFrame[#lateralFrame + 1] = MakeLateralAnim("AnimGL", LATERAL_ANIM_PATH_GREEN, -1);
	lateralFrame[#lateralFrame + 1] = MakeLateralAnim("AnimGR", LATERAL_ANIM_PATH_GREEN, 1);
	lateralFrame[#lateralFrame + 1] = MakeLateralAnim("AnimYL", LATERAL_ANIM_PATH_YELLOW, -1);
	lateralFrame[#lateralFrame + 1] = MakeLateralAnim("AnimYR", LATERAL_ANIM_PATH_YELLOW, 1);
else
	lateralFrame[#lateralFrame + 1] = LoadActor(LATERAL_IMG_PATH) .. {
		Name = "LateralBase",
		InitCommand = cmd(zoomto, SCREEN_WIDTH, SCREEN_HEIGHT),
	};
	if LATERAL_PULSE_ENABLED then
		lateralFrame[#lateralFrame + 1] = LoadActor(LATERAL_IMG_PATH) .. {
			Name = "LateralPulse",
			InitCommand = cmd(
				zoomto, SCREEN_WIDTH, SCREEN_HEIGHT;
				blend, Blend.Add;
				diffusealpha, LATERAL_PULSE_ALPHA;
				visible, false
			),
			StartPulseCommand = function(self)
				self:stoptweening();
				self:visible(true);
				self:diffuseshift();
				self:effectcolor1(LATERAL_PULSE_TINTED and GetLateralColor() or color("#FFFFFFFF"));
				self:effectcolor2(color("#FFFFFF00"));
				self:effectperiod(LATERAL_PULSE_PERIOD);
			end,
		};
	end;
end;


t[#t + 1] = lateralFrame;


t[#t+1] = LoadActor(THEME:GetPathG("","Green Lightning 5x8.jpg"))..{
	InitCommand=cmd(
		x,SCREEN_CENTER_X;
		y,SCREEN_CENTER_Y+170;
		rotationz,0;
		zoomx,2.5;
		zoomy,0.5;
		blend,"BlendMode_Add";
		diffusealpha,0;
		diffuseshift;
		effectcolor1,1,1,1,1;
		effectcolor2,1,1,1,0.7;
		effectperiod,2;
	);

	CurrentSongChangedMessageCommand=function(self)
		if GAMESTATE:GetGameMode() == 'Basic' then
			self:visible(false);
		else
			self:visible(true);
		end;
	end;

	SongChosenMessageCommand=cmd(
		stoptweening;
		decelerate,0.2;
		diffusealpha,0;
	);

	SongUnchosenMessageCommand=cmd(
		stoptweening;
		decelerate,0.2;
		diffusealpha,0;
	);

	FinalizedMessageCommand=cmd(
		stoptweening;
		linear,0.15;
		diffusealpha,0;
	);

	OffCommand=cmd(
		stoptweening;
		linear,0.15;
		diffusealpha,0;
	);

	SelectChannelMessageCommand=cmd(
		stoptweening;
		decelerate,0.1;
		diffusealpha,0.65;
	);

	ChannelChosenMessageCommand=cmd(
		stoptweening;
		decelerate,0.1;
		diffusealpha,0;
	);
};


t[#t+1] = Def.Sprite{
	Texture=THEME:GetPathG("", "ScreenSelectMusic/artifacts/ArcadeMix"),
	InitCommand=cmd(x,SCREEN_CENTER_X;y,SCREEN_CENTER_Y-250;diffusealpha,0;zoom,0.8);

	MainChannelEnteredMessageCommand=function(self, params)
		local esSeriesZone = params and params.IsSeriesZone;
		self:stoptweening();
		self:linear(0.25):diffusealpha(esSeriesZone and 1 or 0);
	end;

	MainChannelExitedMessageCommand=cmd(stoptweening;linear,0.15;diffusealpha,0);
	OffCommand=cmd(stoptweening;linear,0.15;diffusealpha,0);
};




return t;