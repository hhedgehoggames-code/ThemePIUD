

Branch	= {
	AfterCompany = function()
		if GAMESTATE:GetCoinMode() == 'CoinMode_Pay' and GAMESTATE:GetCoins() == 0 and PREFSMAN:GetPreference('ShowOpening') then
			return "ScreenOpening"
		else
			return "ScreenTitleMenu"
		end
	end,
	AfterEvaluation = function()

		-- EVENT
		if GAMESTATE:IsEventMode() then
		
			if GAMESTATE:GetMusicTrainChannel() then
				return "ScreenGameOver";
			else
				for pn in ivalues(PlayerNumber) do
					if GAMESTATE:IsPlayerEnabled(pn) then
						GAMESTATE:JoinPlayer(pn);
					end;
				end;
				return "ScreenNextStage";
			end
		end;
		
		-- NORMAL
		if GAMESTATE:GetGameMode() == 'Basic' and GAMESTATE:GetBiggestNumStagesLeftForAnyHumanPlayer() <= 1 then
			return "ScreenGameOver";
		end;
		
		if GAMESTATE:GetBiggestNumStagesLeftForAnyHumanPlayer() <= 0 then
			local screen ="ScreenGameOver";
			
			for pn in ivalues(PlayerNumber) do
				if GAMESTATE:IsPlayerEnabled(pn) then
					if PROFILEMAN:IsPersistentProfile(pn) then
						screen = "ScreenUsbResult"
					end;
				end;
			end;
			return screen;
		else
			return "ScreenNextStage";
		end
	end,
	AfterStageBreak = function()		
		local screen ="ScreenGameOver";
		for pn in ivalues(PlayerNumber) do
			if GAMESTATE:IsPlayerEnabled(pn) then
				if PROFILEMAN:IsPersistentProfile(pn) then
					screen = "ScreenUsbResult"
				end;
			end;
		end;
		if GAMESTATE:GetGameMode() == "Quest" then
			screen = "ScreenEvaluationQuest";
		end;

		return screen;		
	end,
	AfterGameplay = function()
		local screen = "ScreenLoadSong";
		if GAMESTATE:GetCurrentStageIndex() <= GAMESTATE:NumTrainSongs() and GAMESTATE:GetMusicTrainChannel() then
			screen =  "ScreenLoadSong";
		else	
			if GAMESTATE:GetGameMode() == "Quest" then
				screen = "ScreenEvaluationQuest";
			else
				screen =  "ScreenEvaluation";
			end;
		end	
		return screen;
	end,
	GetScreenIndex = function()
		if GAMESTATE:GetCoinMode() == 'CoinMode_Pay' and GAMESTATE:GetCoins() == 0 then
			return "ScreenCompany"
		else
			return "ScreenTitleMenu"
		end
	end
};

function GetPlat()
	local PlatAnimation = Def.ActorFrame{
	
	children = {
					LoadActor( THEME:GetPathG("","THEME-PLAT") )..{
						OnCommand=cmd(y,60;animate,false);
					};

					LoadActor( THEME:GetPathG("","THEME-PLAT") )..{
						OnCommand=cmd(animate,false;setstate,1;zoom,1;diffusealpha,1;y,52;glow,1,1,0,1;linear,0.3;zoom,1.2;glow,1,1,0,0;diffusealpha,0;sleep,0.3;queuecommand,"On");
						ConfirmStepsMessageCommand=cmd(finishtweening;queuecommand,"On");
					};

					LoadActor( THEME:GetPathG("","THEME-PLAT") )..{
						OnCommand=cmd(animate,false;setstate,2;linear,0.3;y,-30;linear,0.3;y,10;queuecommand,"On");
						ConfirmStepsMessageCommand=cmd(finishtweening;queuecommand,"On");
					};
				};
	};
	
	return PlatAnimation; 
