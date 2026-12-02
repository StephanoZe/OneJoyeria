# Genera un reporte HTML con los resultados de las pruebas unitarias y lo abre en el navegador.
$ErrorActionPreference = 'Stop'
$base = Split-Path -Parent $MyInvocation.MyCommand.Path
$dir  = Join-Path $base 'target\surefire-reports'
$out  = Join-Path $base 'target\reporte-pruebas.html'

if (-not (Test-Path $dir)) { Write-Host 'No hay resultados. Ejecuta primero las pruebas.'; exit 1 }

function Enc([string]$t) { return [System.Net.WebUtility]::HtmlEncode($t) }

# Nombres descriptivos (@DisplayName) de cada prueba
$nombres = @{}
Get-ChildItem (Join-Path $base 'src\test\java') -Recurse -Filter *.java | ForEach-Object {
    $txt = Get-Content $_.FullName -Raw -Encoding UTF8
    foreach ($m in [regex]::Matches($txt, '@DisplayName\("([^"]*)"\)\s*void\s+(\w+)')) {
        $nombres[$m.Groups[2].Value] = $m.Groups[1].Value
    }
}

$secciones = ''
$total = 0; $ok = 0; $tiempo = 0.0
foreach ($f in Get-ChildItem $dir -Filter 'TEST-*.xml') {
    [xml]$x = Get-Content $f.FullName -Raw -Encoding UTF8
    $suite = $x.testsuite
    $clase = ($suite.name -split '\.')[-1]
    $filas = ''
    foreach ($tc in $suite.SelectNodes('testcase')) {
        $total++
        $metodo = $tc.GetAttribute('name') -replace '\(\)$', ''
        $titulo = if ($nombres.ContainsKey($metodo)) { $nombres[$metodo] } else { $metodo }
        $seg = [double]::Parse($tc.GetAttribute('time'), [Globalization.CultureInfo]::InvariantCulture)
        $tiempo += $seg
        $falla = $tc.SelectSingleNode('failure')
        if (-not $falla) { $falla = $tc.SelectSingleNode('error') }
        $salidaNodo = $tc.SelectSingleNode('system-out')
        $salida = if ($salidaNodo) { $salidaNodo.InnerText.Trim() } else { '' }
        if ($falla) {
            $estado = '<span class="chip mal">&#10007; Falló</span>'
            $detalle = $falla.GetAttribute('message')
            $salida = ($salida + "`n" + $detalle).Trim()
        } else {
            $ok++
            $estado = '<span class="chip bien">&#10003; Pasó</span>'
        }
        $bloque = if ($salida) { '<pre>' + (Enc $salida) + '</pre>' } else { '' }
        $filas += "<div class=`"prueba`"><div class=`"cab`"><div><p class=`"titulo`">$(Enc $titulo)</p><p class=`"metodo`">$(Enc $metodo)()</p></div><div class=`"der`">$estado<span class=`"t`">$([math]::Round($seg*1000)) ms</span></div></div>$bloque</div>"
    }
    $secciones += "<section><h2>$(Enc $clase)</h2>$filas</section>"
}

$fallas = $total - $ok
$resumen = if ($fallas -eq 0) { 'Todas las pruebas pasaron' } else { "$fallas prueba(s) fallaron" }
$claseRes = if ($fallas -eq 0) { 'bien' } else { 'mal' }
$fecha = Get-Date -Format 'dd/MM/yyyy HH:mm'

$html = @"
<!doctype html>
<html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Pruebas unitarias - One Joyería</title>
<style>
:root{--verde:#12372F;--oro:#B8893B;--fondo:#F4F6F3;--papel:#FFFFFF;--tinta:#1B2420;--gris:#5B6863;--linea:#D6DDD9;--bien:#1F7A4D;--mal:#B3261E}
*{box-sizing:border-box}body{margin:0;background:var(--fondo);color:var(--tinta);font-family:'Segoe UI',Arial,sans-serif}
header{background:var(--verde);color:#F1EBDD;padding:32px 48px}
header p{margin:0;color:#BFD3CC}header h1{margin:6px 0 0;font-family:Georgia,serif;font-weight:400;font-size:34px}
main{max-width:1000px;margin:0 auto;padding:32px 24px 64px}
.resumen{display:flex;gap:16px;flex-wrap:wrap;margin-bottom:32px}
.cifra{background:var(--papel);border:1px solid var(--linea);border-radius:12px;padding:18px 24px;min-width:170px}
.cifra b{display:block;font-size:34px;font-weight:600}.cifra span{color:var(--gris)}
.cifra.bien b{color:var(--bien)}.cifra.mal b{color:var(--mal)}
h2{font-family:Georgia,serif;font-weight:400;color:var(--verde);border-bottom:2px solid var(--oro);padding-bottom:8px;margin:32px 0 16px}
.prueba{background:var(--papel);border:1px solid var(--linea);border-radius:12px;padding:16px 20px;margin-bottom:12px}
.cab{display:flex;justify-content:space-between;gap:16px;align-items:flex-start}
.titulo{margin:0;font-weight:600}.metodo{margin:4px 0 0;color:var(--gris);font-family:Consolas,monospace;font-size:14px}
.der{display:flex;gap:12px;align-items:center;white-space:nowrap}.t{color:var(--gris);font-size:14px}
.chip{border-radius:999px;padding:4px 12px;font-size:14px;font-weight:600}
.chip.bien{background:#E3F2EA;color:var(--bien)}.chip.mal{background:#FBE7E5;color:var(--mal)}
pre{margin:14px 0 0;background:#0F2A24;color:#E3ECE8;border-radius:8px;padding:12px 16px;font-family:Consolas,monospace;font-size:14px;white-space:pre-wrap}
</style></head><body>
<header><p>One Joyería · Backend Spring Boot · JUnit 5 y Mockito</p><h1>Resultados de las pruebas unitarias</h1></header>
<main>
<div class="resumen">
<div class="cifra $claseRes"><b>$ok / $total</b><span>$resumen</span></div>
<div class="cifra"><b>$fallas</b><span>fallas</span></div>
<div class="cifra"><b>$([math]::Round($tiempo,2)) s</b><span>tiempo total</span></div>
<div class="cifra"><b style="font-size:22px;padding-top:10px">$fecha</b><span>ejecución</span></div>
</div>
$secciones
</main></body></html>
"@

[System.IO.File]::WriteAllText($out, $html, (New-Object System.Text.UTF8Encoding $false))
Start-Process $out
