local t = Def.ActorFrame {
    Name = "RivalEvaluation";

    OnCommand = function(self)
        self:queuecommand("LoadGhostData");
    end;
};

local yStatPos = 269;
local zoomNumbers = 1.26;
local SnapDistance = 37;
local arrayOfRollNumbers = {};
local letterScoreVs2p;
local dataRollNumberMp = {0,0,0,0,0,0}
local dataRollNumberMpExtraJudg = {0,0,0,0,0,0,0}
local extraJudgmentOption = false;

if PREFSMAN:GetPreference('ExtraJudgment') then		
	extraJudgmentOption = true; 
else
	extraJudgmentOption = false;
end;

--:: 2 PLAYERS ::--
--we are simulating the normal behavior of the evaluation numbers here xD
--arka
local digits = {};
local extra="";
local score_s = "";

local cur_text = "";
local cur_text_digits = "";
local cur_digit = 1;
local cur_loop_digit = 0;

function initializeDataForScrollingScore(score)
	score_s = string.format("%01d",score);
	local len = string.len(score_s);

	if len == 6 then
		extra = "?";
	elseif len == 5 then
		extra = "??";
	elseif len == 4 then
		extra = "???";
	elseif len == 3 then
		extra = "????";
	elseif len == 2 then
		extra = "?????";
	elseif len == 1 then
		extra = "??????";		
	elseif len == 0 then
		extra = "???????";	
	end;

	for i=1,len do
		digits[#digits+1]=string.sub(score_s,i,i);
	end;

end;

function DrawRollingScoreNew(x,y,horizalign,font)
	return LoadFont(font)..{

		Name="fontScoreVs2Player";
		OnCommand=function(self)		
			self:x(x);
			self:y(y);
			self:horizalign(horizalign);
		end;

		UpdateBADCommand=function(self)
			
			self:settext(score_s);
		end;


		UpdateCommand=function(self)
			
			if( cur_loop_digit == 5 ) then
				cur_loop_digit = 0;
				cur_text_digits = cur_text_digits..digits[cur_digit];
				cur_digit = cur_digit + 1;
				
				if( cur_digit > #digits ) then
					self:settext(extra..""..cur_text_digits);
					return;
				end;
			end;

			
			cur_text = cur_text_digits..tostring(cur_loop_digit*2+1);

			local cur_text_tamanho = string.len(score_s);
			if cur_text_tamanho == 6 then
				cur_text = "?"..cur_text;
			elseif cur_text_tamanho == 5 then
				cur_text = "??"..cur_text;
			elseif cur_text_tamanho == 4 then
				cur_text = "???"..cur_text;
			elseif cur_text_tamanho == 3 then
				cur_text = "????"..cur_text;
			elseif cur_text_tamanho == 2 then
				cur_text = "?????"..cur_text;
			elseif cur_text_tamanho == 1 then
				cur_text = "??????"..cur_text;
			elseif cur_text_tamanho == 0 then
				cur_text = "????????"..cur_text;
			end;

			self:settext(cur_text);
			cur_loop_digit = cur_loop_digit +1;
			
			self:sleep(.03);
			self:queuecommand('Update');
		end;
		OffCommand=cmd(stoptweening;visible,false);
	}
end;

if PREFSMAN:GetPreference('ExtraJudgment') == false then		
	yStatPos = 257;
end;


function processPlayerOptions(mods)

	local modsProc = {type="",speed=0,decimal=-1,av=0,judg=-1,cv=0}

	local function trim(s)
	    return s:match("^%s*(.-)%s*$")
	end

	local modsPlayer = split(",",string.lower(mods));

	local decimalStates = {
	    ["25"] = 0,
	    ["5"]  = 1,
	    ["75"] = 2
	};

	for i, v in ipairs(modsPlayer) do
	    local trimedString = trim(v);
	    modsPlayer[i] = trimedString;

	    -- SPEED con decimal
	    local speed, decimal = trimedString:match("^(%d+)%.(%d+)x$");

	    -- SPEED sin decimal
	    local speedInteger = trimedString:match("^(%d+)x$");

	    -- AV y CV
	    local av = trimedString:match("^m(%d+)$");
	    local cv = trimedString:match("^c(%d+)$");

	    if speed then
	        modsProc["type"] = "speed";
	        modsProc["speed"] = tonumber(speed) - 1;
	        modsProc["decimal"] = decimalStates[decimal] or -1;

	    elseif speedInteger then
	        modsProc["type"] = "speed";
	        modsProc["speed"] = tonumber(speedInteger) - 1;
	        modsProc["decimal"] = -1;

	    elseif av then
	        modsProc["type"] = "av";
	        modsProc["av"] = tonumber(av);

	    elseif cv then
	        modsProc["type"] = "cv";
	        modsProc["cv"] = tonumber(cv);
	    end;

	    -- JUDGMENT
	    if trimedString == "easyjudgement" then
	        modsProc["judg"] = 17;
	    elseif trimedString == "hardjudgement" then
	        modsProc["judg"] = 0;
	    elseif trimedString == "veryhardjudgement" then
	        modsProc["judg"] = 2;
	    elseif trimedString == "extrahardjudgement" then
	        modsProc["judg"] = 3;
	    elseif trimedString == "ultrahardjudgement" then
	        modsProc["judg"] = 4;
	    end;

	end;


	return modsProc;
end;

function createRollingNumbersVersus()

	if extraJudgmentOption then
		for i=1,7 do
			t[#t+1] = LoadFont("xolonium 20px")..{
				Name="RnVs"..i.."";
				OnCommand=function(self)
					self:visible(false);
					self:diffusealpha(0);
					self:zoom(zoomNumbers);
					self:zoomy(0);

					if GAMESTATE:IsPlayerEnabled(PLAYER_1) then
						self:x(SCREEN_CENTER_X+170);
					end;
					if GAMESTATE:IsPlayerEnabled(PLAYER_2) then
						self:x(SCREEN_CENTER_X-170);
					end;

					self:y( (yStatPos-35) + SnapDistance * i);
					self:settext(dataRollNumberMpExtraJudg[i]);

					arrayOfRollNumbers["rollNumber"..i] = self;
				end;
				RollNumberTsCommand=function(self)
					--check if the number is less than 3 char.
					local numCharText = string.len(tostring(dataRollNumberMpExtraJudg[i]));
					local padding="";

					if(numCharText == 1) then 
						padding="00";
					elseif(numCharText == 2) then 
						padding="0";
					end;
					
					self:diffusealpha(0);
					self:sleep(1.1);
					self:sleep(0.2*(i-1))
					self:settext(padding..dataRollNumberMpExtraJudg[i]);
					self:visible(true);
					self:zoomy(0);
					self:linear(0.2);
					self:diffusealpha(1);
					self:zoomy(zoomNumbers);
				end;		
				FinalizedMessageCommand=cmd(finishtweening;visible,false);
			};
		end;
	else
		for i=1,6 do
			t[#t+1] = LoadFont("xolonium 20px")..{
				Name="RnVs"..i.."";
				OnCommand=function(self)
					self:visible(false);
					self:diffusealpha(0);
					self:zoom(zoomNumbers);
					self:zoomy(0);				
					if GAMESTATE:IsPlayerEnabled(PLAYER_1) then
						self:x(SCREEN_CENTER_X+170);
					end;
					if GAMESTATE:IsPlayerEnabled(PLAYER_2) then
						self:x(SCREEN_CENTER_X-170);
					end;

					self:y(yStatPos + SnapDistance * i);
					self:settext(dataRollNumberMp[i]);

					arrayOfRollNumbers["rollNumber"..i] = self;
				end;
				RollNumberTsCommand=function(self)
					--check if the number is less than 3 char.
					local numCharText = string.len(tostring(dataRollNumberMp[i]));
					local padding="";

					if(numCharText == 1) then 
						padding="00";
					elseif(numCharText == 2) then 
						padding="0";
					end;
					
					self:diffusealpha(0);
					self:sleep(1.1);
					self:sleep(0.2*(i-1))
					self:settext(padding..dataRollNumberMp[i]);
					self:visible(true);
					self:zoomy(0);
					self:linear(0.2);
					self:diffusealpha(1);
					self:zoomy(zoomNumbers);
				end;		
				FinalizedMessageCommand=cmd(finishtweening;visible,false);
			};
		end;
	end;




end;

function createEmptyLetterScore2PlayerDuel()
	local DelayGradeShow = 3.1;

	local sleepForSpeedIcons=1.05;
	local baseXMods = 0;
	local baseXLetter = 0;
	local baseXProfileVsOnline = 0;

	if GAMESTATE:IsPlayerEnabled(PLAYER_1) then
		baseXMods = SCREEN_CENTER_X+610;
		baseXLetter = SCREEN_CENTER_X+372;
		baseXProfileVsOnline = SCREEN_CENTER_X+298;
	end;
	if GAMESTATE:IsPlayerEnabled(PLAYER_2) then
		baseXMods = SCREEN_CENTER_X-610;
		baseXLetter = SCREEN_CENTER_X-372;
		baseXProfileVsOnline = SCREEN_CENTER_X-308;
	end;

	local videoBanner = "online_1";

	return Def.ActorFrame {
		Name="object2PlayerDuel";

		OnCommand=function(self)
			self:visible(false);
			letterScoreVs2p = self;
		end;

		LoadActor(THEME:GetPathG("","ScreenEvaluation/fail_pass_res"))..{
			Name="failPassRes";
			OnCommand=cmd(visible,false;diffusealpha,0;animate,false;setstate,0);
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
			AnimateCommand=cmd(visible,true;Center;x,baseXLetter;y,SCREEN_CENTER_Y;zoom,1.2;diffusealpha,0;sleep,DelayGradeShow + 0.1;linear,0.13;diffusealpha,1;zoom,0.85;rotationz,-4;accelerate,.1;rotationz,4;accelerate,.1;rotationz,-2;linear,.05;rotationz,2;linear,.05;rotationz,0);

		};
		
		LoadActor(THEME:GetPathG("","ScreenEvaluation/pass_res"))..{
			Name="passRes";
			OnCommand=cmd(visible,false;diffusealpha,0;animate,false;setstate,0);			
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
			AnimateCommand=cmd(visible,true;Center;x,baseXLetter;y,SCREEN_CENTER_Y;zoom,1.4;diffusealpha,0;sleep,DelayGradeShow+ 0.1;linear,0.13;diffusealpha,1;zoom,0.85);			
		};


		LoadActor(THEME:GetPathG("","ScreenEvaluation/pass_res"))..{
			Name="passResGlow";
			OnCommand=cmd(visible,false;diffusealpha,0;animate,false;setstate,0);	
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
			AnimateCommand=cmd(stoptweening,Center;x,baseXLetter;y,SCREEN_CENTER_Y;zoom,0.4325;diffusealpha,0;visible,true;sleep,DelayGradeShow + 0.1;linear,0.2;diffusealpha,1;zoom,0.95;linear,0.4;zoom,1.8;diffusealpha,0;blend,Blend.Add);
		};

		LoadActor(THEME:GetPathG("","ScreenEvaluation/ac_play"))..{
			Name="acPlayStatus";
			OnCommand=cmd(visible,false;diffusealpha,0;animate,false;setstate,0);	
			AnimateCommand=cmd(stoptweening,Center;x,baseXLetter;y,SCREEN_CENTER_Y+110;animate,false;zoom,1.4;diffusealpha,0;visible,true;sleep,DelayGradeShow + 0.1;linear,0.13;diffusealpha,1;zoom,0.65);			
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
		};	

		LoadActor(THEME:GetPathG("","ScreenEvaluation/score_bg"))..{
			Name="scoreBg";
			OnCommand=cmd(zoom,0.6;zoomx,0.54;zoomy,0.57;diffusealpha,0.4;x,baseXLetter;y,SCREEN_CENTER_Y-150);
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
		};

		LoadFont("xolonium 20px")..{
			Name="date";	
			OnCommand=cmd(zoom,0.65;y,SCREEN_CENTER_Y-120;x,baseXLetter;shadowlength,1;shadowcolor,color("#191919");diffuse,color("#00fc1e");horizalign,"center";settext,"2026-11-30 23:40:38");
			FinalizedMessageCommand=cmd(finishtweening;diffusealpha,0);
		};


		LoadActor(THEME:GetPathG("","ScreenEvaluation/texto-score"))..{
			Name="ScorePlayerBg";
			OnCommand=cmd(zoom,0.32;diffusealpha,1;x,baseXLetter;y,SCREEN_CENTER_Y-182);
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
		};	

		--estoy aca haciendo los rolling numbres del score, completalo!
		DrawRollingScoreNew(baseXLetter,SCREEN_CENTER_Y-162,"HorizAlign_Center","scorebg");

		LoadActor(THEME:GetPathG("","SaniNet/eval/pfg"))..{
			Name="pfgLabel";
			OnCommand=cmd(zoom,0.75;cropright,1;diffusealpha,1;y,SCREEN_CENTER_Y-115;x,baseXLetter;);
			AniCommand=function(self)
				self:sleep(0.3);
				self:linear(0.2);
				self:cropright(0);
			end;
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
		};

		LoadActor(THEME:GetPathG("","SaniNet/eval/fullcombo"))..{
			Name="fcLabel";
			OnCommand=cmd(zoom,0.75;cropright,1;diffusealpha,1;y,SCREEN_CENTER_Y-115;x,baseXLetter;);
			AniCommand=function(self)
				self:sleep(0.3);
				self:linear(0.2);
				self:cropright(0);
			end;
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
		};

		LoadActor(THEME:GetPathG("","SaniNet/eval/nomiss"))..{
			Name="nmLabel";
			OnCommand=cmd(zoom,0.75;cropright,1;diffusealpha,1;y,SCREEN_CENTER_Y-115;x,baseXLetter;);
			AniCommand=function(self)
				self:sleep(0.3);
				self:linear(0.2);
				self:cropright(0);
			end;
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
		};

		LoadActor(THEME:GetPathG("","SaniNet/eval/autoplay"))..{
			Name="autoplayBox";
			OnCommand=cmd(zoom,0.50;cropright,1;diffusealpha,1;y,SCREEN_CENTER_Y-210;x,baseXLetter;);
			AniCommand=function(self)
				self:sleep(0.3);
				self:linear(0.2);
				self:cropright(0);
			end;
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
		};

		--PROFILE VS

		LoadActor(THEME:GetPathG("","SaniNet/eval/base_profile_vs"))..{
			Name="baseProfileVs";
			OnCommand=cmd(zoom,0.62;diffusealpha,1;x,baseXProfileVsOnline;y,SCREEN_CENTER_Y-328);
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
		};	

		LoadActor( THEME:GetPathG("","SaniNet/eval/"..videoBanner) )..{
			Name="backgroundImg";
			OnCommand=function(self)
				self:x(baseXProfileVsOnline);
				self:y(SCREEN_CENTER_Y-328);			
				self:scaletoclipped(290,44);
				self:diffusealpha(0.6);
				self:play();
			end;
		};

		LoadFont("_XoloPlayer")..{
			OnCommand=cmd(zoom,0.7;shadowlength,1;shadowcolor,0,0,0,1;horizalign,center;y,SCREEN_CENTER_Y-340;x,baseXProfileVsOnline;settext,"VS");
			OffCommand=function(self)
				self:stoptweening();
				self:linear(0.15);
				self:diffusealpha(0);
			end;
		};

		LoadFont("_XoloPlayer")..{
			Name="playerNameVs";
			OnCommand=cmd(zoom,0.9;shadowlength,1;shadowcolor,0,0,0,1;horizalign,center;y,SCREEN_CENTER_Y-321;x,baseXProfileVsOnline;settext,"-");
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


		--AUTOICON
		LoadActor( THEME:GetPathG("","CommandWindow/AUTOicon") )..{
			Name="autoIconMod";
			OnCommand=function(self)
				self:visible(false);
				self:x(baseXMods);
				self:y(SCREEN_CENTER_Y-210);
				self:zoom(0.5);
			end;
		};


		--here we add the basic mods, velocity and judgment.
		--velocity
		LoadActor( THEME:GetPathG("","CommandWindow/Icons02 13x1") )..{
			Name="speedIconModA";
			OnCommand=function(self)
				self:visible(false);
				self:animate(false);
				self:setstate(0);
				self:x(baseXMods);
				self:y(SCREEN_CENTER_Y-165);
				self:zoom(0.5);
			end;
		};
		--decimals
		LoadActor( THEME:GetPathG("","CommandWindow/Icons02 13x1") )..{
			Name="speedIconModB";
			OnCommand=function(self)
				self:visible(false);				
				self:animate(false);
				self:x(baseXMods);
				self:y(SCREEN_CENTER_Y-165);
				self:setstate(6);
				self:zoom(0.5);
				self:diffusealpha(0);
			end;
			AniCommand=function(self)
				self:setstate(6);
				self:sleep(sleepForSpeedIcons);
				self:diffusealpha(1);
				self:sleep(sleepForSpeedIcons);
				self:diffusealpha(0);
				self:queuecommand("Ani");
			end;

			AniBCommand=function(self)
				self:setstate(7);
				self:sleep(sleepForSpeedIcons);
				self:diffusealpha(1);
				self:sleep(sleepForSpeedIcons);
				self:diffusealpha(0);
				self:queuecommand("AniB");
			end;

			AniFullACommand=function(self)
				self:setstate(6);
				self:sleep(sleepForSpeedIcons);
				self:diffusealpha(1);
				self:sleep(sleepForSpeedIcons);
				self:queuecommand("AniFullB");
			end;

			AniFullBCommand=function(self)
				self:setstate(7);
				self:sleep(sleepForSpeedIcons);
				self:diffusealpha(0);
				self:queuecommand("AniFullA");
			end;
			
			OffCommand=function(self)
				self:stoptweening();
				self:linear(0.15);
				self:diffusealpha(0);
			end;

		};

		--AV
		LoadActor( THEME:GetPathG("","CommandWindow/AVicon") )..{
			Name="avIconMod";
			OnCommand=function(self)
				self:visible(false);
				self:x(baseXMods);
				self:y(SCREEN_CENTER_Y-165);
				self:zoom(0.5);
			end;
		};
		LoadActor( THEME:GetPathG("","CommandWindow/CVicon") )..{
			Name="cvIconMod";
			OnCommand=function(self)
				self:visible(false);
				self:x(baseXMods);
				self:y(SCREEN_CENTER_Y-165);
				self:zoom(0.5);
			end;
		};


		LoadFont("interphase/InterNumber numbers").. {
				Name="AVText";
				OnCommand=function(self)
					self:visible(false);
					self:horizalign(center);
					self:x(baseXMods-1);
					self:y(SCREEN_CENTER_Y-170);					
					self:zoom(0.42);
					self:settext("");

				end;
		};

		--judg
		LoadActor( THEME:GetPathG("","CommandWindow/Icons07 18x1") )..{
			Name="judgIconMod";
			OnCommand=function(self)
				self:visible(false);
				self:animate(false);
				self:setstate(0);
				self:x(baseXMods);
				self:y(SCREEN_CENTER_Y+65);
				self:zoom(0.5);
			end;
		};

	}

end;

createRollingNumbersVersus();
t[#t+1] = createEmptyLetterScore2PlayerDuel();

function UpdateGraphicsFor2PlayerDuel(playerStats)
	
	local playerName = playerStats["player"];
	local mpf = 0;
	local mpfNoHolds = 0;
	local pf = playerStats["perfect"];
	local gr = playerStats["great"];
	local gd = playerStats["good"];
	local bd = playerStats["bad"];
	local miss = playerStats["miss"];
	local combo = playerStats["maxCombo"];
	local score = playerStats["score"];
	local failed = playerStats["failed"];
	local playerOptions = playerStats["playerOptions"];

	if extraJudgmentOption then
		mpf = playerStats["extraJudg"]["MPerfectExtraJudg"];
		pf = playerStats["extraJudg"]["PerfectExtraJudg"];
		mpfNoHolds = playerStats["extraJudg"]["MPerfectNoHoldsJudg"];

		if mpfNoHolds == 0 then
			pf = playerStats["perfect"];
			mpf = 0;
		end;

	end;

	--process the mods to show.
	local modsProcData = processPlayerOptions(playerOptions);

	if modsProcData["type"] == "speed" then
		letterScoreVs2p:GetChild("avIconMod"):visible(false);
		letterScoreVs2p:GetChild("cvIconMod"):visible(false);
		letterScoreVs2p:GetChild("speedIconModA"):setstate(modsProcData["speed"]);
		letterScoreVs2p:GetChild("speedIconModA"):visible(true);

		--decimals.
		if modsProcData["decimal"] > -1 then
			if modsProcData["decimal"] == 0 then				
				letterScoreVs2p:GetChild("speedIconModB"):visible(true);
				letterScoreVs2p:GetChild("speedIconModB"):playcommand("Ani");
			elseif modsProcData["decimal"] == 1 then
				letterScoreVs2p:GetChild("speedIconModB"):visible(true);
				letterScoreVs2p:GetChild("speedIconModB"):playcommand("AniB");
			elseif modsProcData["decimal"] == 2 then
				letterScoreVs2p:GetChild("speedIconModB"):visible(true);
				letterScoreVs2p:GetChild("speedIconModB"):playcommand("AniFullA");
			else
				letterScoreVs2p:GetChild("speedIconModB"):visible(false);
			end;
		end;
	elseif modsProcData["type"] == "av" then
		letterScoreVs2p:GetChild("avIconMod"):visible(true);
		letterScoreVs2p:GetChild("cvIconMod"):visible(false);
		letterScoreVs2p:GetChild("speedIconModA"):visible(false);
		letterScoreVs2p:GetChild("speedIconModB"):visible(false);
		letterScoreVs2p:GetChild("AVText"):settext(modsProcData["av"]);
		letterScoreVs2p:GetChild("AVText"):visible(true);
	elseif modsProcData["type"] == "cv" then
		letterScoreVs2p:GetChild("avIconMod"):visible(false);
		letterScoreVs2p:GetChild("cvIconMod"):visible(true);
		letterScoreVs2p:GetChild("speedIconModA"):visible(false);
		letterScoreVs2p:GetChild("speedIconModB"):visible(false);
		letterScoreVs2p:GetChild("AVText"):settext(modsProcData["cv"]);
		letterScoreVs2p:GetChild("AVText"):visible(true);
	end;

	--Judgment
	if modsProcData["judg"] == -1 then
		letterScoreVs2p:GetChild("judgIconMod"):visible(false);
	else
		letterScoreVs2p:GetChild("judgIconMod"):setstate(modsProcData["judg"]);
		letterScoreVs2p:GetChild("judgIconMod"):visible(true);
	end;
	
	--what status is
	local clearStatus = -1;
	local isPfc=false;
	local isFc=false;
	local isNoMiss = false;

	if miss == 0 then
		if gr == 0 and gd == 0 and bd == 0 then
			clearStatus = 0; -- perfect game
			isPfc = true;
		elseif gd == 0 and bd == 0 then
			clearStatus = 1; -- ultimate game
			isFc = true;
		elseif bd == 0 then
			clearStatus = 2; -- extreme game
			isNoMiss = true;
		else
			clearStatus = 3; -- superb game
		end
	elseif miss <= 5 then
		clearStatus = 4; -- marvelous game
	elseif miss <= 10 then
		clearStatus = 5; -- talented game
	elseif miss <= 20 then
		clearStatus = 6; -- fair game
	else
		clearStatus = 7; -- rough game
	end


	-- :: PROFILE NAME :: --
	letterScoreVs2p:GetChild("playerNameVs"):settext(string.upper(playerName));

	if extraJudgmentOption then
	-- :: UPDATE TS RESULT NUMBERS :: --
		dataRollNumberMpExtraJudg[1] = mpf;
		dataRollNumberMpExtraJudg[2] = pf;
		dataRollNumberMpExtraJudg[3] = gr;
		dataRollNumberMpExtraJudg[4] = gd;
		dataRollNumberMpExtraJudg[5] = bd;
		dataRollNumberMpExtraJudg[6] = miss;
		dataRollNumberMpExtraJudg[7] = combo;

		for i=1,7 do
			arrayOfRollNumbers["rollNumber"..i]:queuecommand("RollNumberTs");
		end;

	else
		-- :: UPDATE TS RESULT NUMBERS :: --
		dataRollNumberMp[1] = pf;
		dataRollNumberMp[2] = gr;
		dataRollNumberMp[3] = gd;
		dataRollNumberMp[4] = bd;
		dataRollNumberMp[5] = miss;
		dataRollNumberMp[6] = combo;

		for i=1,6 do
			arrayOfRollNumbers["rollNumber"..i]:queuecommand("RollNumberTs");
		end;

	end;


	letterScoreVs2p:visible(true);



	
	if autoPlay then
		--letterScoreVs2p:GetChild("autoplayBox"):queuecommand("Ani");
		letterScoreVs2p:GetChild("autoIconMod"):visible(true);
	end;

	-- :: UPDATE THE LETTER  AND SCORE :: --
	local stateLetter = gradeTransformState(score);
	if failed then
		letterScoreVs2p:GetChild("failPassRes"):setstate(stateLetter);
		letterScoreVs2p:GetChild("failPassRes"):queuecommand("Animate");
	else
		letterScoreVs2p:GetChild("passRes"):setstate(stateLetter);
		letterScoreVs2p:GetChild("passResGlow"):setstate(stateLetter);

		letterScoreVs2p:GetChild("passRes"):queuecommand("Animate");
		letterScoreVs2p:GetChild("passResGlow"):queuecommand("Animate");

		letterScoreVs2p:GetChild("acPlayStatus"):setstate(clearStatus);
		letterScoreVs2p:GetChild("acPlayStatus"):queuecommand("Animate");

		--
		if isPfc then
			letterScoreVs2p:GetChild("pfgLabel"):queuecommand("Ani");
		end;

		if isFc then
			letterScoreVs2p:GetChild("fcLabel"):queuecommand("Ani");
		end;

		if isNoMiss then
			letterScoreVs2p:GetChild("nmLabel"):queuecommand("Ani");
		end;

	end;

	-- :: UPDATE THE SCORE :: --
	initializeDataForScrollingScore(score);
	letterScoreVs2p:GetChild("fontScoreVs2Player"):sleep(1):queuecommand("Update");
end;

function processGhostData()
	local dgselected = GAMESTATE:Env()["replayGhostENV"]["dataArraySelected"];

	local perfect = 0;
	local great = 0;
	local good = 0;
	local bad = 0;
	local miss = 0;
	local combo = 0;

	if dgselected["Perfect"] ~= nil then
		perfect = dgselected["Perfect"]
		great = dgselected["Great"]
		good = dgselected["Good"]
		bad = dgselected["Bad"]
		miss = dgselected["Miss"]
		combo = dgselected["MaxCombo"]
	end;

    local tGhostStatsExtraJudg = {
    	MPerfectNoHoldsJudg= dgselected.TapScores["TapNoteScore_W1"],
        MPerfectExtraJudg = dgselected.TapScores["TapNoteScore_W1"] + dgselected.TapScores["TapNoteScore_CheckpointHit"],
        PerfectExtraJudg  = dgselected.TapScores["TapNoteScore_W2"],
    }

	local playerStats = {
		player=dgselected["Name"],
		perfect=perfect,
		great=great,
		good=good,
		bad=bad,
		miss=miss,
		maxCombo=combo,
		score=dgselected["Score"],
		playerOptions=dgselected["Mods"],
		extraJudg= tGhostStatsExtraJudg
	}

	UpdateGraphicsFor2PlayerDuel(playerStats);
	--printInLogParamsData("vs",dgselected);
end;

t.LoadGhostDataCommand = function(self)
    processGhostData();
end;

return t;


