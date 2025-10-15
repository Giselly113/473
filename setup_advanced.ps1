Write-Host "🚀 Organizando e corrigindo projeto PWA Vyro Promo..."   

# ===== Criar pastas =====
$dirs = @("icons","css","js")
foreach ($d in $dirs) {
    if (-not (Test-Path $d)) {
        New-Item -ItemType Directory -Path $d | Out-Null
        Write-Host "✅ Pasta $d criada"
    }
}

# ===== Criar manifest.json =====
if (-not (Test-Path "manifest.json")) {
    @"
{
  "name": "Vyro Promo",
  "short_name": "Vyro",
  "id": "/index.html",
  "start_url": "/index.html",
  "display": "standalone",
  "background_color": "#ffffff",
  "theme_color": "#005bea",
  "icons": [
    {"src": "icons/icon-192.png","sizes": "192x192","type": "image/png"},
    {"src": "icons/icon-512.png","sizes": "512x512","type": "image/png"}
  ]
}
"@ | Out-File -Encoding UTF8 manifest.json
    Write-Host "✅ manifest.json criado"
} else { Write-Host "ℹ️ manifest.json já existe" }

# ===== Criar service-worker.js =====
if (-not (Test-Path "service-worker.js")) {
    @"
self.addEventListener('install', e => {
  e.waitUntil(
    caches.open('vyro-cache').then(cache => cache.addAll([
      '/','/index.html','/manifest.json','/icons/icon-192.png','/icons/icon-512.png'
    ]))
  );
  console.log('✅ Service Worker instalado');
});

self.addEventListener('fetch', e => {
  e.respondWith(caches.match(e.request).then(r => r || fetch(e.request)));
});
"@ | Out-File -Encoding UTF8 service-worker.js
    Write-Host "✅ service-worker.js criado"
} else { Write-Host "ℹ️ service-worker.js já existe" }

# ===== Criar ícones fake (requere ImageMagick) =====
if (Get-Command convert -ErrorAction SilentlyContinue) {
    if (-not (Test-Path "icons/icon-192.png")) {
        convert -size 192x192 xc:blue -gravity center -pointsize 48 -fill white -annotate 0 "192" icons/icon-192.png
        Write-Host "✅ Icon 192x192 criado"
    }
    if (-not (Test-Path "icons/icon-512.png")) {
        convert -size 512x512 xc:blue -gravity center -pointsize 128 -fill white -annotate 0 "512" icons/icon-512.png
        Write-Host "✅ Icon 512x512 criado"
    }
} else {
    Write-Host "⚠️ ImageMagick não encontrado — instale para gerar ícones fake"
}

# ===== Corrigir index.html =====
$indexPath = "index.html"
if (Test-Path $indexPath) {

    }    # Fazer backup
    Copy-Item $indexPath "index_backup.html" -Force
    Write-Host "💾 Backup criado: index_backup.html"

    $content = Get-Content $indexPath -Raw

    # ===== Remover links e scripts duplicados =====
    $content = [regex]::Replace($content, '<link\s+rel=["'']manifest["''][^>]*>', '', 'IgnoreCase')
    $content = [regex]::Replace($content, '<link\s+rel=["'']stylesheet["''][^>]*>', '', 'IgnoreCase')
    $content = [regex]::Replace($content, '<script[^>]*></script>', '', 'IgnoreCase')

    # ===== Garantir manifest =====
    if ($content -match '<head>') {
        $content = $content -replace '<head>', "<head>`n    <link rel=`"manifest`" href=`"manifest.json`">"
    }

    # ===== Corrigir paths de CSS, JS e imagens =====
    $content = [regex]::Replace($content, 'href=["''](?!https?://)([^"'']+\.css)["'']', 'href="css/$1"', 'IgnoreCase')
    $content = [regex]::Replace($content, 'src=["''](?!https?://)([^"'']+\.js)["'']', 'src="js/$1"', 'IgnoreCase')
    $content = [regex]::Replace($content, 'src=["''](?!https?://)([^"'']+\.(png|jpg|jpeg|gif|svg))["'']', 'src="icons/$1"', 'IgnoreCase')