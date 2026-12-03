local t = Def.ActorFrame{};

----TITLE----
t[#t+1] = LoadFont("Common normal")..{
		OnCommand=cmd(Center;y,40;settext,"GAME SETTING");
	}
	
local current=1;

local Menu = 
{
	"VIDEO MODE";
	"GAME MODE";
	"INITIAL LIFE";
	"LEVEL";
	"STAGE BREAK";
	"SELECT TIME";
	"SHOW OPENING";
	--"VANILLA MODE";
	"";
	"DEFAULT GAME SETTING";
	"SAVE & EXIT";
	"EXIT";
}

local Option = 
{
	{"SD","HD"},
	{"NORMAL","EVENT" };
	{"5","4"},
	{"2. NORMAL"},
	{"2ND STAGE","3RD STAGE","4TH STAGE","OFF","1ST STAGE"},
	{"60","70","80","90","OFF"},
	{"ON","OFF"},
	--{"ON","OFF"},
}
local COption = {1,1,1,1,1,1,1,1};


--------------------------------------------------INDEX---------------------------------------------------
t[#t+1] = Def.ActorFrame{	
	OpKeyMessageCommand=function(self)
		if getenv("CurrentMenu") == "GAME SETTING" then
			current=current+1;
			if current == 8 then		--9
				current=current+1;
			end;
			if current > #Menu then
				current=1;
			end;
		end;
	end;
};
--------------------------------------------------INDEX---------------------------------------------------
	

for i=1,#Menu do
	t[#t+1] = LoadFont("Common normal")..{
		OnCommand=cmd(x,SCREEN_CENTER_X-150;y,110 + 30*i;horizalign,left;settext,Menu[i];playcommand,"CheckCurrent");
		CheckCurrentCommand=function(self)
			self:diffuse(Color.White);
			if i == current then
				self:diffuse(Color.Red);
			end;
			self:y(110 + 30*i);
		end;
		OpKeyMessageCommand=function(self)
			if getenv("CurrentMenu") == "GAME SETTING" then
				self:queuecommand("On");
			end;
		end;
		SvcKeyMessageCommand=function(self)
			if getenv("CurrentMenu") == "Main" then
				current=1;
				self:queuecommand("CheckCurrent");
			end;
		end;
	}
end


for i=1,#Option do
	t[#t+1] = LoadFont("Common normal")..{
		OnCommand=cmd(x,SCREEN_CENTER_X+150;y,110 + 30*i;playcommand,"CheckCurrent");
		CheckCurrentCommand=function(self)
			self:settext(Option[i][COption[i]]);
			self:diffuse(Color.White);
			if i == current then
				self:diffuse(Color.Red);
			end;
			if COption[i] == 1 then
				self:diffuse(Color.Green);
			end;
			self:y(110 + 30*i);
		end;
		OpKeyMessageCommand=function(self)
			if getenv("CurrentMenu") == "GAME SETTING" then
				self:queuecommand("CheckCurrent");
			end;
		end;
		SvcKeyMessageCommand=function(self)	
			if getenv("CurrentMenu") == "Main" then				
			
				if PREFSMAN:GetPreference('BackgroundFitMode') == 'BackgroundFitMode_CoverDistort' then			--Display
					COption[1] = 2;
				else
					COption[1] = 1;
				end;
				
				if PREFSMAN:GetPreference('EventMode') then				--LIVES
					COption[2] = 2;
					MESSAGEMAN:Broadcast("CoinModeChanged");
				else
					COption[2] = 1;
					MESSAGEMAN:Broadcast("CoinModeChanged");
				end;
				
				if PREFSMAN:GetPreference('SongsPerPlay') == 5 then				--LIVES
					COption[3] = 1;
				else
					COption[3] = 2;
				end;
				
				if PREFSMAN:GetPreference('StageFail') == 1 then				--STAGE BREAK
					COption[5] = 5
				elseif PREFSMAN:GetPreference('StageFail') == 2 then
					COption[5] = 1;	
				elseif PREFSMAN:GetPreference('StageFail') == 3 then
					COption[5] = 2;	
				elseif PREFSMAN:GetPreference('StageFail') == 4 then
					COption[5] = 3;
				elseif PREFSMAN:GetPreference('StageFail') == 999 then
					COption[5] = 4;	
				end;
				
				if PREFSMAN:GetPreference('MenuTimer') and PREFSMAN:GetPreference('SelectTime') == 98 then
					COption[6] = 4;	
				elseif PREFSMAN:GetPreference('MenuTimer') and PREFSMAN:GetPreference('SelectTime') == 58 then
					COption[6] = 1;	
				elseif PREFSMAN:GetPreference('MenuTimer') and PREFSMAN:GetPreference('SelectTime') == 68 then
					COption[6] = 2;	
				elseif PREFSMAN:GetPreference('MenuTimer') and PREFSMAN:GetPreference('SelectTime') == 78 then
					COption[6] = 3;	
				else
					COption[6] = 5;	
				end;
				
				if PREFSMAN:GetPreference('ShowOpening') then				--SHOW OPENING
					COption[7] = 1;
				elseif not PREFSMAN:GetPreference('ShowOpening') then
					COption[7] = 2;	
				end;
				
				if PREFSMAN:GetPreference('DisableVanilla') then				--SHOW OPENING
					COption[8] = 2;
				else
					COption[8] = 1;	
				end;
				
				self:queuecommand("CheckCurrent");
			end;
			if getenv("CurrentMenu") == "GAME SETTING" then
				self:queuecommand("CheckCurrent");
			end;
		end;
	}
