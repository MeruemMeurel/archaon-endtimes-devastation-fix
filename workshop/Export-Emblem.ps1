# Run in the WH3 data directory. Reads one vanilla PNG without modifying the game packs.
param([string]$Data = (Get-Location).Path)
$ErrorActionPreference = 'Stop'
$target = Join-Path $Data 'archaon_endtimes_devastation_fix.png'
if (Test-Path -LiteralPath $target) { throw "Move the existing thumbnail first: $target" }

function Read-EmblemBytes([System.IO.BinaryReader]$Reader) {
    if ($Reader.ReadUInt32() -ne 0x35484650) { return }
    $flags = $Reader.ReadUInt32()
    if ($flags -notin 1,2,65,66) { return } # Standard PFH5 release or patch, optional timestamps
    $null = $Reader.ReadUInt32()
    $deps = $Reader.ReadUInt32()
    $count = $Reader.ReadUInt32()
    $size = $Reader.ReadUInt32()
    $start = 28L + $deps
    $payload = $start + $size
    if ($size -gt 134217728 -or $payload -gt $Reader.BaseStream.Length) { return }
    $Reader.BaseStream.Position = $start
    $index = $Reader.ReadBytes($size)
    $name = 'ui\flags\wh_main_chs_chaos\mon_256.png'
    $text = [Text.Encoding]::ASCII.GetString($index).Replace('/', '\')
    $offset = $text.IndexOf(($name + [char]0), [StringComparison]::OrdinalIgnoreCase)
    if ($offset -lt 0) { return }
    $prefix = if ($flags -band 64) { 9 } else { 5 }
    $pos = 0
    for ($i=0; $i -lt $count -and $pos + $prefix -le $offset; $i++) {
        $length = [BitConverter]::ToUInt32($index, $pos)
        $pos += $prefix
        if ($pos -eq $offset) {
            if ($index[$pos-1] -ne 0 -or $length -lt 24 -or $length -ge 1000000) { return }
            if ($payload + $length -gt $Reader.BaseStream.Length) { return }
            $Reader.BaseStream.Position = $payload
            return ,$Reader.ReadBytes($length)
        }
        $payload += $length
        $pos = $text.IndexOf([char]0, $pos) + 1
        if (!$pos) { return }
    }
}

$packs = Get-ChildItem -LiteralPath $Data -File -Filter '*.pack' |
    Where-Object { $_.BaseName -match '^(data|ui|patch)(_|$|\d)' } | Sort-Object Name -Descending
foreach ($pack in $packs) {
    $reader = [IO.BinaryReader]::new([IO.File]::OpenRead($pack.FullName))
    try { $bytes = Read-EmblemBytes $reader }
    finally { $reader.Dispose() }
    if (!$bytes -or [BitConverter]::ToString($bytes,0,8) -ne '89-50-4E-47-0D-0A-1A-0A') { continue }
    Add-Type -AssemblyName System.Drawing
    $stream = [IO.MemoryStream]::new($bytes)
    try {
        $image = [Drawing.Image]::FromStream($stream, $false, $true)
        try { if ($image.Width -ne 256 -or $image.Height -ne 256) { continue } }
        finally { $image.Dispose() }
    } finally { $stream.Dispose() }
    $output = [IO.File]::Open($target, [IO.FileMode]::CreateNew)
    try { $output.Write($bytes,0,$bytes.Length) }
    finally { $output.Dispose() }
    Write-Output "Copied the original Warriors of Chaos emblem from $($pack.Name) to $target"
    return
}
throw 'No readable emblem found. Export ui/flags/wh_main_chs_chaos/mon_256.png using RPFM instead.'
