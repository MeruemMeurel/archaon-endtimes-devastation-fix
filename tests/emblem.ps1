# Check both vanilla index layouts and rejection of compressed or truncated entries.
$ErrorActionPreference = 'Stop'
$root = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
$null = New-Item -ItemType Directory -Path $root
try {
    try { . "$PSScriptRoot/../workshop/Export-Emblem.ps1" -Data $root }
    catch { if ($_.Exception.Message -notlike 'No readable emblem*') { throw } }
    foreach ($flag in 2,65) {
        $stream = [IO.MemoryStream]::new()
        $reader = [IO.BinaryReader]::new($stream)
        $writer = [IO.BinaryWriter]::new($stream)
        $index = [IO.MemoryStream]::new()
        $entries = [IO.BinaryWriter]::new($index)
        $payload = [Text.Encoding]::ASCII.GetBytes('original bytes from test entry')
        foreach ($name in 'ui\other.png','ui\flags\wh_main_chs_chaos\mon_256.png') {
            $entries.Write([int]$payload.Length)
            if ($flag -band 64) { $entries.Write([int]123) }
            $compression = $index.Position
            $entries.Write([byte]0)
            $entries.Write([Text.Encoding]::ASCII.GetBytes($name + [char]0))
        }
        foreach ($field in 0x35484650,$flag,0,0,2,$index.Length,0) { $writer.Write([int]$field) }
        $writer.Write($index.ToArray())
        $writer.Write([byte[]]::new($payload.Length))
        $writer.Write($payload)
        $stream.Position = 0
        $result = Read-EmblemBytes $reader
        if ([BitConverter]::ToString($result) -ne [BitConverter]::ToString($payload)) { throw 'Wrong entry' }
        $stream.Position = 28 + $compression
        $writer.Write([byte]1)
        $stream.Position = 0
        if (Read-EmblemBytes $reader) { throw 'Accepted compressed data' }
        $stream.Position = 28 + $compression
        $writer.Write([byte]0)
        $stream.SetLength($stream.Length-1)
        $stream.Position = 0
        if (Read-EmblemBytes $reader) { throw 'Accepted incomplete data' }
        $reader.Dispose()
        $writer.Dispose()
        $entries.Dispose()
    }
    'Emblem index checks passed'
} finally { [IO.Directory]::Delete($root) }
