local receptUp   = THEME:GetMetric("Player", "ReceptorArrowsYStandard");
local receptDown = THEME:GetMetric("Player", "ReceptorArrowsYReverse")
local yoffset    = receptDown - receptUp


local function GetActivePlayer()
	local humans = GAMESTATE:GetEnabledPlayers()
	if #humans == 0 then return nil end

	local master = GAMESTATE:GetMasterPlayerNumber()
	for _, pn in ipairs(humans) do
		if pn == master then return pn end
	end
	return humans[1]
end


local t = Def.ActorFrame{}


--WE GET THE DATA FOR THIS REPLAY.

if GAMESTATE:Env()["replayGhostENV"]["dataArraySelected"] == nil then
	return t;
end;

if GAMESTATE:Env()["replayGhostENV"]["valid"] == false then

	GAMESTATE:Env()["replayGhostENV"] = {
		dataArraySelected = nil,
		selectedId = 0,
		song = nil,
		valid=false,
		replayID=""
	};

	return t;
end;

local ghostSelectedData = GAMESTATE:Env()["replayGhostENV"]["dataArraySelected"];
local replayPath   = ghostSelectedData["Path"];
local replayName   = ghostSelectedData["Name"];
local replayPlayer = ghostSelectedData["PlayerIndex"] or 0


if not replayPath or replayPath == "" then
	return t
end

local human = GetActivePlayer()
if not human then
	return t
end

local style = GAMESTATE:GetCurrentStyle(human)
if not style or style:ColumnsPerPlayer() ~= 5 then
	return t
end


local side = (human == PLAYER_1) and 1 or -1
local midX = SCREEN_CENTER_X + ( side * (SCREEN_WIDTH * 0.188) );

local frame = nil


local function MatchPlayerGeometry()
	local screen = SCREENMAN:GetTopScreen()
	if not screen or not frame then return false end

	local p = screen:GetChild("Player" .. ToEnumShortString(human))
	if not p then return false end

	frame:xy(midX, p:GetY() + receptUp):zoom(p:GetZoom())
	return true
end


