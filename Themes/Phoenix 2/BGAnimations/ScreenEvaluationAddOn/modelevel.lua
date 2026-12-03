local dl_distance =63;
local dl_q = 12;
local arrayP={};
arrayP[1]=PLAYER_1;
arrayP[2]=PLAYER_2;
local t = Def.ActorFrame{};



local function FixMeter(meter)
	
	if meter == "!!" then
		meter = "51";
	end;
	if meter == "??" then
		meter = "99";
	end;
	
	meter = string.format("%02i", meter);
	if tonumber(meter) > 99 then
		meter = "99";
	end;
	return meter;
end;


local function DesCustomLabel(ltype)
	local fxlb = string.upper(ltype);

	if (string.find(fxlb, "QUEST")) then
		return "quest";
	elseif (string.find(fxlb, "ANOTHER")) then
		return "another";
	elseif (string.find(fxlb, "PRO")) then
		return "pro";
	elseif (string.find(fxlb, "INFINITY")) then
		return "infinity";
	elseif (string.find(fxlb, "JUMP")) then
		return "jump";
	elseif (string.find(fxlb, "HIDDEN")) then
		return "hidden";
	elseif (string.find(fxlb, "TRAIN")) then
		return "train";
	else
		return "normal";
	end;
	--WriteGamePrefToFile("DBG", "hidden" );
end;


-- Calcula el "state" (frame) del sprite StepBall_Body para el jugador i,
-- según el tipo de chart actual, o según el canal Train/Progressive si está activo.
local function StepBallState(i)
	local CurrentStep = GAMESTATE:GetCurrentSteps(arrayP[i]);
	local state = 0;

	if CurrentStep:GetStepsType() == 'StepsType_Pump_Single' then state = 0; end;
	if CurrentStep:GetStepsType() == 'StepsType_Pump_Single_P' then state = 1; end;
	if CurrentStep:GetStepsType() == 'StepsType_Pump_Halfdouble' then state = 2; end;
	if CurrentStep:GetStepsType() == 'StepsType_Pump_Double' then state = 3; end;
	if CurrentStep:GetStepsType() == 'StepsType_Pump_Double_P' then state = 4; end;
	if CurrentStep:GetPlayers() ~= 1 then state = 5; end;

	if (GAMESTATE:GetMusicTrainChannel() or GAMESTATE:GetProgressiveChannel()) and #vpSteps > 0 then
		local sType = vpSteps[1].modes;
		local sVarType = nil;
		lastStepTypeTrain = sType;
		if #vpSteps > 1 then sVarType = vpSteps[2].modes; end;

		if sType == "pump-single" then state = 0; lastStepTypeTrain = sType; end;
		if sType == "pump-double" then state = 3; lastStepTypeTrain = sType; end;

		if sType == "pump-single-p" then
			lastStepTypeTrain = sType;
			if sVarType ~= nil then
				state = (sVarType == sType) and 1 or 0;
				if sVarType ~= sType then lastStepTypeTrain = "pump-single"; end;
			else
				state = 1;
			end;
		end;

		if sType == "pump-double-p" then
			lastStepTypeTrain = sType;
			if sVarType ~= nil then
				state = (sVarType == sType) and 4 or 3;
				if sVarType ~= sType then lastStepTypeTrain = "pump-double"; end;
			else
				state = 4;
			end;
		end;

		if sType == "pump-half" then
			lastStepTypeTrain = sType;
			if sVarType ~= nil then
				state = (sVarType == sType) and 2 or 3;
				if sVarType ~= sType then lastStepTypeTrain = "pump-double"; end;
			else
				state = 2;
			end;
		end;
	end;

	return state;
end;



--p1 y p2
local arrayBaseX={SCREEN_CENTER_X-145,SCREEN_CENTER_X+145};
local baseY = SCREEN_TOP+185;
local baseZoomLv=0.35;

if isAspectRatio43() then
	arrayBaseX={SCREEN_CENTER_X-170,SCREEN_CENTER_X+170};
	baseY = SCREEN_CENTER_Y-173;
end;


