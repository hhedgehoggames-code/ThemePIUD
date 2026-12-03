local t = Def.ActorFrame {
	
	InitCommand=cmd(Center;diffusealpha,0);
	SurvivalMenuOpenMessageCommand=function(self)
		self:stoptweening():diffusealpha(0):linear(.2):diffusealpha(1);
	end;
	SurvivalMenuCloseMessageCommand=function(self)
		self:stoptweening():diffusealpha(1):linear(.2):diffusealpha(0);
	end;
	
	LoadActor("SSM-MENU") ..{ };
	
	LoadActor("SSM-RANK_TIERS 1x8") ..{ 
		InitCommand=cmd(zoom,.9;addy,15;animate,false;setstate,3);
		SurvivalMenuOpenMessageCommand=function(self, params)
			self:setstate( params.current );
		end;
		SurvivalGradeSwitchMessageCommand=function(self, params)
			self:setstate( params.current );
		end;
		
	};
	
};

return t;