t[#t+1] = Def.ActorFrame{
	FOV = 45,

	InitCommand = function(self)
		frame = self
		self:xy(midX, receptUp)
	end,

	OnCommand = function(self)
		self:sleep(0):queuecommand("MatchGeometry")
	end,

	MatchGeometryCommand = function(self)
		if not MatchPlayerGeometry() then
			self:sleep(0.1):queuecommand("MatchGeometry")
		end
	end,

	Def.NoteField{
		Name         = "RivalField",
		Player       = human,
		Clock        = "Player",
		Replay       = replayPath,
		ReplayPlayer = replayPlayer,

		YReverseOffsetPixels = yoffset,
		ShowJudgment = true,

		InitCommand = function(self)
			self:y(yoffset / 3)
		end,

		ReplayLoadedCommand = function(self)
			if not self:IsReady() then
				Trace("[Rival] no cargo: " .. tostring(self:GetLoadError()))
				self:GetParent():visible(false)
				return
			end

			Trace(("[Rival] %s  %d eventos  %.1f s"):format(
				self:GetReplayProfileName(), self:GetNumEvents(), self:GetEndSeconds()))
		end,
	},

	LoadActor(THEME:GetPathG("","ghostRecordsMenu/gameplay/vs_gameplay_container"))..{
		Name="infoback";
		OnCommand=cmd(visible,true;y,-108;zoom,0.44);
		FinalizedMessageCommand=cmd(finishtweening;visible,false);
	};

	Def.ActorFrame{
		Name="statusVs";
		OnCommand=function(self)		
			self:y(-80);
			if human == PLAYER_1 then
				self:x(-160);
			else
				self:x(160);	
			end;

		end;
		LoadActor(THEME:GetPathG("","ghostRecordsMenu/gameplay/mark_win"))..{
			Name="info_win";
			OnCommand=cmd(visible,true;zoom,0.44;x,16);
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
		};

		LoadActor(THEME:GetPathG("","ghostRecordsMenu/gameplay/mark_lose"))..{
			Name="info_lose";
			OnCommand=cmd(visible,true;zoom,0.44;x,-18);
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
		};

		LoadActor(THEME:GetPathG("","ghostRecordsMenu/gameplay/mark_draw"))..{
			Name="info_draw";
			OnCommand=cmd(visible,true;zoom,0.44;visible,true);
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
		};

	};

	Def.BitmapText{
		Name = "RivalName",
		Font = "_TitleXolonium",
		InitCommand = function(self)
			self:y(-109):zoom(0.45):shadowlength(1):settext(replayName or "");
			self:x(-53);
			self:shadowlength(2);
			self:shadowcolor(0,0,0,1);
			self:maxwidth(300);
		end,
	},

	Def.BitmapText{
		Name = "RivalScore",
		Font = "_TitleXolonium",
		InitCommand = function(self)
			self:y(-109):zoom(0.5):shadowlength(1);
			self:x(70);
			self:shadowlength(2);
			self:shadowcolor(0,0,0,1);

			local scoreRival = ghostSelectedData["Score"];
			self:settext(formatNumberWithDots(scoreRival));

		end,
	},

	Def.BitmapText{
		Name = "RivalDelta",
		Font = "_unispace",
		InitCommand = function(self)
			self:y(175):zoom(0.45):shadowlength(1):settext("");

			if human == PLAYER_1 then
				self:x(-320);
			else
				self:x(320);	
			end;

		end,

		OnCommand = function(self)
			self:queuecommand("Tick")
		end,

		TickCommand = function(self)
			local field = self:GetParent():GetChild("RivalField")
			local statusVsParent = self:GetParent():GetChild("statusVs")
			local stats = STATSMAN:GetCurStageStats():GetPlayerStageStats(human)

			if field and field:IsReady() and stats then
				local mine  = stats:GetPhoenixScore()
				local rival = field:GetPhoenixScore()
				local diff  = mine - rival

				self:settext(("%+d"):format(diff))
				self:diffuse(diff >= 0 and color("#ffffff") or color("#ff0000"))
				self:shadowlength(2);
				self:shadowcolor(0,0,0,1);


				if human == PLAYER_1 then

					if diff < 0 then
						statusVsParent:GetChild("info_win"):visible(true):x(16);
						statusVsParent:GetChild("info_lose"):visible(true):x(-18);
						statusVsParent:GetChild("info_draw"):visible(false);
					elseif diff > 0 then
						statusVsParent:GetChild("info_win"):visible(true):x(-14);
						statusVsParent:GetChild("info_lose"):visible(true):x(20);
						statusVsParent:GetChild("info_draw"):visible(false);

					elseif diff == 0 then
						statusVsParent:GetChild("info_win"):visible(false):x(0);
						statusVsParent:GetChild("info_lose"):visible(false):x(0);
						statusVsParent:GetChild("info_draw"):visible(true);
					end;
				else
					if diff < 0 then
						statusVsParent:GetChild("info_win"):visible(true):x(-14);
						statusVsParent:GetChild("info_lose"):visible(true):x(20);
						statusVsParent:GetChild("info_draw"):visible(false);
					elseif diff > 0 then
						statusVsParent:GetChild("info_win"):visible(true):x(16);
						statusVsParent:GetChild("info_lose"):visible(true):x(-18);
						statusVsParent:GetChild("info_draw"):visible(false);
					elseif diff == 0 then
						statusVsParent:GetChild("info_win"):visible(false):x(0);
						statusVsParent:GetChild("info_lose"):visible(false):x(0);
						statusVsParent:GetChild("info_draw"):visible(true);
					end;	
				end;


			end

			self:sleep(0.25):queuecommand("Tick")
		end,
	},
}


return t
