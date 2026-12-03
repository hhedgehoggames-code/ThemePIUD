local maxReacts = 60;
local bIsWorking = {};

local bIsTwoSides = false;
local bIsCentered = false;

local t = Def.ActorFrame {

	InitCommand=function(self)

		--math.randomseed( Weekday() + Hour()  + Minute() + Second() )
		
		if GAMESTATE:GetCurrentStyle():GetStyleType() == "StyleType_OnePlayerTwoSides" then bIsTwoSides = true; end;
		if GAMESTATE:IsHumanPlayer(PLAYER_1) and GAMESTATE:IsHumanPlayer(PLAYER_2) then bIsTwoSides = true; end;
		if PREFSMAN:GetPreference("Center1Player") then bIsCentered = true; end;
		
		if GAMESTATE:GetGameMode() == "WorldMax" or GAMESTATE:GetGameMode() == "QuestWorld" or GAMESTATE:GetGameMode() == "Infinity" or GAMESTATE:GetGameMode() == "Quest" then
			if GAMESTATE:GetCurrentStyle():GetStyleType() == "StyleType_OnePlayerTwoSides" then
				bIsTwoSides = true; 
			else
				bIsCentered= true;
			end;
		end;
		
	end;
	
	SSSLReactMessageCommand=function(self, params)
		--Trace("params : "  .. params.e);
		for i = 1, maxReacts ,1 do
			
			if not bIsWorking[i] then
					
				local sizegragh = 86;
				local aux_x = 0;
				local mov_x = 0;
				local Inverted = false;
				
				if bIsTwoSides or bIsCentered then
					if math.random(1,2) == 1 then
						Inverted = true;
					end;
				end;
				
				local LimitX = 350;
				if bIsTwoSides then LimitX = 180; end;
				
				local x;
				if Inverted then
					x = SCREEN_WIDTH - math.random(70, LimitX);
				else
					x = math.random(70, LimitX);
				end;
				
				local playerSide = false;
				if not bIsCentered and not bIsTwoSides then
					playerSide = true;
					if GAMESTATE:IsHumanPlayer(PLAYER_1) then
						x = SCREEN_CENTER_X + 350; 
					else
						x = SCREEN_CENTER_X - 350;
					end;
				end;
				
				aux_x = x;
				
				if math.random(1,2) == 1 then
					mov_x = math.random(1,50);
					if playerSide then
						mov_x = math.random(20,180);
					end;
				else
					mov_x = math.random(1,50) * -1;
					if playerSide then
						mov_x = math.random(20,180) * -1;
					end;
				end;
				
				if playerSide or (bIsCentered and not bIsTwoSides) then
					sizegragh = 110;
				end;
				
				aux_y = math.random(260,360);
				
				bIsWorking[i] = true;
				
				local user = params.u;
				if (string.len(user) > 16) then
					user = string.sub(user, 1, 12) .. "...";
				end;
				
				self:GetChild('textuser' .. i):settext(user):diffusealpha(0):bounce():effectmagnitude(10,10,10):effectperiod(2);
				self:GetChild('textuser' .. i):x(aux_x):y(SCREEN_CENTER_Y + aux_y + 40):linear(3):diffusealpha(.7):addy( -300 ):addx(mov_x);
				self:GetChild('textuser' .. i):decelerate(3):addy(-150):accelerate(3):diffusealpha(0):addy(-50);
				
				self:GetChild('sprite' .. i):LoadNoW("Reacts/" .. params.e):setsize(sizegragh,sizegragh):diffusealpha(0):bounce():effectmagnitude(10,10,10):effectperiod(2);
				self:GetChild('sprite' .. i):x(aux_x):y(SCREEN_CENTER_Y + aux_y):linear(3):diffusealpha(1):addy( -300 ):addx(mov_x);
				self:GetChild('sprite' .. i):decelerate(3):addy(-150):accelerate(3):diffusealpha(0):addy(-50):queuecommand("StopWorking");
				break;
			end;
		
		end;
		
	end;
};


for i = 1, maxReacts ,1 do
	bIsWorking[i] = false;
	t[#t+1] = LoadActor(THEME:GetPathG("","_blank"))..{ 	-- i will avoid "", "_blank" because the prompt xd
		Name = "sprite" .. i;
		StopWorkingCommand=function(self)
			bIsWorking[i] = false;
		end;
		InitCommand=cmd(diffusealpha,0);
	};
	t[#t+1] = LoadFont("_mainfont")..{
		Name = "textuser" .. i;
		InitCommand=cmd(diffusealpha,0;settext,"";zoom,.6;shadowlength,1);
	};
end;

return t;