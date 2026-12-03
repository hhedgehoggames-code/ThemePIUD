local t = Def.ActorFrame{};

----TITLE----
t[#t+1] = LoadFont("Common normal")..{
		OnCommand=cmd(Center;y,40;settext,"SOUND SETTING");
	}
	
local current=1;
local abc=0;

local Menu = 
{
	"GAME VOLUME";
	"DEMO VOLUME";
	"DEMO PLAY";
	"";
	"SPEAKER TEST                    STOP";
	"";
	"AUDIO                               #--";
	"";
	"DEFAULT SOUND SETTING";
	"SAVE & EXIT";
	"EXIT";
}

local Option = 
{
	{"80","90","100","60","70"},
	{"80","90","100","60","70"},
	{"ALWAYS","NEVER"},
	{""},
	{""},
	{""},
	{""},
}
local COption = {1,1,1,1,1,1,1};

t[#t+1] = LoadActor("graybar")..{
		OnCommand=cmd(x,390;y,280);	
	}
t[#t+1] = LoadActor("whitebar")..{
		OnCommand=cmd(x,390;y,264);
		SvcKeyMessageCommand=function(self)
			if getenv("CurrentMenu") == "Main" then
				self:y(264);
			end;
		end;
		OpKeyMessageCommand=function(self)
			if getenv("CurrentMenu") == "SOUND SETTING" then
				self:queuecommand("Check");
			end;
		end;
		CheckCommand=function(self)
			self:y(264);
			if abc == 2 then
				self:y(264);
			end;
			if abc == 4 then
				self:y(296);
			end;
		end;
	};

--------------------------------------------------INDEX---------------------------------------------------
t[#t+1] = Def.ActorFrame{	
	OpKeyMessageCommand=function(self)
		if getenv("CurrentMenu") == "SOUND SETTING" then
			-- abc=0;
			if current == 5 and abc == 0 then
				abc=2;
			elseif current == 5 and abc == 2 then
				abc=4;
			else
				current=current+1;
			end;
			
			if current == 4 then
				current=current+1;
			end;
			if current > #Menu-4 then
				current=1;
				abc=0;
			end;
		end;
	end;
};
--------------------------------------------------INDEX---------------------------------------------------
	

for i=1,#Menu-4 do
	t[#t+1] = LoadFont("Common normal")..{
		OnCommand=cmd(x,400;y,110 + 30*i + abc;horizalign,left;settext,Menu[i];playcommand,"CheckCurrent");
		LoadTextCommand=cmd(settext,Menu[i +abc]);
		CheckCurrentCommand=function(self)
			self:diffuse(Color.White);
			if i == current then
				self:diffuse(Color.Red);
			end;
			self:queuecommand("LoadText");
			self:y(110 + 30*i + abc);
		end;
		OpKeyMessageCommand=function(self)
			if getenv("CurrentMenu") == "SOUND SETTING" then
				self:queuecommand("On");
			end;
		end;
		SvcKeyMessageCommand=function(self)
			if getenv("CurrentMenu") == "Main" then
				current=1;
				abc=0;
				self:queuecommand("CheckCurrent");
			end;
		end;
	}
end


