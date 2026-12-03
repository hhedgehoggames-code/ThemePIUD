local t = Def.ActorFrame{};

----TITLE----
t[#t+1] = LoadFont("Common normal")..{
		OnCommand=cmd(Center;y,40;settext,"SYSTEM OPTIONS");
	}
	
	
local current=1;

local Menu = 
{
	"OPEN STEPMANIA CONFIGURATION";
	"";
	"RELOAD SONGS";
	--"";
	--"VIDEO RENDERER";
	--"RENDERER ACCELERATION";
	--"";
	"EXIT";
}

local Option = 
{
	{""},
	{""},
	{""},
	{""},
	{""},
	{""},
	--{"DIRECTX", "OPENGL"},
	--{"OFF", "ON"},
}
local COption = {1,1,1,1,1,1};

--------------------------------------------------INDEX---------------------------------------------------
t[#t+1] = Def.ActorFrame{	
	OpKeyMessageCommand=function(self)
		if getenv("CurrentMenu") == "SYSTEM OPTIONS" then
			current=current+1;
			if current == 2 then -- or current == 4 or current == 7
				current=current+1;
			end;
			
			--if current == 6 and PREFSMAN:GetPreference('VideoRenderers') == 'd3d,opengl' then
			--	current=current+2;
			--end;
			
			if current > #Menu then
				current=1;
			end;
		end;
	end;
};
--------------------------------------------------INDEX---------------------------------------------------
	

for i=1,#Menu do
	t[#t+1] = LoadFont("Common normal")..{
		OnCommand=cmd(x,400;y,110 + 30*i;horizalign,left;settext,Menu[i];playcommand,"CheckCurrent");
		CheckCurrentCommand=function(self)
			self:diffuse(Color.White);
			if i == current then
				self:diffuse(Color.Red);
			end;
			self:y(110 + 30*i);
		end;
		OpKeyMessageCommand=function(self)
			if getenv("CurrentMenu") == "SYSTEM OPTIONS" then
				self:queuecommand("On");
			end;
		end;
		SvcKeyMessageCommand=function(self)
			if getenv("CurrentMenu") == "Main" then
				current=1;
				self:queuecommand("CheckCurrent");
			end;
			

			--if PREFSMAN:GetPreference('VideoRenderers') == "opengl,d3d" then
			--	COption[5] = 2;
			--else
			--	COption[5] = 1;
			--end;
			--
			--if PREFSMAN:GetPreference('AllowUnacceleratedRenderer')  then
			--	COption[6] = 2;
			--else
			--	COption[6] = 1;
			--end;
				
		end;
	}
end


for i=1,#Option do
	t[#t+1] = LoadFont("Common normal")..{
		OnCommand=cmd(x,760;y,110 + 30*i;playcommand,"CheckCurrent");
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
			if getenv("CurrentMenu") == "SYSTEM OPTIONS" then
				self:queuecommand("CheckCurrent");
			end;
		end;
		SvcKeyMessageCommand=function(self)	
			if getenv("CurrentMenu") == "Main" then
				self:queuecommand("CheckCurrent");
			end;
			if getenv("CurrentMenu") == "SYSTEM OPTIONS" then
				self:queuecommand("CheckCurrent");
			end;
		end;
	}
end



	---lógica
t[#t+1]= Def.ActorFrame{
	SvcKeyMessageCommand=function(self)		
		if getenv("CurrentMenu") == "SYSTEM OPTIONS" then
			if current < 3 then
				COption[current] = COption[current]+1;
				if COption[current] > #Option[current] then
					COption[current] = 1;
				end;
			end;

			if current == 3 then
				SCREENMAN:SetNewScreen("ScreenReloadSongs");
			end;
			if current == 1 then	--default
				SCREENMAN:SetNewScreen("ScreenOptionsService");
			end;
			
			
			--if current == 6 then
			--
			--	if COption[6] == 1 then	
			--		PREFSMAN:SetPreference('AllowUnacceleratedRenderer',true);
			--		COption[6] = 2;
			--	elseif COption[6] == 2 then
			--		PREFSMAN:SetPreference('AllowUnacceleratedRenderer',false);
			--		COption[6] = 1;
			--	end;
			--	
			--	PREFSMAN:SavePreferences();
			--end;
			--
			--if current == 5 then	
			--
			--	if COption[5] == 1 then	
			--		PREFSMAN:SetPreference('VideoRenderers','opengl,d3d');
			--		COption[5] = 2;
			--	elseif COption[5] == 2 then
			--		PREFSMAN:SetPreference('VideoRenderers','d3d,opengl');
			--		PREFSMAN:SetPreference('AllowUnacceleratedRenderer',false);
			--		COption[5] = 1;
			--		
			--	end;
			--	
			--	MESSAGEMAN:Broadcast("VideoChanged", {Screen = "Main"} )
			--	
			--	PREFSMAN:SavePreferences();
			--end;
			--
			
			if current == 4 then	--exit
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
	OnCommand=cmd(x,320;y,450;zoom,.8;horizalign,left;settext, "You must restart your game before the new settings will take effect";diffuse,Color.Red;visible,false);
	VideoChangedMessageCommand=function(self,params)
		self:visible(true);
	end;
}

t[#t+1] = LoadFont("Common normal")..{
	OnCommand=cmd(x,1050;y,650;zoom,.6;horizalign,left;vertspacing,-5;settext,"Credits (Source+Theme):\n>Throo\n>JNC\n>Phantom\n>Arkadt");
}

t[#t+1] = LoadFont("Common normal")..{
	OnCommand=cmd(x,490;y,660;zoom,.8;horizalign,left;vertspacing,-5;settext,"MOVE         - TEST             BUTTON\nSELECT       - SERVICE       BUTTON");
}

	
return t;


