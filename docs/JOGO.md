# Reinos Max — como o jogo funciona

Estratégia **em tempo real** (sem turnos), no celular em pé. Você cuida da sua vila: aldeões juntam recursos,
você constrói, treina um exército e derruba o Centro da Vila inimigo. Tudo acontece sozinho; você só dá as ordens.
Regras em `app/lib/jogo/` (Dart puro): `regras.dart` (números), `mundo.dart` (simulação), `comandante.dart`
(reinos inimigos e o Leo), `fases.dart` (40 fases e mapas).

## Recursos e aldeões
| Recurso | De onde vem | Ritmo |
|---|---|---|
| Comida | Frutinhas (150 cada moita) e **fazendas** (não acabam) | 0,9 por segundo |
| Madeira | Árvores (70 cada) | 0,75 por segundo |
| Ouro | Minas (250 cada) | 0,6 por segundo |

- O aldeão carrega até 10 e leva até o Centro da Vila; volta sozinho para a mesma fonte (ou a mais perto do mesmo tipo).
- **Toque numa fonte** e o aldeão mais perto vai buscar. No painel de baixo, o **+** de cada recurso manda mais um.
- Aldeão parado aparece como "parados!" em rosa; o Leo avisa e o botão **Fazer** põe todos para trabalhar.
- Fontes perto de prédios inimigos são perigosas: o Leo e os aldeões automáticos evitam.

## Prédios
| Prédio | Custo | Tempo | O que faz |
|---|---|---|---|
| Centro da Vila | — | — | Treina aldeões, guarda recursos, +5 de população, atira flechas (alcance 5,5) |
| Casa | 30 madeira | curto | +5 de população (máximo 50) |
| Fazenda | 40 madeira | 7 s | Comida sem fim, 1 aldeão |
| Quartel | 100 madeira | médio | Treina os soldados |
| Torre | 60 madeira + 30 ouro | médio | Atira nos inimigos perto |

Construir: **Construir → prédio → toque no mapa** (ou "Pôr no lugar que brilha"). Só perto do seu Centro (9 casas),
nunca em cima de árvore, mina ou outro prédio. Os aldeões escolhidos (ou o mais perto) vão erguer o prédio.

## Unidades
| Unidade | Custo | Vida | Ataque | Forte contra |
|---|---|---|---|---|
| Aldeão | 50 comida | 25 | 2 | — (trabalha) |
| Guerreiro | 50 comida + 20 madeira | 60 | 6 | Cavaleiro (×1,7) |
| Arqueiro | 40 madeira + 20 ouro | 35 | 4,5 (alcance 4,5) | Guerreiro (×1,5) |
| Cavaleiro | 70 comida + 50 ouro | 100 | 8 (rápido) | Arqueiro e catapulta (×2) |
| Catapulta | 120 madeira + 80 ouro | 70 | 18 (alcance 6) | Prédios (×4) |

- O treino cobra na hora e a unidade sai quando a barra enche (quem está na fila já conta na população).
- **Atacar!** manda todo o exército ao Centro inimigo, lutando com quem aparecer. Toque num soldado (duas vezes =
  todos do tipo) ou arraste para escolher um grupo; depois toque no mapa (ir) ou num inimigo (atacar).
- Soldado parado guarda o lugar: briga com quem chega perto e volta.

## Modo automático (botão Auto, a partir da fase 2)
A barra acima do mapa tem velocidade (1x/2x), **Auto** e os poderes. No Auto o jogador liga o que a vila faz sozinha:
- **Aldeões**: cria aldeões (até 16) e põe os parados para trabalhar onde falta recurso.
- **Construções**: casa quando a população vai lotar, fazenda quando a comida acaba, quartel, retoma obra parada.
- **Soldados**: treina no quartel o melhor soldado que dá para pagar.

Atacar e defender continuam com o jogador. A escolha fica salva para as próximas fases e não vale no tutorial.
Código: `Automatico` em `comandante.dart`, que usa a lista de conselhos do Leo (`Conselheiro.todos`).

## Objetivos
- **Derrubar o Centro**: destrua o Centro da Vila de todos os reinos inimigos.
- **Sobreviver**: ondas chegam pela borda de cima; vença quando todas acabarem.
- **Juntar**: colete a quantidade pedida (conta tudo que foi coletado, não o que sobrou no estoque).
- Perder o seu Centro da Vila é derrota. **Segunda chance** (anúncio premiado, uma vez): o Centro volta no mesmo lugar,
  os inimigos em volta fogem e chegam 3 soldados.
- **Estrelas** pelo tempo: 3 até a meta da fase, 2 até meta + metade, 1 só por vencer.

## Poderes (a partir da fase 5)
| Poder | O que faz | Preço no Tesouro |
|---|---|---|
| Reforço | 3 soldados aparecem no Centro (cavaleiros, se já liberados) | 40 moedas ou 1 anúncio |
| Carroça | +100 de comida, madeira e ouro | 60 moedas ou 1 anúncio |

## O Leo (conselheiro) e os reinos inimigos (`comandante.dart`)
O **Conselheiro** olha a vila e diz a coisa mais importante a fazer, nesta ordem: defender quando há inimigo perto,
retomar obra parada, fazer fazenda quando a comida acabar, pôr parados para trabalhar, casa quando a população lotar,
mais aldeões (até 16), quartel, soldados, ouro, atacar quando o exército é maior que o do inimigo (contando as torres).
O botão **Fazer** executa. O mesmo Conselheiro é o **piloto automático** dos testes.

O **Comandante** joga pelos reinos inimigos com os mesmos comandos que você: põe aldeões para trabalhar, treina mais,
constrói casa, quartel, fazendas e torres, guarda um exército em casa e, de tempos em tempos, manda uma leva contra você.

