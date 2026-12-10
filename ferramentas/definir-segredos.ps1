# Grava no GitHub (Agsterr/age-of-empires) os segredos da chave criada pelo ferramentas\criar-chave.ps1.
# Precisa do GitHub CLI (gh) logado. Nada é mostrado na tela nem gravado em outro lugar. Rode na pasta do repositório:
#   powershell -ExecutionPolicy Bypass -File ferramentas\definir-segredos.ps1
$ErrorActionPreference = 'Stop'
$repo  = 'Agsterr/age-of-empires'
$props = Join-Path (Join-Path $env:USERPROFILE 'chaves-reinosmax') 'chave.properties'

function Put([string]$nome, [string]$valor) {
  if (-not $valor) { Write-Host "  $nome vazio, pulado"; return }
  $tmp = New-TemporaryFile
  try {
    [IO.File]::WriteAllText($tmp.FullName, $valor, (New-Object Text.UTF8Encoding($false)))
    # Pelo pipe o PowerShell 5 acrescenta uma quebra de linha (o base64 da chave fica inválido no CI): o cmd lê o arquivo.
    cmd /c "gh secret set $nome -R $repo < `"$($tmp.FullName)`""
    if ($LASTEXITCODE -ne 0) { throw "Falhou ao gravar $nome" }
    Write-Host "  $nome ok"
  } finally { Remove-Item $tmp.FullName -Force }
}

if (-not (Test-Path $props)) { throw "Nao achei $props. Rode antes o ferramentas\criar-chave.ps1." }
$p = @{}
Get-Content $props | ForEach-Object { if ($_ -match '^\s*([^=#]+)=(.*)$') { $p[$Matches[1].Trim()] = $Matches[2].Trim() } }
$jks = $p['storeFile']
if (-not (Test-Path $jks)) { throw "Nao achei a chave em $jks" }

Write-Host 'Chave de assinatura:'
Put 'ANDROID_KEYSTORE_BASE64'   ([Convert]::ToBase64String([IO.File]::ReadAllBytes($jks)))
Put 'ANDROID_KEYSTORE_PASSWORD' $p['storePassword']
Put 'ANDROID_KEY_ALIAS'         $p['keyAlias']
Put 'ANDROID_KEY_PASSWORD'      $p['keyPassword']

Write-Host ''
Write-Host 'Conta de servico da Play (arquivo .json), para enviar sozinho para a loja. Pode ser a mesma dos outros jogos.'
$json = (Read-Host 'Caminho do arquivo .json (Enter = pular)').Trim('"', ' ')
if ($json) {
  if (-not (Test-Path $json)) { throw "Arquivo nao encontrado: $json" }
  Put 'PLAY_SERVICE_ACCOUNT_JSON' ([IO.File]::ReadAllText($json))
}
Write-Host ''
Write-Host 'Pronto. Avise o Claude: o proximo APK sai com a chave fixa (desinstale UMA ultima vez e instale esse).'
