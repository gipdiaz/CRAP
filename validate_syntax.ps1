# CRAP Addon - Script de Validación de Sintaxis
# Uso: .\validate_syntax.ps1
# 
# IMPORTANTE: Solo valida sintaxis Lua, NO funciones específicas de WoW
# Los errores de funciones como CreateFrame, UnitIsPartyLeader, etc. son NORMALES

Write-Host "=== CRAP ADDON - VALIDACIÓN DE SINTAXIS ===" -ForegroundColor Cyan
Write-Host "⚠️  NOTA: Errores de funciones de WoW (CreateFrame, etc.) son normales" -ForegroundColor Yellow
Write-Host ""

# Archivos principales a validar
$mainFiles = @('core.lua', 'options.lua', 'scripts.lua')
$libFiles = Get-ChildItem 'libs/*.lua' -Name
$pluginFiles = Get-ChildItem 'plugins/*.lua' -Name

Write-Host "📁 ARCHIVOS PRINCIPALES:" -ForegroundColor Green
foreach ($file in $mainFiles) {
    if (Test-Path $file) {
        $result = lua -e "local f, err = loadfile('$file'); if f then print('✅ $file : Sintaxis OK') else print('❌ $file : Error - ' .. err) end" 2>&1
        Write-Host "   $result"
    } else {
        Write-Host "   ❌ $file : Archivo no encontrado" -ForegroundColor Red
    }
}

Write-Host "`n📚 LIBRERÍAS:" -ForegroundColor Green
foreach ($file in $libFiles) {
    $fullPath = "libs/$file"
    $result = lua -e "local f, err = loadfile('$fullPath'); if f then print('✅ $file : Sintaxis OK') else print('❌ $file : Error - ' .. err) end" 2>&1
    Write-Host "   $result"
}

Write-Host "`n🔌 PLUGINS:" -ForegroundColor Green
foreach ($file in $pluginFiles) {
    $fullPath = "plugins/$file"
    $result = lua -e "local f, err = loadfile('$fullPath'); if f then print('✅ $file : Sintaxis OK') else print('❌ $file : Error - ' .. err) end" 2>&1
    Write-Host "   $result"
}

Write-Host "`n=== VALIDACIÓN COMPLETADA ===" -ForegroundColor Cyan
Write-Host "🎯 Para probar funcionalidad: copiar addon a WoW y testear in-game" -ForegroundColor Yellow
