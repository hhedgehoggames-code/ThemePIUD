function RankLevelUpActor(pn)
	local change = RankMedalGetChange(pn);
	if not change then
		return Def.ActorFrame{};
	end;


	local MEDAL_SIZE   = 220;   -- medallas
	local LEVELUP_SIZE = 440;   -- LevelUp.png
	local newSize      = MEDAL_SIZE;

	local newPath;
	if change.medalChanged then
		newPath = GetRankMedalPath(change.after);
	else
		local lvPath = THEME:GetPathG("", "profiles/ranks/LevelUp.png", true);
		if lvPath ~= nil and lvPath ~= "" and FILEMAN:DoesFileExist(lvPath) then
			newPath = lvPath;
			newSize = LEVELUP_SIZE;
		else
			newPath = GetRankMedalPath(change.after);
		end;
	end;
	local oldPath = change.medalChanged and GetRankMedalPath(change.before) or nil;

	local gold  = color("1,0.85,0.3,1");
	local white = color("1,1,1,1");
	local px = SCREEN_CENTER_X;
	if GAMESTATE:GetNumPlayersEnabled() > 1 then
		px = SCREEN_CENTER_X + (pn == PLAYER_1 and -1 or 1) * SCREEN_WIDTH * 0.25;
	end;
	local py = SCREEN_CENTER_Y;

	-- Tiempos (segundos)
	local T_POP  = 0.15;                       -- aparece la medalla anterior
	local T_SWAP = oldPath and 1.00 or 0.25;   -- aparece la medalla nueva + explosión
	local T_END  = T_SWAP + 2.20;              -- empieza el fade-out

	local t = Def.ActorFrame{};

	local fx = Def.ActorFrame{
		InitCommand=function(self) self:xy(px, py); end;
		OnCommand=function(self)
			self:sleep(T_END):linear(0.4):diffusealpha(0);
		end;
	};

	local RAYS = 10;
	local rays = Def.ActorFrame{
		InitCommand=function(self)
			self:zoom(0):diffusealpha(0);
			self:spin():effectmagnitude(0, 0, 15);
		end;
		OnCommand=function(self)
			self:sleep(T_SWAP):linear(0):diffusealpha(1):zoom(0.3);
			self:decelerate(0.7):zoom(1);
		end;
	};
	for i = 1, RAYS do
		rays[#rays+1] = Def.ActorFrame{
			InitCommand=function(self) self:rotationz((i - 1) * (360 / RAYS)); end;
			Def.Quad{
				InitCommand=function(self)
					self:y(-260):zoomto(i % 2 == 0 and 26 or 14, 520);
					self:diffusetopedge(color("1,0.85,0.3,0"));
					self:diffusebottomedge(color("1,0.85,0.3,0.55"));
					self:blend("BlendMode_Add");
				end;
			};
		};
	end;

	local FX_SIZE      = 720;    -- tamaño del cuadro en px (MedalFx y LevelFx)
	local FX_FRAME_DLY = 0.06;   -- segundos por frame
	local FX_ADDITIVE  = true;   -- true = se mezcla en aditivo (brillo)

	local function FindFx(name)
		local p = THEME:GetPathG("", "profiles/ranks/" .. name, true);
		if p ~= nil and p ~= "" and FILEMAN:DoesFileExist(p) then
			return p;
		end;
		return nil;
	end;

	local fxSheet;
	if change.medalChanged then
		fxSheet = FindFx("MedalFx") or FindFx("LevelFx");
	else
		fxSheet = FindFx("LevelFx") or FindFx("MedalFx");
	end;

	if fxSheet then
		fx[#fx+1] = Def.ActorFrame{
			InitCommand=function(self) self:zoom(0); end;
			OnCommand=function(self)
				self:sleep(T_SWAP):linear(0):zoom(0.3);
				self:decelerate(0.5):zoom(1);
			end;
			Def.Sprite{
				Texture=fxSheet;
				InitCommand=function(self)
					self:scaletofit(-FX_SIZE / 2, -FX_SIZE / 2, FX_SIZE / 2, FX_SIZE / 2);
					self:SetAllStateDelays(FX_FRAME_DLY);
					self:animate(false):setstate(0);
					if FX_ADDITIVE then
						self:blend("BlendMode_Add");
					end;
				end;
				OnCommand=function(self)
					self:sleep(T_SWAP):queuecommand("Go");
				end;
				GoCommand=function(self)
					self:setstate(0):animate(true);
				end;
			};
		};
	else
		fx[#fx+1] = rays;
	end;

	-- ---------- Medalla anterior (se encoge y desaparece) ----------
	if oldPath then
		fx[#fx+1] = Def.ActorFrame{
			InitCommand=function(self) self:zoom(0); end;
			OnCommand=function(self)
				self:sleep(T_POP):linear(0):zoom(0.3);
				self:decelerate(0.3):zoom(1);
				self:sleep(T_SWAP - T_POP - 0.3 - 0.12);
				self:accelerate(0.12):zoomx(0);
			end;
			Def.Sprite{
				Texture=oldPath;
				InitCommand=function(self) self:scaletofit(-110, -110, 110, 110); end;
			};
		};
	end;

	-- ---------- Medalla nueva (rebote + glow) ----------
	if newPath then
		fx[#fx+1] = Def.ActorFrame{
			InitCommand=function(self) self:zoom(0); end;
			OnCommand=function(self)
				self:sleep(T_SWAP):linear(0):zoom(0.4);
				self:decelerate(0.18):zoom(1.25);
				self:accelerate(0.12):zoom(1.0);
			end;
			Def.Sprite{
				Texture=newPath;
				InitCommand=function(self)
					self:scaletofit(-newSize / 2, -newSize / 2, newSize / 2, newSize / 2);
					self:glowshift();
					self:effectcolor1(color("1,1,1,0.10"));
					self:effectcolor2(color("1,0.85,0.3,0.45"));
					self:effectperiod(1.5);
				end;
			};
		};
	end;

	-- ---------- Texto principal ----------
	fx[#fx+1] = LoadFont("Phoenix2 20px")..{
		InitCommand=function(self)
			self:settext(change.rankUp and "New Rank!!" or "New Level!!");
			self:y(-(MEDAL_SIZE / 2 + 50)):zoom(2):diffuse(white):diffusealpha(0):shadowlength(2);
		end;
		OnCommand=function(self)
			self:sleep(T_SWAP):decelerate(0.25):diffusealpha(1):zoom(2.0);
		end;
	};

	-- ---------- Texto del nivel ----------
	fx[#fx+1] = LoadFont("Phoenix2 20px")..{
		InitCommand=function(self)
			self:settext("Level  " .. tostring(change.after));
			self:y(MEDAL_SIZE / 2 + 50):zoom(1.5):diffuse(white):diffusealpha(0):shadowlength(1);
		end;
		OnCommand=function(self)
			self:sleep(T_SWAP + 0.2):linear(0.25):diffusealpha(1);
		end;
	};

	-- ---------- Chispas ----------
	local SPARKS = 14;
	for i = 1, SPARKS do
		local ang  = math.rad((i - 1) * (360 / SPARKS) + (i % 2) * 10);
		local dist = 180 + (i % 3) * 50;
		fx[#fx+1] = Def.Quad{
			InitCommand=function(self)
				self:zoomto(8, 8):rotationz(45);
				self:diffuse(color("1,0.9,0.5,0"));
				self:blend("BlendMode_Add");
			end;
			OnCommand=function(self)
				self:sleep(T_SWAP):linear(0):diffusealpha(1);
				self:decelerate(0.9):x(math.cos(ang) * dist):y(math.sin(ang) * dist):diffusealpha(0);
			end;
		};
	end;

	------------ Sonido ----------
	local sndPath = "";
	if change.rankUp then
		sndPath = THEME:GetPathS("", "RankUp", true);
	end;
	if sndPath == nil or sndPath == "" then
		sndPath = THEME:GetPathS("", "LevelUp", true);
	end;

	if sndPath ~= nil and sndPath ~= "" then
		fx[#fx+1] = Def.Actor{
			OnCommand=function(self)
				self:sleep(T_SWAP):queuecommand("PlaySnd");
			end;
			PlaySndCommand=function(self)
				SOUND:PlayOnce(sndPath);
			end;
		};
	end;

	t[#t+1] = fx;
	return t;
end;

function RankLevelUpDim()
	local tEnd = nil;

	for _, pn in ipairs({PLAYER_1, PLAYER_2}) do
		local change = RankMedalGetChange(pn);
		if change then
			local oldPath = change.medalChanged and GetRankMedalPath(change.before) or nil;
			local te = (oldPath and 1.00 or 0.25) + 2.20;
			if not tEnd or te > tEnd then
				tEnd = te;
			end;
		end;
	end;

	if not tEnd then
		return Def.ActorFrame{};
	end;

	return Def.Quad{
		InitCommand=function(self)
			self:xy(SCREEN_CENTER_X, SCREEN_CENTER_Y);
			self:zoomto(SCREEN_WIDTH, SCREEN_HEIGHT);
			self:diffuse(color("0,0,0,0"));
		end;
		OnCommand=function(self)
			self:linear(0.15):diffusealpha(0.65);
			self:sleep(tEnd - 0.15);
			self:linear(0.4):diffusealpha(0);
		end;
	};
end;
