local BASE = THEME:GetPathB("", "ScreenSystemLayer decorations");
if string.sub(BASE, -1) == "/" then
	BASE = string.sub(BASE, 1, -2);
end;
if string.sub(BASE, -4) == ".lua" then
	BASE = string.match(BASE, "^(.*)/[^/]*$") or BASE;
end;

SANINET_ASSET_DIR = BASE .. "/online";

local CHILD_NAME = "SaniNetModule";
local MAX_MODULES = 4;

local EXTRA_MODULES = {
	SaniNetEval = { "SaniNetScores" },
};

local screenCache = {};
local pathCache = {};
local currentModule = false;
local pendingModule = false;
local pendingMessages = {};
local MAX_PENDING = 64;

local BUFFERED_MESSAGES = {
	"SaniNetClientConnected",
	"SaniNetClientState",
	"SaniNetEvaluationSelect",
	"SaniNetEvaluationStats",
	"SaniNetLoginNumPad",
	"SaniNetLoginScreen",
	"SaniNetMainMenu",
	"SaniNetMainMenuChange",
	"SaniNetMessage",
	"SaniNetPlayerReady",
	"SaniNetRoom",
	"SaniNetSongInfo",
	"SaniNetSongInfoEmpty",
	"SaniNetStats",
};
local saniNetAlive = false;

local function ModuleForScreen(name)
	local hit = screenCache[name];
	if hit ~= nil then
		return hit;
	end;

	local m = false;
	if name == "ScreenTitleMenu" then
		m = "SaniNetLogin";
	elseif string.sub(name, 1, 17) == "ScreenSelectMusic" then
		m = "SaniNetMusic";
	elseif string.sub(name, 1, 16) == "ScreenEvaluation" then
		m = "SaniNetEval";
	elseif string.sub(name, 1, 14) == "ScreenGameplay" and string.find(name, "Sync") == nil then
		m = "SaniNetGame";
	end;

	screenCache[name] = m;
	return m;
end;

local function PathForModule(m)
	local hit = pathCache[m];
	if hit ~= nil then
		return hit;
	end;

	local p = BASE .. "/online/" .. m .. ".lua";
	if not FILEMAN:DoesFileExist(p) then
		p = false;
	end;

	pathCache[m] = p;
	return p;
end;

local function SaniNetUser()
	local u = GAMESTATE:Env()["saninetUsername"];
	if u == nil then
		return "";
	end;
	return u;
end;

local function ErrorTextFor(code)
	if code == 0 then
		return "Please log off from Saninet to enable two players play";
	elseif code == 1 or code == 3 then
		return "Saninet services are only available for single player";
	elseif code == 2 then
		return "Logged off from the Saninet server";
	end;
	return nil;
end;

local function ErrorAllowed(code)
	if code == 0 or code == 2 then
		return true;
	end;
	if GAMESTATE:GetGameMode() == 'Basic' then
		return false;
	end;
	return #SaniNetUser() > 0;
end;

local function TopScreenName()
	local scr = SCREENMAN:GetTopScreen();
	if scr == nil then
		return "";
	end;
	return scr:GetName();
end;

