local versionNotify = false;

local function GetFixedChannelName(path)
	if (arrChannelTitle[path] ~= nil) then
		return arrChannelTitle[path]
	else
		return path
	end
end;

local upperCase = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
local lowerCase = "abcdefghijklmnopqrstuvwxyz"
local numbers = "0123456789"
local symbols = "!@#$%&()*+-,./\:;<=>?^[]{}"

local characterSet = upperCase .. lowerCase .. numbers .. symbols

local keyLength = 6
local output = ""

for	i = 1, keyLength do
	local rand = math.random(#characterSet)
	output = output .. string.sub(characterSet, rand, rand)
end

local t = Def.ActorFrame
{
	LoadActor("SL-NEWVERSION")..
	{
		InitCommand=cmd(x,SCREEN_WIDTH+200;y,SCREEN_TOP+120;setstate,1;animate,false);
		NotifyCommand=function(self)
			self:visible(false);
			local current_screen = nil;
			if SCREENMAN:GetTopScreen() then
				current_screen = SCREENMAN:GetTopScreen():GetName();
				if current_screen == "ScreenSelectMusic" then
					if (gLANG() == "EN-") then
						self:setstate(0);
					end;
					if not versionNotify and GAMESTATE:IsDiscordEnabled() and DISCORD:IsNewVersionAvailable() then
						self:sleep(1):x(SCREEN_WIDTH+220):visible(true):diffusealpha(0):linear(.25):diffusealpha(1):x(SCREEN_WIDTH-220);
						self:sleep(5):linear(.5):diffusealpha(0);
					end;
					versionNotify = true;
				end;
			end;
			
		end;
		
		
		ScreenChangedMessageCommand=cmd(finishtweening;queuecommand,"Notify");
	};

	LoadActor("ShortcutHelp").. { };

	LoadActor("SSSL").. { };
	
	LoadActor("InfoMessage").. { };
	
	--LoadFont("sysdata")..{
	--	InitCommand=cmd(Center;x,20;y,25;diffusealpha,.6;zoom,.65;horizalign,left;shadowlength,1;settext, "T?st ver ?????A????\nErr :" .. output );
	--	ScreenChangedMessageCommand=function(self)
	--		local src = SCREENMAN:GetTopScreen():GetName();
	--		if src == "ScreenLogo" or src == "ScreenMainMenu"  or src == "ScreenTitleMenu" or src == "ScreenCompany" or src == "ScreenRandomWall" or src == "ScreenInit" or src == "ScreenOpening" then
	--			self:visible(false);
	--		else
	--			self:visible(true);
	--		end;
	--	end;
	--};
	--[[LoadActor(THEME:GetPathG("","SL-MASKLABELS"))..
	{
		InitCommand=cmd(x,SCREEN_CENTER_X;y,SCREEN_BOTTOM-20;animate,false;queuecommand,"Text");
		TextCommand=function(self)
			local Coins = GAMESTATE:GetCoins();
			local CoinForCredit = GAMESTATE:GetCoinsNeededToJoin();
			local Credits = math.floor(Coins/CoinForCredit)
			
			self:setstate(0);
			
			if PREFSMAN:GetPreference('EventMode') then
				self:setstate(3);
			else
				if Credits > 9 and GAMESTATE:GetCoinMode() == "CoinMode_Pay" then
					self:setstate(1);
				elseif GAMESTATE:GetCoinMode() == "CoinMode_Free" then
					self:setstate(2);
				elseif GAMESTATE:GetCoinMode() == "CoinMode_Home" then
					self:setstate(2);
				end;
			end;

			if SCREENMAN:GetTopScreen() then
				self:visible(true);
				
				local current_screen = SCREENMAN:GetTopScreen():GetName();
				
				if current_screen == "ScreenMain" or current_screen == "ScreenLoadSong" or current_screen == "ScreenRandomWall" or current_screen == "ScreenInit" or current_screen == "ScreenTestInput" or current_screen == "ScreenStageInformation" then
					self:visible(false);
				end;
			end;
			
		end;
		PlayerJoinedMessageCommand=cmd(queuecommand,"Text");
		CoinInsertedMessageCommand=cmd(queuecommand,"Text");
		CoinModeChangedMessageCommand=cmd(queuecommand,"Text");
		ScreenChangedMessageCommand=cmd(queuecommand,"Text");
		NoShowLayerMessageCommand=cmd(visible,false);
	};
	LoadFont("credits")..{
		InitCommand=cmd(x,SCREEN_CENTER_X+59;y,SCREEN_BOTTOM-20;queuecommand,"Text");
		TextCommand=function(self)
			local Coins = GAMESTATE:GetCoins();
			local CoinForCredit = GAMESTATE:GetCoinsNeededToJoin();
			local Credits = math.floor(Coins/CoinForCredit)
			local Remain = Coins % CoinForCredit
			
			if GAMESTATE:GetCoinMode() ~= "CoinMode_Pay" then
				self:settext("");
			else
				self:settext(string.format("%i !!%i   %i", Credits, Remain, CoinForCredit));
			end;
			
			if SCREENMAN:GetTopScreen() then
				self:visible(true);
					if SCREENMAN:GetTopScreen():GetName() == "ScreenMain" or SCREENMAN:GetTopScreen():GetName() == "ScreenLoadSong" or SCREENMAN:GetTopScreen():GetName() == "ScreenRandomWall" or SCREENMAN:GetTopScreen():GetName() == "ScreenInit" or SCREENMAN:GetTopScreen():GetName() == "ScreenTestInput" then
						self:visible(false);
					end;
			end;
		end;
		PlayerJoinedMessageCommand=cmd(queuecommand,"Text");
		CoinInsertedMessageCommand=cmd(queuecommand,"Text");
		CoinModeChangedMessageCommand=cmd(queuecommand,"Text");
		ScreenChangedMessageCommand=cmd(queuecommand,"Text");
		NoShowLayerMessageCommand=cmd(visible,false);
	};]]
};

--[[ 
Dirty Fix:
_mainfont and other fonts are now loading oriental fonts and that stuff
Doing this Loadfont will load and keep those textures in memory
With this action, every screen switch will keep the font, instead of loading them everytime is needed.
Profit ? : fast loading screen instead of black screen -- JNC
]]-- 
t[#t+1] = LoadFont("_mainfont")..{ };
	
return t;
