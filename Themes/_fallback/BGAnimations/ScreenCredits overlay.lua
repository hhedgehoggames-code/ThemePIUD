local niceBlue = color("#88DDFF")
local plainWhite = color("#FFFFFF")
local goldText = color("#FFCC55")
local dimGrey = color("#AAB6C2")

local teamLines = {
	{ text= "XSANITY ITS A FORK OF STEPMANIA 5 WITH A LOT OF FEATURES", c= goldText, zoom= 0.55, h= 14 },
	{ text= "", h= 5 },
	{ text= "", h= 5 },
	{ text= "", h= 5 },
	{ text= "XSanity Team", c= niceBlue, zoom= 0.68, h= 18 },
	{ text= "Throo", c= plainWhite, zoom= 0.52, h= 15 },
	{ text= "Phantom", c= plainWhite, zoom= 0.52, h= 15 },
	{ text= "Juan Ochoa ( JNC )", c= plainWhite, zoom= 0.52, h= 15 },
	{ text= "Arkadt", c= plainWhite, zoom= 0.52, h= 15 },
	{ text= "", h= 5 },
	{ text= "", h= 5 },
	{ text= "Special Thanks (XSanity contributors)", c= niceBlue, zoom= 0.6, h= 17 },
	{ text= "          ", h= 5 },
	{ text= "Legacy (Simfiles, Feedback & Testing)", c= plainWhite, zoom= 0.42 },
	{ text= "Sanita (Role-playing)", c= plainWhite, zoom= 0.42 },
	{ text= "SofiaXY (Simfiles, Feedback & Testing)", c= plainWhite, zoom= 0.42 },
	{ text= "Yuukae (Feedback & Testing)", c= plainWhite, zoom= 0.42 },
	{ text= "Shadow1521 (Feedback, Graphics & Testing)", c= plainWhite, zoom= 0.42 },
	{ text= "Myra (Feedback & Testing)", c= plainWhite, zoom= 0.42 },
	{ text= "Hans (General Support)", c= plainWhite, zoom= 0.42 },
	{ text= "LogosPump (Graphics & Testing)", c= plainWhite, zoom= 0.42 },
	{ text= "CYO Style (Sounds & Testing)", c= plainWhite, zoom= 0.42 },
	{ text= "BOSS_PIUVN (ZhaoYun, The Newbees, Dr Box, Feedback & Testing)", c= plainWhite, zoom= 0.42 },
	{ text= "Osvixx (Testing)", c= plainWhite, zoom= 0.42 },
	{ text= "Xmax (Big Feedback)", c= plainWhite, zoom= 0.42 },
	{ text= "Val (Simfiles, Graphics & Testing)", c= plainWhite, zoom= 0.42 },
	{ text= "Rave it Out Team (Feedback & Testing)", c= plainWhite, zoom= 0.42 },
	{ text= "Gyo Design (Graphics & Testing)", c= plainWhite, zoom= 0.42 },
	{ text= "EUNHU (Feedback & Testing)", c= plainWhite, zoom= 0.42 },
	{ text= "happyf33tz (Feedback & Testing)", c= plainWhite, zoom= 0.42 },
	{ text= "Yaminekross (Graphics & Testing)", c= plainWhite, zoom= 0.42 },
	{ text= "J INTRMNS (Feedback)", c= plainWhite, zoom= 0.42 },
	{ text= "Xenesis Velasco (Simfiles)", c= plainWhite, zoom= 0.42 },
	{ text= "Stepmaker Neto (Simfiles & Testing)", c= plainWhite, zoom= 0.42 },
	{ text= "shiawesepat (Simfiles)", c= plainWhite, zoom= 0.42 },
	{ text= "OverCross Teamwork (Feedback & Simfiles)", c= plainWhite, zoom= 0.42 },
	{ text= "Neox (Simfiles & Testing)", c= plainWhite, zoom= 0.42 },
	{ text= "Nirvash (Feedback, Simfiles & File Resources)", c= plainWhite, zoom= 0.42 },
	{ text= "NRGeek (File Resources)", c= plainWhite, zoom= 0.42 },
	{ text= "mjsilver (Sanita Concept Creator & Graphics)", c= plainWhite, zoom= 0.42 },
	{ text= "Azurii-nya (Sanita Concept Creator & Graphics)", c= plainWhite, zoom= 0.42 },
	{ text= "Dreamss (Sanita Concept Creator & Graphics)", c= plainWhite, zoom= 0.42 },
	{ text= "Obywatel X (Music Resources)", c= plainWhite, zoom= 0.42 },
	{ text= "Z Glebi Umyslu (File Resources)", c= plainWhite, zoom= 0.42 },
	{ text= "Nonsens (Graphics & Testing)", c= plainWhite, zoom= 0.42 },
	{ text= "Litho (Feedback & Testing)", c= plainWhite, zoom= 0.42 },
	{ text= "Xuma (Feedback & Testing)", c= plainWhite, zoom= 0.42 },
}