local t = Def.ActorFrame {

	Def.ActorFrame {
		Name = "SaniNetOverlay";

		InitCommand = function(self)
			self:queuecommand("SaniNetRefresh");
		end;

		ScreenChangedMessageCommand = function(self)
			self:queuecommand("SaniNetRefresh");
		end;

		SaniNetAliveMessageCommand = function(self, params)
			saniNetAlive = params.Alive;
			self:queuecommand("SaniNetRefresh");
		end;

		SaniNetRefreshCommand = function(self)
			local kind = ModuleForScreen(TopScreenName());

			local status = self:GetChild("SaniNetStatus");
			if status ~= nil then
				status:visible(kind == "SaniNetLogin");
			end;

			local list = {};
			if saniNetAlive and kind ~= false then
				list[#list + 1] = kind;
				local extra = EXTRA_MODULES[kind];
				if extra ~= nil then
					for i = 1, #extra do
						list[#list + 1] = extra[i];
					end;
				end;
			end;

			local want = false;
			if #list > 0 then
				want = table.concat(list, ",");
			end;

			self:stoptweening();

			if want == currentModule then
				pendingModule = false;
				return;
			end;

			if currentModule ~= false then
				for i = 1, MAX_MODULES do
					self:RemoveChild(CHILD_NAME .. i);
				end;
				currentModule = false;
			end;

			if pendingModule ~= want then
				pendingMessages = {};
			end;
			pendingModule = want;

			if want ~= false then
				self:sleep(0.1):queuecommand("SaniNetSwap");
			end;
		end;

		SaniNetSwapCommand = function(self)
			local want = pendingModule;
			pendingModule = false;

			if want == false or want == currentModule then
				pendingMessages = {};
				return;
			end;

			local names = split(",", want);

			Trace("SaniNet overlay: mounting " .. want .. ", replaying " .. #pendingMessages .. " buffered message(s)");

			for n = 1, #names do
				local path = PathForModule(names[n]);
				if path ~= false and self:AddChildFromPath(path) then
					local child = self:GetChildAt(self:GetNumChildren());
					if child ~= nil then
						child:name(CHILD_NAME .. n);
						child:playcommand("On");
						child:playcommand("SaniNetAlive", { Alive = saniNetAlive });
						currentModule = want;

						for i = 1, #pendingMessages do
							child:playcommand(pendingMessages[i].name, pendingMessages[i].params);
						end;
					end;
				end;
			end;
		end;

		LoadActor(SaniNetGraphic( "SaniNet/ServerStatus")) .. {
			Name = "SaniNetStatus";
			InitCommand = function(self)
				self:animate(false):setstate(1):zoom(0.32):xy(SCREEN_CENTER_X, SCREEN_BOTTOM - 45):visible(false);
			end;
			SaniNetAliveMessageCommand = function(self, params)
				self:setstate(not params.Alive and 1 or 0);
			end;
		};

		Def.Quad {
			Name = "SaniNetErrorBack";
			InitCommand = function(self)
				self:xy(SCREEN_CENTER_X, SCREEN_TOP + 100):setsize(SCREEN_WIDTH, 50):zoomx(0):diffuse(color('0,0,0,0')):faderight(0.5):fadeleft(0.5);
			end;
			SaniNetErrorMessageMessageCommand = function(self, params)
				if ErrorTextFor(params.Message) == nil or not ErrorAllowed(params.Message) then
					return;
				end;
				self:finishtweening():linear(0.2):zoomx(1):diffuse(color('0,0,0,0.9')):sleep(3):linear(0.2):diffuse(color('0,0,0,0')):sleep(0):zoomx(0);
			end;
		};

		SaniNetFont("normalxolonium") .. {
			Name = "SaniNetErrorText";
			InitCommand = function(self)
				self:xy(SCREEN_CENTER_X, SCREEN_TOP + 100):shadowlength(1):shadowcolor(color("#000000")):zoom(0.84):diffuse(color('1,1,0,0'));
			end;
			SaniNetErrorMessageMessageCommand = function(self, params)
				local text = ErrorTextFor(params.Message);
				if text == nil or not ErrorAllowed(params.Message) then
					return;
				end;
				self:settext(text);
				self:finishtweening():sleep(0.1):linear(0.1):diffuse(color('1,1,0,1')):sleep(3):linear(0.2):diffuse(color('1,1,0,0'));
			end;
		};
	};
};

for i = 1, #BUFFERED_MESSAGES do
	local name = BUFFERED_MESSAGES[i];
	t[1][name .. "MessageCommand"] = function(self, params)
		if pendingModule == false or #pendingMessages >= MAX_PENDING then
			return;
		end;
		pendingMessages[#pendingMessages + 1] = { name = name, params = params };
	end;
end;

return t;
