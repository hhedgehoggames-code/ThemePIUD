local t = Def.ActorFrame
{
	CoopAPromptMessageCommand=function(self, params)

		local number = params.p;
		local printed_text = "Coop Assist Mode disabled";
		if number > 0 then
			printed_text = "Coop Assist Mode for Player " .. number .. " Noteskin";
		end;

		MESSAGEMAN:Broadcast("PopupMessage", {Text = printed_text} );
	end;

	ScreenChangedMessageCommand=function(self)

		if SCREENMAN:GetTopScreen() then
			local current_screen = SCREENMAN:GetTopScreen():GetName();
			if current_screen == "ScreenGameplay" then
				local cur_assist = GAMESTATE:GetCoopAssist()
				if cur_assist > 0 then
					MESSAGEMAN:Broadcast("CoopAPrompt", {p = cur_assist} );
				end;
			end;
		end;

	end;


	PopupMessageMessageCommand=function(self, params)

		SCREENMAN:Notify{
			text     = params.Text,
			anchor   = "Top",
			image    = "pulse",
			duration = 2,
			textsize = 13,
			override = true,
			key = "coopassist",
		};
	end;
};


return t;
