local t = Def.ActorFrame{};

----TITLE----
t[#t+1] = LoadFont("Common normal")..{
		OnCommand=cmd(Center;y,40;settext,"CREDIT SETTING");
	}
	
local current=1;

local Menu = 
{
	"COIN SETTING";
	"CREDIT LIMIT";
	"";
	"COIN CLEAR";
	"";
	"DEFAULT CREDIT SETTING";
	"SAVE & EXIT";
	"EXIT";
}

local Option = 
{
	{"1 CREDIT / 1 COIN","1 CREDIT / 2 COIN","1 CREDIT / 3 COIN","1 CREDIT / 4 COIN","1 CREDIT / 5 COIN","FREE PLAY"},
	{"OFF","1","2","3","4","5","6","7","8","9","10"}
}
local COption = {2,2};


--------------------------------------------------INDEX---------------------------------------------------
t[#t+1] = Def.ActorFrame{	
	OpKeyMessageCommand=function(self)
		if getenv("CurrentMenu") == "CREDIT SETTING" then
			current=current+1;
			if current == 3 then
				current=current+1;
			end;
			if current == 5 then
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
		OnCommand=cmd(x,400;y,110 + 30*i;horizalign,left;settext,Menu[i];playcommand,"CheckCurrent");
		CheckCurrentCommand=function(self)
			self:diffuse(Color.White);
			if i == current then
				self:diffuse(Color.Red);
			end;
			self:y(110 + 30*i);
		end;
		OpKeyMessageCommand=function(self)
			if getenv("CurrentMenu") == "CREDIT SETTING" then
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
			if getenv("CurrentMenu") == "CREDIT SETTING" then
				self:queuecommand("CheckCurrent");
			end;
		end;
		SvcKeyMessageCommand=function(self)	
			if getenv("CurrentMenu") == "Main" then
				
				----------LOL
				if GAMESTATE:GetCoinMode() == "CoinMode_Free" then						--COINS
					COption[1] = 6;
				elseif GAMESTATE:GetCoinMode() == "CoinMode_Home" then
					COption[1] = 6;
				elseif PREFSMAN:GetPreference('CoinsPerCredit') == 1 then
					COption[1] = 1;					
				elseif PREFSMAN:GetPreference('CoinsPerCredit') == 2 then
					COption[1] = 2;
				elseif PREFSMAN:GetPreference('CoinsPerCredit') == 3 then
					COption[1] = 3;
				elseif PREFSMAN:GetPreference('CoinsPerCredit') == 4 then
					COption[1] = 4;
				elseif PREFSMAN:GetPreference('CoinsPerCredit') == 5 then
					COption[1] = 5;
				end;
				
				if PREFSMAN:GetPreference('CreditLimit') == 999 then
					COption[2] = 1;
				elseif PREFSMAN:GetPreference('CreditLimit') == 1 then							--LIMIT
					COption[2] = 2;
				elseif PREFSMAN:GetPreference('CreditLimit') == 2 then
					COption[2] = 3;
				elseif PREFSMAN:GetPreference('CreditLimit') == 3 then
					COption[2] = 4;
				elseif PREFSMAN:GetPreference('CreditLimit') == 4 then
					COption[2] = 5;
				elseif PREFSMAN:GetPreference('CreditLimit') == 5 then
					COption[2] = 6;
				elseif PREFSMAN:GetPreference('CreditLimit') == 6 then
					COption[2] = 7;
				elseif PREFSMAN:GetPreference('CreditLimit') == 7 then
					COption[2] = 8;
				elseif PREFSMAN:GetPreference('CreditLimit') == 8 then
					COption[2] = 9;
				elseif PREFSMAN:GetPreference('CreditLimit') == 9 then
					COption[2] = 10;
				elseif PREFSMAN:GetPreference('CreditLimit') == 10 then
					COption[2] = 11;
				end;
				
				self:queuecommand("CheckCurrent");
			end;
			if getenv("CurrentMenu") == "CREDIT SETTING" then
				self:queuecommand("CheckCurrent");
			end;
		end;
	}
end

local function SavePreferences()
	
	if COption[1] == 6 then															--COINS
		GAMESTATE:SetCoinMode("Free");
		PREFSMAN:SetPreference('CoinMode','CoinMode_Free')
	elseif COption[1] == 7 then
		PREFSMAN:SetPreference('CoinMode','CoinMode_Home')
		GAMESTATE:SetCoinMode("Home");
	elseif COption[1] == 1 then
		PREFSMAN:SetPreference('CoinsPerCredit',1);
		GAMESTATE:SetCoinMode("Pay")
	elseif COption[1] == 2 then
		PREFSMAN:SetPreference('CoinsPerCredit',2);
		GAMESTATE:SetCoinMode("Pay")
	elseif COption[1] == 3 then
		PREFSMAN:SetPreference('CoinsPerCredit',3);
		GAMESTATE:SetCoinMode("Pay")
	elseif COption[1] == 4 then
		PREFSMAN:SetPreference('CoinsPerCredit',4);
		GAMESTATE:SetCoinMode("Pay")
	elseif COption[1] == 5 then
		PREFSMAN:SetPreference('CoinsPerCredit',5);	
		GAMESTATE:SetCoinMode("Pay")
	end;
	
	if COption[2] == 1 then															--LIMIT
		PREFSMAN:SetPreference('CreditLimit',999);
	elseif COption[2] == 2 then
		PREFSMAN:SetPreference('CreditLimit',1);
	elseif COption[2] == 3 then
		PREFSMAN:SetPreference('CreditLimit',2);
	elseif COption[2] == 4 then
		PREFSMAN:SetPreference('CreditLimit',3);
	elseif COption[2] == 5 then
		PREFSMAN:SetPreference('CreditLimit',4);
	elseif COption[2] == 6 then
		PREFSMAN:SetPreference('CreditLimit',5);
	elseif COption[2] == 7 then
		PREFSMAN:SetPreference('CreditLimit',6);
	elseif COption[2] == 8 then
		PREFSMAN:SetPreference('CreditLimit',7);
	elseif COption[2] == 9 then
		PREFSMAN:SetPreference('CreditLimit',8);
	elseif COption[2] == 10 then
		PREFSMAN:SetPreference('CreditLimit',9);
	elseif COption[2] == 11 then
		PREFSMAN:SetPreference('CreditLimit',10);
	end;
	
	if COption[1] ~= 6 and COption[1] ~= 7 then
		PREFSMAN:SetPreference('EventMode',false);
	end;

	PREFSMAN:SavePreferences();
	
end;


	---lógica
t[#t+1]= Def.ActorFrame{
	SvcKeyMessageCommand=function(self)		
		if getenv("CurrentMenu") == "CREDIT SETTING" then
			if current < 3 then
				COption[current] = COption[current]+1;
				if COption[current] > #Option[current] then
					COption[current] = 1;
				end;
			end;
			
			if current == 4 then
				GAMESTATE:ClearCoins();
				SOUND:PlayOnce(THEME:GetPathS("ScreenSelectMusic","song chosen"));				 
			end;
			
			
			if current == 6 then	--default
				for i=1,#COption do
					COption[i] = 1;
				end;
			end;
			if current == 7 then	--save & exit
				MESSAGEMAN:Broadcast("KeyScreen", {Screen = "Main"} )
				SavePreferences();
				self:queuecommand("ChangeEnv");
			end;
			if current == 8 then	--exit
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