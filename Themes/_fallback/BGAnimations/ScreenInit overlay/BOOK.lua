local t = Def.ActorFrame{};

----TITLE----
t[#t+1] = LoadFont("Common normal")..{
		OnCommand=cmd(Center;y,40;settext,"BOOKKEEPING");
	}
	
local current=1;

local Menu = 
{
	"SERVICE";
	"COIN";
	"";
	"";
	"RESET BOOKKEEPING";
	"RESET RANKING";
	"";
	"SAVE & EXIT";
	"EXIT";
}

local Option ={0,0};
local COption = {1,1};


--------------------------------------------------INDEX---------------------------------------------------
t[#t+1] = Def.ActorFrame{	
	OpKeyMessageCommand=function(self)
		if getenv("CurrentMenu") == "BOOKKEEPING" then
			current=current+1;
			if current == 3 then
				current=current+2;
			end;
			if current == 7 then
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
		OnCommand=cmd(x,460;y,110 + 30*i;horizalign,left;settext,Menu[i];playcommand,"CheckCurrent");
		CheckCurrentCommand=function(self)
			self:diffuse(Color.White);
			if i == current then
				self:diffuse(Color.Red);
			end;
			self:y(110 + 30*i);
		end;
		OpKeyMessageCommand=function(self)
			if getenv("CurrentMenu") == "BOOKKEEPING" then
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
		OnCommand=cmd(x,800;y,110 + 30*i;playcommand,"CheckCurrent");
		CheckCurrentCommand=function(self)
			self:settext(Option[i]);
			self:diffuse(Color.White);
			if i == current then
				self:diffuse(Color.Red);
			end;
			self:y(110 + 30*i);
		end;
		OpKeyMessageCommand=function(self)
			if getenv("CurrentMenu") == "BOOKKEEPING" then
				self:queuecommand("CheckCurrent");
			end;
		end;
		SvcKeyMessageCommand=function(self)	
			if getenv("CurrentMenu") == "Main" then				
				
				Option[1] = GAMESTATE:GetBookOperator();
				Option[2] = GAMESTATE:GetBookCoins();
				self:queuecommand("CheckCurrent");
			end;
			if getenv("CurrentMenu") == "BOOKKEEPING" then
				self:queuecommand("CheckCurrent");
			end;
		end;
	}
end

local function SavePreferences()
	GAMESTATE:SetCoinsAndOperator(Option[2],Option[1]);
	GAMESTATE:Bookkeeping(false,false,false,false,true, false);
end;


	---lógica
t[#t+1]= Def.ActorFrame{
	SvcKeyMessageCommand=function(self)		
		if getenv("CurrentMenu") == "BOOKKEEPING" then

			if current == 5 then	--RESET BOOK
				Option[1] = 0;
				Option[2] = 0
			end;
			if current == 6 then	--exit
			end;
			if current == 8 then	--save & exit
				MESSAGEMAN:Broadcast("KeyScreen", {Screen = "Main"} )
				SavePreferences();
				self:queuecommand("ChangeEnv");
			end;
			if current == 9 then	--exit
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