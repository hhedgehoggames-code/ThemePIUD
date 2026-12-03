local t = Def.ActorFrame{};
local actualSong = "";

local iCenter = 8;
local iMove = 0;

local ITEM_W = 175;
local ITEM_H = 160;
local DEFORM_BANNER = true;

local function FitBanner(actor, w, h)
	if DEFORM_BANNER then
		actor:setsize(w, h);
	else
		actor:scaletoclipped(w, h);
	end;
end;


local newBadgeScoreCache = {};

-- ============================================================
-- PERFIL ACTUAL
-- ============================================================
local function getCachedProfile()
	return PROFILEMAN:GetProfile(GAMESTATE:GetMasterPlayerNumber());
end;

-- ============================================================
-- CLAVE UNICA DEL PERFIL
-- ============================================================
local function getProfileCacheKey(profile)
	if not profile then
		return "NO_PROFILE";
	end;

	if profile.GetGUID then
		return profile:GetGUID();
	end;

	return tostring(profile);
end;

-- ============================================================
-- CLAVE DE LA CANCION
-- ============================================================
local function songCacheKey(song)
	if song.GetSongDir then
		return song:GetSongDir();
	end;

	return tostring(song);
end;

-- ============================================================
-- COMPROBAR SI EL PERFIL TIENE ALGUN SCORE
-- ============================================================
-- La cache depende de: PERFIL + CANCION
local function songHasAnyScore(song, profile)
	if not song or not profile then
		return false;
	end;

	local key = getProfileCacheKey(profile) .. "|" .. songCacheKey(song);

	if newBadgeScoreCache[key] ~= nil then
		return newBadgeScoreCache[key];
	end;

	for _, steps in ipairs(song:GetAllSteps()) do
		local hsList = profile:GetHighScoreList(song, steps);
		local scores = hsList:GetHighScores();

		if scores and #scores > 0 then
			newBadgeScoreCache[key] = true;
			return true;
		end;
	end;

	newBadgeScoreCache[key] = false;
	return false;
end;

-- ============================================================
-- CONFIGURACION DEL TEXTO INFERIOR DEL BANNER
-- ============================================================
local SONG_NAME_ZOOM = 0.40;
local SONG_NAME_MAX_WIDTH = ITEM_W - 20;
local SONG_NAME_LEFT_X = -(ITEM_W / 2) + 10;
local SONG_NAME_Y = (ITEM_H / 2) - 8;

local function ApplySongNameLayout(label, songTitle)
	if not label then return end;

	local text = songTitle or "";

	label:stoptweening();
	label:zoom(SONG_NAME_ZOOM);
	label:cropright(0);
	label:settext(text);

	local textW = label:GetWidth() * SONG_NAME_ZOOM;

	-- Si cabe, queda centrado.
	if textW <= SONG_NAME_MAX_WIDTH then
		label:halign(0.5);
		label:x(0);
		label:settext(text);
		label:cropright(0);
		return;
	end;


	local ellipsis = "...";
	local truncated = text;
	local len = string.len(truncated);

	while len > 0 do
		local candidate = string.sub(truncated, 1, len) .. ellipsis;
		label:settext(candidate);

		if (label:GetWidth() * SONG_NAME_ZOOM) <= SONG_NAME_MAX_WIDTH then
			truncated = candidate;
			break;
		end;

		len = len - 1;
	end;

	if len <= 0 then
		truncated = ellipsis;
		label:settext(truncated);
	end;

	label:halign(0);
	label:x(SONG_NAME_LEFT_X);
	label:settext(truncated);
	label:cropright(0);
end;

