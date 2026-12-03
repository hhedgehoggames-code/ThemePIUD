local arrLocalized = {
	["CONNECTED"] 					= 		"Cliente de ayuda conectado";
	["DISCONECTED"] 				= 		"Cliente de ayuda desconectado";
	["ENABLESONGREQUESTS"] 			= 		"Solicitud de canciones activado";
	["DISABLESONGREQUESTS"] 		= 		"Solicitud de canciones desactivado";
	["ENABLEATTACKREQUESTS"] 		= 		"Solicitud de attacks activado";
	["DISABLEATTACKREQUESTS"] 		= 		"Solicitud de attacks desactivado";

	["SONGREQUEST"] 				= 		" a solicitado la cancion ";
	["RANDOMATTACK"] 				= 		" te mandó un random attack";
	["CUSTOMATTACK"] 				= 		" te mandó el attack ";


	["EN-CONNECTED"] 				= 		"Client helper connected";
	["EN-DISCONECTED"] 				= 		"Client helper disconnected";
	["EN-ENABLESONGREQUESTS"] 		= 		"Song requests enabled";
	["EN-DISABLESONGREQUESTS"]		= 		"Song requests disabled";
	["EN-ENABLEATTACKREQUESTS"] 	= 		"Attacks requests enabled";
	["EN-DISABLEATTACKREQUESTS"]	= 		"Attacks requests disabled";

	["EN-SONGREQUEST"] 				= 		" has requested the song ";
	["EN-RANDOMATTACK"] 			= 		" sent a random attack";
	["EN-CUSTOMATTACK"] 			= 		" sent the attack ";
}

local function GetLangStr(String)
	if (arrLocalized[gLANG() .. String] ~= nil) then
		return arrLocalized[gLANG() .. String]
	else
		return arrLocalized["EN-" .. String]
	end
end;

local function Show(sText, sImage)
	SCREENMAN:Notify{
		text     = sText,
		image    = sImage,
		anchor   = "Bottom",
		sound = "none",
		override = true,
		key = "ssl",
		duration = 2.5,
		textsize = 12,
	};
end;

local t = Def.ActorFrame
{
	SSSLStablishedMessageCommand=function(self, params)
		if params.b == true then
			Show( GetLangStr("CONNECTED"), "success" );
		else
			Show( GetLangStr("DISCONECTED"), "error" );
		end;
	end;

	SSSLSongRequestMessageCommand=function(self, params)
		local bShowAllScreens = PREFSMAN:GetPreference('SongListenerGlobal');

		if (bShowAllScreens) then
			if SCREENMAN:GetTopScreen() then
				local current_screen = SCREENMAN:GetTopScreen():GetName();
				local name = string.lower(current_screen);
				if (name == "screengameplay" or name == "screenselectmusic" or name == "screenevaluation" or name == "screenstagebreak") then
					Show( params.u .. GetLangStr("SONGREQUEST") .. params.s );
				end;
			end;
		else

			if SCREENMAN:GetTopScreen() then
				local current_screen = SCREENMAN:GetTopScreen():GetName();
				if current_screen == "ScreenSelectMusic" then
					Show( params.u .. GetLangStr("SONGREQUEST") .. params.s );
				end;
			end;
		end;
	end;

	SSSLRandomAttackMessageCommand=function(self, params)
		Show( params.u .. GetLangStr("RANDOMATTACK"), "alert" );
	end;

	SSSLCustomAttackMessageCommand=function(self, params)
		Show( params.u .. GetLangStr("CUSTOMATTACK") .. params.a, "alert" );
	end;


	SSSLSongListenerMessageCommand=function(self, params)
		if params.b == true then
			Show( GetLangStr("ENABLESONGREQUESTS") );
		else
			Show( GetLangStr("DISABLESONGREQUESTS") );
		end;
	end;

	SSSLAttacksListenerMessageCommand=function(self, params)
		if params.b == true then
			Show( GetLangStr("ENABLEATTACKREQUESTS") );
		else
			Show( GetLangStr("DISABLEATTACKREQUESTS") );
		end;
	end;

};


return t;
