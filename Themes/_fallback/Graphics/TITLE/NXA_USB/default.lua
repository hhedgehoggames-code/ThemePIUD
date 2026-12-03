local t = Def.ActorFrame {};
local curAspect = round(GetScreenAspectRatio(),5);
local xAuxP2 = SCREEN_CENTER_X + 160;
if curAspect == 1.33333 then -- 4:3
	xAuxP2 = SCREEN_CENTER_X + 105;
end;
------------------------------------------------PLAYER 1------------------------------------------------
	t[#t+1] = LoadActor("nbase") ..
	{
		OnCommand=cmd(visible,true;animate,false;setstate,0;diffusealpha,0.5;halign,0;valign,0;y,440);
	};
	t[#t+1] = LoadActor("nbase") ..
	{
		OnCommand=cmd(animate,false;setstate,0;blend,"BlendMode_Add";diffusealpha,0;halign,0;valign,0;y,440);
		ProfileMessageCommand=function(self,params)
			if params.Player == PLAYER_1 then
				self:finishtweening():diffusealpha(1):linear(0.25):diffusealpha(0);
			end;
		end;
		PrevModMessageCommand=function(self,params) 
			if params.GameMode == "WorldMax" then
				self:finishtweening():diffusealpha(1):linear(0.25):diffusealpha(0);
			end; 
		end;
		NextModMessageCommand=function(self,params) 
			if params.GameMode == "WorldMax" then
				self:finishtweening():diffusealpha(1):linear(0.25):diffusealpha(0);
			end; 
		end;
	};	
	t[#t+1] = LoadActor("nbase") ..
	{
		OnCommand=cmd(animate,false;setstate,1;blend,"BlendMode_Add";halign,0.25;valign,0.5;diffusealpha,1;xy,64,460);
		ProfileMessageCommand=function(self,params)
			if params.Player == PLAYER_1 then
				self:finishtweening():zoom(1.2):linear(0.25):zoom(1);
			end;
		end;
		PrevModMessageCommand=function(self,params) 
			if params.GameMode == "WorldMax" then
				self:finishtweening():zoom(1.2):linear(0.25):zoom(1);
			end; 
		end;
		NextModMessageCommand=function(self,params) 
			if params.GameMode == "WorldMax" then
				self:finishtweening():zoom(1.2):linear(0.25):zoom(1);
			end; 
		end;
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
	t[#t+1] = LoadActor("LINE 1x2") ..
	{
		OnCommand=cmd(setstate,1;animate,false;blend,"BlendMode_Add";diffusealpha,0;xy,45,460);
		ProfileMessageCommand=function(self,params)
			if params.Player == PLAYER_1 then
				self:finishtweening():diffusealpha(0.75):zoomx(4):zoomy(2):linear(0.25):zoom(1):diffusealpha(0);
			end;
		end;
		PrevModMessageCommand=function(self,params) 
			if params.GameMode == "WorldMax" then
				self:finishtweening():diffusealpha(0.75):zoomx(4):zoomy(2):linear(0.25):zoom(1):diffusealpha(0);
			end; 
		end;
		NextModMessageCommand=function(self,params) 
			if params.GameMode == "WorldMax" then
				self:finishtweening():diffusealpha(0.75):zoomx(4):zoomy(2):linear(0.25):zoom(1):diffusealpha(0);
			end; 
		end;
	};
	
	
------------------------------------------------PLAYER 2------------------------------------------------
	t[#t+1] = LoadActor("nbase") ..
	{
		OnCommand=cmd(visible,true;animate,false;setstate,0;diffusealpha,0.5;halign,0;valign,0;y,440;x,xAuxP2 + 55;rotationy,180);
	};
	t[#t+1] = LoadActor("nbase") ..
	{
		OnCommand=cmd(animate,false;setstate,0;blend,"BlendMode_Add";diffusealpha,0;halign,0;valign,0;y,440;x,xAuxP2 + 55;rotationy,180);
		ProfileMessageCommand=function(self,params)
			if params.Player == PLAYER_2 then
				self:finishtweening():diffusealpha(1):linear(0.25):diffusealpha(0);
			end;
		end;
		PrevModMessageCommand=function(self,params) 
			if params.GameMode == "WorldMax" then
				self:finishtweening():diffusealpha(1):linear(0.25):diffusealpha(0);
			end; 
		end;
		NextModMessageCommand=function(self,params) 
			if params.GameMode == "WorldMax" then
				self:finishtweening():diffusealpha(1):linear(0.25):diffusealpha(0);
			end; 
		end;
	};	
	t[#t+1] = LoadActor("nbase") ..
	{
		OnCommand=cmd(animate,false;setstate,1;blend,"BlendMode_Add";halign,0.25;valign,0.5;diffusealpha,1;xy,xAuxP2,460;rotationy,180);
		ProfileMessageCommand=function(self,params)
			if params.Player == PLAYER_2 then
				self:finishtweening():zoom(1.2):linear(0.25):zoom(1);
			end;
		end;
		PrevModMessageCommand=function(self,params) 
			if params.GameMode == "WorldMax" then
				self:finishtweening():zoom(1.2):linear(0.25):zoom(1);
			end; 
		end;
		NextModMessageCommand=function(self,params) 
			if params.GameMode == "WorldMax" then
				self:finishtweening():zoom(1.2):linear(0.25):zoom(1);
			end; 
		end;
	};	
	t[#t+1] = LoadFont("_TITLE/NICKON") .. 
	{
		OnCommand=cmd(halign,0.5;valign,0;xy,xAuxP2-30,461.5;settext,"XSANITY");
		ProfileMessageCommand=function(self,params)
			if params.Player == PLAYER_2 then
				self:settext(string.upper(PROFILEMAN:GetLocalProfileFromIndex(params.Index):GetDisplayName()));
			end;
		end;
	};
	t[#t+1] = LoadActor("LINE 1x2") ..
	{
		OnCommand=cmd(setstate,1;animate,false;blend,"BlendMode_Add";diffusealpha,0;xy,xAuxP2,460;rotationy,180);
		ProfileMessageCommand=function(self,params)
			if params.Player == PLAYER_2 then
				self:finishtweening():diffusealpha(0.75):zoomx(4):zoomy(2):linear(0.25):zoom(1):diffusealpha(0);
			end;
		end;
		PrevModMessageCommand=function(self,params) 
			if params.GameMode == "WorldMax" then
				self:finishtweening():diffusealpha(0.75):zoomx(4):zoomy(2):linear(0.25):zoom(1):diffusealpha(0);
			end; 
		end;
		NextModMessageCommand=function(self,params) 
			if params.GameMode == "WorldMax" then
				self:finishtweening():diffusealpha(0.75):zoomx(4):zoomy(2):linear(0.25):zoom(1):diffusealpha(0);
			end; 
		end;
	};

return t;