end;
function GetUsb()
	local ARRAY={};
	ARRAY[-1]=PLAYER_1;
	ARRAY[1]=PLAYER_2;
	local t = Def.ActorFrame{};
	for p=-1,1,2 do
		t[#t+1] = Def.ActorFrame{
			LoadActor(THEME:GetPathG("","THEME-BANKAVATAR")) .. {
				OnCommand=cmd(Center;addx,404*p;addy,337;animate,false;setstate,0;visible,GAMESTATE:IsHumanPlayer(ARRAY[p]);queuecommand,"Profile");
				ProfileCommand=function(self)
					if GAMESTATE:IsHumanPlayer(ARRAY[p]) then
						profile = PROFILEMAN:GetProfile(ARRAY[p]);
					end;
				end;
				PlayerJoinedMessageCommand=cmd(queuecommand,"On");
			};

			LoadFont("title")..{
				OnCommand=cmd(Center;addx,p == 1 and 340 or -470;addy,330;zoom,0.8;visible,GAMESTATE:IsHumanPlayer(ARRAY[p]);horizalign,left;queuecommand,"Profile");
				ProfileCommand=function(self)
					if GAMESTATE:IsHumanPlayer(ARRAY[p]) then
						self:finishtweening():stopeffect();
						profile = PROFILEMAN:GetProfile(ARRAY[p]);
						self:settext(string.upper(profile:GetDisplayName()));
					end;				
				end;
				PlayerJoinedMessageCommand=cmd(queuecommand,"On");
			};
			
			LoadActor(THEME:GetPathG("","THEME-GRIDAVATAR"))..{
				OnCommand=cmd(Center;addx,p == 1 and 309 or -501;zoomx,.36;zoomy,.32;y,SCREEN_CENTER_Y+337;visible,GAMESTATE:IsHumanPlayer(ARRAY[p]);animate,false;setstate,0;queuecommand,"Profile");
				ProfileMessageCommand=function(self,params)
					if params.Player == player then
						self:finishtweening();
						self:setstate(PROFILEMAN:GetProfile(ARRAY[p]):GetBirthYear());
					end;
				end;
				CardDisconnectedMessageCommand=function(self,params)
					if params.Player == player then
						self:y(SCREEN_CENTER_Y+437);
					end;
				end;
			};
			LoadFont("USBL")..{
				OnCommand=cmd(Center;addx,p == 1 and 358 or -452;addy,377;visible,GAMESTATE:IsHumanPlayer(ARRAY[p]);horizalign,left;queuecommand,"Profile");
				ProfileCommand=function(self)
					if GAMESTATE:IsHumanPlayer(ARRAY[p]) then
							profile = PROFILEMAN:GetProfile(ARRAY[p]);
						self:settext(string.format("%05i", profile:GetUserLevel()));
					end;
				end;
				PlayerJoinedMessageCommand=cmd(queuecommand,"On");
			};
			
			Def.Sound {
				RecoverHeartMessageCommand=function(self)				
					SOUND:PlayOnce(THEME:GetPathS("","HEART_PLUS.wav"));
				end;
			};
		};
		
		
		for h=1,PREFSMAN:GetPreference("SongsPerPlay"),1 do
			t[#t+1]=LoadActor(THEME:GetPathG("","THEME-BANKAVATAR")) .. {
				OnCommand=function(self)
					self:Center():addx((p == 1 and 527 or -281) + 19 * (h*-1)):addy(337):animate(false):setstate(1):visible(GAMESTATE:IsHumanPlayer(ARRAY[p])):diffuseshift():effectcolor1(color("1,1,1,1")):effectcolor2(color("1,1,1,1"));
					if SCREENMAN:GetTopScreen():GetName() == "ScreenSelectMusic" then
						self:queuecommand("Check");
					end;
					self:visible(false);
					if h <= GAMESTATE:GetNumStagesLeft(ARRAY[p]) then
						self:visible(true);
					end;
				end;
				CurrentSongChangedMessageCommand=cmd(finishtweening;queuecommand,"Check");
				CheckCommand=function(self)
					if SCREENMAN:GetTopScreen():GetSelectionState() ~= 'SelectingChannel' then
						local heart = GAMESTATE:GetCurrentSong():GetHearts();
						self:effectcolor2(color("1,1,1,1"));
						if GAMESTATE:GetNumStagesLeft(ARRAY[p])-h < heart then
							self:effectcolor2(color("1,1,0,0.5"));
						end;
					end;
				end;
				SelectChannelMessageCommand=cmd(finishtweening;effectcolor2,color("1,1,1,1"));
				ChannelChosenMessageCommand=cmd(finishtweening;queuecommand,"Check");
				PlayerJoinedMessageCommand=cmd(queuecommand,"On");
			};
		end;
		
		for h=1, PREFSMAN:GetPreference("SongsPerPlay"),1 do
			t[#t+1]=LoadActor(THEME:GetPathG("","THEME-BANKAVATAR")) .. {
				OnCommand=cmd(diffusealpha,0;Center;addx,(p == 1 and 527 or -281) + 19 * (h*-1);addy,337;animate,false;setstate,1;visible,GAMESTATE:IsHumanPlayer(ARRAY[p]);queuecommand,"Check");
				CheckCommand=function(self)
					local heart = GAMESTATE:GetCurrentSong():GetHearts();
					if h > GAMESTATE:GetNumStagesLeft(ARRAY[p]) then
						self:diffusealpha(0);
					end;
					
				end;
				FakeRecoverHeartMessageCommand=function(self,params)
					if params.Player == ARRAY[p] then
						local heart = GAMESTATE:GetCurrentSong():GetHearts();						
						if h <= params.Hearts then	
							self:diffusealpha(1);
						end;
					end;
				end;
				
				RecoverHeartMessageCommand=function(self,params)
					if params.Player == ARRAY[p] then
						local heart = GAMESTATE:GetCurrentSong():GetHearts();						
						if h > GAMESTATE:GetNumStagesLeft(ARRAY[p]) and h <= GAMESTATE:GetNumStagesLeft(ARRAY[p]) + params.Hearts then	
							self:y(SCREEN_CENTER_Y+330):zoom(2):linear(0.5):zoom(1):y(SCREEN_CENTER_Y+337):diffusealpha(1);
						end;
					end;
				end;
				PlayerJoinedMessageCommand=cmd(queuecommand,"On");
			};
		end;
	end;


	return t;
end;
