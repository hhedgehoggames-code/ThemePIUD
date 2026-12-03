local t = Def.ActorFrame{};
--Survival Mode
if GAMESTATE:GetSurvivalChannel() then

	t.OnCommand=function(self)
		self:sleep(3):queuecommand("ShowSurvival");
	end;

	t.ShowSurvivalCommand=function(self)
		local level = GAMESTATE:GetSurvivalLevel();
		local plays = GAMESTATE:GetCountSurvivalGames();
		local es = (gLANG() == "ES-");

		if (plays > 2) then
			SCREENMAN:Notify{
				text = es and ("Llevas jugando "..plays.." canciones seguidas.")
				          or ("You have played "..plays.." songs in a row."),
				anchor = "BottomRight",
				image    = "pulse",
				textsize = 12,
				duration = 7,
			};
		end;

		if GAMESTATE:GetSurvivalBoolNextLevel() then
			local sText;
			if (level == 24) then
				sText = es and "¡Sigue así!" or "Keep it up!";
			else
				sText = es and "¡Lo hiciste! La dificultad aumentará."
				           or "You did it!. Difficulty increased.";
			end;

			SCREENMAN:Notify{
				text     = sText,
				textsize = 14,
				image    = "success",
				sound    = "none",
				anchor   = "Top",
				duration = 5,
			};
		else
			SCREENMAN:Notify{
				text = es and "¡No lo has conseguido! La dificultad bajará."
				          or "You didn't pass the song. Difficulty decreased.",
				textsize = 14,
				image    = "error",
				--sound    = "error",
				anchor   = "Top",
				duration = 5,
			};
		end;
	end;

end;

return t;
