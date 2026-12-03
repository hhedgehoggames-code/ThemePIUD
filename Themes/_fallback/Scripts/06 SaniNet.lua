local saninetTextMisc = {

	["en-room-create"] = "Create Room";
	["en-room-join-room"] = "Join Room";
	["en-room-join-public-room"] = "Join Public Room";
	["en-room-leave-room"] = "Leave Room";
	["en-login-text"] = "Enter your 4 digits pin";
	["en-login-exit"] = "PRESS F12 TO CANCEL AND GO BACK";
	["en-login-success"] = "Login success";
	["en-login-failed"] = "Login failed";
	["en-login-footer-no-user"] = "SELECT YOUR PROFILE\n AND PRESS F12 TO LOG IN";
	["en-login-footer-connected"] = "Connected as: ";

	["es-room-create"] = "Crear Sala";
	["es-room-join-room"] = "Unirse a una sala";
	["es-room-join-public-room"] = "Unirse a sala publica";
	["es-room-leave-room"] = "Salir de la sala";

	["es-login-text"] = "Ingresa tu pin de 4 digitos";
	["es-login-exit"] = "Presiona F12 para cancelar y cerrar la ventana";
	["es-login-success"] = "Inicio de sesión exitoso";
	["es-login-failed"] = "Error al iniciar sesión";
	["es-login-footer-no-user"] = "SELECCIONA TU PERFIL Y PRESIONA\n F12 PARA INICIAR SESION";
	["es-login-footer-connected"] = "Conectado como: ";

	["pt-room-create"] = "Criar sala";
	["pt-room-join-room"] = "Entrar em uma sala";
	["pt-room-join-public-room"] = "Entrar em sala pública";
	["pt-room-leave-room"] = "Sair da sala";
	["pt-login-text"] = "Digite seu PIN de 4 dígitos";
	["pt-login-exit"] = "Pressione F12 para cancelar e fechar a janela";
	["pt-login-success"] = "Login realizado com sucesso";
	["pt-login-failed"] = "Erro no login";
	["pt-login-footer-no-user"] = "SELECIONE SEU PERFIL\n E PRESSIONE F12 PARA FAZER LOGIN";
	["pt-login-footer-connected"] = "Logado como: ";

	["ko-room-create"] = "방 만들기";
	["ko-room-join-room"] = "방 참여하기";
	["ko-room-join-public-room"] = "공방 참여하기";
	["ko-room-leave-room"] = "방 나가기";
	["ko-login-text"] = "비밀번호 4자리를 입력하세요";
	["ko-login-exit"] = "F12키로 취소 후 뒤로가기";
	["ko-login-success"] = "로그인 성공";
	["ko-login-failed"] = "로그인 실패";
	["ko-login-footer-no-user"] = "프로필 선택 후 \n F12키로 로그인 하세요";
	["ko-login-footer-connected"] = " 님으로 접속되었습니다.";
}

function getSaninetTextLang(name)
	if saninetTextMisc[PREFSMAN:GetPreference('Language').."-"..name] == nil then
		return "-";
	else
		return saninetTextMisc[PREFSMAN:GetPreference('Language').."-"..name];
	end;
end;

function gradeTransformState(scorePlayer)
	if scorePlayer >= 995000 then
		return 0;
	elseif scorePlayer >= 990000 then
		return 1;
	elseif scorePlayer >= 985000 then
		return 2;
	elseif scorePlayer >= 980000 then
		return 3;
	elseif scorePlayer >= 975000 then
		return 4;
	elseif scorePlayer >= 970000 then
		return 5;
	elseif scorePlayer >= 960000 then
		return 6;
	elseif scorePlayer >= 950000 then
		return 7;
	elseif scorePlayer >= 925000 then
		return 8;
	elseif scorePlayer >= 900000 then
		return 9;
	elseif scorePlayer >= 825000 then
		return 10;
	elseif scorePlayer >= 750000 then
		return 11;
	elseif scorePlayer >= 650000 then
		return 12;
	elseif scorePlayer >= 550000 then
		return 13;
	elseif scorePlayer >= 450000 then
		return 14;
	end;
	return 15;
end;

function getZeroStringFromScore(score)
	local hsLengthMb = string.len(tostring(score));
	local backScoreMb = "";

	if (7-hsLengthMb) > 0 then
		for i=1,(7-hsLengthMb) do
			backScoreMb = backScoreMb.."0";
		end;
	end;
	return backScoreMb;
end;

function printInLogParamsData(title,params)
	Trace("=== "..title.." Param debug ===")
	if not params then Trace("(nil)"); return end
	for k, v in pairs(params) do
		Trace(string.format("param[%s] = %s", tostring(k), tostring(v)))
	end
end;

function defaultDifficultyListSkin()
	return "list";
end;

function getCustomOptionValuePlayer(player,option)
	if not PROFILEMAN:IsPersistentProfile(player) then
		return nil;
	end;

	local profile = PROFILEMAN:GetProfile(player);
	if profile == nil or profile.GetCustomOptionValue == nil then
		return nil;
	end;

	return profile:GetCustomOptionValue(option);
end;

function SaniNetHostSelectionState()
	local scr = SCREENMAN:GetTopScreen();
	if scr == nil or scr.GetSelectionState == nil then
		return nil;
	end;
	return scr:GetSelectionState();
end;

function SaniNetHostGoToNextScreen()
	local scr = SCREENMAN:GetTopScreen();
	if scr == nil or scr.StartTransitioningScreen == nil then
		return;
	end;
	scr:StartTransitioningScreen("SM_GoToNextScreen");
end;

SANINET_ASSET_DIR = SANINET_ASSET_DIR or "";

local saninetAssetCache = {};

function SaniNetAssetPath(sub, element, mask)
	local key = sub .. "|" .. element;
	local hit = saninetAssetCache[key];
	if hit ~= nil then
		return hit;
	end;

	local dir = "";
	local base = element;
	local head = string.match(element, "^(.*)/[^/]*$");
	if head ~= nil then
		dir = head .. "/";
		base = string.sub(element, #head + 2);
	end;

	local root = SANINET_ASSET_DIR .. "/" .. sub .. "/" .. dir;
	local list = FILEMAN:GetDirListing(root .. base .. (mask or "*"));
	local path = "";

	if list ~= nil and list[1] ~= nil then
		path = root .. list[1];
	end;

	if path == "" then
		if sub == "Fonts" then
			path = THEME:GetPathF("", element, true);
		else
			path = THEME:GetPathG("", element, true);
		end;
		if path == nil then
			path = "";
		end;
	end;

	if path == "" then
		Trace("SaniNet overlay: missing asset " .. sub .. "/" .. element);
	end;

	saninetAssetCache[key] = path;
	return path;
end;

function SaniNetGraphic(element)
	return SaniNetAssetPath("Graphics", element);
end;

function SaniNetFont(name)
	return Def.BitmapText {
		_Level = 2,
		File = SaniNetAssetPath("Fonts", name, "*.ini")
	};
end;

local saninetLegacyScore = nil;

function SaniNetLegacyInternalScore()
	if saninetLegacyScore == nil then
		saninetLegacyScore = false;
		if THEME:HasMetric("Common", "InternalScore") then
			saninetLegacyScore = string.lower(THEME:GetMetric("Common", "InternalScore")) == "legacy";
		end;
	end;
	return saninetLegacyScore;
end;
