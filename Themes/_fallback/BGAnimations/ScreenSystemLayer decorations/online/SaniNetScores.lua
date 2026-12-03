local roomSize = GAMESTATE:Env()["saninet_roomsize_game"];
if roomSize == nil then
	roomSize = 0;
end;

local isVersus = roomSize > 1;
local isDuel = roomSize == 2;

local pn = nil;
if GAMESTATE:IsPlayerEnabled(PLAYER_1) then
	pn = PLAYER_1;
elseif GAMESTATE:IsPlayerEnabled(PLAYER_2) then
	pn = PLAYER_2;
end;

local sideSign = -1;
if pn == PLAYER_2 then
	sideSign = 1;
end;

local legacyTheme = SaniNetLegacyInternalScore();

local localScore = 0;
local localFailed = false;
if pn ~= nil then
	local stats = STATSMAN:GetCurStageStats():GetPlayerStageStats(pn);
	if stats ~= nil then
		localFailed = stats:GetFailedAux();
		if legacyTheme then
			localScore = stats:GetPhoenixScore();
		else
			localScore = stats:GetScore();
		end;
	end;
end;

local localLabel = "LEGACY";
if legacyTheme then
	localLabel = "SCORE";
end;

local gradeState = gradeTransformState(localScore);
local gradeGraphic = "ScreenEvaluation/pass_res";
if localFailed then
	gradeGraphic = "ScreenEvaluation/fail_pass_res";
end;

local baseX = SCREEN_CENTER_X + (300 * sideSign);
local baseY = SCREEN_TOP + 96;

local rivalX = SCREEN_CENTER_X - (372 * sideSign);
local rivalY = SCREEN_CENTER_Y;

local TABLE_WIDTH = 400;
local TABLE_HEIGHT = 72;
local TABLE_Y = rivalY + 122;

local BOX_WIDTH = 360;
local BOX_HEIGHT = 44;
local BOX_STEP = 52;
local RIVAL_BOX_Y = TABLE_Y + (TABLE_HEIGHT / 2) + 30;

local COLUMNS = {
	{ key = "perfect", label = "PERFECT", color = color("#4DA6FF") },
	{ key = "great",   label = "GREAT",   color = color("#5FD35F") },
	{ key = "good",    label = "GOOD",    color = color("#F2D24B") },
	{ key = "bad",     label = "BAD",     color = color("#E06AC4") },
	{ key = "miss",    label = "MISS",    color = color("#E85A5A") },
};

local rival = nil;

local function IsMe(id)
	local mine = GAMESTATE:Env()["saninetConnectionId"];
	if mine == nil or id == nil then
		return false;
	end;
	return mine == id;
end;

local function ReadRival(params)
	if IsMe(params["ConnectionId"]) then
		return nil;
	end;

	local hits = 0;
	local misses = 0;
	if params["CheckpointHit"] ~= nil then
		hits = params["CheckpointHit"];
	end;
	if params["CheckpointMiss"] ~= nil then
		misses = params["CheckpointMiss"];
	end;

	local data = {
		perfect = (params["Perfect"] or 0) + hits,
		great = params["Great"] or 0,
		good = params["Good"] or 0,
		bad = params["Bad"] or 0,
		miss = (params["Miss"] or 0) + misses,
		legacy = params["Score"] or 0,
		phoenix = params["ScorePhoenix"] or 0,
	};

	if data.perfect == 0 and data.great == 0 and data.good == 0 and data.bad == 0 and data.miss == 0 and data.legacy == 0 and data.phoenix == 0 then
		return nil;
	end;

	return data;
end;

local function ScoreBox(x, y, label, valueKey, updateCommandName)
	local frame = Def.ActorFrame {
		Def.Quad {
			InitCommand = function(self)
				self:x(x):y(y):setsize(BOX_WIDTH, BOX_HEIGHT):diffuse(color("0,0,0,0.72"));
			end;
		};

		Def.Quad {
			InitCommand = function(self)
				self:x(x):y(y - BOX_HEIGHT / 2):setsize(BOX_WIDTH, 2):diffuse(color("#00D8FF"));
			end;
		};

		Def.Quad {
			InitCommand = function(self)
				self:x(x):y(y + BOX_HEIGHT / 2):setsize(BOX_WIDTH, 2):diffuse(color("#00D8FF"));
			end;
		};

		SaniNetFont("xolonium 20px") .. {
			InitCommand = function(self)
				self:x(x - (BOX_WIDTH / 2) + 12):y(y):zoom(0.46):horizalign(left);
				self:diffuse(color("#00D8FF")):settext(label);
			end;
		};
	};

	frame[#frame + 1] = SaniNetFont("scorebg") .. {
		InitCommand = function(self)
			self:x(x + (BOX_WIDTH / 2) - 12):y(y):zoom(0.62):horizalign(right):settext("0");
		end;
		[updateCommandName] = function(self)
			if valueKey == nil then
				self:settext(string.format("%d", localScore));
				return;
			end;
			if rival == nil then
				return;
			end;
			self:settext(string.format("%d", rival[valueKey]));
		end;
	};

	return frame;
