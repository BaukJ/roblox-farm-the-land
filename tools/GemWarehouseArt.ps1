# Draws assets/gem-packs/Warehouse.png: a wooden warehouse, doors thrown open on a glowing hoard of
# green gems, in the style of the Pile, Bag and Chest pictures. Drawn at 1024px and reduced to 512px.
# Run: powershell -NoProfile -ExecutionPolicy Bypass -File tools\GemWarehouseArt.ps1
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$S = 1024
$bitmap = New-Object System.Drawing.Bitmap $S, $S
$g = [System.Drawing.Graphics]::FromImage($bitmap)
$g.SmoothingMode = 'AntiAlias'
$g.PixelOffsetMode = 'HighQuality'
$g.InterpolationMode = 'HighQualityBicubic'
$random = New-Object System.Random 7

function C([string]$hex, [int]$alpha = 255) {
    [System.Drawing.Color]::FromArgb($alpha, [Convert]::ToInt32($hex.Substring(0, 2), 16), [Convert]::ToInt32($hex.Substring(2, 2), 16), [Convert]::ToInt32($hex.Substring(4, 2), 16))
}
function Pts($list) {
    $points = New-Object 'System.Drawing.PointF[]' ($list.Count / 2)
    for ($i = 0; $i -lt $list.Count; $i += 2) { $points[$i / 2] = New-Object System.Drawing.PointF ([single]$list[$i]), ([single]$list[$i + 1]) }
    , $points
}
function Fill($points, $brush) { $g.FillPolygon($brush, $points) }
function Solid($hex, $alpha = 255) { New-Object System.Drawing.SolidBrush (C $hex $alpha) }
function Linear($x1, $y1, $x2, $y2, $from, $to) {
    New-Object System.Drawing.Drawing2D.LinearGradientBrush (New-Object System.Drawing.PointF $x1, $y1), (New-Object System.Drawing.PointF $x2, $y2), (C $from), (C $to)
}
function Glow($cx, $cy, $rx, $ry, $hex, $alpha) {
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddEllipse([single]($cx - $rx), [single]($cy - $ry), [single](2 * $rx), [single](2 * $ry))
    $brush = New-Object System.Drawing.Drawing2D.PathGradientBrush $path
    $brush.CenterColor = C $hex $alpha
    $brush.SurroundColors = @((C $hex 0))
    $g.FillPath($brush, $path)
}
function Line($x1, $y1, $x2, $y2, $hex, $width, $alpha = 255) {
    $pen = New-Object System.Drawing.Pen (C $hex $alpha), $width
    $pen.StartCap = 'Round'; $pen.EndCap = 'Round'
    $g.DrawLine($pen, [single]$x1, [single]$y1, [single]$x2, [single]$y2)
}
function Outline($points, $hex, $width) {
    $pen = New-Object System.Drawing.Pen (C $hex), $width
    $pen.LineJoin = 'Round'
    $g.DrawPolygon($pen, $points)
}

# Background: deep green, brighter behind the building.
$backdrop = New-Object System.Drawing.Drawing2D.GraphicsPath
$backdrop.AddRectangle((New-Object System.Drawing.Rectangle 0, 0, $S, $S))
$g.Clear((C '04180B'))
Glow 512 560 640 600 '0F7A35' 150
Glow 512 600 420 360 '3DE070' 120

# Ground shadow and glow spilling from the doors.
Glow 512 850 470 90 '000000' 190
Glow 512 880 360 120 '49F27C' 150

# Stone plinth.
Fill (Pts @(165, 800, 859, 800, 884, 862, 140, 862)) (Linear 0 800 0 862 '9AA0A5' '565C62')
for ($x = 190; $x -lt 850; $x += 96) { Line $x 806 ($x - 12) 858 '444A50' 4 }
Line 150 800 874 800 'D2D7DB' 4

# Wall.
$planks = Linear 0 470 0 800 'C07A33' '8B5222'
Fill (Pts @(200, 470, 824, 470, 824, 800, 200, 800)) $planks
for ($y = 520; $y -lt 800; $y += 52) { Line 200 $y 824 $y '5E3414' 5; Line 200 ($y + 5) 824 ($y + 5) 'D89A55' 2 120 }
for ($i = 0; $i -lt 70; $i++) {
    $x = 205 + $random.Next(0, 600); $y = 475 + $random.Next(0, 320)
    Line $x $y ($x + 20 + $random.Next(0, 40)) $y '6A3B17' 2 120
}