end

local function SavePreferences()
	if COption[1] == 1 then											--DISPLAY
		PREFSMAN:SetPreference('BackgroundFitMode','FitInside')
		PREFSMAN:SetPreference('StretchBackgrounds',false)
	elseif COption[1] == 2 then
		PREFSMAN:SetPreference('BackgroundFitMode','CoverDistort')
		PREFSMAN:SetPreference('StretchBackgrounds', true)
	end;
	
	--EVENT
	if COption[2] == 2 then
		PREFSMAN:SetPreference('EventMode',true);
	else
		PREFSMAN:SetPreference('EventMode',false);
		PREFSMAN:SetPreference('CoinMode','CoinMode_Free')	-- BECAUSE YES CTM
	end;
	
	MESSAGEMAN:Broadcast("CoinModeChanged");
	
	if COption[3] == 1 then											--LIVES
		PREFSMAN:SetPreference('SongsPerPlay',5)
	elseif COption[3] == 2 then
		PREFSMAN:SetPreference('SongsPerPlay',4)
	end;
	
	if COption[5] == 1 then											--STAGE BREAK
		PREFSMAN:SetPreference('StageFail',2)
	elseif COption[5] == 2 then
		PREFSMAN:SetPreference('StageFail',3)
	elseif COption[5] == 3 then
		PREFSMAN:SetPreference('StageFail',4)
	elseif COption[5] == 4 then
		PREFSMAN:SetPreference('StageFail',999)
	elseif COption[5] == 5 then
		PREFSMAN:SetPreference('StageFail',1)
	end;
	
	if COption[6] == 4 then											--SELECT TIME
		PREFSMAN:SetPreference('MenuTimer',true)
		PREFSMAN:SetPreference('SelectTime',98)
	elseif COption[6] == 5 then
		PREFSMAN:SetPreference('MenuTimer',false)
		PREFSMAN:SetPreference('SelectTime',98)
	elseif COption[6] == 1 then
		PREFSMAN:SetPreference('MenuTimer',true)
		PREFSMAN:SetPreference('SelectTime',58)
	elseif COption[6] == 2 then
		PREFSMAN:SetPreference('MenuTimer',true)
		PREFSMAN:SetPreference('SelectTime',68)
	elseif COption[6] == 3 then	
		PREFSMAN:SetPreference('MenuTimer',true)
		PREFSMAN:SetPreference('SelectTime',78)
	end;
	
	if COption[7] == 1 then											--SHOW OPENING
		PREFSMAN:SetPreference('ShowOpening',true)
	elseif COption[7] == 2 then
		PREFSMAN:SetPreference('ShowOpening',false)
	end;
	
	--if COption[8] == 2 then											--SHOW OPENING
	--	PREFSMAN:SetPreference('DisableVanilla',true)
	--elseif COption[8] == 1 then
	--	PREFSMAN:SetPreference('DisableVanilla',false)
	--end;

	PREFSMAN:SavePreferences();
	
end;


	---lógica
t[#t+1]= Def.ActorFrame{
	SvcKeyMessageCommand=function(self)		
		if getenv("CurrentMenu") == "GAME SETTING" then
			if current < 9 then
				COption[current] = COption[current]+1;
				if COption[current] > #Option[current] then
					COption[current] = 1;
				end;
			end;
			
			if current == 9 then	--default
				for i=1,#COption do
					COption[i] = 1;
				end;
			end;
			if current == 10 then	--save & exit
				MESSAGEMAN:Broadcast("KeyScreen", {Screen = "Main"} )
				SavePreferences();
				self:queuecommand("ChangeEnv");
			end;
			if current == 11 then	--exit
				MESSAGEMAN:Broadcast("KeyScreen", {Screen = "Main"} )
				self:queuecommand("ChangeEnv");
			end;
		end;
	end;
	ChangeEnvCommand=function(self)
		setenv("CurrentMenu","Main");
	end;
};


t[#t+1] = LoadFont("Common normal")..{
	OnCommand=cmd(x,SCREEN_CENTER_X;y,660;zoom,.8;settext,"MOVE         - TEST             BUTTON\nSELECT       - SERVICE       BUTTON");
}

return t;