| Nível | Aldeões | Comportamento |
|---|---|---|
| 0 | 4 | Quase parado; no tutorial nunca ataca |
| 1 | 6 | Ataques pequenos e espaçados |
| 2 | 9 | Ataques maiores, mais tipos de soldado, torres |
| 3 (imperador) | 12 | Exército misto, ataques frequentes |

## Fases (`fases.dart`)
Mapa de 20×28 casas, sua vila embaixo, inimigos em cima (ou nos cantos, com dois rivais). Cada base tem frutinhas,
mina e mata; há mais madeira e ouro no meio. O mesmo número de fase sempre gera o mesmo mapa.
Libera: fazenda na fase 2, torre na 3, arqueiro na 6, cavaleiro na 11, catapulta na 21. Fase 10 de cada era é o chefe
(inimigo com quartel, guardas e torre).

| Fase | Era | Objetivo | Inimigos (nível) | Meta 3★ | Novidade |
|---|---|---|---|---|---|
| 1 | pedra | Derrubar o Centro | n0 | 4:40 | tutorial |
| 2 | pedra | Juntar 300 comida + 200 madeira | — | 2:20 | juntar, fazenda |
| 3 | pedra | Sobreviver a 3 ondas | — | 5:30 | sobreviver, torre |
| 4 | pedra | Derrubar o Centro | n0 | 5:50 |  |
| 5 | pedra | Juntar 200 ouro + 200 madeira | n1 | 2:40 | poderes |
| 6 | pedra | Derrubar o Centro | n1 | 6:10 | arqueiro |
| 7 | pedra | Sobreviver a 3 ondas | — | 5:30 |  |
| 8 | pedra | Derrubar o Centro | n1 | 6:30 |  |
| 9 | pedra | Sobreviver a 3 ondas | — | 5:30 |  |
| 10 | pedra | Derrubar o Centro | n1 | 9:30 | chefe |
| 11 | bronze | Derrubar o Centro | n1 | 5:10 | cavaleiro |
| 12 | bronze | Juntar 500 comida + 380 madeira | n1 | 3:00 |  |
| 13 | bronze | Sobreviver a 4 ondas | — | 6:30 |  |
| 14 | bronze | Derrubar o Centro | n1 | 5:10 |  |
| 15 | bronze | Juntar 280 ouro + 280 madeira | n1 | 3:00 |  |
| 16 | bronze | Derrubar o Centro | n2 | 9:20 |  |
| 17 | bronze | Sobreviver a 4 ondas | — | 6:30 |  |
| 18 | bronze | Derrubar o Centro | n2 | 7:00 |  |
| 19 | bronze | Sobreviver a 4 ondas | — | 6:30 |  |
| 20 | bronze | Derrubar o Centro | n2 | 15:40 | chefe |
| 21 | medieval | Derrubar o Centro | n2 | 10:10 | catapulta |
| 22 | medieval | Juntar 600 comida + 460 madeira | n1 | 3:30 |  |
| 23 | medieval | Sobreviver a 4 ondas | — | 6:20 |  |
| 24 | medieval | Derrubar o Centro | n2 | 5:10 |  |
| 25 | medieval | Juntar 360 ouro + 360 madeira | n1 | 3:40 |  |
| 26 | medieval | Derrubar o Centro | n2, n2 | 5:20 | dois inimigos |
| 27 | medieval | Sobreviver a 4 ondas | — | 7:30 |  |
| 28 | medieval | Derrubar o Centro | n2, n2 | 7:10 |  |
| 29 | medieval | Sobreviver a 4 ondas | — | 6:30 |  |
| 30 | medieval | Derrubar o Centro | n2, n2 | 6:10 | chefe |
| 31 | imperial | Derrubar o Centro | n2 | 4:50 |  |
| 32 | imperial | Juntar 700 comida + 540 madeira | n1 | 3:30 |  |
| 33 | imperial | Sobreviver a 5 ondas | — | 8:00 |  |
| 34 | imperial | Derrubar o Centro | n2, n2 | 6:10 |  |
| 35 | imperial | Juntar 440 ouro + 440 madeira | n1, n1 | 4:00 |  |
| 36 | imperial | Derrubar o Centro | n3, n3 | 6:10 | imperador |
| 37 | imperial | Sobreviver a 5 ondas | — | 7:20 |  |
| 38 | imperial | Derrubar o Centro | n3, n3 | 7:10 |  |
| 39 | imperial | Sobreviver a 5 ondas | — | 9:20 |  |
| 40 | imperial | Derrubar o Centro | n3 | 16:40 | chefe |

A meta de 3 estrelas vem da simulação (`metaSimulada` em `fases.dart`): o maior tempo do piloto automático seguindo o
Leo a cada 1,5 s e a cada 4 s, mais 15%. Recalcular depois de mexer em regra, fase ou inteligência:
`flutter test test/equilibrio_test.dart --dart-define=PROCURAR=true` e copiar a lista impressa.
`test/equilibrio_test.dart` confere que toda fase é vencida seguindo o Leo e que as 3 estrelas são alcançáveis.

## Tutorial (fase 1)
O Leo guia 10 passos, com a mãozinha apontando no mapa ou no botão: tocar no Centro → criar aldeão → tocar numa árvore
→ tocar nas frutinhas → Construir → Casa → Construir → Quartel → tocar no quartel → treinar 4 guerreiros → Atacar!
O inimigo da fase 1 tem só 2 aldeões e um Centro mais fraco, e nunca ataca. Cada novidade (fazenda, torre, ondas,
juntar, arqueiro, cavaleiro, catapulta, dois inimigos, imperador, poderes, nova era) aparece num balão do Leo, uma vez,
com o tempo parado.