# Gable end and roof.
Fill (Pts @(215, 470, 512, 232, 809, 470)) (Linear 0 232 0 470 'B06E2D' '8C5324')
for ($x = 260; $x -lt 780; $x += 46) {
    $top = 232 + [math]::Abs($x - 512) * 0.8
    Line $x ($top + 18) $x 468 '5E3414' 4
}
foreach ($side in @(-1, 1)) {
    $edge = Pts @((512 + $side * 372), 486, 512, 150, 512, 214, (512 + $side * 300), 474)
    Fill $edge (Linear 0 150 0 486 '8F969C' '4B5156')
    Outline $edge '2A2F33' 5
    $lit = Pts @((512 + $side * 360), 482, 512, 156, 512, 168, (512 + $side * 346), 474)
    Fill $lit (Solid 'D6DBDE' 150)
    for ($i = 1; $i -lt 6; $i++) {
        $t = $i / 6.0
        $px = (512 + $side * 372) + (512 - (512 + $side * 372)) * $t
        $py = 486 + (150 - 486) * $t
        Line $px $py ($px - $side * 60 * 0.15) ($py + 52 * 0.9) '30363A' 3 150
    }
}
$cap = Pts @(512, 130, 548, 176, 512, 222, 476, 176)
Fill $cap (Linear 0 130 0 222 'E2E6E8' '6A7177')
Outline $cap '2A2F33' 4

# Round window glowing green in the gable.
$g.FillEllipse((Solid '5C3A1A'), 458, 306, 108, 108)
$g.FillEllipse((Linear 0 316 0 404 'B8FFD0' '1FB85A'), 468, 316, 88, 88)
$ring = New-Object System.Drawing.Pen (C '5B6268'), 10
$g.DrawEllipse($ring, 463, 311, 98, 98)
Line 512 316 512 404 '4B5156' 5
Line 468 360 556 360 '4B5156' 5
Glow 512 360 90 90 '6DFF9F' 120

# Eave band with studs.
Fill (Pts @(190, 458, 834, 458, 834, 508, 190, 508)) (Linear 0 458 0 508 '9BA2A8' '545A60')
Line 190 462 834 462 'E3E7EA' 3
Line 190 506 834 506 '33383C' 4
for ($x = 250; $x -lt 830; $x += 110) {
    $stud = Pts @($x, 472, ($x + 15), 483, $x, 494, ($x - 15), 483)
    Fill $stud (Linear 0 472 0 494 'F0F2F3' '6B7278')
    Outline $stud '2A2F33' 2
}

# Doorway: a bright green hoard inside.
$doorTop = 540
Fill (Pts @(350, $doorTop, 674, $doorTop, 674, 800, 350, 800)) (Solid '052A12')
$state = $g.Save()
$g.SetClip((New-Object System.Drawing.Rectangle 350, $doorTop, 324, 260))
Glow 512 740 240 230 'D9FFE6' 255
Glow 512 720 200 190 '5DFF8C' 230

function Gem($cx, $cy, $r, $turn) {
    $outer = @(); $inner = @()
    for ($i = 0; $i -lt 6; $i++) {
        $a = ($turn + $i * 60) * [math]::PI / 180
        $outer += @(($cx + [math]::Cos($a) * $r), ($cy + [math]::Sin($a) * $r * 0.92))
        $inner += @(($cx + [math]::Cos($a) * $r * 0.5 - $r * 0.06), ($cy + [math]::Sin($a) * $r * 0.46 - $r * 0.1))
    }
    for ($i = 0; $i -lt 6; $i++) {
        $j = ($i + 1) % 6
        $facet = Pts @($outer[2 * $i], $outer[2 * $i + 1], $outer[2 * $j], $outer[2 * $j + 1], $inner[2 * $j], $inner[2 * $j + 1], $inner[2 * $i], $inner[2 * $i + 1])
        $angle = ($turn + $i * 60 + 30) * [math]::PI / 180
        $light = [math]::Max(0, [math]::Min(1, 0.5 + 0.5 * [math]::Cos($angle + 2.3)))
        $shade = [int](40 + 190 * $light)
        $hex = '{0:X2}{1:X2}{2:X2}' -f [int](10 + 70 * $light), [int](90 + 160 * $light), [int](40 + 70 * $light)
        Fill $facet (Solid $hex)
        Outline $facet '0A5A28' 2
    }
    $table = Pts $inner
    Fill $table (Linear ($cx - $r * 0.5) ($cy - $r * 0.5) ($cx + $r * 0.4) ($cy + $r * 0.4) 'C8FFD8' '38D96E')
    Outline $table '0A5A28' 2
    $g.FillEllipse((Solid 'FFFFFF' 230), [single]($cx - $r * 0.34), [single]($cy - $r * 0.42), [single]($r * 0.22), [single]($r * 0.14))
}
function Crystal($cx, $baseY, $w, $h) {
    $tipY = $baseY - $h
    $shoulder = $tipY + $h * 0.22
    $left = Pts @(($cx - $w / 2), $baseY, ($cx - $w / 2), $shoulder, $cx, $tipY, ($cx - $w * 0.1), $shoulder, ($cx - $w * 0.1), $baseY)
    $mid = Pts @(($cx - $w * 0.1), $baseY, ($cx - $w * 0.1), $shoulder, $cx, $tipY, ($cx + $w * 0.2), $shoulder, ($cx + $w * 0.2), $baseY)
    $right = Pts @(($cx + $w * 0.2), $baseY, ($cx + $w * 0.2), $shoulder, $cx, $tipY, ($cx + $w / 2), $shoulder, ($cx + $w / 2), $baseY)
    Fill $left (Linear ($cx - $w / 2) 0 ($cx - $w * 0.1) 0 '0F7A38' '25B25A')
    Fill $mid (Linear ($cx - $w * 0.1) 0 ($cx + $w * 0.2) 0 '4BE283' 'A9FFC8')
    Fill $right (Linear ($cx + $w * 0.2) 0 ($cx + $w / 2) 0 '2AC764' '0C6E32')
    foreach ($facet in @($left, $mid, $right)) { Outline $facet '0A5A28' 3 }
    Line ($cx - $w * 0.02) ($tipY + $h * 0.1) ($cx - $w * 0.02) ($baseY - $h * 0.2) 'FFFFFF' ([math]::Max(3, $w * 0.05)) 170
}

