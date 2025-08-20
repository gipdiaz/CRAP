# CRAP Addon - Syntax Validation Script
# Usage: .\validate_syntax.ps1
# 
# IMPORTANT: Only validates Lua syntax, NOT WoW-specific functions
# Errors from functions like CreateFrame, UnitIsPartyLeader, etc. are NORMAL

Write-Host "=== CRAP ADDON - SYNTAX VALIDATION ===" -ForegroundColor Cyan
Write-Host "⚠️  NOTE: WoW function errors (CreateFrame, etc.) are normal" -ForegroundColor Yellow
Write-Host ""

# Main files to validate
$mainFiles = @('core.lua', 'options.lua', 'scripts.lua')
$libFiles = Get-ChildItem 'libs/*.lua' -Name
$pluginFiles = Get-ChildItem 'plugins/*.lua' -Name

Write-Host "📁 MAIN FILES:" -ForegroundColor Green
foreach ($file in $mainFiles) {
    if (Test-Path $file) {
        $result = lua -e "local f, err = loadfile('$file'); if f then print('✅ $file : Syntax OK') else print('❌ $file : Error - ' .. err) end" 2>&1
        Write-Host "   $result"
    } else {
        Write-Host "   ❌ $file : File not found" -ForegroundColor Red
    }
}

Write-Host "`n📚 LIBRARIES:" -ForegroundColor Green
foreach ($file in $libFiles) {
    $fullPath = "libs/$file"
    $result = lua -e "local f, err = loadfile('$fullPath'); if f then print('✅ $file : Syntax OK') else print('❌ $file : Error - ' .. err) end" 2>&1
    Write-Host "   $result"
}

Write-Host "`n🔌 PLUGINS:" -ForegroundColor Green
foreach ($file in $pluginFiles) {
    $fullPath = "plugins/$file"
    $result = lua -e "local f, err = loadfile('$fullPath'); if f then print('✅ $file : Syntax OK') else print('❌ $file : Error - ' .. err) end" 2>&1
    Write-Host "   $result"
}

Write-Host "`n=== VALIDATION COMPLETED ===" -ForegroundColor Cyan
Write-Host "🎯 To test functionality: copy addon to WoW and test in-game" -ForegroundColor Yellow