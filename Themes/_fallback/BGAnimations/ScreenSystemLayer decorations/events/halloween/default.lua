local function TopScreenName()
	local scr = SCREENMAN:GetTopScreen();
	if scr == nil then
		return "";
	end;
	return scr:GetName();
end;

local bSansSide = false;
local bSansBelow = false;
local bSansScreen = false;
local bGhosties = false;

local bSansFromLeft = false;

local rnd_alt = 0;
local rnd_time = 0;

local t = Def.ActorFrame {
	Name = "Halloween";
	InitCommand = function(self)
		
		self:GetChild("Sans"):stoptweening():visible(false);
		self:GetChild("SusSans"):stoptweening():visible(false);

		self:GetChild("FaceSansBG"):stoptweening():visible(false);
		self:GetChild("FaceSans"):stoptweening():visible(false);
		
		self:GetChild("Ghost"):stoptweening():visible(false);
		self:GetChild("Decorations"):stoptweening():visible(false);
		
		self:queuecommand("ScreenCheck");
	end;
	ScreenChangedMessageCommand = function(self)
		self:queuecommand("ScreenCheck");
	end;
	ScreenCheckCommand=function(self)
		local screen = TopScreenName();
		

		self:GetChild("Sans"):stoptweening():visible(false);
		self:GetChild("SusSans"):stoptweening():visible(false);

		self:GetChild("FaceSansBG"):stoptweening():visible(false);
		self:GetChild("FaceSans"):stoptweening():visible(false);
		
		self:GetChild("Ghost"):stoptweening():visible(false);
		self:GetChild("Decorations"):stoptweening():visible(false);
		
		if string.sub(screen, 1, 17) == "ScreenSelectMusic" then
			local random = math.random(0,100);
			
			rnd_alt = math.random(0,100);
			rnd_time = math.random(3.0,10.0);
			

			bSansSide = (random > 10 and random <= 20) and true or false;
			bSansBelow = random <= 10 and true or false;
			bSansScreen = random >= 90 and true or false;
			bGhosties = (random > 20 and random < 50) and true or false;
			--Trace("random : " .. random)
			
			--Trace(bSansBelow and "This is bSansBelow" or "No" .. "bSansScreen ")
			self:visible(true);
			
			if (bSansSide) then
				self:GetChild("Sans"):visible(true):queuecommand("Set");
			end;
			
			if (bSansBelow) then
				self:GetChild("SusSans"):visible(true):queuecommand("Set");
			end;
			
			if (bSansScreen) then
				self:GetChild("FaceSans"):visible(true):queuecommand("Set");
				self:GetChild("FaceSansBG"):visible(true):queuecommand("Set");
			end;
			
			if (bGhosties) then
				self:GetChild("Ghost"):visible(true):queuecommand("Set");
			end;
			
			self:GetChild("Decorations"):visible(true);
		end;
	end;
	
	
	Def.ActorFrame {
		Name="Decorations";
	
		FinalizedMessageCommand=cmd(stoptweening;visible,true);
		
		LoadActor("spider") .. {
			InitCommand=cmd(zoom,.55;y,0;x,98;queuecommand,"Animate");
			AnimateCommand=cmd(y,0;sleep,math.random(1,5);linear,math.random(1,1.5);y,80;sleep,5;linear,.5;y,0;sleep,math.random(1,5);queuecommand,"Animate");
		};
		
		LoadActor("top") .. {
			InitCommand=cmd(zoom,.55;y,72;x,98);
		};
		
		LoadActor("top") .. {
			InitCommand=cmd(zoom,.55;y,72;x,98;blend,"BlendMode_Add";diffuseshift;effectperiod,4;effectcolor1,1,1,1,.5;effectcolor2,1,1,1,0);
		};


		LoadActor("spider") .. {
			InitCommand=cmd(zoom,.55;y,0;x,SCREEN_WIDTH-98;rotationy,180;queuecommand,"Animate");
			AnimateCommand=cmd(y,0;sleep,math.random(1,5);linear,math.random(1,1.5);y,80;sleep,5;linear,.5;y,0;sleep,math.random(1,5);queuecommand,"Animate");
		};
		
		LoadActor("top") .. {
			InitCommand=cmd(zoom,.55;y,72;x,SCREEN_WIDTH-98;rotationy,180);
		};
		
		LoadActor("top") .. {
			InitCommand=cmd(zoom,.55;y,72;x,SCREEN_WIDTH-98;rotationy,180;blend,"BlendMode_Add";diffuseshift;effectperiod,4;effectcolor1,1,1,1,.5;effectcolor2,1,1,1,0);
		};

		LoadActor("halloween") .. {
			InitCommand=cmd(zoom,.4;y,SCREEN_HEIGHT-30;x,SCREEN_CENTER_X);
			
		};
	};
	
	
	Def.ActorFrame {
		Name="Ghost";
		
		FinalizedMessageCommand=cmd(visible,false);
		
		LoadActor("ghost") .. {
			SetCommand=function(self)
				local yPos = SCREEN_CENTER_Y + math.random(-250, 200);
				local bAux = math.random(0,1) == 1;
				
				local dir = bAux and math.random(-100,-50) or SCREEN_WIDTH + math.random(50,150);
				local dir_end = bAux and SCREEN_WIDTH + 50 or math.random(-100,-50);
				local rot = bAux and 0 or 180;
				local zoomValue = math.random(20,50) * 0.01;
				
				
				self:stoptweening():diffusealpha(0.2):zoom(zoomValue):bounce():y(yPos):x(dir):rotationy(rot):linear(math.random(5,10)):x(dir_end):diffusealpha(0);
				
			end;
		};
		
		LoadActor("ghost") .. {
			
			SetCommand=function(self)
				local yPos = SCREEN_CENTER_Y + math.random(-250, 200);
				local bAux = math.random(0,1) == 1;
				
				local dir = bAux and math.random(-100,-50) or SCREEN_WIDTH + math.random(50,150);
				local dir_end = bAux and SCREEN_WIDTH + 50 or math.random(-100,-50);
				local rot = bAux and 0 or 180;
				local zoomValue = math.random(20,50) * 0.01;
				
				
				self:stoptweening():diffusealpha(0.2):zoom(zoomValue):bounce():y(yPos):x(dir):rotationy(rot):linear(math.random(5,10)):x(dir_end):diffusealpha(0);
				
			end;
		};
		
		LoadActor("ghost") .. {
			SetCommand=function(self)
				local yPos = SCREEN_CENTER_Y + math.random(-250, 200);
				local bAux = math.random(0,1) == 1;
				
				local dir = bAux and math.random(-100,-50) or SCREEN_WIDTH + math.random(50,150);
				local dir_end = bAux and SCREEN_WIDTH + 50 or math.random(-100,-50);
				local rot = bAux and 0 or 180;
				local zoomValue = math.random(20,50) * 0.01;
				
				
				self:stoptweening():diffusealpha(0.2):zoom(zoomValue):bounce():y(yPos):x(dir):rotationy(rot):linear(math.random(5,10)):x(dir_end):diffusealpha(0);
				
			end;
		};
	};
	--SelectChannelMessageCommand=function(self)
	--	Trace("Hola")
	--end;

	
	LoadActor("sans") .. {
		Name="Sans";
		InitCommand=cmd(diffusealpha,0);
		FinalizedMessageCommand=cmd(stoptweening;diffusealpha,0);
		SetCommand=function(self)
			bSansFromLeft = rnd_alt <= 50;
			local oriX = bSansFromLeft and (-90) or (SCREEN_WIDTH + 90);
			self:stoptweening():diffusealpha(1):rotationz(0):rotationy(0):zoom(1):y(SCREEN_CENTER_Y):x(oriX):SetAllStateDelays(0.5):sleep(rnd_time):queuecommand("Animate");
		end;
		AnimateCommand=function(self)
			local fromLeft = bSansFromLeft;
			local oriX = fromLeft and (-90) or (SCREEN_WIDTH + 90);
			local endX = fromLeft and (-5) or (SCREEN_WIDTH + 5);
			-- rotationy(180) invierte el sentido de rotationz, por eso
			-- el lado derecho tambien usa 35 para inclinarse hacia dentro.
			self:stoptweening():x(oriX):rotationy(fromLeft and 0 or 180):rotationz(35):linear(.5):x(endX);
			self:sleep(4):linear(.5):rotationz(0):x(oriX):sleep(0.2):diffusealpha(0);
		end;
	};
	
	LoadActor("sussans") .. {
		Name="SusSans";
		InitCommand=cmd(diffusealpha,0);
		FinalizedMessageCommand=cmd(stoptweening;diffusealpha,0);
		SetCommand=cmd(diffusealpha,1;x,SCREEN_CENTER_X;y,SCREEN_HEIGHT+110;SetAllStateDelays,0.5;sleep,rnd_time;queuecommand,"Animate");
		AnimateCommand=function(self)
			local oriY = SCREEN_HEIGHT+110;
			self:y(oriY):linear(.5):y(SCREEN_HEIGHT+10);
			self:sleep(4):linear(.5):y(oriY):sleep(0.2):diffusealpha(0);
		end;
	};

	Def.Quad {
		Name="FaceSansBG";
		InitCommand=cmd(diffusealpha,0);
		FinalizedMessageCommand=cmd(stoptweening;diffusealpha,0);
		SetCommand=cmd(diffusealpha,0;x,SCREEN_CENTER_X;y,SCREEN_CENTER_Y;zoomto,SCREEN_WIDTH,SCREEN_HEIGHT;diffuse,0,0,0,0;sleep,rnd_time;queuecommand,"Animate");
		AnimateCommand=function(self)
			self:diffusealpha(1):sleep(0):linear(.1):diffusealpha(0);
		end;
	};
		
	LoadActor("facesans") .. {
		Name="FaceSans";
		InitCommand=cmd(diffusealpha,0);
		FinalizedMessageCommand=cmd(stoptweening;diffusealpha,0);
		SetCommand=cmd(diffusealpha,0;Center;animate,false;setstate,math.random(0,1);sleep,rnd_time;queuecommand,"Animate");
		AnimateCommand=function(self)
			self:diffusealpha(1):sleep(0):linear(.15):diffusealpha(0);
		end;
	};
	
};

return t;