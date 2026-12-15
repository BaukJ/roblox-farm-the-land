$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
. (Join-Path $root 'tools/ScriptLayout.ps1')
function Source($name) { Get-Content -Raw -Encoding UTF8 (Get-GameSourcePath "$name.lua") }
$bundle='local Color3={fromRGB=function(...)return {...}end,fromHSV=function(...)return {...}end};local typeof=type;local CFrame={new=function(x,y,z)return {X=x,Y=y,Z=z}end};local Vector3={zero={X=0,Y=0,Z=0}};local warn=function()end;local workspace={FindFirstChild=function() return nil end}'
$bundle+="`nlocal Config=(function()`n"+(Source 'Config')+"`nend)()`n"
$bundle+="local Rules=(function()`n"+((Source 'Rules') -replace 'local Config=require\(script.Parent.Config\)','')+"`nend)()`n"
$bundle+=(Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'XPProfileHarness.lua')).Split([string[]]@('local function run(Codec,Items)'),[StringSplitOptions]::None)[0]
$items=(Source 'BagItems') -replace 'local (Config|Rules)=require\([^\r\n]+\)\r?\n','' -replace 'local Http=game:GetService\("HttpService"\)',''
$bundle+="`nlocal Items=(function()`n"+$items+"`nend)()`n"
$bundle+="local function resetFactory(script,require,task)`n"+((Source 'ProgressReset') -replace 'local Config=require\([^\r\n]+\)\r?\n','')+"`nend`n"
$bundle+="local Tutorial=(function()`n"+(Source 'FarmTutorial')+"`nend)()`n"
$bundle+="local FarmCatalog=(function()`n"+(Source 'FarmCatalog')+"`nend)()`n"
$bundle+="local FarmRebirth=(function()`n"+(Source 'FarmRebirthRules')+"`nend)()`n"
$bundle+="local Economy={SpendGems=function(p,amount) local gems=p:GetAttribute('Gems') or 0; if gems<amount then return false end; p:SetAttribute('Gems',gems-amount); return true end}`n"
$bundle+="local FarmAnalytics={RebirthCompleted=function()end,GrantRebirthTokens=function()end}`n"
$farmSource=Source 'FarmService'
$farmReset=$farmSource.Substring($farmSource.IndexOf('local function resetFields'))
$claimStart=$farmSource.IndexOf('function Farms.ClaimTutorial')
$farmClaim=$farmSource.Substring($claimStart,$farmSource.IndexOf('function Farms.SkipTutorial')-$claimStart)
$bundle+="local function farmFactory(Farms,active,Catalog,Plots,resetPlotAppearance,clear,newData,refreshFrontier,setState,Sprint,space,require,script)`nlocal cans=Config.FarmWateringCans`nlocal applyGateVisual=function()end;local showRocks=function()end`n"+$farmClaim+$farmReset+"`nend`n"
$bundle+=Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'ProgressResetAssertions.lua')
$target=Join-Path $root '.tools/ProgressResetTests.lua'
[IO.File]::WriteAllText($target,$bundle)
& (Join-Path $root '.tools/luau/luau.exe') $target
if($LASTEXITCODE -ne 0){throw 'Gameplay reset tests failed'}
