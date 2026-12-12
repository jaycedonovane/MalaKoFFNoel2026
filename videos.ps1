# Videos: H.264 720p, metadata (GPS) removed, poster image, then videos.js
$root = $PSScriptRoot
$in = Join-Path $root 'A_AJOUTER'
$out = Join-Path $root 'videos'
New-Item -ItemType Directory -Force $out | Out-Null
if (Get-Command ffmpeg -ErrorAction SilentlyContinue) {
    foreach ($f in Get-ChildItem $in -Filter *.mp4) {
        $dest = Join-Path $out ($f.BaseName + '.mp4')
        if (Test-Path $dest) { continue }
        ffmpeg -v error -y -i $f.FullName -map_metadata -1 -vf "scale=1280:1280:force_original_aspect_ratio=decrease:force_divisible_by=2" -c:v libx264 -crf 27 -preset fast -pix_fmt yuv420p -c:a aac -b:a 128k -movflags +faststart $dest
        ffmpeg -v error -y -ss 1 -i $dest -frames:v 1 (Join-Path $out ($f.BaseName + '.jpg'))
        Write-Host "Ajoutee : $($f.Name)"
    }
}
$names = @(Get-ChildItem $out -Filter *.mp4 | Sort-Object Name | ForEach-Object { '"' + $_.BaseName + '"' })
[IO.File]::WriteAllText((Join-Path $root 'videos.js'), ('window.VIDEOS = [' + ($names -join ',') + '];'), (New-Object Text.UTF8Encoding $false))
Write-Host "$($names.Count) video(s) sur le site."
