local t = Def.ActorFrame{};
--Survival Mode

if GAMESTATE:GetSurvivalChannel() then
	t.InitCommand=function(self)
		self:sleep(1):queuecommand("ShowSurvival");
	end;

	t.ShowSurvivalCommand=function(self)
		local player = GAMESTATE:GetMasterPlayerNumber();
		local SurvivorLevel = GAMESTATE:GetCurrentSteps(player):GetMeter();
		local GradeGoal = SurvivalGradeToText( GAMESTATE:GetExpectedSurvivalGrade() );
			
		SCREENMAN:Notify{
			text     = GetSurvivalTextGamePlay( SurvivorLevel, GradeGoal ),
			anchor   = "Bottom",
			image    = "pulse",
			sound	 = "none",
			textsize = 12,
			duration = 3,
			title 	 = "Survival",
			titlesize = 13,
		};
	end;
end;

return t;
