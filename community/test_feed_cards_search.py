import ctypes
from pathlib import Path
pre=Path('test_client.py').read_text().split("test=r'''",1)[1].split("'''",1)[0].split('local sent={}',1)[0]
pre=pre.replace('function methods:GetPropertyChangedSignal() return {Connect=function() end} end', '''function methods:GetPropertyChangedSignal(key)
 self.signals=self.signals or {}; local obj=self
 return {Connect=function(_,fn) obj.signals[key]=obj.signals[key] or {};table.insert(obj.signals[key],fn) end}
end
function methods:fire(key) for _,fn in ipairs((self.signals or {})[key] or {}) do fn() end end''')
pre=pre.replace('UDim2={new=function() return {} end,fromOffset=function() return {} end}', 'UDim2={new=function(a,b,c,d) return {a,b,c,d} end,fromOffset=function(a,b) return {0,a,0,b} end}')
src=Path('client.lua').read_text()
test=pre+'\nlocal attach=(function()\n'+src+'\nend)()\n'+r'''
local requests={}
local posts={{title="Hola",description="Solo texto",author="Alma",authorId="123",image="",category="other",data={}},
 {title="Paisaje",description="Azul",author="Nico",authorId="456",image="999",category="other",data={}}}
local http={JSONDecode=function()return {posts=posts}end}
game={GetService=function(_,s)if s=="Players" then return {LocalPlayer={Name="U",UserId=1}}end return http end}
local page=Instance.new("Frame");page.Parent=Instance.new("Frame");page.Visible=true
attach({CreateTab=function()return {Page=page}end},{apiUrl="https://test",request=function(r)requests[#requests+1]=r;return {StatusCode=200,Body="ok"}end})
local function named(name) local r={};for _,o in ipairs(all) do if o.Name==name and not o.dead then r[#r+1]=o end end;return r end
local cards=named("CommunityPost");local images=named("PostImage");local avatars=named("AuthorAvatar");local authors=named("AuthorName")
assert(#cards==2 and cards[1].AutomaticSize==Enum.AutomaticSize.Y and cards[2].AutomaticSize==Enum.AutomaticSize.Y)
assert(#named("PostActions")==0, "las publicaciones de texto no muestran botones innecesarios")
local descriptions=named("PostDescription");assert(descriptions[1].Size[2]==0 and descriptions[1].AutomaticSize==Enum.AutomaticSize.Y)
assert(#images==1 and images[1].Image=="rbxassetid://999")
assert(#avatars==2 and avatars[1].Image:find("id=123",1,true) and authors[1].Text=="@Alma")
local search=named("CommunitySearch")[1];search.Text="nico";search:fire("Text")
assert(cards[1].Visible==false and cards[2].Visible==true)
search.Text="TEXTO";search:fire("Text");assert(cards[1].Visible and not cards[2].Visible)
search.Text="";search:fire("Text");assert(cards[1].Visible and cards[2].Visible)
assert(named("CommunityRefresh")[1].Parent==named("CommunityToolbar")[1])
print("OK: tarjetas con y sin imagen, avatar y búsqueda por texto y autor")
'''
lib=ctypes.CDLL('liblua5.4.so.0');lib.luaL_newstate.restype=ctypes.c_void_p
lib.luaL_openlibs.argtypes=[ctypes.c_void_p];lib.luaL_loadstring.argtypes=[ctypes.c_void_p,ctypes.c_char_p];lib.luaL_loadstring.restype=ctypes.c_int
lib.lua_pcallk.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p];lib.lua_pcallk.restype=ctypes.c_int
lib.lua_tolstring.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_void_p];lib.lua_tolstring.restype=ctypes.c_char_p
s=lib.luaL_newstate();lib.luaL_openlibs(s);rc=lib.luaL_loadstring(s,test.encode())
if rc==0:rc=lib.lua_pcallk(s,0,0,0,0,None)
if rc:raise SystemExit(lib.lua_tolstring(s,-1,None).decode())
