local function TopScreenName()
	local scr = SCREENMAN:GetTopScreen();
	if scr == nil then
		return "";
	end;
	return scr:GetName();
end;

local pols = { "chi", "per", "pol" };

local index = -1;

if (month == 8 and  day == 18) then index = 1; end;
if (month == 6 and day == 28) then index = 2; end;
if (month == 10 and day == 11) then index = 3; end;

if (index == -1) then return Def.ActorFrame {}; end;

local t = Def.ActorFrame {
	Name = "COUNTRY";
	InitCommand = function(self)
		self:queuecommand("ScreenCheck");
	end;
	ScreenChangedMessageCommand = function(self)
		self:queuecommand("ScreenCheck");
	end;
	ScreenCheckCommand=function(self)
		local screen = TopScreenName();
		
		self:GetChild("Decorations"):stoptweening():visible(true);
		
		if string.sub(screen, 1, 17) == "ScreenSelectMusic" then
			self:visible(true);
		end;
	end;
	
	
	Def.ActorFrame {
		Name="Decorations";
	
		FinalizedMessageCommand=cmd(stoptweening;visible,false);
		
		LoadActor( pols[index] .. "decor") .. {
			InitCommand=cmd(zoom,.7;y,45;x,100;rotationz,-5);
		};
		
		LoadActor(pols[index] .. "decor") .. {
			InitCommand=cmd(zoom,.7;y,45;x,100;rotationz,-5;blend,"BlendMode_Add";diffuseshift;effectperiod,4;effectcolor1,1,1,1,.5;effectcolor2,1,1,1,0);
		};

		
		LoadActor(pols[index] .. "decor") .. {
			InitCommand=cmd(zoom,.7;y,45;x,SCREEN_WIDTH-98;rotationy,180;rotationz,-5);
		};
		
		LoadActor(pols[index] .. "decor") .. {
			InitCommand=cmd(zoom,.7;y,45;x,SCREEN_WIDTH-98;rotationy,180;rotationz,-5;blend,"BlendMode_Add";diffuseshift;effectperiod,4;effectcolor1,1,1,1,.5;effectcolor2,1,1,1,0);
		};

		LoadActor(pols[index] .. "flag") .. {
			InitCommand=cmd(zoom,.8;y,26;x,SCREEN_CENTER_X);
			
		};
		
		LoadActor(pols[index] .. "guy") .. {
			InitCommand=cmd(zoom,.4;y,13;animate,false;x,125;y,SCREEN_HEIGHT-40;queuecommand,"Set");
			SetCommand=function(self)
				local state = math.random(0,2);
				self:setstate(state);
			end;
		};
		
		LoadActor(pols[index] .. "guy") .. {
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