for i=1,#Option-4 do
	t[#t+1] = LoadFont("Common normal")..{
		OnCommand=cmd(x,798;y,110 + 30*i;playcommand,"CheckCurrent");
		CheckCurrentCommand=function(self)
			self:settext(Option[i+abc][COption[i+abc]]);
			self:diffuse(Color.White);
			if i == current then
				self:diffuse(Color.Red);
			end;
			if COption[i+abc] == 1 then
				self:diffuse(Color.Green);
			end;
			self:y(110 + 30*i);
		end;
		OpKeyMessageCommand=function(self)
			if getenv("CurrentMenu") == "SOUND SETTING" then
				self:queuecommand("CheckCurrent");
			end;
		end;
		SvcKeyMessageCommand=function(self)	
			if getenv("CurrentMenu") == "Main" then
				
			if PREFSMAN:GetPreference('SoundVolume') == 0.800000 then				--GAME VOLUMEN
				COption[1] = 1;
			elseif PREFSMAN:GetPreference('SoundVolume') == 0.900000 then
				COption[1] = 2;					
			elseif PREFSMAN:GetPreference('SoundVolume') == 1.000000 then
				COption[1] = 3;
			elseif PREFSMAN:GetPreference('SoundVolume') == 0.600000 then
				COption[1] = 4;
			elseif PREFSMAN:GetPreference('SoundVolume') == 0.700000 then
				COption[1] = 5;
			end;
				
			if PREFSMAN:GetPreference('SoundVolumeAttract') == 0.800000 then				--GAME VOLUMEN
				COption[2] = 1;
			elseif PREFSMAN:GetPreference('SoundVolumeAttract') == 0.900000 then
				COption[2] = 2;					
			elseif PREFSMAN:GetPreference('SoundVolumeAttract') == 1.000000 then
				COption[2] = 3;
			elseif PREFSMAN:GetPreference('SoundVolumeAttract') == 0.600000 then
				COption[2] = 4;
			elseif PREFSMAN:GetPreference('SoundVolumeAttract') == 0.700000 then
				COption[2] = 5;
			end;
				
			
				
			if PREFSMAN:GetPreference('DemoSound') == false then								--DEMOSOUND
				COption[3] = 2;
			else
				COption[3] = 1;
			end;
			
			self:queuecommand("CheckCurrent");
			end;
			if getenv("CurrentMenu") == "SOUND SETTING" then
				self:queuecommand("CheckCurrent");
			end;
		end;
	}
end

local function SavePreferences()

	if COption[1] == 1 then															--GAME VOLUMEN
		PREFSMAN:SetPreference('SoundVolume',0.800000);
	elseif COption[1] == 2 then
		PREFSMAN:SetPreference('SoundVolume',0.900000);
	elseif COption[1] == 3 then
		PREFSMAN:SetPreference('SoundVolume',1.000000);
	elseif COption[1] == 4 then
		PREFSMAN:SetPreference('SoundVolume',0.600000);
	elseif COption[1] == 5 then
		PREFSMAN:SetPreference('SoundVolume',0.700000);
	end;

	if COption[3] == 1 then			
		if COption[2] == 1 then															--GAME VOLUMEN
			PREFSMAN:SetPreference('SoundVolumeAttract',0.800000);
		elseif COption[2] == 2 then
			PREFSMAN:SetPreference('SoundVolumeAttract',0.900000);
		elseif COption[2] == 3 then
			PREFSMAN:SetPreference('SoundVolumeAttract',1.000000);
		elseif COption[2] == 4 then
			PREFSMAN:SetPreference('SoundVolumeAttract',0.600000);
		elseif COption[2] == 5 then
			PREFSMAN:SetPreference('SoundVolumeAttract',0.700000);
		end;
	end;

	if COption[3] == 2 then				--DEMOSOUND
		PREFSMAN:SetPreference('SoundVolumeAttract',0.000000);
		PREFSMAN:SetPreference('DemoSound', false);
	else
		PREFSMAN:SetPreference('DemoSound', true);
	end;


	PREFSMAN:SavePreferences();
	
end;


	---lógica
t[#t+1]= Def.ActorFrame{
	SvcKeyMessageCommand=function(self)		
		if getenv("CurrentMenu") == "SOUND SETTING" then
			if  current < 4 then
				COption[current] = COption[current]+1;
				if COption[current] > #Option[current] then
					COption[current] = 1;
				end;
			end;			
			if current == 5 then	--default
				for i=1,#COption do
					COption[i] = 1;
				end;
			end;
			if current == 6 then	--save & exit
				MESSAGEMAN:Broadcast("KeyScreen", {Screen = "Main"} )
				SavePreferences();
				self:queuecommand("ChangeEnv");
			end;
			if current == 7 then	--exit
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
	OnCommand=cmd(x,440;y,660;zoom,.8;horizalign,left;vertspacing,-5;settext,"MOVE         - TEST             BUTTON\nSELECT       - SERVICE       BUTTON");
}
	
return t;