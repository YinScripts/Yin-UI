import ctypes
from pathlib import Path
source=Path("github_images.lua").read_text()
test="local make=(function()\n"+source+"\nend)()\n"+r'''
local disk, calls={},0
function isfile(p) return disk[p]~=nil end
function readfile(p) return assert(disk[p]) end
function writefile(p,v) assert(not p:match("%.url$"), "Delta rechaza extensión url"); disk[p]=v end
function isfolder() return true end
function makefolder() end
function getcustomasset(p) assert(disk[p]); return "asset:"..p end
local bytes=string.char(137).."PNG\r\n"..string.char(26).."\n".."12345678"
local resolver=make(function(req)
 calls=calls+1
 return {StatusCode=200,Body=bytes}
end)
local url="https://raw.githubusercontent.com/user/repo/main/picture.png"
local first=assert(resolver(url))
assert(first:match("^asset:") and calls==1)
local second=assert(resolver(url))
assert(second==first and calls==1, "la segunda lectura usa caché")
assert(resolver("https://bad.example/user/repo/main/picture.png")==nil and calls==1)
assert(resolver("https://raw.githubusercontent.com/user/repo/main/script.lua")==nil and calls==1)
local jpg="https://raw.githubusercontent.com/user/repo/main/photo.jpg"
assert(resolver(jpg)==nil and calls==2, "rechazar formato incorrecto")
for path in pairs(disk) do if path:match("%.png$") then disk[path]="bad" end end
assert(resolver(url) and calls==3, "reparar caché dañada")
print("OK: imagen, caché, validación de enlace, formato y reparación")
'''
lib=ctypes.CDLL("liblua5.4.so.0");lib.luaL_newstate.restype=ctypes.c_void_p
lib.luaL_openlibs.argtypes=[ctypes.c_void_p]
lib.luaL_loadstring.argtypes=[ctypes.c_void_p,ctypes.c_char_p];lib.luaL_loadstring.restype=ctypes.c_int
lib.lua_pcallk.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p];lib.lua_pcallk.restype=ctypes.c_int
lib.lua_tolstring.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_void_p];lib.lua_tolstring.restype=ctypes.c_char_p
st=lib.luaL_newstate();lib.luaL_openlibs(st)
rc=lib.luaL_loadstring(st,test.encode())
if rc==0:rc=lib.lua_pcallk(st,0,0,0,0,None)
if rc:raise SystemExit(lib.lua_tolstring(st,-1,None).decode())
