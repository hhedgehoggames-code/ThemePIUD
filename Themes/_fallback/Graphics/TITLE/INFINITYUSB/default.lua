local t = Def.ActorFrame{};

t[#t+1] = LoadActor("footer_gfx")..{
	InitCommand=cmd(vertalign,bottom;y,1.5);
};

--[[t[#t+1] = LoadActor("avatar/L01")..{
	InitCommand=cmd(vertalign,bottom;y,1.5;zoom,0.5);
};
t[#t+1] = LoadActor("avatar/R01")..{
	InitCommand=cmd(vertalign,bottom;y,1.5;zoom,0.5);
};]]
t[#t+1] = Def.ActorFrame{
	Def.ActorFrame{
		LoadActor("readyUSB")..{
			InitCommand=cmd(vertalign,bottom;y,1.5;x,-161.5;blend,Blend.Add;diffuseshift;effectcolor1,1,1,1,1;effectcolor2,1,1,1,0.66;effectperiod,3);
		};

		LoadFont("INFINITY/Shruti Normal")..{
			Text="";
			InitCommand=cmd(horizalign,right;x,-102;zoom,0.45;y,-16;strokecolor,0,0,0,0.75;settext,"XSANITY";shadowlength,1;maxwidth,280;uppercase,false);
			ProfileMessageCommand=function(self,params)
				if params.Player == PLAYER_1 then
					self:settext(string.upper(PROFILEMAN:GetLocalProfileFromIndex(params.Index):GetDisplayName()));
				end;
			end;
		};
	};	
	--[[Def.ActorFrame{
		LoadActor("playerjoined")..{
			InitCommand=cmd(vertalign,bottom;;x,-169;blend,Blend.Add;zoomx,-1;diffusealpha,0);
			ProfileMessageCommand=function(self,params) if params.Player == PLAYER_1 then self:playcommand("Flash"); MESSAGEMAN:Broadcast("Particles", { Player = params.Player }); end; end;
			FlashCommand=cmd(stoptweening;diffusealpha,1;sleep,0.1;linear,0.3;diffusealpha,0);
			PrevModMessageCommand=function(self,params) if params.GameMode == "Infinity" then self:playcommand("Flash"); MESSAGEMAN:Broadcast("Particles", { Player = PLAYER_1 }); end; end;
			NextModMessageCommand=function(self,params) if params.GameMode == "Infinity" then self:playcommand("Flash"); MESSAGEMAN:Broadcast("Particles", { Player = PLAYER_1 }); end; end;
		};
	};]]	
};


t[#t+1] = Def.ActorFrame{
	Def.ActorFrame{
		LoadActor("readyUSB")..{
			InitCommand=cmd(vertalign,bottom;y,1.5;x,159;blend,Blend.Add;zoomx,-1;diffuseshift;effectcolor1,1,1,1,1;effectcolor2,1,1,1,0.66;effectperiod,3);
		};		
		LoadFont("INFINITY/Shruti Normal")..{
			Text="";
			InitCommand=cmd(horizalign,left;x,102;zoom,0.45;y,-16;strokecolor,0,0,0,0.75;settext,"XSANITY";shadowlength,1;;maxwidth,280;uppercase,false);
			ProfileMessageCommand=function(self,params)
				if params.Player == PLAYER_2 then
					self:settext(string.upper(PROFILEMAN:GetLocalProfileFromIndex(params.Index):GetDisplayName()));
				end;
			end;
		};
	};		
	--[[Def.ActorFrame{				
		LoadActor("playerjoined")..{
			InitCommand=cmd(vertalign,bottom;;x,165;blend,Blend.Add;diffusealpha,0);
			ProfileMessageCommand=function(self,params) if params.Player == PLAYER_2 then self:playcommand("Flash"); MESSAGEMAN:Broadcast("Particles", { Player = params.Player }); end; end;
			FlashCommand=cmd(stoptweening;diffusealpha,1;sleep,0.1;linear,0.3;diffusealpha,0);
			PrevModMessageCommand=function(self,params) if params.GameMode == "Infinity" then self:playcommand("Flash"); MESSAGEMAN:Broadcast("Particles", { Player = PLAYER_2 }); end; end;
			NextModMessageCommand=function(self,params) if params.GameMode == "Infinity" then self:playcommand("Flash"); MESSAGEMAN:Broadcast("Particles", { Player = PLAYER_2 }); end; end;
		};	
	};]]
};



