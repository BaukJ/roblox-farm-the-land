# Keeps src/core identical to the shared roblox-core repository (a git subtree).
#   ./tools/Core.ps1 Check   fail if src/core differs from core main
#   ./tools/Core.ps1 Pull    merge new core commits into this game
#   ./tools/Core.ps1 Push    publish core edits made in this game
param([Parameter(Mandatory)][ValidateSet('Check','Pull','Push')][string]$Command)
$ErrorActionPreference = 'Stop'
$remote = 'git@github.com:BaukJ/roblox-core.git'
$prefix = 'src/core'
$root = Split-Path $PSScriptRoot -Parent
Push-Location $root
try {
    function Invoke-Git { & git.exe @args; if ($LASTEXITCODE -ne 0) { throw "git $($args -join ' ') failed" } }
    if ($Command -ne 'Check' -and (& git status --porcelain --untracked-files=no)) {
        throw 'Commit or stash changes first; subtree needs a clean working tree.'
    }
    switch ($Command) {
        'Check' {
            Invoke-Git fetch --quiet $remote main
            $local = (& git rev-parse "HEAD:$prefix").Trim()
            $core = (& git rev-parse 'FETCH_HEAD^{tree}').Trim()
            $manifest = Get-Content -Raw -Encoding UTF8 (Join-Path $root "$prefix/core.manifest.json") | ConvertFrom-Json
            foreach ($name in $manifest.shared) {
                if (-not (Test-Path -LiteralPath (Join-Path $root "$prefix/$name.lua"))) { throw "core.manifest.json lists missing module $name" }
            }
            if ($local -ne $core) { throw "src/core differs from roblox-core main. Run Pull, or Push your core edits." }
            'PASS: src/core matches roblox-core main'
        }
        'Pull' { Invoke-Git subtree pull --prefix=$prefix $remote main -m 'Pull roblox-core' }
        'Push' {
            # Farm and the imported core history repeat the same initial join
            # trailers. Rebuild the split using the shared commits as anchors.
            Invoke-Git fetch --quiet $remote main
            $base = Invoke-Git rev-parse FETCH_HEAD
            $split = Invoke-Git subtree split --quiet --prefix=$prefix --ignore-joins --onto=$base
            if ((Invoke-Git rev-parse "${split}^{tree}") -ne (Invoke-Git rev-parse "HEAD:$prefix")) {
                throw 'The exported tree differs from src/core.'
            }
            Invoke-Git merge-base --is-ancestor $base $split
            Invoke-Git push $remote "${split}:refs/heads/main"
        }
    }
} finally {
    Pop-Location
}
