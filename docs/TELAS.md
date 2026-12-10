# Telas e artes

Toda a arte (mapa, aldeões, soldados, prédios, o Leo, ícone, céu) é desenhada em código, com a fonte **Fredoka** (licença OFL,
`app/assets/fontes/OFL.txt`). Não há imagens para manter.

## Regerar as capturas (`docs/telas/`) e as artes (`docs/artes/`, `docs/play-store/`)
```bash
cd app
flutter test --dart-define=CAPTURAS=true
```
Os testes de tela rodam sempre (e falham se algo estourar o layout); só salvam PNG com `CAPTURAS=true`.
Tamanhos testados: celular comum (360×780), **celular pequeno com fonte 1,3×** (320×600) e tablet (800×1280).
O banner aparece como uma faixa cinza "Anúncio (banner)" nas capturas, para mostrar o espaço que ele ocupa.

| Arquivo | O que mostra |
|---|---|
| `01-inicio` | Tela inicial |
| `02-fases` | Fases por era |
| `03-partida`, `04-centro`, `05-construir`, `06-ataque` | Partida em tempo real, Centro escolhido, menu Construir, exército atacando |
| `07-vitoria`, `08-derrota` | Resultado |
| `09-tesouro` | Loja de poderes |
| `10-tutorial-01..12` | Tutorial passo a passo da fase 1 (do "Olá" até a vitória) |
| `11-como-jogar-1..5` | Como jogar |
| `12-medieval`, `13-imperial` | Eras mais adiante (dois inimigos, neve) |
| `14-inicio-en`, `15-partida-es` | Inglês e espanhol |
| `16-dica-poderes`, `17-dica-bronze` | Balões de novidade do Leo |
| `18-auto`, `19-auto-ligado` | Painel do modo automático e a barra com ele ligado |
| `29-continuar-inicio`, `29-pausa-salva` | Partida salva: botão Continuar no início e o aviso na pausa |
| `20..28-pequena-*` | Celular pequeno com fonte grande (`28`: três reinos no mapa grande) |
| `30-tablet-partida`, `31-tablet-inicio`, `32-tablet-lendaria` | Tablet |
| `40-ouro-rio` | Era do Ouro: outono, rio e pontes |
| `41-lendaria-tres-reinos`, `42-lendaria-arrastado` | Mapa grande com mapinha e botão da vila; depois de arrastar o dedo |
| `43-vila` | Vila com mercado, forja, mina, madeireira, viveiro, muro de pedra, torre forte e veteranos com estrelas |
| `44-mercado`, `45-forja` | Painel do mercado (vender/comprar) e da forja (tecnologias prontas e pesquisando) |
| `46-construir-tudo`, `46-construir-tudo-rolado` | Lista de construir rolando de lado com todos os prédios |
| `47-heroi` | Soldado Herói escolhido (posto no painel) |
| `48-pequena-mercado`, `48-pequena-forja`, `49-tablet-vila` | Mercado e forja na tela pequena e no tablet |
| `50-livre-escolha`, `50-livre-continuar`, `51-livre-dica` | Modo livre: escolher vizinhos, paz/guerra e era; com reino salvo (pergunta continuar ou começar de novo); dica do Leo (`fluxo_test`) |
| `52-armadilhas` | Estacas disparando, buraco, fogo aceso e areia movediça na frente da vila, com saque subindo |
| `53-centro-pesquisa`, `54-centro-batalha` | Painéis dos centros (Disciplina trancada até o Treinamento) |
| `55-construir-armadilhas` | Fim da lista de construir com os centros e as armadilhas |
| `56-pequena-livre`, `56-pequena-livre-rolada`, `57-pequena-centro-batalha` | Modo livre (com "Recursos no começo" em Muitos) e centro de batalha na tela pequena |
| `60-qg-cidade-arrumada`, `61-qg-painel` | Exército guardado no Quartel General (plaquinha com o número) e o painel Soltar/Guardar |
| `63-estrategias`, `64-ataque-predios`, `65-pequena-estrategias` | Painel "Como atacar?" (com catapulta), o exército indo nas casas e o painel na tela pequena |
| `66-fogo`, `67-apagar`, `68-estrategias-fogo` | Casas inimigas em chamas, aldeões apagando a sua (botão Apagar) e o Atacar! com "Atear fogo" |
| `69-formacao-escolha`, `70-formacao-cunha` | Painel do Atacar! com a Cunha escolhida e o exército marchando em V (guerreiros na frente, arqueiros atrás) |
| `71-conquista` | Reino vermelho conquistado: a vila fica azul e aparece o aviso |
| `72-deserto`, `73-gelo` | Cenários do modo livre: deserto (palmeiras, cactos, oásis) e gelo (pinheiros, lagos) |
| `74-mar-barco` | Mar no meio do mapa, portos dos dois lados e um barco levando 6 soldados |
| `75-bichos` | Floresta cheia no modo livre, urso e bando de lobos atacando a vila |
| `76-canto-do-mapa` | Arrastado até o canto: o mapa passa da borda e o reino do canto sai de baixo do mapinha |
| `77-mapinha-fechado` | Mapinha fechado pelo botão do canto (só os botões de abrir e de ir para a vila) |
| `78-domesticar-lobo` | Aldeão indo domesticar um lobo; dois cães do reino com lenço azul perto da vila |
| `79-leo-domar` | Lobo perto da vila: o Leo sugere domesticar com o botão Fazer |
| `80-navios` | Dois navios de guerra azuis e um vermelho no mar; Porto escolhido com Barco e Navio de guerra |
| `81-reino-novo` | Modo livre: reino novo chegou depois que o vermelho caiu; aviso com o jeito dele (ex.: Reino Fortaleza) |
| `56-pequena-livre-cenario` | Escolha de cenário, mar e tamanho do mapa na tela pequena |
| `58-tablet-livre`, `59-tablet-livre-partida` | Modo livre no tablet: escolha e partida com 3 vizinhos em guerra |

Artes da loja (`test/artes_test.dart`): `docs/artes/icone-512.png`, `icone-adaptativo-frente.png`,
`destaque-1024x500-{pt,en,es}.png` e `docs/play-store/{pt,en,es}/1..6.png` (1080×1920).

## Ícones do Android
Depois de regerar as artes, atualize os mipmaps e a imagem da abertura:
```bash
cd app/android/app/src/main/res && python3 - <<'PY'
from PIL import Image
base = Image.open('../../../../../../docs/artes/icone-512.png').convert('RGBA')
frente = Image.open('../../../../../../docs/artes/icone-adaptativo-frente.png').convert('RGBA')
for d, px in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.items():
    base.resize((px, px), Image.LANCZOS).save(f'mipmap-{d}/ic_launcher.png')
    frente.resize((px * 9 // 4, px * 9 // 4), Image.LANCZOS).save(f'mipmap-{d}/ic_launcher_foreground.png')
frente.resize((288, 288), Image.LANCZOS).save('drawable-nodpi/abertura_icone.png')
PY
```
| `05-construir-exercito` | Menu Construir com as abas Economia, Exército e Defesa; aba Exército escolhida |