local leftX = SCREEN_LEFT + 140
local rightX = SCREEN_RIGHT - 240
local topY = SCREEN_CENTER_Y - 190
local textSize = 0.62

local function lineSpace(ln)
	if ln.text == "" then return textSize * 9 end
	return textSize * 25
end

local splitIndex = #teamLines + 1
for i, line in ipairs(teamLines) do
	if line.text:find("          ", 1, true) then splitIndex = i break end
end

local leftSide = Def.ActorFrame{
	InitCommand= function(self) self:xy(leftX, topY) end,
}
local staticH = 0
for i = 1, splitIndex - 1 do
	local ln = teamLines[i]
	local yy = staticH
	leftSide[#leftSide+1] = Def.BitmapText{
		Font= "Common Normal",
		Text= ln.text,
		InitCommand= function(self)
			self:horizalign(left):y(yy):zoom(textSize):shadowcolor(color("0,0,0,1")):shadowlength(2)
			self:diffuse(ln.c or plainWhite):strokecolor(color("#000000"))
		end,
	}
	staticH = staticH + lineSpace(ln)
end

local scrollRowH = textSize * 25
local scrollTop = topY + staticH - 4
local scrollBottom = SCREEN_BOTTOM - 20
local scrollItems = (scrollBottom - scrollTop) / scrollRowH
local scrollHalf = scrollItems / 2
local scrollFade = 1

local thanksRoll = Def.ActorScroller{
	InitCommand= function(self)
		self:xy(leftX, (scrollTop + scrollBottom) / 2)
		self:SetLoop(true):SetNumItemsToDraw(scrollItems):SetSecondsPerItem(1.5)
	end,
	OnCommand= function(self) self:ScrollThroughAllItems():SetPauseCountdownSeconds(3) end,
	TransformFunction= function(self, offset, itemIndex, numItems)
		self:y(scrollRowH * offset)
		self:diffusealpha(clamp(scale(scrollHalf - math.abs(offset), 0, scrollFade, 0, 1), 0, 1)):zoom(textSize)
	end,
}
do
	local scrollLines = {}
	for i = splitIndex, #teamLines do scrollLines[#scrollLines+1] = teamLines[i] end
	
	for i, line in ipairs(scrollLines) do
		local ln = line
		thanksRoll[#thanksRoll+1] = Def.BitmapText{
			Font= "Common Normal",
			Text= ln.text,
			InitCommand= function(self)
				self:horizalign(left):shadowcolor(color("0,0,0,1")):shadowlength(2)
				self:diffuse(ln.c or plainWhite):strokecolor(color("#000000"))
			end,
		}
	end
end

local normalLine = cmd(zoom,0.5;diffuse,dimGrey;strokecolor,color("#000000"))
local headerLine = cmd(zoom,0.58;diffuse,niceBlue;strokecolor,color("#000000"))
local rowHeight = 16

local smRoll = Def.ActorScroller{
	SecondsPerItem = 0.8;
	NumItemsToDraw = 40;
	TransformFunction = function( self, offset, itemIndex, numItems)
		self:y(rowHeight*offset)
	end;
	OnCommand = cmd(scrollwithpadding,4,15);
}

