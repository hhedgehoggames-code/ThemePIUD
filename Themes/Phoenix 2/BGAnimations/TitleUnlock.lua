
local DELAY = 7;     -- segundos antes del primer popup
local TOTAL   = 3;       -- duracion de cada popup
local IN_TIME   = 0.15;      -- velocidad de aparicion
local OUT_TIME    = 0.15;     -- velocidad de salida
local GAP     = 0.05;    -- pausa entre popups
local HOLD    = TOTAL - IN_TIME - OUT_TIME;
local FULLSCREEN  = true;    -- true = a pantalla completa
local BADGE_ZOOM  = 1.0;     -- solo se usa si FULLSCREEN = false
local SFX_NAME    = "NewTitle"; -- sonido
local TEXT_Y      = 2;      -- posicion vertical del texto (relativa al centro de la imagen)
local TEXT_ZOOM   = 1.5;
local TEXT_MAXW   = 450;

-- Etiqueta del titulo equipado
local TITLE_Y        = 65;
local TITLE_X_OFFSET = 335;   -- distancia desde el centro
local TITLE_ZOOM     = 0.5;
local TITLE_MAXWIDTH = 420;
--================================================================

local MAX_POPUPS = (Titles and Titles.MAX_POPUPS) or 5;
local queue = {};
local idx = 0;

local function Img(name, fallbackColor)
	local path = THEME:GetPathG("", name, true);
	if path and path ~= "" and FILEMAN:DoesFileExist(path) then
		return LoadActor(path);
	end;
	return Def.Quad {
		InitCommand = function(self) self:setsize(100, 100):diffuse(fallbackColor); end;
	};
end;

local function Badge(name, fallbackColor)
	return Img(name, fallbackColor) .. {
		Name = name;
		InitCommand = function(self) self:visible(false); end;
		PopupInCommand = function(self)
			self:stoptweening():visible(true):diffusealpha(1);
			if FULLSCREEN then
				self:zoomto(0, SCREEN_HEIGHT):linear(IN_TIME):zoomto(SCREEN_WIDTH, SCREEN_HEIGHT);
			else
				self:zoom(BADGE_ZOOM):zoomx(0):linear(IN_TIME):zoomx(BADGE_ZOOM);
			end;
		end;
		PopupOutCommand = function(self)
			self:stoptweening():linear(OUT_TIME):zoomx(0):diffusealpha(0);
		end;
		HideCommand = function(self) self:stoptweening():visible(false); end;
	};
end;

local function Sfx()
	local path = (SFX_NAME ~= "") and THEME:GetPathS("", SFX_NAME, true) or "";
	if path and path ~= "" then
		return Def.Sound { Name = "Sfx"; File = path; SupportPan = false; };
	end;
	return Def.Actor { Name = "Sfx"; };
end;

local function Font()
	local path = THEME:GetPathF("", "Russo One", true);
	if path and path ~= "" then return LoadFont("Russo One "); end;
	return LoadFont("_TitleXolonium 30px");
end;

local DIAG = false;
local t = Def.ActorFrame {
	Name = "TitleRoot";
	InitCommand = function(self) self:draworder(120); end;

	OnCommand = function(self)
		if DIAG then
			local msg = "UserTable: NO disponible";
			local p = PROFILEMAN and PROFILEMAN:GetProfile(PLAYER_1) or nil;
			if p and p.GetUserTable then
				local ut = p:GetUserTable();
				msg = "UserTable previo = " .. tostring(ut.PhoenixTest);
				ut.PhoenixTest = (tonumber(ut.PhoenixTest) or 0) + 1;
			end;
			local d = self:GetChild("Diag");
			if d then d:settext(msg):diffusealpha(1):sleep(8):linear(0.5):diffusealpha(0); end;
		end;

		if type(TitleCollect) == "function" then
			local ok, res = pcall(TitleCollect);
			if ok and type(res) == "table" then queue = res; end;
		end;
		local lastOf = {};
		for _, item in ipairs(queue) do
			lastOf[item.pn or PLAYER_1] = item;
		end;
		queue = {};
		for _, pn in ipairs({ PLAYER_1, PLAYER_2 }) do
			if lastOf[pn] then queue[#queue + 1] = lastOf[pn]; end;
		end;
		if #queue == 0 then return; end;
		idx = 0;
		self:sleep(DELAY):queuecommand("ShowNext");
	end;

	ShowNextCommand = function(self)
		idx = idx + 1;
		local item = queue[idx];
		if not item then return; end;
		self:GetChild("Popup"):playcommand("Show", item);
		self:sleep(TOTAL + GAP):queuecommand("ShowNext");
	end;

	Def.ActorFrame {
		Name = "Popup";
		InitCommand = function(self) self:xy(SCREEN_CENTER_X, SCREEN_CENTER_Y):visible(false); end;

		ShowCommand = function(self, params)
			local pn = params.pn or PLAYER_1;
			local badge = self:GetChild(pn == PLAYER_2 and "NewTitleP2" or "NewTitleP1");

			self:stoptweening():visible(true);
			self:GetChild("NewTitleP1"):playcommand("Hide");
			self:GetChild("NewTitleP2"):playcommand("Hide");

			self:GetChild("Title"):settext(params.title or params.name or "");

			if badge then badge:playcommand("PopupIn"); end;
			local sfx = self:GetChild("Sfx");
			if sfx and sfx.play then sfx:play(); end;
			self:GetChild("Title"):playcommand("PopupIn");

			
			if params.equipped then
				MESSAGEMAN:Broadcast("TitleChanged", { pn = pn, text = params.title or params.name });
			end;

			self:sleep(IN_TIME + HOLD):queuecommand("PopupOut");
		end;

		PopupOutCommand = function(self)
			for _, n in ipairs({ "NewTitleP1", "NewTitleP2", "Title" }) do
				local c = self:GetChild(n);
				if c then c:playcommand("PopupOut"); end;
			end;
			self:sleep(OUT_TIME):queuecommand("Hide");
		end;

		HideCommand = function(self)
			self:visible(false);
			for _, n in ipairs({ "NewTitleP1", "NewTitleP2" }) do
				local c = self:GetChild(n);
				if c then c:playcommand("Hide"); end;
			end;
		end;

		Sfx();
		Badge("NewTitleP1", color("1,0.6,0.2,0.85"));
		Badge("NewTitleP2", color("0.4,0.7,1,0.85"));

		Font() .. {
			Name = "Title";
			InitCommand = function(self)
				self:y(TEXT_Y):zoom(TEXT_ZOOM):shadowlength(2):maxwidth(TEXT_MAXW / TEXT_ZOOM)
					:horizalign(center):diffusealpha(0);
			end;
			PopupInCommand = function(self)
				self:stoptweening():diffusealpha(0):linear(IN_TIME):diffusealpha(1);
			end;
			PopupOutCommand = function(self)
				self:stoptweening():linear(OUT_TIME):diffusealpha(0);
			end;
		};
	};

};



return t;
