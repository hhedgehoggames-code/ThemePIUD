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
	Name = "NEWYEAR";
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
		
		LoadActor("tnewyear") .. {
			InitCommand=cmd(zoom,1;y,40;rotationz,-25;x,100);
		};
		
		LoadActor("tnewyear") .. {
			InitCommand=cmd(zoom,1;y,40;rotationz,25;x,SCREEN_WIDTH-100);
		};
		
		LoadActor("top") .. {
			InitCommand=cmd(zoom,.6;y,72;x,65);
		};
		
		LoadActor("top") .. {
			InitCommand=cmd(zoom,.6;y,72;x,65 ;blend,"BlendMode_Add";diffuseshift;effectperiod,4;effectcolor1,1,1,1,.5;effectcolor2,1,1,1,0);
		};

		
		LoadActor("top") .. {
			InitCommand=cmd(zoom,.6;y,72;x,SCREEN_WIDTH-65;rotationy,180);
		};
		
		LoadActor("top") .. {
			InitCommand=cmd(zoom,.6;y,72;x,SCREEN_WIDTH-65;rotationy,180;blend,"BlendMode_Add";diffuseshift;effectperiod,4;effectcolor1,1,1,1,.5;effectcolor2,1,1,1,0);
		};

		LoadActor("newyear") .. {
			InitCommand=cmd(zoom,.6;y,SCREEN_HEIGHT-25;x,SCREEN_CENTER_X);
		};
		LoadActor("newyear") .. {
			InitCommand=cmd(zoom,.6;y,SCREEN_HEIGHT-25;x,SCREEN_CENTER_X;blend,"BlendMode_Add";diffuseshift;effectperiod,4;effectcolor1,1,1,1,.5;effectcolor2,1,1,1,0);
		};

	};
	
	
	--SelectChannelMessageCommand=function(self)
	--	Trace("Hola")
	--end;

	
};

return t;