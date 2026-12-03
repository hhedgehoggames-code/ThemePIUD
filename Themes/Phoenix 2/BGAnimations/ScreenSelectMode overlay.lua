
local _ap = 1;
local _by = false;
local _ao = false;
local _bp = false;
local _cx = false;
local _bo;
local _bm;
local _cr;
local _cs = 0;
local _bx = 0;
local _bw = 0;
local _i = 0.07;
local _n = 0.32;
local _x = rawget(_G, "ThemeSafeCall");
if type(_x) ~= "function" then
_x = function(fn)
if type(fn) == "function" then
pcall(fn);
end;
end;
end;
local _dd = 0;
local function _bz()
local _cf = rawget(_G, "os");
if _cf and type(_cf.clock) == "function" then
return _cf.clock();
end;
return _dd;
end;
local function _cd(_cv)
if _cv == nil then
return "";
end;
return string.lower(tostring(_cv));
end;
local function _be(event)
local _bu = {};
local _cy = {};
local function _y(_cv)
if _cv == nil or _cv == "" then
return;
end;
_cv = tostring(_cv);
if not _cy[_cv] then
_cy[_cv] = true;
_bu[#_bu + 1] = _cv;
end;
end;
if event and event.button then
_y(event.button);
end;
if event and event.GameButton ~= nil then
local _cg, _cv = pcall(function()
return ToEnumShortString(event.GameButton);
end);
if _cg and type(_cv) == "string" and _cv ~= "" then
_y(_cv);
end;
end;
if event and event.DeviceInput and event.DeviceInput.button then
_y(tostring(event.DeviceInput.button));
end;
return _bu;
end;
local function _aw(event)
if not event or not event.DeviceInput or not event.DeviceInput.button then
return nil;
end;
local _ax = string.lower(tostring(event.DeviceInput.button));
if string.find(_ax, "mouse", 1, true) then
return "mouse";
end;
if _ax == "devicebutton_left" then
return "left";
end;
if _ax == "devicebutton_right" then
return "right";
end;
if _ax == "devicebutton_enter"
or _ax == "devicebutton_return"
or _ax == "devicebutton_space"
or _ax == "devicebutton_keypad enter"
or string.find(_ax, "enter", 1, true)
then
return "start";
end;
if _ax == "devicebutton_escape" then
return "back";
end;
return nil;
end;
local function _bv(event, names)
local _bu = _be(event);
if #_bu == 0 then
return false;
end;
for _, k in ipairs(_bu) do
local _cc = _cd(k);
for _, _ca in ipairs(names) do
if _cc == _cd(_ca) or k == _ca then
return true;
end;
end;
end;
return false;
end;
local _j = {
"MenuLeft",
"MenuButtonLeft",
"DownLeft",
"Left",
"UpLeft"
};
local _m = {
"MenuRight",
"MenuButtonRight",
"DownRight",
"Right",
"UpRight"
};
local _w = {
"Start",
"Center",
"MenuStart",
"Enter",
"Select"
};
local _a = {
"Back",
"MenuButtonBack",
"Escape"
};

local _k = {
"PlatPglow",
"PlatSelect",
"PlatStart",
"PlatCenterGlow",
"PlatBn",
"PlatPressCenter",
};

local _l = {
"PlatBase",
"PlatPglow",
"PlatSelect",
"PlatStart",
"PlatCenterGlow",
"PlatBn",
"PlatPressCenter",
};
local function _bl(_cl)
if not _cl then
return;
end;
for i = 1, #_l do
local _ak = _cl:GetChild(_l[i]);
if _ak ~= nil then
pcall(function()
_ak:finishtweening();
end);
pcall(function()
_ak:playcommand("Off");
end);
end;
end;
_cl:visible(false);
end;

local _u = 546;
local _t = 650;
local _r = 80;
local _s = 100;
local _q = 448;
local _p = 280;
local _v = 1.5;
local _o = 20;
local _f = 1;
local function _db(iw, ih)
local _bt = iw or _u;
local _bn = ih or _t;
if _bt <= 0 then
_bt = _u;
end;
if _bn <= 0 then
_bn = _t;
end;
return math.min(
_q / _bt,
_p / _bn
) * _v;
end;
local function _da(_ac)
local _do = _db(
_u,
_t
);
if _ac and _ac.GetZoom then
local _af = _ac:GetZoom();
if _af and _af > 0 then
_do = _af;
end;
end;
return _do;
end;
local function _dc(_aq)
local _ac = _aq and _aq.GetChild and _aq:GetChild("BannerBg") or nil;
local _do = _da(_ac);
return (
_u
- 2 * _r
) * _do;
end;


local function _aa()
local _bb = (_ap == 2);
pcall(function()
PREFSMAN:SetPreference("EventMode", _bb);
end);
end;
local function _bh()
if _by then
return;
end;
_by = true;
if SCREENMAN and SCREENMAN.SetNewScreen then
SCREENMAN:SetNewScreen("ScreenRandomWall");
end;
end;
local function _bk()
if _by then
return;
end;
_by = true;
SCREENMAN:SetNewScreen("ScreenTitleMenu");
end;
local function _cp(soundName)
_x(function()
if not soundName
or soundName == ""
or not SOUND
or not SOUND.PlayOnce
then
return;
end;
local _ck = THEME:GetPathS("", soundName);
if _ck and _ck ~= "" then
SOUND:PlayOnce(_ck);
end;
end);
end;
local function _cm()
_cp("SM_MODE_MOVE");
end;
local function _co()
_cp("SM_MODE_SELECT");
end;
local function _cn()
_cp("SM_MODE_OUT");
end;
local function _z()
_cx = false;
if _by then
return;
end;
_aa();
_bh();
end;
local function _ct(root)
_ao = false;
_bl(
root:GetChild("PressCenterPlate")
);
_cr(root);
end;

local function _ay(root)
if _by or _bp or _ao then
return;
end;
_ao = true;
_bx = _bz();
_co();

local _cl = root:GetChild("PressCenterPlate");
if _cl then
pcall(function()
_cl:finishtweening();
end);
_cl:visible(true);
pcall(function()
_cl:diffusealpha(1);
end);
_cl:playcommand("RestartPlatLoops");
end;
local _cz = root:GetChild("Selector");
if not _cz then
return;
end;
local _ag = _cz:GetChild("Col1");
local _ah = _cz:GetChild("Col2");
if _ap == 1 then
_ag:playcommand("ConfirmSelectGlow");
_ah:playcommand("Dim");
else
_ah:playcommand("ConfirmSelectGlow");
_ag:playcommand("Dim");
end;
end;

local _h = 0.58;
local _g = 720;
local function _az(root)
if _by or _bp or not _ao then
return;
end;
_bp = true;
_cx = true;
_bl(
root:GetChild("PressCenterPlate")
);
_cn();
local _cz = root:GetChild("Selector");
local _aq = _cz
and _cz:GetChild(_ap == 1 and "Col1" or "Col2")
or nil;
local _cj = _cz
and _cz:GetChild(_ap == 1 and "Col2" or "Col1")
or nil;
local _au = _cz
and _cz:GetChild("Cursor")
or nil;
local _aj = SCREEN_CENTER_Y - 10;
if _aq and _aq.linear then
if _cj then
_cj:visible(false);
end;
if _au then
_au:visible(false);
end;
local _al = _aq:GetChild("ChanGlow");
if _al and _al.playcommand then
pcall(function()
_al:playcommand("Off");
end);
end;
_aq:finishtweening();
_aq:rotationy(0);
_aq:zoom(1);
pcall(function()
_aq:draworder(24);
end);
local _df =
_ap == 1
and (SCREEN_CENTER_X - 260)
or (SCREEN_CENTER_X + 260);
_aq:xy(_df, _aj);
local _de =
_ap == 1
and -_g
or _g;
_aq:linear(_h)
:xy(SCREEN_CENTER_X, _aj)
:rotationy(_de)
:zoom(1.1);
root:sleep(_h)
:queuecommand("ConfirmFadeToWall");
return;
end;
local _at =
_cz
and _cz:GetChild(_ap == 1 and "Col1" or "Col2")
or nil;
local _bd =
_at
and _at:GetChild("ChanGlow")
or nil;
if _bd and _bd.playcommand then
pcall(function()
_bd:playcommand("Off");
end);
end;
local _bc = root:GetChild("TransitionFade");
if _bc then
_bc:visible(true);
_bc:finishtweening();
_bc:diffusealpha(0);
_bc:linear(0.5);
_bc:diffusealpha(1);
_bc:queuecommand("GoNext");
if root and root.queuecommand then
root:queuecommand("ArmWallFallback");
end;
else
_cx = false;
_z();
end;
end;
local function _ci()
if _by then
return;
end;
_ap = 1;
_aa();
_bh();
end;




_cr = function(root)
local _ar =
root:GetChild("Selector"):GetChild("Col1");
local _as =
root:GetChild("Selector"):GetChild("Col2");
local _au =
root:GetChild("Selector"):GetChild("Cursor");
local _dl = SCREEN_CENTER_X - 260;
local _dm = SCREEN_CENTER_X + 260;
local _dn = SCREEN_CENTER_Y + 218;
if _ap == 1 then
_ar:playcommand("Highlight");
_as:playcommand("Dim");
_au:stoptweening();
_au:linear(0.08);
_au:x(_dl);
_au:y(_dn);
else
_ar:playcommand("Dim");
_as:playcommand("Highlight");
_au:stoptweening();
_au:linear(0.08);
_au:x(_dm);
_au:y(_dn);
end;
end;



local _b = 0.62;
local _d = 0.78;
local _e = 1;
local _c = 2.15;
local function _an(_bf)
if not _bf then
return;
end;
local _ab = _bf:GetChild("ChanGlowBase");
local _cv = _bf:GetChild("ChanGlowShift");
if _ab then
_ab:finishtweening();
end;
if _cv then
_cv:stopeffect();
_cv:finishtweening();
end;
_bf:finishtweening();
end;
local function _am(_bf, confirmStep)
if not _bf then
return;
end;
local _ab = _bf:GetChild("ChanGlowBase");
local _cv = _bf:GetChild("ChanGlowShift");
local _bq =
confirmStep
and 0.2
or 0.1;
if _ab then
_ab:finishtweening();
_ab:diffuse(1, 1, 1);
_ab:diffusealpha(0);
_ab:sleep(_bq)
:linear(0.5)
:diffusealpha(_b);
end;
if _cv then
_cv:finishtweening();
_cv:stopeffect();
_cv:diffuse(1, 1, 1);
_cv:diffusealpha(0);
_cv:sleep(_bq)
:linear(0.5)
:diffusealpha(_d)
:queuecommand("StartShiftGlow");
end;
end;



local function _ae(root)
return function(event)
if _by or not event then
return;
end;
if _bp then
return;
end;
local _cu = _aw(event);
if _cu == "mouse" then
return;
end;
local _ba = event.type;
local _br =
(_ba == nil or _ba == "InputEventType_FirstPress");
local _bs =
(_ba == "InputEventType_Repeat");
if not _br and not _bs then
return;
end;
local _ai = nil;
if _cu == "left"
or _bv(event, _j)
then
_ai = "left";
elseif _cu == "right"
or _bv(event, _m)
then
_ai = "right";
elseif _cu == "start"
or _bv(event, _w)
then
_ai = "start";
elseif _cu == "back"
or _bv(event, _a)
then
_ai = "back";
end;
if not _ai then
return;
end;

if _bs then
if _ai == "left" or _ai == "right" then
local _ce = _bz();
if _ce - _bw < _i then
return;
end;
_bw = _ce;
elseif _ai == "start" then
if not _ao then
return;
end;
if _bz() - _bx
< _n
then
return;
end;
else
return;
end;
elseif not _br then
return;
end;
local function _bg()
local _cq = _ap;
if _ao then
_ct(root);
end;
if _cq ~= 1 then
_cm();
end;
_ap = 1;
_cr(root);
_aa();
end;
local function _bi()
local _cq = _ap;
if _ao then
_ct(root);
end;
if _cq ~= 2 then
_cm();
end;
_ap = 2;
_cr(root);
_aa();
end;
local function _bj()
if _ao then
_az(root);
else
_ay(root);
end;
end;
if _ai == "left" then
_bg();
return;
end;
if _ai == "right" then
_bi();
return;
end;
if _ai == "start" then
_bj();
return;
end;
if _ai == "back" then
if _ao then
_ct(root);
return;
end;
_bk();
return;
end;
end;
end;
local function _cw(scr)
if not scr or not scr.GetName then
return false;
end;
local _cg, _ca = pcall(function()
return scr:GetName();
end);
if not _cg or not _ca then
return false;
end;
_ca = tostring(_ca);
return string.find(
_ca,
"SelectMode",
1,
true
) ~= nil;
end;
local function _dk()
if _bm
and _bo
and _bm.RemoveInputCallback
then
pcall(function()
_bm:RemoveInputCallback(_bo);
end);
end;
_bm = nil;
_bo = nil;
end;



local _dg = Def.ActorFrame {
Name = "ScreenSelectModeRoot";
InitCommand = function(self)
self:visible(true);
if type(self.SetUpdateFunction) == "function" then
self:SetUpdateFunction(function(_, dt)
_dd =
_dd
+ (tonumber(dt) or 0);
end);
end;
end;
OnCommand = function(self)
_cs = 0;
self:sleep(0.08)
:queuecommand("RegisterSelectModeInput");
_cr(self);
_aa();
end;
RegisterSelectModeInputCommand = function(self)
_cs =
_cs + 1;
local _dj =
SCREENMAN
and SCREENMAN.GetTopScreen
and SCREENMAN:GetTopScreen()
or nil;
local _cb =
_dj
and _cw(_dj);
local _ch =
_dj
and (
_cb
or _cs >= 35
);
if not _ch then
if _cs < 100 then
self:sleep(0.03)
:queuecommand("RegisterSelectModeInput");
end;
return;
end;
if not _dj then
return;
end;
_dk();
_bm = _dj;
_bo = _ae(self);
if _bm.AddInputCallback then
pcall(function()
_bm:AddInputCallback(_bo);
end);
end;
end;
OffCommand = function(self)
_dk();
end;
LossOfLifeMessageCommand = function(self)
_ci();
end;
MenuTimerLostMessageCommand = function(self)
_ci();
end;
ConfirmFadeToWallCommand = function(self)
local _bc =
self:GetChild("TransitionFade");
_cx = true;
if _bc then
_bc:visible(true);
_bc:finishtweening();
_bc:diffusealpha(0);
_bc:linear(0.5);
_bc:diffusealpha(1);
_bc:queuecommand("GoNext");
self:queuecommand("ArmWallFallback");
else
_cx = false;
_z();
end;
end;
ArmWallFallbackCommand = function(self)
self:sleep(0.75)
:queuecommand("WallFallbackCheck");
end;
WallFallbackCheckCommand = function(self)
if _by
or not _cx
or not _bp
then
return;
end;
_z();
end;



LoadActor(
THEME:GetPathG("", "commonBackground/Green2.mp4")
) .. {
Name = "BackdropVideo";
InitCommand = cmd(
Center;
zoomto,
SCREEN_WIDTH,
SCREEN_HEIGHT
);
};
LoadActor(
THEME:GetPathG("","commonBackground/back3")
)..{
OnCommand=cmd(zoom,0.8;x,SCREEN_CENTER_X;y,SCREEN_CENTER_Y;diffusealpha,1);
};	


Def.Sound {
Name = "BGM";
OnCommand = cmd(
queuecommand,
"Lot"
);
LotCommand = function(self)
SOUND:PlayMusicPart(
THEME:GetPathS("", "SM_MODE_BGM"),
0,
14,
0,
0,
true,
false,
false
);
end;
};



Def.ActorFrame {
Name = "Selector";
InitCommand = cmd(draworder, 4);

LoadFont("Phoenix2") .. {
Name = "ScreenTitle";
Text = THEME:GetString(
"ScreenSelectMode",
"Title"
);
InitCommand = function(self)
self:xy(
SCREEN_CENTER_X,
SCREEN_CENTER_Y - 250
);
self:horizalign("center");
self:zoom(1);
pcall(function()
self:skewx(-0.12);
end);
self:maxwidth(900 / 0.55);
self:shadowlength(2);
self:diffuse(
color("#2dff52")
);
self:glowshift();
self:effectcolor1(
color("#E8FFFF")
);
self:effectcolor2(
color("#00C8E8")
);
self:effectperiod(1.2);
end;
};



Def.ActorFrame {
Name = "Col1";
InitCommand = cmd(
xy,
SCREEN_CENTER_X - 260,
SCREEN_CENTER_Y - 10
);
HighlightCommand = function(self)
local _bf =
self:GetChild("ChanGlow");
local _ac =
self:GetChild("BannerBg");
if _bf
and _ac
and _ac.GetZoom
then
_bf:zoom(
_ac:GetZoom()
* _f
);
end;
if _bf then
_bf:finishtweening();
_an(_bf);
_bf:visible(true);
_am(_bf, false);
end;
self:GetChild("Title")
:stoptweening()
:stopeffect()
:diffuse(
color("#7cf9ff")
);
self:GetChild("Desc")
:stoptweening()
:diffuse(
color("#d0f8ff")
);
end;
DimCommand = function(self)
local _bf =
self:GetChild("ChanGlow");
if _bf then
_an(_bf);
_bf:visible(false);
end;
self:GetChild("Title")
:stoptweening()
:stopeffect()
:diffuse(
color("#557799")
);
self:GetChild("Desc")
:stoptweening()
:diffuse(
color("#556677")
);
end;
ConfirmSelectGlowCommand = function(self)
local _bf =
self:GetChild("ChanGlow");
local _ac =
self:GetChild("BannerBg");
if _bf
and _ac
and _ac.GetZoom
then
_bf:zoom(
_ac:GetZoom()
* _f
);
end;
if _bf then
_bf:finishtweening();
_an(_bf);
_bf:visible(true);
_am(_bf, true);
end;
local _di =
self:GetChild("Title");
local _av =
self:GetChild("Desc");
_di:stoptweening();
_di:stopeffect();
_di:diffuse(
color("#e8ffff")
);
_di:glowshift();
_di:effectperiod(0.35);
_di:effectcolor1(
color("#ffffff")
);
_di:effectcolor2(
color("#44ffff")
);
_di:shadowlength(4);
_av:stoptweening();
_av:diffuse(
color("#f0ffff")
);
end;

Def.ActorFrame {
Name = "ChanGlow";
InitCommand = function(self)
self:xy(
0,
_o
);
self:visible(false);
self:draworder(-3);
end;
OffCommand = function(self)
_an(self);
self:visible(false);
end;
LoadActor(
THEME:GetPathG(
"",
"ScreenSelectMusic/artifacts/normalglow"
)
) .. {
Name = "ChanGlowBase";
InitCommand = function(self)
self:diffuse(1, 1, 1);
self:diffusealpha(0);
end;
OffCommand = function(self)
self:finishtweening();
end;
};
LoadActor(
THEME:GetPathG(
"",
"ScreenSelectMusic/artifacts/normalglow"
)
) .. {
Name = "ChanGlowShift";
InitCommand = function(self)
self:zoomz(1);
self:zoomy(
_e
);
self:diffuse(1, 1, 1);
self:diffusealpha(0);
self:draworder(1);
end;
StartShiftGlowCommand = function(self)
self:stopeffect();
self:diffuseshift();
self:effectcolor1(
color("#FFFFFFFF")
);
self:effectcolor2(
color("#FFFFFF00")
);
self:effectperiod(
_c
);
end;
OffCommand = function(self)
self:stopeffect();
self:finishtweening();
end;
};
};

LoadActor(
THEME:GetPathG("", "Normalmode")
) .. {
Name = "BannerBg";
InitCommand = function(self)
self:xy(
0,
_o
);
local _do =
_db(
_u,
_t
);
pcall(function()
local _dh =
self:GetTexture();
if _dh
and _dh:GetImageWidth() > 0
and _dh:GetImageHeight() > 0
then
_do =
_db(
_dh:GetImageWidth(),
_dh:GetImageHeight()
);
end;
end);
self:zoom(_do);
end;
};
};



Def.ActorFrame {
Name = "Col2";
InitCommand = cmd(
xy,
SCREEN_CENTER_X + 260,
SCREEN_CENTER_Y - 10
);
HighlightCommand = function(self)
local _bf =
self:GetChild("ChanGlow");
local _ac =
self:GetChild("BannerBg");
if _bf
and _ac
and _ac.GetZoom
then
_bf:zoom(
_ac:GetZoom()
* _f
);
end;
if _bf then
_bf:finishtweening();
_an(_bf);
_bf:visible(true);
_am(_bf, false);
end;
self:GetChild("Title")
:stoptweening()
:stopeffect()
:diffuse(
color("#ff7aab")
);
self:GetChild("Desc")
:stoptweening()
:diffuse(
color("#ffe0e8")
);
end;
DimCommand = function(self)
local _bf =
self:GetChild("ChanGlow");
if _bf then
_an(_bf);
_bf:visible(false);
end;
self:GetChild("Title")
:stoptweening()
:stopeffect()
:diffuse(
color("#775566")
);
self:GetChild("Desc")
:stoptweening()
:diffuse(
color("#665560")
);
end;
ConfirmSelectGlowCommand = function(self)
local _bf =
self:GetChild("ChanGlow");
local _ac =
self:GetChild("BannerBg");
if _bf
and _ac
and _ac.GetZoom
then
_bf:zoom(
_ac:GetZoom()
* _f
);
end;
if _bf then
_bf:finishtweening();
_an(_bf);
_bf:visible(true);
_am(_bf, true);
end;
local _di =
self:GetChild("Title");
local _av =
self:GetChild("Desc");
_di:stoptweening();
_di:stopeffect();
_di:diffuse(
color("#fff0f8")
);
_di:glowshift();
_di:effectperiod(0.35);
_di:effectcolor1(
color("#ffffff")
);
_di:effectcolor2(
color("#ff88dd")
);
_di:shadowlength(4);
_av:stoptweening();
_av:diffuse(
color("#ffeef8")
);
end;

Def.ActorFrame {
Name = "ChanGlow";
InitCommand = function(self)
self:xy(
0,
_o
);
self:visible(false);
self:draworder(-3);
end;
OffCommand = function(self)
_an(self);
self:visible(false);
end;
LoadActor(
THEME:GetPathG(
"",
"ScreenSelectMusic/artifacts/premiumglow"
)
) .. {
Name = "ChanGlowBase";
InitCommand = function(self)
self:diffuse(1, 1, 1);
self:diffusealpha(0);
end;
OffCommand = function(self)
self:finishtweening();
end;
};
LoadActor(
THEME:GetPathG(
"",
"ScreenSelectMusic/artifacts/premiumglow"
)
) .. {
Name = "ChanGlowShift";
InitCommand = function(self)
self:zoomz(0.6);
self:zoomy(
_e
);
self:diffuse(1, 1, 1);
self:diffusealpha(0);
self:draworder(1);
end;
StartShiftGlowCommand = function(self)
self:stopeffect();
self:diffuseshift();
self:effectcolor1(
color("#FFFFFFFF")
);
self:effectcolor2(
color("#FFFFFF00")
);
self:effectperiod(
_c
);
end;
OffCommand = function(self)
self:stopeffect();
self:finishtweening();
end;
};
};

LoadActor(
THEME:GetPathG("", "Premiummode")
) .. {
Name = "BannerBg";
InitCommand = function(self)
self:xy(
0,
_o
);
local _do =
_db(
_u,
_t
);
pcall(function()
local _dh =
self:GetTexture();
if _dh
and _dh:GetImageWidth() > 0
and _dh:GetImageHeight() > 0
then
_do =
_db(
_dh:GetImageWidth(),
_dh:GetImageHeight()
);
end;
end);
self:zoom(_do);
end;
};
};



LoadActor(
THEME:GetPathG("", "SelectMode_Arrow")
) .. {
Name = "Cursor";
InitCommand = function(self)
self:rotationz(0);
self:zoom(0.5);
self:diffuse(
color("#ffff00")
);
self:_bf(
color("#ffff00")
);
end;
};
};



LoadActor(
THEME:GetPathG("", "Selectmode/HG")
) .. {
Name = "HGGraphic";
InitCommand = function(self)
self:Center();
self:addy(-320);
self:zoom(0.7)
self:draworder(2);
end;
};
LoadActor(
THEME:GetPathG("", "ScreenSelectMusic/artifacts/select")
) .. {
Name = "HGGraphic";
InitCommand = function(self)
self:Center();
self:addy(-210);
self:zoom(0.9)
self:draworder(2);
end;
};



GetPlat() .. {
Name = "PressCenterPlate";
InitCommand = cmd(
visible,
false;
Center;
zoom,
1.4;
addy,
120;
draworder,
8
);
RestartPlatLoopsCommand = function(self)
local _ad =
self:GetChild("PlatBase");
if _ad
and _ad.finishtweening
then
pcall(function()
_ad:finishtweening();
end);
end;
for i = 1, #_k do
local _ak =
self:GetChild(
_k[i]
);
if _ak ~= nil
and type(_ak.playcommand) == "function"
then
pcall(function()
_ak:finishtweening();
_ak:playcommand("Loop");
end);
end;
end;
end;
};



Def.Quad {
Name = "TransitionFade";
InitCommand = function(self)
self:FullScreen();
self:diffuse(
color("0,0,0,1")
);
self:diffusealpha(0);
self:visible(false);
self:draworder(50);
end;
GoNextCommand = function(self)
_z();
end;
};
};



_dg[#_dg+1] = Def.ActorFrame {
LoadActor("profile/default") .. {
OnCommand = function(self)
self:zoom(1.15);
self:x(-100);
end;
};
};
return _dg;