for section in ivalues(StepManiaCredits.Get()) do
	StepManiaCredits.AddLineToScroller(smRoll, section.name, headerLine)
	for name in ivalues(section) do
		StepManiaCredits.AddLineToScroller(smRoll, name, normalLine)
	end
	StepManiaCredits.AddLineToScroller(smRoll)
	StepManiaCredits.AddLineToScroller(smRoll)
end

smRoll.BeginCommand = function(self)
	SCREENMAN:GetTopScreen():PostScreenMessage( 'SM_MenuTimer', (smRoll.SecondsPerItem * (#smRoll + 4) + 10) );
end;

local screenW = SCREEN_WIDTH

local space = Def.ActorFrame{}

space[#space+1] = Def.Quad{
	InitCommand= function(self)
		self:xy(SCREEN_CENTER_X, SCREEN_CENTER_Y):zoomto(screenW, SCREEN_HEIGHT)
		self:diffusetopedge(color("#04010E")):diffusebottomedge(color("#150027"))
	end,
}

local function auroraStrip(rgb, height, topAlpha, sway, speed)
	local f = Def.ActorFrame{
		OnCommand= function(self) self:queuecommand("S1") end,
		S1Command= function(self) self:linear(speed):addx(sway):queuecommand("S2") end,
		S2Command= function(self) self:linear(speed):addx(-sway):queuecommand("S1") end,
	}
	local rows = 8
	for i = 1, rows do
		local t  = (i - 1) / (rows - 1)
		local yy = SCREEN_BOTTOM - t * height
		local a  = topAlpha * (1 - t)
		f[#f+1] = Def.Quad{ InitCommand= function(self)
			self:xy(SCREEN_CENTER_X, yy):zoomto(screenW*1.2, height/rows + 2):blend("BlendMode_Add"):diffuse(color(rgb..","..a)) end }
	end
	return f
end

space[#space+1] = auroraStrip("0.15,0.9,0.7", 90, 0.10,  30, 14)
space[#space+1] = auroraStrip("0.7,0.2,0.9", 70, 0.07, -24, 18)

local tailLen = screenW * 0.55
local function makeComet(waitMin, waitMax)
	local f = Def.ActorFrame{
		OnCommand= function(self) self:queuecommand("Wait") end,
		WaitCommand= function(self)
			self:finishtweening():visible(false)
			self:sleep(scale(math.random(), 0, 1, waitMin, waitMax)):queuecommand("Go")
		end,
		GoCommand= function(self)
			self:visible(true)
			local dir = (math.random() < 0.5) and 1 or -1
			local sy = scale(math.random(), 0, 1, SCREEN_TOP + 30, SCREEN_CENTER_Y)
			local ey = sy + scale(math.random(), 0, 1, 40, 120)
			local sx = (dir == 1) and (SCREEN_LEFT - 80)  or (SCREEN_RIGHT + 80)
			local ex = (dir == 1) and (SCREEN_RIGHT + 80) or (SCREEN_LEFT - 80)
			local dur = scale(math.random(), 0, 1, 2.6, 3.8)
			self:diffusealpha(1):xy(sx, sy):rotationz(math.deg(math.atan2(ey - sy, ex - sx)))
			self:linear(dur):xy(ex, ey)
			self:queuecommand("Wait")
		end,
	}
	f[#f+1] = Def.Quad{ InitCommand= function(self)
		self:x(-tailLen/2):zoomto(tailLen, 4):blend("BlendMode_Add")
		self:diffuserightedge(color("0.8,0.9,1.0,0.9")):diffuseleftedge(color("0.8,0.9,1.0,0")) end }
	f[#f+1] = Def.Quad{ InitCommand= function(self)
		self:zoomto(20, 20):rotationz(45):blend("BlendMode_Add"):diffuse(color("0.7,0.85,1.0,0.45")) end }
	f[#f+1] = Def.Quad{ InitCommand= function(self)
		self:zoomto(8, 8):rotationz(45):blend("BlendMode_Add"):diffuse(color("1,1,1,1")) end }
	return f
end

space[#space+1] = makeComet(10.0, 22.0)

for i = 1, 40 do
	space[#space+1] = Def.Quad{
		InitCommand= function(self)
			self:xy(scale(math.random(),0,1,SCREEN_LEFT,SCREEN_RIGHT),
			        scale(math.random(),0,1,SCREEN_TOP,SCREEN_BOTTOM))
			self:zoomto(1, 1):diffuse(color("1,1,1,"..scale(math.random(),0,1,0.05,0.18)))
			self:queuecommand("Float")
		end,
		FloatCommand= function(self)
			self:linear(scale(math.random(),0,1,6,12)):addy(-(SCREEN_HEIGHT+20))
			self:queuecommand("Reset")
		end,
		ResetCommand= function(self)
			self:y(SCREEN_BOTTOM + 10):x(scale(math.random(),0,1,SCREEN_LEFT,SCREEN_RIGHT))
			self:queuecommand("Float")
		end,
	}
end

local starColors = { "1,1,1", "0.6,0.9,1", "1,0.7,0.95", "1,0.85,0.5" }
local function starField(howMany, sizeMin, sizeMax, dimMin, dimMax, swayX, swayY, speed, colored)
	local f = Def.ActorFrame{
		OnCommand= function(self) self:queuecommand("D1") end,
		D1Command= function(self) self:linear(speed):addx(swayX):addy(swayY):queuecommand("D2") end,
		D2Command= function(self) self:linear(speed):addx(-swayX):addy(-swayY):queuecommand("D1") end,
	}
	for i = 1, howMany do
		local sx	= scale(math.random(), 0, 1, SCREEN_LEFT - 20, SCREEN_RIGHT + 20)
		local sy	= scale(math.random(), 0, 1, SCREEN_TOP - 20, SCREEN_BOTTOM + 20)
		local ss	= scale(math.random(), 0, 1, sizeMin, sizeMax)
		local blink = scale(math.random(), 0, 1, 1.4, 3.8)
		local bright = scale(math.random(), 0, 1, dimMin, dimMax)
		local col = colored and starColors[math.random(#starColors)] or "1,1,1"
		f[#f+1] = Def.Quad{
			InitCommand= function(self) self:xy(sx, sy):zoomto(ss, ss) end,
			OnCommand= function(self)
				self:diffuseshift():effectcolor1(color(col..","..(bright*0.15))):effectcolor2(color(col..","..bright)):effectperiod(blink)
			end,
		}
	end
	return f
end

space[#space+1] = starField(45, 0.8, 1.4, 0.25, 0.6, 6,  3,  16, false)
space[#space+1] = starField(35, 1.2, 2.0, 0.4,  0.8, 12, 6,  11, false)
space[#space+1] = starField(22, 1.8, 2.8, 0.6,  1.0, 20, 10, 8,  true)

local function shootingStar(waitMin, waitMax)
	return Def.Quad{
		InitCommand= function(self)
			self:blend("BlendMode_Add"):zoomto(1, 2.5)
			self:diffuserightedge(color("0.85,0.95,1.0,1")):diffuseleftedge(color("0.85,0.95,1.0,0"))
			self:queuecommand("Wait")
		end,
		WaitCommand= function(self)
			self:finishtweening():zoomx(0)
			self:sleep(scale(math.random(), 0, 1, waitMin, waitMax)):queuecommand("Shoot")
		end,
		ShootCommand= function(self)
			local dir	= (math.random() < 0.5) and 1 or -1
			local startx = scale(math.random(), 0, 1, SCREEN_CENTER_X - screenW*0.5*dir, SCREEN_CENTER_X)
			local starty = scale(math.random(), 0, 1, SCREEN_TOP - 10, SCREEN_CENTER_Y - 30)
			local rad	= math.rad(scale(math.random(), 0, 1, 22, 40))
			local len	= screenW * 0.95
			local dx 	= math.cos(rad) * len * dir
			local dy 	= math.sin(rad) * len
			local dur	= scale(math.random(), 0, 1, 0.5, 0.85)
			self:finishtweening()
			self:xy(startx, starty):rotationz(math.deg(math.atan2(dy, dx))):zoomx(0)
			self:linear(0.10):zoomx(100)
			self:linear(dur):addx(dx):addy(dy)
			self:linear(0.12):zoomx(0)
			self:queuecommand("Wait")
		end,
	}
end

space[#space+1] = shootingStar(1.0, 10.0)
space[#space+1] = shootingStar(2.0, 11.0)
space[#space+1] = shootingStar(5.0, 14.0)

local function sparkle(waitMin, waitMax)
	local f = Def.ActorFrame{
		OnCommand= function(self) self:queuecommand("Wait") end,
		WaitCommand= function(self)
			self:finishtweening():visible(false)
			self:sleep(scale(math.random(), 0, 1, waitMin, waitMax)):queuecommand("Flash")
		end,
		FlashCommand= function(self)
			self:visible(true)
			self:xy(scale(math.random(), 0, 1, SCREEN_LEFT + 30, SCREEN_RIGHT - 30),
					scale(math.random(), 0, 1, SCREEN_TOP + 30, SCREEN_BOTTOM - 30))
			self:rotationz(math.random() * 90):zoom(0)
			self:linear(0.16):zoom(1)
			self:linear(0.34):zoom(0)
			self:queuecommand("Wait")
		end,
	}
	f[#f+1] = Def.Quad{ InitCommand= function(self) self:zoomto(26, 2):blend("BlendMode_Add"):diffuse(color("1,1,1,0.9")) end }
	f[#f+1] = Def.Quad{ InitCommand= function(self) self:zoomto(2, 26):blend("BlendMode_Add"):diffuse(color("1,1,1,0.9")) end }
	return f
end

space[#space+1] = sparkle(2.0, 6.0)
space[#space+1] = sparkle(4.0, 9.0)

local function bigFlash(waitMin, waitMax)
	local f = Def.ActorFrame{
		OnCommand= function(self) self:queuecommand("Wait") end,
		WaitCommand= function(self)
			self:sleep(scale(math.random(), 0, 1, waitMin, waitMax)):queuecommand("Boom")
		end,
		BoomCommand= function(self)
			self:xy(scale(math.random(), 0, 1, SCREEN_LEFT + 50, SCREEN_RIGHT - 50),
					scale(math.random(), 0, 1, SCREEN_TOP + 50, SCREEN_BOTTOM - 50))
			self:playcommand("Flash")
			self:sleep(1.5):queuecommand("Wait")
		end,
	}
	f[#f+1] = Def.Quad{
		InitCommand= function(self) self:zoomto(160, 160):rotationz(45):blend("BlendMode_Add"):diffuse(color("0.6,0.8,1.0,1")):diffusealpha(0) end,
		FlashCommand= function(self)
			self:finishtweening():zoom(0.05):diffusealpha(0.85)
			self:linear(0.9):zoom(1):diffusealpha(0)
		end,
	}
	f[#f+1] = Def.Quad{
		InitCommand= function(self) self:zoomto(14, 14):rotationz(45):blend("BlendMode_Add"):diffuse(color("1,1,1,1")):diffusealpha(0) end,
		FlashCommand= function(self)
			self:finishtweening():zoom(0):diffusealpha(1)
			self:linear(0.12):zoom(1.6)
			self:linear(0.5):zoom(0):diffusealpha(0)
		end,
	}
	return f
end

space[#space+1] = bigFlash(8.0, 20.0)

local function starShape(dots)
	local f = Def.ActorFrame{
		InitCommand= function(self) self:diffusealpha(0) end,
		OnCommand= function(self) self:sleep(math.random() * 5):queuecommand("In") end,
		InCommand= function(self) self:linear(2):diffusealpha(0.3):sleep(3.5):queuecommand("Out") end,
		OutCommand= function(self)
			self:linear(2):diffusealpha(0)
			self:sleep(scale(math.random(), 0, 1, 4, 9)):queuecommand("In")
		end,
	}
	for i = 1, #dots - 1 do
		local a, b = dots[i], dots[i+1]
		local dx, dy = b[1]-a[1], b[2]-a[2]
		local len = math.sqrt(dx*dx + dy*dy)
		f[#f+1] = Def.Quad{ InitCommand= function(self)
			self:xy((a[1]+b[1])/2, (a[2]+b[2])/2):rotationz(math.deg(math.atan2(dy, dx)))
			self:zoomto(len, 1):blend("BlendMode_Add"):diffuse(color("0.6,0.85,1.0,0.45")) end }
	end
	for _, p in ipairs(dots) do
		f[#f+1] = Def.Quad{ InitCommand= function(self)
			self:xy(p[1], p[2]):zoomto(2.6, 2.6):blend("BlendMode_Add"):diffuse(color("1,1,1,0.9")) end }
	end
	return f
end

local function randomShape()
	local n		= math.random(3, 6)
	local spread = scale(math.random(), 0, 1, 35, 70)
	local pts	= { {0, 0} }
	local x, y	= 0, 0
	for i = 2, n do
		local ang = math.random() * 2 * math.pi
		local d   = scale(math.random(), 0, 1, spread*0.5, spread)
		x = x + math.cos(ang) * d
		y = y + math.sin(ang) * d
		pts[i] = {x, y}
	end
	local ax = scale(math.random(), 0, 1, SCREEN_LEFT + 70, SCREEN_RIGHT - 70)
	local ay = scale(math.random(), 0, 1, SCREEN_TOP + 60, SCREEN_BOTTOM - 60)
	for _, p in ipairs(pts) do p[1] = p[1] + ax; p[2] = p[2] + ay end
	return starShape(pts)
end

for i = 1, 4 do
	space[#space+1] = randomShape()
end

space[#space+1] = Def.Quad{ InitCommand= function(self)
	self:xy(SCREEN_CENTER_X, SCREEN_TOP):vertalign(top):zoomto(screenW, 90)
	self:diffusetopedge(color("0,0,0,0.7")):diffusebottomedge(color("0,0,0,0")) end }
space[#space+1] = Def.Quad{ InitCommand= function(self)
	self:xy(SCREEN_CENTER_X, SCREEN_BOTTOM):vertalign(bottom):zoomto(screenW, 90)
	self:diffusebottomedge(color("0,0,0,0.7")):diffusetopedge(color("0,0,0,0")) end }
space[#space+1] = Def.Quad{ InitCommand= function(self)
	self:xy(SCREEN_LEFT, SCREEN_CENTER_Y):horizalign(left):zoomto(120, SCREEN_HEIGHT)
	self:diffuseleftedge(color("0,0,0,0.7")):diffuserightedge(color("0,0,0,0")) end }
space[#space+1] = Def.Quad{ InitCommand= function(self)
	self:xy(SCREEN_RIGHT, SCREEN_CENTER_Y):horizalign(right):zoomto(120, SCREEN_HEIGHT)
	self:diffuserightedge(color("0,0,0,0.7")):diffuseleftedge(color("0,0,0,0")) end }

return Def.ActorFrame{
	space,
	Def.Sprite{
		Texture= THEME:GetPathG("", "PIU LOGO"),
		InitCommand= function(self)
			self:xy(SCREEN_CENTER_X, SCREEN_TOP + 75):zoom(0.75)
		end,
	},
	leftSide,
	thanksRoll,
	Def.BitmapText{
		Font= "Common Normal",
		Text= "STEPMANIA CREDITS",
		InitCommand= function(self)
			self:xy(rightX, topY - 14):zoom(0.7):diffuse(goldText):strokecolor(color("#000000"))
		end,
	},
	smRoll..{
		InitCommand= function(self) self:xy(rightX, SCREEN_CENTER_Y + 150) end,
	},
};
