# Resize photos from A_AJOUTER into photos\ (EXIF/GPS removed), then rebuild photos.js
Add-Type -AssemblyName System.Drawing
$root = $PSScriptRoot
$in = Join-Path $root 'A_AJOUTER'
$out = Join-Path $root 'photos'
New-Item -ItemType Directory -Force $in, $out | Out-Null

foreach ($f in Get-ChildItem $in -File) {
    try { $img = [System.Drawing.Image]::FromFile($f.FullName) }
    catch { Write-Host "Format non lu (mettre en JPG ou PNG) : $($f.Name)"; continue }
    if ($img.PropertyIdList -contains 274) {
        switch ($img.GetPropertyItem(274).Value[0]) {
            3 { $img.RotateFlip('Rotate180FlipNone') }
            6 { $img.RotateFlip('Rotate90FlipNone') }
            8 { $img.RotateFlip('Rotate270FlipNone') }
        }
    }
    $k = [Math]::Min(1.0, 1600.0 / [Math]::Max($img.Width, $img.Height))
    $bmp = New-Object System.Drawing.Bitmap ([int]($img.Width * $k)), ([int]($img.Height * $k))
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = 'HighQualityBicubic'
    $g.DrawImage($img, 0, 0, $bmp.Width, $bmp.Height)
    $dest = Join-Path $out ($f.BaseName + '.jpg')
    $bmp.Save($dest, [System.Drawing.Imaging.ImageFormat]::Jpeg)
    $g.Dispose(); $bmp.Dispose(); $img.Dispose()
    Write-Host "Ajoutee : $($f.Name)"
}

$names = @(Get-ChildItem $out -Filter *.jpg | Sort-Object Name | ForEach-Object { '"' + $_.Name + '"' })
$js = 'window.PHOTOS = [' + ($names -join ',') + '];'
[IO.File]::WriteAllText((Join-Path $root 'photos.js'), $js, (New-Object Text.UTF8Encoding $false))
Write-Host "$($names.Count) photo(s) sur le site."
