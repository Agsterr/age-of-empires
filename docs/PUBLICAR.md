# Publicar na Play Store

A pipeline (`.github/workflows/android.yml`) faz quase tudo sozinha. O que é preciso fazer uma vez, à mão:

## 1. Criar o app no Play Console
1. Play Console → **Criar app** → nome "Reinos Max", jogo, gratuito.
2. Pacote: `com.agsterr.reinosmax` (definido em `app/android/app/build.gradle.kts`).
3. Ficha da loja (textos prontos em `docs/LOJA.md`): ícone `docs/artes/icone-512.png`, destaque
   `docs/artes/destaque-1024x500-pt.png` e as **6 imagens de telefone** em `docs/play-store/pt/` (1080×1920, na ordem 1 a 6).
   Adicione as traduções **inglês (en-US)** e **espanhol (es-419/es-ES)** com os textos de `docs/LOJA.md` e as imagens de
   `docs/play-store/en/`, `docs/play-store/es/` e `destaque-1024x500-en/es.png`.
4. Política de privacidade: `docs/privacidade/index.html`. Com o GitHub Pages ligado (Settings → Pages → branch `main`,
   pasta `/docs`), o link fica `https://agsterr.github.io/age-of-empires/privacidade/`.
5. Classificação de conteúdo, público-alvo (**não** marque crianças: os anúncios podem ser personalizados) e
   "Segurança dos dados" (o AdMob coleta o ID de publicidade).
6. **O primeiro AAB precisa ser enviado à mão** (a API da Play não aceita o primeiro envio de um app novo): baixe o
   `app-release.aab` do artefato `reinos-max-android` de uma execução **assinada** do workflow e envie em
   Teste interno. Depois disso, os próximos sobem sozinhos.

## 2. Chave de assinatura (faça logo: sem ela o celular pede para desinstalar)
Sem os segredos da chave, o APK sai com uma chave de teste guardada no cache do GitHub, que muda a cada sessão nova
do agente (branch novo) ou depois de 7 dias sem build. Quando a assinatura muda, o Android não deixa atualizar: tem de
desinstalar e o progresso se perde. Com a chave nos segredos, todo APK (e todo envio para a Play) sai igual.

No Windows, na pasta do repositório (precisa do Java `keytool` e do GitHub CLI `gh` logado):
```powershell
powershell -ExecutionPolicy Bypass -File ferramentas\criar-chave.ps1      # cria %USERPROFILE%\chaves-reinosmax
powershell -ExecutionPolicy Bypass -File ferramentas\definir-segredos.ps1 # grava os 4 segredos ANDROID_KEY*
```
Guarde uma cópia da pasta `chaves-reinosmax` e a senha fora do repositório. Ative o **Play App Signing**.
O resumo de cada execução do workflow mostra o SHA-256 da assinatura do APK: se for igual ao do APK instalado, o
celular atualiza por cima.

## 3. AdMob
Crie o app no AdMob e **três blocos**: banner, intersticial e premiado. Ligue o AdMob ao app no Play Console.

## 4. Segredos e variáveis do GitHub (Settings → Secrets and variables → Actions)
| Segredo | Valor |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | saída do `base64` acima |
| `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_PASSWORD` | senhas da chave |
| `ANDROID_KEY_ALIAS` | `reinosmax` |
| `ADMOB_APP_ID` | `ca-app-pub-…~…` |
| `ADMOB_BANNER`, `ADMOB_INTERSTICIAL`, `ADMOB_PREMIADO` | `ca-app-pub-…/…` |
| `PLAY_SERVICE_ACCOUNT_JSON` | JSON da conta de serviço com acesso de "Lançamento" ao app no Play Console (pode ser a mesma dos outros jogos) |

| Variável | Valor |
|---|---|
| `PLAY_TRACK` | `internal` no começo; `alpha` para o teste fechado; `production` quando liberar |
| `PLAY_RELEASE_STATUS` | `draft` até o app ser aprovado a 1ª vez; depois `completed` (publica sozinho) |

Sem os segredos o CI ainda gera o APK, assinado com chave de teste e com anúncios de teste (serve para instalar no
celular: baixe o artefato `reinos-max-android`).

## 5. Como cada versão sobe
Cada push nos branches `main`, `claude/**` ou `ccr-*` roda: formatação → análise → testes → AAB e APK assinados →
confere o ID do AdMob no APK → **envia para a Play** na faixa `PLAY_TRACK` → abre o APK num emulador e falha se o jogo
fechar. O **versionCode** é `100 + número da execução` (sempre cresce); o nome da versão vem de `version:` no
`app/pubspec.yaml` (suba quando quiser marcar uma versão grande, ex.: 1.1.0).
Disparo manual: Actions → "Android e Play Store" → Run workflow (dá para escolher faixa e situação).
