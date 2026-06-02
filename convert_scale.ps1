$tscnDir = "C:\Users\tumba\Documents\conta-seguido-vx-0.0.5\scenes\Minijuegos"
$backupDir = "C:\Users\tumba\Documents\conta-seguido-vx-0.0.5\scenes\Minijuegos_bak_scale"

function Convert-File($path) {
    $lines = Get-Content -LiteralPath $path
    $newLines = @()
    $seenFirstNode = $false
    $inRoot = $false
    
    foreach ($line in $lines) {
        if ($line -match '^\[node name="([^"]+)"') {
            if (-not $seenFirstNode) {
                $seenFirstNode = $true
                $inRoot = $true
            } else {
                $inRoot = $false
            }
        } elseif ($line -match '^\[.*\]' -and -not $line.StartsWith('[node')) {
            $inRoot = $false
        }
        
        if ($inRoot -and $line -match '^\s*scale = Vector2\(0\.33, 0\.33\)') {
            continue
        }
        
        if ($line -match '(offset_(left|top|right|bottom)\s*=\s*)(-?[\d.]+)') {
            $prefix = $Matches[1]
            $val = [double]$Matches[3]
            $newVal = [Math]::Round($val / 3.0)
            if ([Math]::Abs($newVal) -gt 24) {
                $newVal = [Math]::Round($newVal / 8.0) * 8
            }
            $newLines += $prefix + $newVal
            continue
        }
        
        if ($line -match '(custom_minimum_size\s*=\s*Vector2\()([\d.]+)\s*,\s*([\d.]+)(\))') {
            $x = [Math]::Round([double]$Matches[2] / 3.0)
            $y = [Math]::Round([double]$Matches[3] / 3.0)
            if ($x -gt 24) { $x = [Math]::Round($x / 8.0) * 8 }
            if ($y -gt 24) { $y = [Math]::Round($y / 8.0) * 8 }
            $newLines += $Matches[1] + $x + ", " + $y + $Matches[4]
            continue
        }
        
        if ($line -match '(theme_override_font_sizes/font_size\s*=\s*)(\d+)') {
            $val = [Math]::Max([Math]::Round([double]$Matches[2] / 3.0), 8)
            $newLines += $Matches[1] + $val
            continue
        }
        
        if ($line -match '((anchor_right|anchor_bottom)\s*=\s*)([\d.]+)') {
            $anchorVal = [double]$Matches[3]
            if ($anchorVal -gt 1.0) {
                $newAnchorVal = [Math]::Round($anchorVal / 3.0 * 100) / 100
                if ($newAnchorVal -gt 1.0) { $newAnchorVal = 1.0 }
                $newLines += $Matches[1] + $newAnchorVal
                continue
            }
        }
        
        $newLines += $line
    }
    
    Copy-Item -LiteralPath $path -Destination "$backupDir\$((Get-Item $path).Name)" -Force
    Set-Content -LiteralPath $path -Value ($newLines -join "`r`n") -Encoding UTF8
    Write-Host "  OK: $((Get-Item $path).Name)"
}

Get-ChildItem "$tscnDir\*.tscn" | Where-Object { $_.Name -ne "CardCuenta.tscn" } | ForEach-Object {
    Convert-File $_.FullName
}
Write-Host "Done!"
