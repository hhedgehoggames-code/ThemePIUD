-- Cada shader de la lista se convierte en un metodo del Actor.
--
--     Def.Sprite{
--         Texture = "banner.png",
--         InitCommand = function(self)
--             self:Center():shaderVignette( 1.0, 0.75 )
--         end,
--     }
--
-- Funciona en Sprite, Quad, BitmapText, cualquier Actor.
--
-- Los numeros van en el mismo orden en que estan escritos aqui abajo. Vignette
-- es { "strength", "radius" }, asi que el primero es strength y el segundo
-- radius. Si pasas nil, ese se queda como estaba.
--
-- Para saber que hace cada uno: Data/Shaders/Editor_ScreenShaders.txt
--
-- Cambiar un solo valor, sin repetir toda la llamada:
--
--     self:shaderUniform( "radius", 0.3 )
--
-- Quitarlo:
--
--     self:deletecurrentShader()
--
-- Los que tienen tex = true necesitan una imagen, y va primero:
--
--     self:shaderDisplace( "Graphics/noise.png", 0.05, 0, 1 )
--
-- Se puede llamar cada frame sin problema, no recompila nada.
--
-- Un aviso: los shaders redondos (BlackHole, ZoomPunch, Magnify, Bulge) se
-- deforman si el actor no ocupa toda la pantalla, porque calculan con el
-- tamano de la pantalla y no con el del actor.

local SHADERS =
{
	{ "CRT",                 { "curvature", "scanline", "aberration" } },
	{ "Wave",                { "amplitude", "frequency", "speed" } },
	{ "Scanlines",           { "count", "intensity" } },
	{ "Swirl",               { "strength", "radius" } },
	{ "Vignette",            { "strength", "radius" } },
	{ "HueShift",            { "amount", "speed" } },
	{ "Kaleidoscope",        { "sides", "speed" } },
	{ "Brightness",          { "Param" } },
	{ "Contrast",            { "Param" } },
	{ "Saturate",            { "Param" } },
	{ "ChromaticAberration", { "amount" } },
	{ "FilmGrain",           { "amount" } },
	{ "Glitch",              { "amount" } },
	{ "RadialBlur",          { "strength" } },
	{ "Sharpen",             { "amount" } },
	{ "VHS",                 { "amount" } },
	{ "ToneMapping",         { "exposure" } },
	{ "Fisheye",             { "strength" } },
	{ "Sobel",               { "thickness" } },
	{ "Halftone",            { "scale" } },
	{ "Pixelate",            { "size" } },
	{ "Posterize",           { "levels" } },
	{ "FastBlur",            { "radius" } },
	{ "Bloom",               { "threshold", "intensity", "radius" } },
	{ "BlurH",               { "radius" } },
	{ "BlurV",               { "radius" } },
	{ "BrightPass",          { "threshold" } },
	{ "Sphere",              { "radius", "refraction", "shade" } },
	{ "Mirror",              { "axis", "offset", "flip", "quad" } },
	{ "Grayscale",           {} },
	{ "Invert",              {} },
	{ "Sepia",               {} },
	{ "Passthrough",         {} },
	{ "SolidTest",           {} },
	{ "Unpremultiply",       {} },
	{ "Cel",                 {} },
	{ "Colorize",            { "ParamR", "ParamG", "ParamB" } },
	{ "DirectionalBlur",     { "amount", "angle" } },
	{ "Globe",               { "radius", "spin", "tilt", "zoom", "shade" } },
	{ "Replicate",           { "cols", "rows", "mirror", "zoom" } },
	{ "Ripple",              { "centerx", "centery", "radius", "width", "amplitude" } },
	{ "Shake",               { "amount", "speed", "roll", "seed" } },
	{ "Shatter",             { "pieces", "amount", "spread", "rotate", "gap" } },
	{ "SimpleDataMosh",      { "blocksize", "amount", "speed", "seed", "smear" } },
	{ "Transform",           { "offsetx", "offsety", "zoom", "angle", "wrap" } },
	{ "Tunnel",              { "depth", "speed", "twist", "tiles", "fade" } },
	{ "Wipe",                { "pos", "angle", "width", "push", "glow" } },
	{ "ShockWave",           { "progress", "width", "strength", "glow", "erase" } },
	{ "GlitchBurst",         { "progress", "blocks", "split", "slice", "seed" } },
	{ "ShardOut",            { "progress", "pieces", "spin", "gravity", "spread" } },
	{ "BlackHole",           { "centerx", "centery", "radius", "swirl", "pull" } },
	{ "Bulge",               { "centerx", "centery", "radius", "height", "feather" } },
	{ "Magnify",             { "centerx", "centery", "radius", "magnification", "feather" } },
	{ "RoughenEdges",        { "amount", "scale", "roughness", "evolution", "tint" } },
	{ "PixelSort",           { "threshold", "angle", "smear", "softness", "invert" } },
	{ "HeatHaze",            { "amount", "scale", "speed", "rise", "falloff" } },
	{ "ZoomPunch",           { "punch", "radial", "chroma", "centerx", "centery" } },
	{ "Squash",              { "zoomx", "zoomy", "pivotx", "pivoty", "wrap" } },
	{ "RGBShift",            { "amount", "angle", "spread", "falloff", "smear" } },
	{ "Strobe",              { "rate", "duty", "mode", "phase", "strength" } },
	{ "Overlay",             {}, tex = true, method = "Overlay" },
	{ "Screen",              {}, tex = true, method = "ScreenBlend" },
	{ "Color burn",          {}, tex = true, method = "ColorBurn" },
	{ "Color dodge",         {}, tex = true, method = "ColorDodge" },
	{ "Hard mix",            {}, tex = true, method = "HardMix" },
	{ "Vivid light",         {}, tex = true, method = "VividLight" },
	{ "Displace",            { "amount", "speed", "scale" }, tex = true },
	{ "BloomCombine",        { "intensity" }, tex = true },
}