-- t[#t+1] = LoadActor("exp bubble")..{
	-- InitCommand=cmd(y,-50;diffusealpha,0;zoom,0.8);
	-- OffCommand=cmd(stoptweening;linear,0.2;diffusealpha,0);
	-- PopupCommand=cmd(decelerate,0.3;y,-78.5;diffusealpha,1;sleep,4.3;accelerate,0.3;y,-50;diffusealpha,0);
	-- OnCommand=function(self) if GAMESTATE:GetMasterPlayerNumber() == PLAYER_1 then self:x(-170); elseif GAMESTATE:GetMasterPlayerNumber() == PLAYER_2 then self:x(170); end; end;
	-- ExpMessageCommand=function(self, params)
		-- self:stoptweening();
		-- self:playcommand("Popup");
	-- end;
-- };

-- t[#t+1] = LoadFont("INFINITY/Shruti Normal")..{
	-- InitCommand=cmd(diffuse,1,0.925,0,0;y,-50;zoom,0.51;strokecolor,0.075,0.05,0,1);
	-- OffCommand=cmd(stoptweening;linear,0.2;diffusealpha,0);
	-- PopupCommand=cmd(decelerate,0.3;y,-80.5;diffusealpha,1;glow,1,1,0.6,0.33;linear,0.15;glow,1,1,0.6,1;linear,0.15;glow,1,1,0.6,0;sleep,4;accelerate,0.3;y,-50;diffusealpha,0);
	-- OnCommand=function(self) if GAMESTATE:GetMasterPlayerNumber() == PLAYER_1 then self:x(-170); elseif GAMESTATE:GetMasterPlayerNumber() == PLAYER_2 then self:x(170); end; end;
	-- ExpMessageCommand=function(self, params)
		-- self:settext("+"..params.Prize.." EXP");
		-- self:stoptweening();
		-- self:playcommand("Popup");
	-- end;
-- };

-- t[#t+1] = LoadFont("INFINITY/Shruti Metal")..{
	-- InitCommand=cmd(diffusealpha,0;y,-52;zoom,0.5;strokecolor,0,0,0,0.75);
	-- OffCommand=cmd(stoptweening;linear,0.2;diffusealpha,0);
	-- PopupCommand=cmd(decelerate,0.3;diffusealpha,1;glow,1,1,1,0;linear,0.15;glow,1,1,1,1;linear,0.15;glow,1,1,1,0);
	-- ZoneMessageCommand=function(self,params)
		-- self:settext('Unlocked '..params.Prize);
		-- self:playcommand("Popup");
	-- end;
-- };













--for particle=1,60 do
--[[t[#t+1] = LoadActor("particle")..{
	-- InitCommand=cmd(diffuse,0.4,0.8,1,0;zoom,math.random(1,50)/100;rotationz,math.random(0,360);blend,Blend.Add);
	ParticlesMessageCommand=function(self,params) 
		if params.Player == PLAYER_1 then 
			self:finishtweening():xy(math.random(-180,-140),0); 
		elseif params.Player == PLAYER_2 then 
			self:finishtweening():xy(math.random(140,180),0);
		end;
		self:diffuse(0.4,0.8,1,0):zoom(math.random(1,50)/100):rotationz(math.random(0,360)):blend(Blend.Add);
		self:playcommand("Animate"); 
	end;
	AnimateCommand=cmd(stoptweening;diffusealpha,0;sleep,0.05;diffusealpha,1;decelerate,math.random(3,12)/7.5;addx,math.random(-120,120);addy,math.random(-250,10);rotationz,math.random(-900,900);diffusealpha,0);
	FadeOutCommand=cmd(accelerate,0.1;;diffusealpha,0);


};

end
		
-- t[#t+1] = LoadActor(THEME:GetPathS("","INFINITY/playerjoined"))..{
	-- PlayerJoinedMessageCommand=cmd(play)
-- };]]
	
	
return t