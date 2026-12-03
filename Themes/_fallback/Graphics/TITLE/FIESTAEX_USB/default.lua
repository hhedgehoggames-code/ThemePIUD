local t = Def.ActorFrame {};
local curAspect = round(GetScreenAspectRatio(),5);
local xAuxP2 = SCREEN_CENTER_X + 130;
if curAspect == 1.33333 then -- 4:3
	xAuxP2 = SCREEN_CENTER_X + 75;
end;
------------------------------------------------PLAYER 1------------------------------------------------
	t[#t+1] = LoadActor("nbase") ..
	{
		OnCommand=cmd(visible,true;animate,false;setstate,0;diffusealpha,0.5;halign,0.5;valign,0;y,442;x,76;rotationy,180);
		PrevModMessageCommand=function(self,params) 
			if params.GameMode == "QuestWorld" then
				self:finishtweening():diffusealpha(1):zoomx(0):linear(0.15):zoomx(1);
			end; 
		end;
		NextModMessageCommand=function(self,params) 
			if params.GameMode == "QuestWorld" then
				self:finishtweening():diffusealpha(1):zoomx(0):linear(0.15):zoomx(1);
			end; 
		end;
		ProfileMessageCommand=function(self,params)
			if params.Player == PLAYER_1 then
				self:finishtweening():diffusealpha(1):zoomx(0):linear(0.15):zoomx(1);
			end;
		end;
	};
	t[#t+1] = LoadActor("nbase") ..
	{
		OnCommand=cmd(animate,false;setstate,0;diffusealpha,0;halign,0.5;valign,0;y,442;x,76;rotationy,180;queuecommand,"Animate");
		ProfileMessageCommand=function(self,params)
			if params.Player == PLAYER_1 then
				self:finishtweening():diffusealpha(1):zoomx(0):linear(0.15):zoomx(1.1):queuecommand("Animate");
			end;
		end;
		PrevModMessageCommand=function(self,params) 
			if params.GameMode == "QuestWorld" then
				self:finishtweening():diffusealpha(1):zoomx(0):linear(0.15):zoomx(1.1):queuecommand("Animate");
			end; 
		end;
		NextModMessageCommand=function(self,params) 
			if params.GameMode == "QuestWorld" then
				self:finishtweening():diffusealpha(1):zoomx(0):linear(0.15):zoomx(1.1):queuecommand("Animate");
			end; 
		end;
		AnimateCommand=cmd(finishtweening;diffusealpha,1;linear,1;diffusealpha,0;linear,1;diffusealpha,1;queuecommand,"Animate");
	};	
	t[#t+1] = LoadFont("_TITLE/NICKON") .. 
	{
		OnCommand=cmd(halign,0.5;valign,0;xy,73,461.5;settext,"XSANITY");
		ProfileMessageCommand=function(self,params)
			if params.Player == PLAYER_1 then
				self:settext(string.upper(PROFILEMAN:GetLocalProfileFromIndex(params.Index):GetDisplayName()));
			end;
		end;
	};
	
	
------------------------------------------------PLAYER 2------------------------------------------------
	t[#t+1] = LoadActor("nbase") ..
	{
		OnCommand=cmd(visible,true;animate,false;setstate,0;diffusealpha,0.5;halign,0.5;valign,0;y,442;x,xAuxP2;rotationy,180);
		PrevModMessageCommand=function(self,params) 
			if params.GameMode == "QuestWorld" then
				self:finishtweening():diffusealpha(1):zoomx(0):linear(0.15):zoomx(1);
			end; 
		end;
		NextModMessageCommand=function(self,params) 
			if params.GameMode == "QuestWorld" then
				self:finishtweening():diffusealpha(1):zoomx(0):linear(0.15):zoomx(1);
			end; 
		end;
		ProfileMessageCommand=function(self,params)
			if params.Player == PLAYER_2 then
				self:finishtweening():diffusealpha(1):zoomx(0):linear(0.15):zoomx(1);
			end;
		end;
	};
	t[#t+1] = LoadActor("nbase") ..
	{
		OnCommand=cmd(animate,false;setstate,0;diffusealpha,0;halign,0.5;valign,0;y,442;x,xAuxP2;rotationy,180;queuecommand,"Animate");
		ProfileMessageCommand=function(self,params)
			if params.Player == PLAYER_2 then
				self:finishtweening():diffusealpha(1):zoomx(0):linear(0.15):zoomx(1.1):queuecommand("Animate");
			end;
		end;
		PrevModMessageCommand=function(self,params) 
			if params.GameMode == "QuestWorld" then
				self:finishtweening():diffusealpha(1):zoomx(0):linear(0.15):zoomx(1.1):queuecommand("Animate");
			end; 
		end;
		NextModMessageCommand=function(self,params) 
			if params.GameMode == "QuestWorld" then
				self:finishtweening():diffusealpha(1):zoomx(0):linear(0.15):zoomx(1.1):queuecommand("Animate");
			end; 
		end;
		AnimateCommand=cmd(finishtweening;diffusealpha,1;linear,1;diffusealpha,0;linear,1;diffusealpha,1;queuecommand,"Animate");
	};	
	t[#t+1] = LoadFont("_TITLE/NICKON") .. 
	{
		OnCommand=cmd(halign,0.5;valign,0;xy,xAuxP2,461.5;settext,"XSANITY");
		ProfileMessageCommand=function(self,params)
			if params.Player == PLAYER_2 then
				self:settext(string.upper(PROFILEMAN:GetLocalProfileFromIndex(params.Index):GetDisplayName()));
			end;
		end;
	};
return t;