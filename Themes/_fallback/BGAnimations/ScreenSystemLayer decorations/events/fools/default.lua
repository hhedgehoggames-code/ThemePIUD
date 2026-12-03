local function TopScreenName()
	local scr = SCREENMAN:GetTopScreen();
	if scr == nil then
		return "";
	end;
	return scr:GetName();
end;

local rnd_alt = 0;
local rnd_time = 0;

local numglitch = math.random(1,5);

local bFly = false;
local bGlitchOne = false;
local bFakeNotify = false;
local bOverlay = false;
local t = Def.ActorFrame {
	Name = "FOOLS";
	InitCommand = function(self)
		
		self:GetChild("Decorations"):stoptweening():visible(false);
		self:GetChild("fly"):stoptweening():visible(false);
		self:GetChild("Glitch"):stoptweening():visible(false);
		self:GetChild("Overlay"):stoptweening():visible(false);
		
		self:queuecommand("ScreenCheck");
	end;
	ScreenChangedMessageCommand = function(self)
		self:queuecommand("ScreenCheck");
	end;
	ScreenCheckCommand=function(self)
		local screen = TopScreenName();
		
		self:GetChild("Decorations"):stoptweening():visible(false);
		self:GetChild("fly"):stoptweening():visible(false);
		self:GetChild("Glitch"):stoptweening():visible(false);
		self:GetChild("Overlay"):stoptweening():visible(false);
		
		if string.sub(screen, 1, 17) == "ScreenSelectMusic" then
			local random = math.random(0,100);
			
			rnd_alt = 40; -- math.random(0,100);
			rnd_time = math.random(3.0,10.0);
			
			--Trace("random : " .. random)
			
			bFly = (random <= 13) and true or false;
			bGlitchOne = (random > 15 and random <= 20) and true or false;
			bFakeNotify = random >= 95 and true or false;
			bOverlay = (random > 20 and random < 35) and true or false;
			
			self:visible(true);
			
			if (bFly) then
				self:GetChild("fly"):visible(true):queuecommand("Set");
			end;
			if (bFakeNotify) then
				self:GetChild("FakeNotify"):sleep(2):queuecommand("Set");
			end;
			if (bGlitchOne) then
				self:GetChild("Glitch"):sleep(1):visible(true):queuecommand("Set");
			end;
			
			if (bOverlay) then
				self:GetChild("Overlay"):visible(true):queuecommand("Set");
			end;
			
			self:GetChild("Decorations"):visible(true);
		end;
	end;
	
	
	Def.ActorFrame {
		Name="Decorations";
	
		FinalizedMessageCommand=cmd(stoptweening;visible,true);
		
		LoadActor("top") .. {
			InitCommand=cmd(zoom,.55;y,35;x,98);
		};
		
		LoadActor("top") .. {
			InitCommand=cmd(zoom,.55;y,35;x,SCREEN_WIDTH-98;rotationy,180);
		};
		LoadActor("fools") .. {
			InitCommand=cmd(zoom,.4;y,SCREEN_HEIGHT-27;x,SCREEN_CENTER_X);
		};
		
	};
	
	LoadActor( numglitch .. "f") .. {
		Name="Glitch";
		InitCommand=cmd(diffusealpha,1;blend,"BlendMode_Add";FullScreen);
		FinalizedMessageCommand=cmd(stoptweening; visible, false);
	};
	
	
	LoadActor("fly") .. {
		Name="fly";
		InitCommand=cmd(zoom,.1);

		SetCommand=function(self)
			local minX, maxX = 100, SCREEN_WIDTH / 2;
			local minY, maxY = 300, SCREEN_HEIGHT - 100;

			self:xy(math.random(minX, maxX), math.random(minY, maxY));
			self:rotationz(math.random(0, 359));

			self.movesLeft = math.random(2, 6);
			self:queuecommand("Move");
		end;

		MoveCommand=function(self)
			local turnRange = 35;
			local stepTime  = math.random(15, 35) / 100;
			local speed     = math.random(40, 90);

			local heading = self:GetRotationZ() + math.random(-turnRange, turnRange);
			local rad = math.rad(heading);

			local dx = math.sin(rad) * speed * stepTime;
			local dy = -math.cos(rad) * speed * stepTime;

			local x = self:GetX() + dx;
			local y = self:GetY() + dy;

			local minX, maxX = 50, SCREEN_WIDTH - 50;
			local minY, maxY = 300, SCREEN_HEIGHT - 100;
			if x < minX then x = minX; heading = -heading;
			elseif x > maxX then x = maxX; heading = -heading; end

			if y < minY then y = minY; heading = 180 - heading;
			elseif y > maxY then y = maxY; heading = 180 - heading; end

			heading = heading % 360;

			self.movesLeft = self.movesLeft - 1;

			self:rotationz(heading):sleep(stepTime):xy(x, y):queuecommand(
				self.movesLeft > 0 and "Move" or "Rest"
			);
		end;

		-- Se queda quieta, pero no "muerta" y sus las alitas xd
		RestCommand=function(self)
			local pauseTime = math.random(100, 300) / 100;
			local jitter    = math.random(0, 3);
			local baseRot     = self:GetRotationZ();

			self:finishtweening();

			for i = 1, jitter do
				local wiggle = baseRot + math.random(-4, 4);
				self:sleep(pauseTime / (jitter + 1)):rotationz(wiggle);
			end
			self:sleep(pauseTime / (jitter + 1)):rotationz(baseRot);

			if math.random(1, 100) <= 12 then
				self.flightsLeft = math.random(3, 7);
				self:queuecommand("Fly");
			else
				self.movesLeft = math.random(2, 6);
				self:queuecommand("Move");
			end
		end;

		FlyCommand=function(self)
			local turnRange = 60;
			local stepTime  = math.random(24, 60) / 100;
			local speed     = math.random(180, 320);

			local heading = self:GetRotationZ() + math.random(-turnRange, turnRange);
			local rad = math.rad(heading);

			local dx = math.sin(rad) * speed * stepTime;
			local dy = -math.cos(rad) * speed * stepTime;

			local x = self:GetX() + dx;
			local y = self:GetY() + dy;

			local minX, maxX = 50, SCREEN_WIDTH - 50;
			local minY, maxY = 300, SCREEN_HEIGHT - 100;

			if x < minX then x = minX; heading = -heading;
			elseif x > maxX then x = maxX; heading = -heading; end

			if y < minY then y = minY; heading = 180 - heading;
			elseif y > maxY then y = maxY; heading = 180 - heading; end

			heading = heading % 360; 

			local currentRot = self:GetRotationZ();
			local diff = ((heading - currentRot + 180) % 360) - 180; 
			local smoothTarget = currentRot + diff;

			self.flightsLeft = self.flightsLeft - 1;

			self:sleep(stepTime):linear(.15):zoom(.15):rotationz(smoothTarget):xy(x, y):linear(.1):zoom(.1):queuecommand(
				self.flightsLeft > 0 and "Fly" or "Rest"
			);
		end;
	
		FinalizedMessageCommand=cmd(stoptweening; visible, false);
	};
		
	Def.ActorFrame {
		Name="FakeNotify";
		
		SetCommand=function(self)
		
			local fakeMessages = {
				{ text = "Your scores have been deleted.", image = "error" },
				{ text = "Corrupted profile detected.", image = "error" },
				{ text = "Save file lost forever.", image = "error" },
				{ text = "Song database corrupted.", image = "error" },
				{ text = "Your system has a virus.", image = "error" },
				{ text = "All settings reset to default.", image = "error" },
				{ text = "Your online account has been deleted.", image = "error" },
				{ text = "Machine profile load failure.", image = "error" },
				{ text = "Your pad/keyboard driver is corrupted.", image = "error" },
				{ text = "Deleting System32 in 3..2..1..", image = "error" },
				{ text = "There\'s problem between the game and the pad/keyboard.", image = "error" },
				{ text = "The game will close due to player skill issue.", image = "error" },
			};
			local msg = fakeMessages[math.random(#fakeMessages)];
			
			SCREENMAN:Notify{
					text = msg.text,
					anchor = "BottomRight",
					image    = "error",
					textsize = 10,
					duration = 5,
				};
			self:sleep(3):queuecommand("jk");
		end;
		
		jkCommand=function(self)
			SCREENMAN:Notify{
					text = "Just kidding, happy april fools day.",
					anchor = "BottomRight",
					image    = "default",
					textsize = 10,
					duration = 3,
				};
		end;
	};
	
	Def.ActorFrame {
		Name="Overlay";
		Def.Quad {
			InitCommand=cmd(diffusealpha,0);
			SetCommand=cmd(diffusealpha,0;x,SCREEN_CENTER_X;y,SCREEN_CENTER_Y;zoomto,SCREEN_WIDTH,SCREEN_HEIGHT;diffuse,0,0,0.996,0);
			FinalizedMessageCommand=function(self)
				if (bOverlay and rnd_alt > 50) then
					self:stoptweening():diffusealpha(1):sleep(1.5):diffusealpha(0);
				end;
			end;
		};
	
		LoadActor("error") .. {
			InitCommand=cmd(diffusealpha,0;Center);
			FinalizedMessageCommand=function(self)
				if (bOverlay and rnd_alt > 50) then
					self:stoptweening():diffusealpha(1):sleep(1.5):diffusealpha(0);
				end;
			end;
		};
		
		Def.Quad {
			InitCommand=cmd(diffusealpha,0);
			SetCommand=cmd(diffusealpha,0;x,SCREEN_CENTER_X;y,SCREEN_CENTER_Y;zoomto,SCREEN_WIDTH,SCREEN_HEIGHT;diffuse,0,0,0,0);
			FinalizedMessageCommand=function(self)
				if (bOverlay and rnd_alt <= 50) then
					self:stoptweening():diffusealpha(1):sleep(1.5):diffusealpha(0);
				end;
			end;
		};
	
		LoadActor("yes") .. {
			InitCommand=cmd(diffusealpha,0;Center);
			FinalizedMessageCommand=function(self)
				if (bOverlay and (rnd_alt <= 50 and rnd_alt >= 21)) then
					self:stoptweening():diffusealpha(1):sleep(1.5):diffusealpha(0);
				end;
			end;
		};
		
		LoadActor("navy") .. {
			InitCommand=cmd(diffusealpha,0;Center);
			FinalizedMessageCommand=function(self)
				if (bOverlay and (rnd_alt <= 20 and rnd_alt >= 10)) then
					self:stoptweening():diffusealpha(1):sleep(1.5):diffusealpha(0);
				end;
			end;
		};
		
		LoadActor("mrbeast") .. {
			InitCommand=cmd(diffusealpha,0;Center);
			FinalizedMessageCommand=function(self)
				if (bOverlay and rnd_alt < 10) then
					self:stoptweening():diffusealpha(1):sleep(1.5):diffusealpha(0);
				end;
			end;
		};
		
	};
	--SelectChannelMessageCommand=function(self)
	--	Trace("Hola")
	--end;

	
};

return t;