end;

local function RivalColumn(index)
	local entry = COLUMNS[index];
	local step = TABLE_WIDTH / #COLUMNS;
	local columnX = rivalX - (TABLE_WIDTH / 2) + (step / 2) + (step * (index - 1));

	return Def.ActorFrame {
		SaniNetFont("xolonium 20px") .. {
			InitCommand = function(self)
				self:x(columnX):y(TABLE_Y - 19):zoom(0.52):horizalign(center);
				self:diffuse(entry.color):settext(entry.label);
			end;
		};

		SaniNetFont("xolonium 20px") .. {
			InitCommand = function(self)
				self:x(columnX):y(TABLE_Y + 17):zoom(0.85):horizalign(center):settext("0");
			end;
			SaniNetRivalUpdateCommand = function(self)
				if rival == nil then
					return;
				end;
				self:settext(string.format("%d", rival[entry.key]));
			end;
		};
	};
end;

local t = Def.ActorFrame {
	Name = "SaniNetScores";

	OnCommand = function(self)
		self:visible(pn ~= nil and isVersus);
	end;

	FinalizedMessageCommand = function(self)
		self:stoptweening():linear(0.15):diffusealpha(0);
	end;

	OffCommand = function(self)
		self:stoptweening():linear(0.15):diffusealpha(0);
	end;
};

local localBox = ScoreBox(baseX, baseY, localLabel, nil, "SaniNetLocalUpdateCommand");

localBox.OnCommand = function(self)
	self:playcommand("SaniNetLocalUpdate");
end;

t[#t + 1] = localBox;

if legacyTheme then
	t[#t + 1] = LoadActor(SaniNetGraphic(gradeGraphic)) .. {
		Name = "localGrade";
		OnCommand = function(self)
			self:x(baseX + (BOX_WIDTH / 2) + 48):y(baseY):animate(false):setstate(gradeState);
			self:zoom(0.24);
		end;
		FinalizedMessageCommand = cmd(finishtweening;visible,false);
	};
end;

local rivalTable = Def.ActorFrame {
	Name = "rivalTable";

	OnCommand = function(self)
		self:visible(false);
	end;

	SaniNetEvaluationStatsMessageCommand = function(self, params)
		if not isDuel then
			return;
		end;

		local data = ReadRival(params);
		if data == nil then
			return;
		end;

		rival = data;
		self:visible(true);
		self:playcommand("SaniNetRivalUpdate");
		self:stoptweening():diffusealpha(0):decelerate(0.2):diffusealpha(1);
	end;

	FinalizedMessageCommand = function(self)
		self:stoptweening():linear(0.15):diffusealpha(0);
	end;

	Def.Quad {
		InitCommand = function(self)
			self:x(rivalX):y(TABLE_Y):setsize(TABLE_WIDTH, TABLE_HEIGHT):diffuse(color("0,0,0,0.72"));
		end;
	};

	Def.Quad {
		InitCommand = function(self)
			self:x(rivalX):y(TABLE_Y - TABLE_HEIGHT / 2):setsize(TABLE_WIDTH, 2):diffuse(color("#00D8FF"));
		end;
	};

	Def.Quad {
		InitCommand = function(self)
			self:x(rivalX):y(TABLE_Y + TABLE_HEIGHT / 2):setsize(TABLE_WIDTH, 2):diffuse(color("#00D8FF"));
		end;
	};
};

for i = 1, #COLUMNS do
	rivalTable[#rivalTable + 1] = RivalColumn(i);
end;

rivalTable[#rivalTable + 1] = ScoreBox(rivalX, RIVAL_BOX_Y, "LEGACY", "legacy", "SaniNetRivalUpdateCommand");
rivalTable[#rivalTable + 1] = ScoreBox(rivalX, RIVAL_BOX_Y + BOX_STEP, "SCORE", "phoenix", "SaniNetRivalUpdateCommand");

t[#t + 1] = rivalTable;

return t;