t[#t+1] = Def.ActorFrame {
	FullModeMessageCommand=function(self)
		iMove = 0;
	end;

	FullModeCWMessageCommand=function(self)
		iMove = 0;
	end;

	RankModeCWMessageCommand=function(self)
		iMove = 0;
	end;

	SelectChannelMessageCommand=function(self)
		iMove = 0;
	end;

	ChannelChosenMessageCommand=function(self)
		iMove = 0;
	end;

	CurrentSongChangedMessageCommand=function(self)
		iMove = 0;

		-- Limpiar la cache al cambiar de canción.
		newBadgeScoreCache = {};
	end;

	PreviousSongMessageCommand=function(self)
		iMove = -1;
	end;

	NextSongMessageCommand=function(self)
		iMove = 1;
	end;

	SetMessageCommand=function(self, params)

		self:finishtweening()
			:rotationy(0)
			:zoom(1)
			:diffusealpha(1);

		if (iMove ~= 0 and params.DrawIndex == iCenter) then
			self:linear(.175)
				:zoom(.9)
				:linear(.175)
				:zoom(1);
		end;

		local isCenter = (params.DrawIndex == iCenter);

		if params.Song then

			local bpath = GetSongBannerPath(params.Song);

			if GAMESTATE:IsSideJoined(PLAYER_1) then
				if params.Song:GetFavorite(PLAYER_1) then
					self:GetChild("starp1"):visible(true);
				else
					self:GetChild("starp1"):visible(false);
				end;
			end;

			if GAMESTATE:IsSideJoined(PLAYER_2) then
				if params.Song:GetFavorite(PLAYER_2) then
					self:GetChild("starp2"):visible(true);
				else
					self:GetChild("starp2"):visible(false);
				end;
			end;

			-- ====================================================
			-- BANNERS
			-- ====================================================
			FitBanner(
				self:GetChild("blurBanner"):LoadFromCachedBanner(bpath),
				ITEM_W * .64, ITEM_H * .64
			);

			FitBanner(
				self:GetChild("gBanner"):LoadFromCachedBanner(bpath),
				ITEM_W + 4, ITEM_H + 8
			);

			FitBanner(
				self:GetChild("nBanner"):LoadFromCachedBanner(bpath),
				ITEM_W, ITEM_H
			);

			self:GetChild("Random"):visible(false);

			-- ====================================================
			-- LABEL NEW
			-- ====================================================
			local showNew = not songHasAnyScore(
				params.Song,
				getCachedProfile()
			);

			self:GetChild("LabelNEW"):visible(showNew);

			local label = self:GetChild("SongNameLabel");

			ApplySongNameLayout(
				label,
				params.Song:GetDisplayMainTitle()
			);

			local alpha = isCenter and 0 or 1;

			self:GetChild("SongNameBG")
				:finishtweening()
				:smooth(0.15)
				:diffusealpha(alpha);

			label
				:smooth(0.15)
				:diffusealpha(alpha);

		else

			self:GetChild("blurBanner"):Load(nil);
			self:GetChild("gBanner"):Load(nil);
			self:GetChild("nBanner"):Load(nil);

			self:GetChild("Random"):visible(true);

			self:GetChild("LabelNEW"):visible(false);

			self:GetChild("SongNameBG")
				:finishtweening()
				:smooth(0.15)
				:diffusealpha(0);

			self:GetChild("SongNameLabel")
				:finishtweening()
				:settext("")
				:halign(0.5)
				:x(0)
				:cropright(0)
				:smooth(0.15)
				:diffusealpha(0);
		end;
	end;

	favStarCommand=function(self) end;

	FinalizedMessageCommand=cmd(finishtweening;diffusealpha,0);

	Def.Banner {
		Name="blurBanner";

		InitCommand=function(self)
			self:setsize(ITEM_W * .64, ITEM_H * .64)
				:xy(0, -10)
				:z(-120)
				:croptop(0.2)
				:blend(Blend.Add)
				:diffusealpha(.24)
				:diffuseshift()
				:effectcolor1(color("rgb(15, 112, 31)"))
				:effectcolor2(color("#0d831d9b"))
				:effectclock('beat')
				:effectperiod(5)
				:fadeleft(0.1)
				:faderight(0.1);
		end;
	};

	Def.Quad {
		Name="bBack2";

		InitCommand=function(self)
			self:zoomto(ITEM_W + 4, ITEM_H + 8)
				:diffuse(color("rgb(19, 117, 56)"))
				:shadowlength(3);
		end;
	};

	Def.Quad {
		Name="bBack";

		InitCommand=function(self)
			self:zoomto(ITEM_W, ITEM_H)
				:diffuse(color("rgb(19, 117, 56)"));
		end;
	};

	Def.Banner {
		Name="gBanner";

		InitCommand=function(self)
			self:setsize(ITEM_W + 2, ITEM_H + 4)
				:xy(0, 0)
				:blend(Blend.Add)
				:diffusealpha(0.4);
		end;
	};

	Def.Banner {
		Name="nBanner";

		InitCommand=function(self)
			self:setsize(ITEM_W - 2, ITEM_H - 2)
				:xy(0, 0);
		end;
	};

	Def.Quad {
		Name="SongNameBG";

		InitCommand=function(self)
			self:zoomto(ITEM_W, 28)
				:xy(0, ITEM_H / 2)
				:valign(1)
				:diffuse(color("#000000DD"))
				:diffusealpha(0)
				:z(0.8);
		end;
	};

	Def.BitmapText {
		Name="SongNameLabel";

		Font="_SubTitleXolonium";

		InitCommand=function(self)
			self:xy(0, SONG_NAME_Y)
				:zoom(SONG_NAME_ZOOM)
				:diffuse(color("#FFFFFFFF"))
				:shadowlength(1)
				:shadowcolor(color("#000000CC"))
				:valign(1)
				:halign(0.5)
				:diffusealpha(0)
				:z(2);
		end;
	};

	Def.Quad {
		Name="PhoenixFocusBorder";

		InitCommand=function(self)
			self:zoomto(ITEM_W + 12, ITEM_H + 12)
				:diffuse(color("#2bf707"))
				:diffusealpha(0)
				:clearzbuffer(true);
		end;

		GainFocusCommand=cmd(
			stoptweening;
			diffusealpha,1;
			diffuseshift;
			effectcolor1,color("#26ff00");
			effectcolor2,color("#26ff00");
			effectperiod,0.5
		);

		LoseFocusCommand=cmd(
			stoptweening;
			diffusealpha,0;
			stopeffect
		);
	};

	LoadActor(THEME:GetPathG("","ScreenSelectMusic/starfav")) .. {
		Name="starp2";

		InitCommand=function(self)
			self:visible(false)
				:zoom(0.8)
				:y((ITEM_H / 2) + 15)
				:x(5);
		end;
	};

	LoadActor(THEME:GetPathG("","ScreenSelectMusic/starfav")) .. {
		Name="starp1";

		InitCommand=function(self)
			self:visible(false)
				:zoom(0.8)
				:y((ITEM_H / 2) + 15)
				:x(-5);
		end;
	};

	LoadActor(THEME:GetPathG("","ScreenSelectMusic/Wheel_random")) .. {
		Name="Random";

		InitCommand=function(self)
			self:visible(false)
				:setsize(ITEM_W - 2, ITEM_H - 2);
		end;
	};

	LoadActor(THEME:GetPathG("","ScreenSelectMusic/LabelNEW")) .. {
		Name="LabelNEW";

		InitCommand=function(self)
			self:visible(false)
				:halign(0)
				:valign(0)
				:x(-(ITEM_W / 2) + 4)
				:y(-(ITEM_H / 2) + 6)
				:z(3)
				:zoom(0.45);
		end;
	};
};


t[#t+1] = LoadActor(THEME:GetPathG("","WheelItem_Cover"))..{

	InitCommand=function(self)
		self:zoom(1)
			--:setsize(ITEM_W, ITEM_H)
			:SetTextureFiltering(true);
	end;

	SetMessageCommand=function(self, params)

		self:finishtweening()
			:rotationy(0)
			:zoom(1)
			:diffusealpha(1)
			--:glow(color("1,1,1,0"));

		if (iMove ~= 0 and params.DrawIndex == iCenter) then
			self:linear(.175)
				:zoom(.9)
				--:glow(color("1,1,1,.6"))
				:linear(.175)
				:zoom(1)
				--:glow(color("1,1,1,0"));
		end;
	end;

	FinalizedMessageCommand=cmd(
		finishtweening;
		diffusealpha,0
	)
};

return t;