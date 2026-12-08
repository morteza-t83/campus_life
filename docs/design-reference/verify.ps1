Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = Join-Path $PSScriptRoot '../CampusLife_inspect.figcraft'
$zip = [IO.Compression.ZipFile]::OpenRead($archive)
try {
    $reader = [IO.StreamReader]::new($zip.GetEntry('document.json').Open())
    try { $document = $reader.ReadToEnd() | ConvertFrom-Json -AsHashtable } finally { $reader.Dispose() }
} finally { $zip.Dispose() }
$frames = @($document.nodes.Values | Where-Object { $_.type -eq 'frame' -and $_.width -eq 412 -and $_.height -eq 892 } | Sort-Object id)
if ($frames.Count -ne 34) { throw 'Expected 34 phone frames' }
$mapping = foreach ($frame in $frames) {
    $file = Join-Path $PSScriptRoot ('frames/' + $frame.name + '.png')
    $bytes = [IO.File]::ReadAllBytes($file)
    $width = [Net.IPAddress]::NetworkToHostOrder([BitConverter]::ToInt32($bytes,16))
    $height = [Net.IPAddress]::NetworkToHostOrder([BitConverter]::ToInt32($bytes,20))
    if ($width -ne 412 -or $height -ne 892) { throw "Wrong dimensions: $file" }
    [ordered]@{ id=$frame.id; page=$document.nodes[[string]$frame.parent].name; name=$frame.name; file=('frames/' + $frame.name + '.png'); width=$width; height=$height; sha256=(Get-FileHash $file -Algorithm SHA256).Hash }
}
$links = foreach ($node in ($document.nodes.Values | Sort-Object id)) {
    foreach ($interaction in $node.interactions) {
        foreach ($action in $interaction.actions) {
            $target = if ($action.ContainsKey('dest')) { $document.nodes[[string]$action.dest] } else { $null }
            if ($action.ContainsKey('dest') -and !$target) { throw "Dangling destination on $($node.id)" }
            [ordered]@{ source_id=$node.id; source_name=$node.name; trigger=$interaction.trigger; action=$action; destination_name=$target.name; transition=$interaction.transition }
        }
    }
}
[ordered]@{ archive_sha256=(Get-FileHash $archive -Algorithm SHA256).Hash; renderer='figcraft-cli 0.20.0'; scale=1; frames=@($mapping); prototype_actions=@($links) } | ConvertTo-Json -Depth 20 | Set-Content (Join-Path $PSScriptRoot 'manifest.json') -Encoding utf8
Write-Output "Verified $($mapping.Count) frames and $(@($links).Count) prototype actions."
