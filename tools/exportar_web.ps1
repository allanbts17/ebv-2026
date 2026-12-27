# Exporta el juego para navegador: build/web (página web) y build/pwa (instalable y sin conexión).
# Uso:  ./tools/exportar_web.ps1 [-Preset Web|PWA] [-Godot ruta] [-Servir]
param(
	[ValidateSet('Web', 'PWA', 'Todo')] [string]$Preset = 'Todo',
	[string]$Godot = $env:GODOT,
	# Al terminar, abre un servidor local para probar (Ctrl+C para cerrarlo).
	[switch]$Servir
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent

if (-not $Godot) {
	$Godot = "$HOME\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
}
if (-not (Test-Path $Godot)) {
	throw "No se encontró Godot en «$Godot». Indica la ruta del ejecutable de consola con -Godot."
}

# Con `= []` como valor inicial, estas listas funcionan en el editor pero llegan vacías al juego exportado.
$unsafe = Get-ChildItem "$root/scripts", "$root/scenes" -Recurse -Filter *.gd |
	Select-String -Pattern '@export.*:\s*Packed\w+Array\s*=\s*\['
if ($unsafe) {
	throw "Usa «PackedXxxArray()» en lugar de «[]» como valor inicial en:`n$($unsafe -join "`n")"
}

# Godot reutiliza los datos ya convertidos aunque hayan cambiado los scripts; se regeneran al exportar.
$cache = Join-Path $root '.godot/exported'
if (Test-Path $cache) { Remove-Item $cache -Recurse -Force -Confirm:$false }

$names = if ($Preset -eq 'Todo') { 'Web', 'PWA' } else { , $Preset }
foreach ($name in $names) {
	$folder = Join-Path $root "build/$($name.ToLower())"
	if (Test-Path $folder) { Remove-Item $folder -Recurse -Force -Confirm:$false }
	New-Item -ItemType Directory -Force $folder | Out-Null
	& $Godot --headless --path $root --export-release $name (Join-Path $folder 'index.html')
	if ($LASTEXITCODE -ne 0 -or -not (Test-Path "$folder/index.pck") -or -not (Test-Path "$folder/index.wasm")) {
		throw "Falló la exportación «$name»."
	}
	# Godot vuelve a guardar el logo de carga con más del doble de peso; se deja el archivo ya reducido.
	Copy-Item (Join-Path $root 'assets/branding/pantalla-carga-web.png') (Join-Path $folder 'index.png') -Force
	$size = (Get-ChildItem $folder -File | Measure-Object Length -Sum).Sum / 1MB
	Write-Host ("{0}: {1} ({2:N1} MB)" -f $name, $folder, $size) -ForegroundColor Green
}

if ($Servir) {
	$served = Join-Path $root "build/$($names[-1].ToLower())"
	Write-Host "Abre http://localhost:8060 (Ctrl+C para cerrar)" -ForegroundColor Cyan
	python -m http.server 8060 --directory $served
}
