local fs=require('@lune/fs')
local SourcePath={}
function SourcePath.Find(name)
 for _,directory in {'src/core/','src/'} do
  local path=directory..name
  if fs.isFile(path) then return path end
 end
end
-- A game's Config.lua only holds overrides of core/BaseConfig.lua; this joins them into one chunk.
function SourcePath.ConfigText()
 local game=fs.readFile('src/Config.lua')
 if not fs.isFile('src/core/BaseConfig.lua') then return game end
 return 'local BaseConfig=(function()\n'..fs.readFile('src/core/BaseConfig.lua')..'\nend)()\n'..game:gsub('require%(script%.Parent%.BaseConfig%)','BaseConfig')
end
return SourcePath