for i=1,#arrayP do
	
	t[#t+1] = Def.ActorFrame{
		OnCommand=function(self)
			self:x(arrayBaseX[i]):y(baseY-35):visible(true):diffusealpha(1);


			local CurrentStep = GAMESTATE:GetCurrentSteps(arrayP[i]);

			if GAMESTATE:IsHumanPlayer(arrayP[i]) then
				local stepArtist = CurrentStep:GetAuthorCredit();
				if #stepArtist > 0 then

					if #stepArtist <= 13 then
						self:GetChild("saSprite"):visible(true);
						self:GetChild("bigsaSprite"):visible(false);
						self:GetChild("stepmakerName"):settext(stepArtist);
					else
						self:GetChild("bigsaSprite"):visible(true);
						self:GetChild("saSprite"):visible(false);
						self:GetChild("stepmakerName"):settext(stepArtist);
					end;
					
					self:visible(true);
				else
					self:visible(false);
				end;	
				self:stoptweening();
				self:linear(0.2);
			else
				self:visible(false);	
			end;


		end;

		OffCommand=function(self)
			self:stoptweening();
			self:linear(0.15);
			self:diffusealpha(0);
		end;

		LoadActor(THEME:GetPathG("","ScreenSelectMusic/stepartistsprite"))..{
			Name="saSprite";
			OnCommand=function(self)
				self:zoom(0.6);
			end;
		};	

		LoadActor(THEME:GetPathG("","ScreenSelectMusic/big_stepartistsprite"))..{
			Name="bigsaSprite";
			OnCommand=function(self)
				self:zoom(0.6);
			end;
		};	

		LoadFont("_century gothic")..{
			Name="stepmakerName";
			OnCommand=function(self)
				self:zoom(0.6);
				self:maxwidth(210);
				self:y(-2);
				self:x(37);
				self:horizalign("center");
			end;
		};

	};



--[[
	t[#t+1] = LoadActor(THEME:GetPathG("","ScreenSelectMusic/stepartistsprite"))..{
			OnCommand=function(self)
				self:visible(true):setstate(0):diffusealpha(1):animate(false):x(arrayBaseX[i]):y(baseY-30):zoom(baseZoomLv+0.15):visible(false);
				self:queuecommand("Show");
			end;
			ShowCommand=function(self)
				local CurrentStep = GAMESTATE:GetCurrentSteps(arrayP[i]);

				if arrayP[i] == PLAYER_1 then
					self:addx(5);
				else
					self:addx(-5);
				end;

				if GAMESTATE:IsHumanPlayer(arrayP[i]) then
					local stepArtist = CurrentStep:GetAuthorCredit();
					if #stepArtist > 0 then
						self:visible(true);
					else
						self:visible(false);
					end;	
					self:stoptweening();
					self:linear(0.2);
				else
					self:visible(false);	
				end;

			end;

			FinalizedMessageCommand=function(self)
				self:stoptweening();
				self:linear(0.15);
				self:diffusealpha(0);
			end;
			OffCommand=function(self)
				self:stoptweening();
				self:linear(0.15);
				self:diffusealpha(0);
			end;

	};	

	t[#t+1] = LoadFont("_century gothic")..{
			OnCommand=cmd(x,arrayBaseX[i]+29;y,baseY-32;zoom,0.5;settext,"";horizalign,center;queuecommand,"artistStep");
			artistStepCommand=function(self)
				local CurrentStep = GAMESTATE:GetCurrentSteps(arrayP[i]);

				if arrayP[i] == PLAYER_1 then
					self:addx(5);
				else
					self:addx(-5);
				end;

				if GAMESTATE:IsHumanPlayer(arrayP[i]) then					
					local stepArtist = CurrentStep:GetAuthorCredit();
					if #stepArtist > 0 then
						self:visible(true);
						self:settext(stepArtist);
					else
						self:settext("");
						self:visible(false);
					end;
				else
					self:visible(false);
				end;			
			end;

			FinalizedMessageCommand=function(self)
				self:stoptweening();
				self:linear(0.15);
				self:diffusealpha(0);
			end;
			OffCommand=function(self)
				self:stoptweening();
				self:linear(0.15);
				self:diffusealpha(0);
			end;
		};	

]]
--BASIC MODE
if GAMESTATE:GetGameMode() == 'Basic' then

	t[#t+1] = LoadActor(THEME:GetPathG("","ScreenSelectMusic/BASICMODE/basicBacklv"))..{
			OnCommand=function(self)
				self:visible(true):setstate(0):diffusealpha(1):animate(false):x(arrayBaseX[i]):y(baseY+22):zoom(baseZoomLv+0.1):visible(false);
				self:queuecommand("Show");
			end;
			ShowCommand=function(self)
				if GAMESTATE:IsHumanPlayer(arrayP[i]) then
					local CurrentStep = GAMESTATE:GetCurrentSteps(arrayP[i]);	

					local modeStateColorLevel = basicModeLevelStateAndColor(CurrentStep:GetMeter(),CurrentStep:GetStepsType());
					self:setstate(modeStateColorLevel["state"]);

					self:visible(true);
				end;
			end;

			FinalizedMessageCommand=function(self)
				self:stoptweening();
				self:linear(0.15);
				self:diffusealpha(0);
			end;
			OffCommand=function(self)
				self:stoptweening();
				self:linear(0.15);
				self:diffusealpha(0);
			end;

	};

else

	-- Fondo del orbe de dificultad (antes: Def.Quad "BgRect" estático)
	t[#t+1] = LoadActor(THEME:GetPathG("","ScreenSelectMusic/DifficultyList/orbs/StepBall_Body"))..{
			Name="StepBallBg";
			OnCommand=function(self)
				self:x(arrayBaseX[i]):y(baseY+23):zoom(0.3):setstate(0):diffusealpha(1):animate(false);
				--self:fadebottom(1);
				--self:fadetop(0.05);

				if GAMESTATE:IsHumanPlayer(arrayP[i]) then
					self:setstate(StepBallState(i));
					self:visible(true);
				else
					self:visible(false);
				end;
			end;
			OffCommand=function(self)
				self:stoptweening();
				self:linear(0.15);
				self:diffusealpha(0);
			end;
		};
	

	


	
	
