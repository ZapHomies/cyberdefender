# check_gdscript_errors.ps1 - GDScript 4 Error Scanner
# Run: powershell -ExecutionPolicy Bypass -File tools\check_gdscript_errors.ps1

param([string]$Root = "C:\laragon\www\PKL\cyber_guardian")

$ErrorCount = 0
$WarnCount  = 0
$Files = Get-ChildItem -Path $Root -Filter "*.gd" -Recurse |
         Where-Object { $_.FullName -notlike "*.godot*" }

Write-Host ""
Write-Host "=== Cyber Guardian GDScript Scanner ===" -ForegroundColor Cyan
Write-Host "Files found: $($Files.Count)" -ForegroundColor Gray
Write-Host ""

foreach ($File in $Files) {
    $Rel    = $File.FullName.Replace($Root + "\", "res://").Replace("\", "/")
    $Lines  = Get-Content $File.FullName -Encoding UTF8 -ErrorAction SilentlyContinue
    if (-not $Lines) { continue }

    # Check if file extends CanvasLayer
    $IsCanvasLayer = ($Lines | Where-Object { $_ -match "^extends\s+CanvasLayer" }).Count -gt 0

    $Issues = @()

    for ($i = 0; $i -lt $Lines.Count; $i++) {
        $L  = $Lines[$i]
        $LN = $i + 1

        # ERROR: modulate on CanvasLayer
        if ($IsCanvasLayer) {
            if ($L -match '^\s+modulate\s*=' -or $L -match 'tween_property\(self,\s*"modulate"') {
                $Issues += "  ERROR line $LN - modulate used directly on CanvasLayer (use _root.modulate)"
                $ErrorCount++
            }
        }

        # ERROR: Array literal index without type
        if ($L -match 'var\s+\w+\s*:=\s*\[.*\]\[\w') {
            $Issues += "  ERROR line $LN - Array literal index returns Variant, add explicit type"
            $ErrorCount++
        }

        # ERROR: .values()[i] without cast
        if ($L -match 'var\s+\w+\s*:=\s*\w+\.values\(\)\[') {
            $Issues += "  ERROR line $LN - .values()[i] returns Variant, use 'as TypeName' cast"
            $ErrorCount++
        }

        # ERROR: for key in dict -> var x := dict[key]
        if ($L -match 'var\s+\w+\s*:=\s*\w+\[\w+\]\s*$') {
            $Prev = if ($i -gt 0) { $Lines[$i-1] } else { "" }
            if ($Prev -match 'for\s+\w+\s+in\s+\w+') {
                $Issues += "  WARN  line $LN - Dictionary value without type (may fail inference)"
                $WarnCount++
            }
        }

        # ERROR: Variant + String concat inferred
        if ($L -match 'var\s+\w+\s*:=\s*\w+\s*\+\s*\w+\s*\+') {
            $Issues += "  WARN  line $LN - String concat may have Variant source, add : String"
            $WarnCount++
        }

        # ERROR: static func using instance method
        if ($L -match '^static func\s+\w+') {
            # Track we're in a static function
            # Skip for now - complex to check properly
        }
    }

    if ($Issues.Count -gt 0) {
        Write-Host $Rel -ForegroundColor Yellow
        foreach ($Issue in $Issues) {
            if ($Issue -like "*ERROR*") {
                Write-Host $Issue -ForegroundColor Red
            } else {
                Write-Host $Issue -ForegroundColor DarkYellow
            }
        }
        Write-Host ""
    }
}

Write-Host "=======================================" -ForegroundColor Cyan
Write-Host "Errors:   $ErrorCount" -ForegroundColor $(if ($ErrorCount -gt 0) { "Red" } else { "Green" })
Write-Host "Warnings: $WarnCount"  -ForegroundColor $(if ($WarnCount  -gt 0) { "Yellow" } else { "Green" })
if ($ErrorCount -eq 0) {
    Write-Host "No critical errors found!" -ForegroundColor Green
}
Write-Host ""
