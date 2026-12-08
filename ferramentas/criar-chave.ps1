# Cria a chave de assinatura (upload) do Reinos Max. Com ela nos segredos do GitHub, todo APK sai com a
# MESMA assinatura: o celular atualiza por cima, sem desinstalar e sem perder o progresso. A Play também usa esta chave.
# Você digita a senha; ela fica só neste computador (nunca vai para o Git). Rode na pasta do repositório:
#   powershell -ExecutionPolicy Bypass -File ferramentas\criar-chave.ps1
$ErrorActionPreference = 'Stop'

$pasta = Join-Path $env:USERPROFILE 'chaves-reinosmax'
$chave = Join-Path $pasta 'reinosmax-upload.jks'
$props = Join-Path $pasta 'chave.properties'

if (Test-Path $chave) {
  Write-Host "A chave ja existe em $chave. Nada foi alterado."
  exit 1
}

function Ler($texto) {
  $s = Read-Host $texto -AsSecureString
  [Runtime.InteropServices.Marshal]::PtrToStringAuto(
    [Runtime.InteropServices.Marshal]::SecureStringToBSTR($s))
}

$senha = Ler 'Crie uma senha (8 ou mais letras e numeros, sem acento)'
$outra = Ler 'Digite a mesma senha de novo'
if ($senha -cne $outra) { Write-Host 'As senhas nao batem. Rode de novo.'; exit 1 }
if ($senha -notmatch '^[\x21-\x7E]{8,}$') {
  Write-Host 'Use pelo menos 8 caracteres, sem acento e sem espaco.'; exit 1
}

New-Item -ItemType Directory -Force $pasta | Out-Null
$env:SENHA_CHAVE = $senha
try {
  keytool -genkeypair -keystore $chave -alias upload -keyalg RSA -keysize 2048 `
    -validity 10000 -storepass:env SENHA_CHAVE -keypass:env SENHA_CHAVE `
    -dname 'CN=Reinos Max, O=Agsterr, C=BR'
  if ($LASTEXITCODE -ne 0) { throw 'O keytool falhou.' }

  @(
    "storeFile=$($chave.Replace('\', '/'))"
    "storePassword=$senha"
    'keyAlias=upload'
    "keyPassword=$senha"
  ) | Set-Content -Path $props -Encoding ascii

  Write-Host ''
  Write-Host 'Pronto!' -ForegroundColor Green
  Write-Host "Chave: $chave"
  Write-Host 'FACA UMA COPIA dessa pasta e anote a senha em lugar seguro.'
  Write-Host 'Agora rode: powershell -ExecutionPolicy Bypass -File ferramentas\definir-segredos.ps1'
} finally {
  Remove-Item Env:SENHA_CHAVE -ErrorAction SilentlyContinue
}
