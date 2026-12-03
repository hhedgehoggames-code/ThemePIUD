local t = Def.ActorFrame{};

local current=1;
local abc=0;

local Menu = {
	"SYSTEM OPTIONS";
	"I/O TEST";
	"GAME SETTING";
	"CREDIT SETTING";
	"USB DRIVE";
	"SOUND SETTING";
	"BOOKKEEPING";
	"STATISTICS";
	"RESTRICTION";
	"LANGUAGE";
	"";
	"FACTORY SETTING";
	"EXIT";
}

-- Idiomas disponibles :))) 
local sLanguage = {
	"ESPAÑOL";
	"ENGLISH";
	"PORTUGUÊS";
}



--------------------------------------------------INDEX---------------------------------------------------
t[#t+1] = Def.ActorFrame{	
	OpKeyMessageCommand=function(self)
		if getenv("CurrentMenu") == "Main" then
			current=current+1;
			if current == 11 then
				current=current+1;
			end;
			if current > #Menu then
				current=1;
				abc=0;
			end;
		end;
	end;
};
--------------------------------------------------INDEX---------------------------------------------------



t[#t+1] = LoadActor("graybar")..{
		OnCommand=cmd(x,SCREEN_CENTER_X-160;y,277);	
	}
t[#t+1] = LoadActor("whitebar")..{
	OnCommand=cmd(x,SCREEN_CENTER_X-160;y,260);
	OpKeyMessageCommand=function(self)
		if getenv("CurrentMenu") == "Main" then
			self:queuecommand("Check");
		end;
	end;
	CheckCommand=function(self)
		self:y(260);
		if current > 6 then
			self:y(293);
		end;
	end;
};


----setup menu----
t[#t+1] = LoadFont("Common normal")..{
		OnCommand=cmd(Center;y,40;queuecommand,"Show");
		ShowCommand=function(self)
			self:settext("SETUP MENU");
		end;
	}	
	

for i=1,#Menu-1 do
	t[#t+1] = LoadFont("Common normal")..{
		OnCommand=cmd(x,SCREEN_CENTER_X-150;y,80 + 30*i + abc;horizalign,left;settext,Menu[i+abc];playcommand,"CheckCurrent");
		LoadTextCommand=cmd(settext,Menu[i+abc]);
		CheckCurrentCommand=function(self)			
			self:diffuse(Color.White);
			if i+abc == current then
				self:diffuse(Color.Red);
			end;
			abc=0;
			if current >= 7 then
				abc=1;
			end;
			self:queuecommand("LoadText");
			self:y(80 + 30*i + abc);
		end;
		OpKeyMessageCommand=function(self)
			if getenv("CurrentMenu") == "Main" then
				self:queuecommand("On");
			end;
		end;
	}
end

local curLang = 1;
local function GetLanguage(str)
	if str == nil or str == "" then
		return "ESPAÑOL"
	end;
	if (str == "pt") then str = "po"; end;
	for i=1,#sLanguage do
		if string.upper(str) == string.sub(sLanguage[i], 1,2) then
			curLang = i;
			return sLanguage[i];
		end;
	end;
end;
	

t[#t+1] = LoadFont("Common normal")..{
	OnCommand=cmd(x,SCREEN_CENTER_X+100;y,380;horizalign,left;playcommand,"CheckCurrent");
	CheckCurrentCommand=function(self)			
		self:diffuse(Color.Green);
		if current >= 7 then
			self:y(350);
		else
			self:y(380);
		end;

		self:settext(GetLanguage(PREFSMAN:GetPreference('Language')));
	end;
	OpKeyMessageCommand=function(self)
		if getenv("CurrentMenu") == "Main" then
			self:queuecommand("On");
		end;
	end;
	ChangeLangMessageCommand=function(self, params)
		
		local langprefix = string.lower(string.sub(sLanguage[params.Lang], 1,2));
		if (langprefix == "po") then str = "pt"; end;
				
		PREFSMAN:SetPreference('Language', langprefix );
		self:queuecommand("On");
		PREFSMAN:SavePreferences();
	end;
};



local _screen;
---lógica
t[#t+1]= Def.ActorFrame{
	SvcKeyMessageCommand=function(self)
		if getenv("CurrentMenu") == "Main" then
			_screen = Menu[current];
			if  _screen ~= "USB DRIVE" 
			and _screen ~= "STATISTICS" 
			and _screen ~= "RESTRICTION"
			and _screen ~= "SOUND SETTING "
			and _screen ~= "LANGUAGE"
			and _screen ~= "SOUND SETTING"
			and _screen ~= "CREDIT SETTING"
			and _screen ~= "BOOKKEEPING"
			and _screen ~= "FACTORY SETTING" then				
				MESSAGEMAN:Broadcast("KeyScreen", {Screen = _screen} )
				self:queuecommand("ChangeEnv");
			end;
			if _screen == "LANGUAGE" then
				if (curLang == #sLanguage) then
					curLang = 1;
				else
					curLang  = curLang + 1;
				end;
				MESSAGEMAN:Broadcast("ChangeLang", {Lang = curLang} )
			end;
			if _screen == "SYSTEM OPTIONS" then
				SCREENMAN:SetNewScreen("ScreenOptionsService");
			end;
			if _screen == "I/O TEST" then
				SCREENMAN:SetNewScreen("ScreenTestInput");
			end;
			if  _screen == "EXIT" then
				SCREENMAN:SetNewScreen(Branch.GetScreenIndex());
			end;
			
		end;
	end;
	ChangeEnvCommand=function(self)
		setenv("CurrentMenu",_screen);
	end;
	
};


t[#t+1] = LoadFont("Common normal")..{
	OnCommand=cmd(x,630;y,500;horizalign,left;vertspacing,-5;settext,"Lock OK = 0  Err = 0");
}


t[#t+1] = LoadFont("Common normal")..{
	OnCommand=cmd(x,SCREEN_CENTER_X;y,660;zoom,.8;settext,"MOVE         - TEST             BUTTON\nSELECT       - SERVICE       BUTTON");
}

--t[#t+1] = LoadFont("Common normal")..{
--	OnCommand=cmd(x,720;y,660;horizalign,left;vertspacing,-5;settext,"SELECT F2 KEY");
--}



	
return t;