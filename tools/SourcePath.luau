local fs=require('@lune/fs')
local SourcePath={}
function SourcePath.Find(name)
 for _,directory in {'src/core/','src/'} do
  local path=directory..name
  if fs.isFile(path) then return path end
 end
end
return SourcePath