# Hoard inside the doorway.
Crystal 512 810 120 300
Crystal 440 810 90 190
Crystal 590 810 96 210
foreach ($gem in @(@(420, 770, 44, 10), @(610, 774, 46, 20), @(500, 790, 50, 0), @(380, 800, 38, 30), @(650, 800, 40, 5), @(560, 810, 44, 15), @(455, 815, 42, 25))) {
    Gem $gem[0] $gem[1] $gem[2] $gem[3]
}
$g.Restore($state)
Glow 512 700 300 280 '8CFFB0' 70

# Open door leaves, iron-bound.
function Leaf([int]$side) {
    $x0 = 512 + $side * 162; $x1 = 512 + $side * 250
    $leaf = Pts @($x0, 538, $x1, 572, $x1, 792, $x0, 802)
    Fill $leaf (Linear 0 540 0 800 'B7702F' '7E4A1F')
    $step = 22 * $side
    for ($x = $x0 + $step; [math]::Abs($x - $x0) -lt [math]::Abs($x1 - $x0); $x += $step) {
        $t = [math]::Abs($x - $x0) / [math]::Abs($x1 - $x0)
        Line $x (538 + 34 * $t) $x (802 - 10 * $t) '5E3414' 3
    }
    foreach ($y in @(0.18, 0.78)) {
        $ya = 538 + (802 - 538) * $y; $yb = 572 + (792 - 572) * $y
        $band = Pts @($x0, ($ya - 16), $x1, ($yb - 14), $x1, ($yb + 14), $x0, ($ya + 16))
        Fill $band (Linear 0 $ya 0 ($ya + 20) '9BA2A8' '4D5359')
        Outline $band '2A2F33' 3
    }
    Outline $leaf '2A2F33' 5
}
Leaf -1
Leaf 1

# Corner straps with rivets.
foreach ($x in @(188, 780)) {
    $strap = Pts @($x, 478, ($x + 56), 478, ($x + 56), 800, $x, 800)
    Fill $strap (Linear $x 0 ($x + 56) 0 '8E959B' '4B5156')
    Outline $strap '2A2F33' 4
    Line ($x + 6) 484 ($x + 6) 794 'E0E4E6' 3 160
    foreach ($y in @(540, 640, 740)) {
        $rivet = Pts @(($x + 28), ($y - 16), ($x + 44), $y, ($x + 28), ($y + 16), ($x + 12), $y)
        Fill $rivet (Linear 0 ($y - 16) 0 ($y + 16) 'F0F2F3' '5B6268')
        Outline $rivet '2A2F33' 2
    }
}

# Gems spilling onto the ground in front.
Glow 512 850 330 70 '6DFF9F' 140
foreach ($gem in @(@(318, 842, 34, 12), @(400, 862, 46, 40), @(512, 868, 40, 8), @(626, 858, 52, 22), @(720, 846, 36, 50), @(470, 884, 30, 18), @(568, 888, 34, 34))) {
    Gem $gem[0] $gem[1] $gem[2] $gem[3]
}
Gem 810 836 78 15
Gem 218 856 62 35
Crystal 900 868 56 110
Gem 128 880 36 5

# Sparkles and floating gems.
function Sparkle($cx, $cy, $r) {
    $star = Pts @($cx, ($cy - $r), ($cx + $r * 0.18), ($cy - $r * 0.18), ($cx + $r), $cy, ($cx + $r * 0.18), ($cy + $r * 0.18), $cx, ($cy + $r), ($cx - $r * 0.18), ($cy + $r * 0.18), ($cx - $r), $cy, ($cx - $r * 0.18), ($cy - $r * 0.18))
    Fill $star (Solid 'FFFFFF' 230)
}
Sparkle 150 300 34
Sparkle 880 250 28
Sparkle 300 150 22
Sparkle 740 120 24
Sparkle 60 620 20
Sparkle 960 560 26
Gem 120 470 26 20
Gem 910 430 30 40

$g.Dispose()
$final = New-Object System.Drawing.Bitmap 512, 512
$out = [System.Drawing.Graphics]::FromImage($final)
$out.InterpolationMode = 'HighQualityBicubic'
$out.SmoothingMode = 'HighQuality'
$out.PixelOffsetMode = 'HighQuality'
$out.DrawImage($bitmap, 0, 0, 512, 512)
$out.Dispose()
$target = Join-Path (Split-Path $PSScriptRoot -Parent) 'assets\gem-packs\Warehouse.png'
$final.Save($target, [System.Drawing.Imaging.ImageFormat]::Png)
$bitmap.Dispose(); $final.Dispose()
"Wrote $target"
