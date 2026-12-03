local EXCLUDED  = { ["preview.png"] = true }
local VALID_EXT = { png = true, jpg = true, jpeg = true, gif = true, bmp = true }
local DEFAULT_COUNT = 9  -- SRW-WALL01 ... SRW-WALL10

-- Sprite de "loading" reutilizable
local function loadingSprites()
	return Def.ActorFrame {
		LoadActor(THEME:GetPathG("", "v2_loading_sprite")) .. {
			OnCommand=cmd(x,SCREEN_RIGHT-100;y,SCREEN_BOTTOM-40;zoom,0.62;cropright,1;sleep,0.1;decelerate,0.2;cropright,0);
		};

		LoadActor(THEME:GetPathG("", "v2_loading_sprite")) .. {
			OnCommand=cmd(x,SCREEN_RIGHT-100;y,SCREEN_BOTTOM-40;zoom,0.62;cropright,1;blend,"BlendMode_Add";sleep,0.6;queuecommand,"Ani");
			AniCommand=function(self)
				self:diffusealpha(0.1):decelerate(0.5):cropright(0);
			end;
			OffCommand=function(self)
				self:stoptweening():linear(1):diffusealpha(0);
			end;
		};
	};
end

local function defaultWall()
	local num = math.random(1, DEFAULT_COUNT);
	local name = string.format("SRW-WALL%02d", num);

	return Def.ActorFrame {
		LoadActor(THEME:GetPathG("", name)) .. {
			OnCommand=cmd(zoomto,SCREEN_WIDTH,SCREEN_HEIGHT;Center);
		};
		loadingSprites();
	};
end

-- Wallpaper a partir de una imagen concreta (mod elegido)
local function imageWall(fullPath)
	return Def.ActorFrame {
		LoadActor(fullPath) .. {
			OnCommand=cmd(zoomto,SCREEN_WIDTH,SCREEN_HEIGHT;Center);
		};
		loadingSprites();
	};
end

local function getWallpaper()
	local selected = getWallpaperModSelectedOption();

	-- Nada elegido -> por defecto
	if not selected or selected["name"] == "none" then
		return defaultWall();
	end;

	local data = getWallpaperModSelectedByName(selected["name"], selected["player"]);
	if not data or data["active"] == false then
		return defaultWall();
	end;

	-- Mod con Lua (protegido: si falla, usa el por defecto)
	if data["useLua"] then
		local ok, actor = pcall(function()
			return LoadActor(data["luaPath"])(data["basePath"]);
		end);
		if ok and actor then return actor; end;
		Warn("ScreenRandomWall: fallo al cargar el mod Lua, usando wallpaper por defecto");
		return defaultWall();
	end;

	-- Mod de imagenes: filtrar excluidos y extensiones invalidas
	local images = {};
	for _, file in ipairs(data["array_images"] or {}) do
		local lower = file:lower();
		local ext = lower:match("%.(%w+)$");
		if not EXCLUDED[lower] and ext and VALID_EXT[ext] then
			images[#images + 1] = file;
		end;
	end;

	-- Carpeta sin imagenes validas -> por defecto
	if #images == 0 then
		return defaultWall();
	end;

	return imageWall(data["basePath"] .. images[math.random(1, #images)]);
end;

return getWallpaper();