setenv("CurrentMenu","Main");

local function InputHandler(event)
	if not event.PlayerNumber or not event.button then
		return false
	end
	
	if event.button == "Operator" then
		MESSAGEMAN:Broadcast("OpKey");
		SCREENMAN:GetTopScreen():lockinput(0.25);
	end;
	if event.button == "Service" then
		MESSAGEMAN:Broadcast("SvcKey");
		SCREENMAN:GetTopScreen():lockinput(0.27);
	end;
end;

local t = Def.ActorFrame{
	
	OnCommand=function(self)
		SCREENMAN:GetTopScreen():AddInputCallback(InputHandler);
		SCREENMAN:GetTopScreen():lockinput(0.176);

	end;
	

	LoadActor("MENU")..{
		KeyScreenMessageCommand=function(self,params)
			self:visible(false);
			if params.Screen == "Main" then
				self:visible(true);
			end;
		end;
	};
	
--------------------------------------------------------------------------------------
	--LoadActor("SYSTEM.lua")..{
	--	OnCommand=cmd(visible,false);
	--	KeyScreenMessageCommand=function(self,params)
	--		self:visible(false);
	--		if params.Screen == "SYSTEM OPTIONS" then
	--			self:visible(true);
	--		end;
	--	end;
	--};
	LoadActor("GAME.lua")..{
		OnCommand=cmd(visible,false);
		KeyScreenMessageCommand=function(self,params)
			self:visible(false);
			if params.Screen == "GAME SETTING" then
				self:visible(true);
			end;
		end;
	};
	LoadActor("CREDIT.lua")..{
		OnCommand=cmd(visible,false);
		KeyScreenMessageCommand=function(self,params)
			self:visible(false);
			if params.Screen == "CREDIT SETTING" then
				self:visible(true);
			end;
		end;
	};
	LoadActor("SOUND.lua")..{
		OnCommand=cmd(visible,false);
		KeyScreenMessageCommand=function(self,params)
			self:visible(false);
			if params.Screen == "SOUND SETTING" then
				self:visible(true);
			end;
		end;
	};
	LoadActor("BOOK.lua")..{
		OnCommand=cmd(visible,false);
		KeyScreenMessageCommand=function(self,params)
			self:visible(false);
			if params.Screen == "BOOKKEEPING" then
				self:visible(true);
			end;
		end;
	};

	LoadFont("Common normal")..{
		OnCommand=cmd(x,50;y,620;horizalign,left;vertspacing,-5;settext,"XSANITY (" .. string.upper(PREFSMAN:GetPreference('Language')) .. ")" .. "\nXSANITY TEAM.\nOWNER: ( " .. GetMachineName() .. " )");
		MachineEditedMessageCommand=cmd(x,50;y,620;horizalign,left;vertspacing,-5;settext,"XSANITY (" .. string.upper(PREFSMAN:GetPreference('Language')) .. ")" .. "\nXSANITY TEAM.\nOWNER: ( " .. GetMachineName() .. " )");
	};
};


return t;