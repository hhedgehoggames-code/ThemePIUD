local function TopScreenName()
	local scr = SCREENMAN:GetTopScreen();
	if scr == nil then
		return "";
	end;
	return scr:GetName();
end;

local rnd_alt = 0;
local rnd_time = 0;

local t = Def.ActorFrame {
	Name = "XMAS";
	InitCommand = function(self)
		
		self:GetChild("Decorations"):stoptweening():visible(false);
		
		self:queuecommand("ScreenCheck");
	end;
	ScreenChangedMessageCommand = function(self)
		self:queuecommand("ScreenCheck");
	end;
	ScreenCheckCommand=function(self)
		local screen = TopScreenName();
		
		self:GetChild("Decorations"):stoptweening():visible(false);
		
		if string.sub(screen, 1, 17) == "ScreenSelectMusic" then
			local random = math.random(0,100);
			
			rnd_alt = math.random(0,100);
			rnd_time = math.random(3.0,10.0);
			
			--Trace("random : " .. random)
			
			--Trace(bSansBelow and "This is bSansBelow" or "No" .. "bSansScreen ")
			self:visible(true);
			
			if (bGhosties) then
				self:GetChild("Ghost"):visible(true):queuecommand("Set");
			end;
			
			self:GetChild("Decorations"):visible(true);
		end;
	end;
	
	
	Def.ActorFrame {
		Name="Decorations";
	
		FinalizedMessageCommand=cmd(stoptweening;visible,true);
		
		LoadActor("top") .. {
			InitCommand=cmd(zoom,.55;y,72;x,98);
		};
		
		LoadActor("top") .. {
			InitCommand=cmd(zoom,.55;y,72;x,98;blend,"BlendMode_Add";diffuseshift;effectperiod,4;effectcolor1,1,1,1,.5;effectcolor2,1,1,1,0);
		};

		
		LoadActor("top") .. {
			InitCommand=cmd(zoom,.55;y,72;x,SCREEN_WIDTH-98;rotationy,180);
		};
		
		LoadActor("top") .. {
			InitCommand=cmd(zoom,.55;y,72;x,SCREEN_WIDTH-98;rotationy,180;blend,"BlendMode_Add";diffuseshift;effectperiod,4;effectcolor1,1,1,1,.5;effectcolor2,1,1,1,0);
		};

		LoadActor("xmas") .. {
			InitCommand=cmd(zoom,.4;y,SCREEN_HEIGHT-30;x,SCREEN_CENTER_X);
		};
		
		LoadActor("txmas") .. {
			InitCommand=cmd(zoom,.3;y,13;x,SCREEN_CENTER_X);
			
		};
		
		LoadActor("gift ") .. {
			InitCommand=cmd(zoom,.4;y,13;animate,false;x,125;y,SCREEN_HEIGHT-40;queuecommand,"Set");
			SetCommand=function(self)
				local state = math.random(0,2);
				self:setstate(state);
			end;
		};
		
		LoadActor("gift ") .. {
			InitCommand=cmd(zoom,.4;y,13;rotationy,180;animate,false;x,SCREEN_WIDTH-125;y,SCREEN_HEIGHT-40;queuecommand,"Set");
			SetCommand=function(self)
				local state = math.random(0,2);
				self:setstate(state);
			end;
		};
	};
	
	
	--SelectChannelMessageCommand=function(self)
	--	Trace("Hola")
	--end;

	
};

return t;