end;


	t[#t+1] = LoadFont("level")..{
		OnCommand=function(self)
			self:visible(GAMESTATE:IsHumanPlayer(arrayP[i])):x(arrayBaseX[i]):y(baseY+18):zoomx(baseZoomLv+0.1):zoomy(baseZoomLv +0.1):queuecommand("Refresh");				
		end;

		FinalizedMessageCommand=cmd(stoptweening;linear,0.2;diffusealpha,0);
		PlayerJoinedMessageCommand=cmd(finishtweening;playcommand,"On");
		RefreshCommand=function(self)
			if GAMESTATE:IsHumanPlayer(arrayP[i]) then
				local CurrentStep = GAMESTATE:GetCurrentSteps(arrayP[i]);
				--[[
				local meter = CurrentStep:GetMeter();

				meter = FixMeter(meter);
				if (meter == "49" or meter == "50" or meter == "99") then
					meter = "??";
				end;
				if meter == "51" then
					meter = "!!";
				end;
				]]

				local meter = DisplayLV_New(CurrentStep);
				if CurrentStep:GetPlayers() ~= 1 then
					meter = "x"..CurrentStep:GetPlayers();
				end;
				
				if GAMESTATE:GetMusicTrainChannel() or  GAMESTATE:GetProgressiveChannel()  then
					meter = "??";
				end;				
				self:settext(meter);				
			end;
		end;
	};	


	t[#t+1] = LoadFont("borderlevel")..{
			OnCommand=function(self)
			self:visible(GAMESTATE:IsHumanPlayer(arrayP[i])):x(arrayBaseX[i]):y(baseY+18):zoomx(baseZoomLv+0.1):zoomy(baseZoomLv +0.1):queuecommand("Refresh");				
			end;
			FinalizedMessageCommand=cmd(stoptweening;linear,0.2;diffusealpha,0);
			PlayerJoinedMessageCommand=cmd(finishtweening;playcommand,"On");
			
			RefreshCommand=function(self)		
				if GAMESTATE:IsHumanPlayer(arrayP[i]) then
					local CurrentStep = GAMESTATE:GetCurrentSteps(arrayP[i]);
					if CurrentStep:GetStepsType() == 'StepsType_Pump_Single' then
						self:diffuse(color("#000000"));
					end;
					if CurrentStep:GetStepsType() == 'StepsType_Pump_Double' then
						self:diffuse(color("#000000"));
					end;
					if CurrentStep:GetStepsType() == 'StepsType_Pump_Single_P' then
						self:diffuse(color("#000000"));
					end;
					if CurrentStep:GetStepsType() == 'StepsType_Pump_Double_P' then
						self:diffuse(color("#000000"));
					end;
					if  CurrentStep:GetStepsType() == 'StepsType_Pump_Halfdouble' then
						self:diffuse(color("#000000"));
					end;

					--[[
					local meter = CurrentStep:GetMeter();
					meter = FixMeter(meter);
					if (meter == "49" or meter == "50" or meter == "99") then
						meter = "??";
					end;
					if meter == "51" then
						meter = "!!";
					end;
					]]
					
					local meter = DisplayLV_New(CurrentStep);
					if CurrentStep:GetPlayers() ~= 1 then
						meter = "x"..CurrentStep:GetPlayers();
						self:diffuse(color("#000000"));
					end;
					
					if GAMESTATE:GetGameMode() == 'Basic' then
						
						self:diffuse(color("#04bbc2"));
						if CurrentStep:GetMeter() > 2 and CurrentStep:GetMeter() <= 4 then
							self:diffuse(color("#f5b402"));
						end;			
						if CurrentStep:GetMeter() > 4 then
							self:diffuse(color("#ff0000"));	
						end;
						if CurrentStep:GetStepsType() == "StepsType_Pump_Double" then
							self:diffuse(color("#21a305"));
						end;

					end;
					
					if GAMESTATE:GetMusicTrainChannel() or  GAMESTATE:GetProgressiveChannel()  then
						if lastStepTypeTrain == "pump-single" then
							self:diffuse(color("#000000"));
						end;
						if lastStepTypeTrain == "pump-double" then
							self:diffuse(color("#000000"));
						end;
						if lastStepTypeTrain == "pump-single-p" then
							self:diffuse(color("#000000"));
						end;
						if lastStepTypeTrain == "pump-double-p" then
							self:diffuse(color("#000000"));
						end;
						if lastStepTypeTrain == "pump-half" then
							self:diffuse(color("#000000"));
						end;
						meter = "??";
					end;
					
					self:settext(meter);
				end;
			end;
		};


end;



return t;