local current = setmetatable( {}, { __mode = "k" } )

local function bind( act, sName )
	if current[act] == sName then
		return true
	end
	act:SetShader( sName )
	if not act:HasShader() then
		current[act] = nil
		Warn( "shader: could not compile \"" .. sName .. "\"" )
		return false
	end
	current[act] = sName
	return true
end

function Actor:currentShader()
	return current[self]
end

function Actor:deletecurrentShader()
	current[self] = nil
	self:ClearShaderTexture()
	self:ClearShader()
	return self
end

function Actor:shaderTexture( sPath )
	if sPath == nil or sPath == "" then
		self:ClearShaderTexture()
	else
		self:SetShaderTexture( sPath )
	end
	return self
end

function Actor:shaderUniform( sName, a, b, c, d )
	self:SetShaderUniform( sName, a, b, c, d )
	return self
end

function Actor:shaderCustom( sFragPath, sVertPath )
	current[self] = nil
	self:SetShaderFiles( sVertPath or "", sFragPath )
	if not self:HasShader() then
		Warn( "shaderCustom: could not compile \"" .. sFragPath .. "\"" )
	else
		current[self] = sFragPath
	end
	return self
end

for _, def in ipairs(SHADERS) do
	local sName = def[1]
	local params = def[2]
	local sMethod = "shader" .. (def.method or sName)

	if def.tex then
		Actor[sMethod] = function( self, sTexture, a, b, c, d )
			if not bind( self, sName ) then
				return self
			end
			if sTexture ~= nil then
				self:SetShaderTexture( sTexture )
			end
			local args = { a, b, c, d }
			for i = 1, #params do
				if args[i] ~= nil then
					self:SetShaderUniform( params[i], args[i] )
				end
			end
			return self
		end
	elseif def.vec then
		local sUniform = params[1]
		Actor[sMethod] = function( self, a, b, c, d )
			if not bind( self, sName ) then
				return self
			end
			if a ~= nil then
				self:SetShaderUniform( sUniform, a, b, c, d )
			end
			return self
		end
	else
		Actor[sMethod] = function( self, a, b, c, d, e )
			if not bind( self, sName ) then
				return self
			end
			local args = { a, b, c, d, e }
			for i = 1, #params do
				if args[i] ~= nil then
					self:SetShaderUniform( params[i], args[i] )
				end
			end
			return self
		end
	end
end
