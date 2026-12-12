# Reinos Max — como o jogo funciona

Estratégia **em tempo real** (sem turnos), no celular em pé. Você cuida da sua vila: aldeões juntam recursos,
você constrói, treina um exército e derruba o Centro da Vila inimigo. Tudo acontece sozinho; você só dá as ordens.
Regras em `app/lib/jogo/` (Dart puro): `regras.dart` (números), `mundo.dart` (simulação), `comandante.dart`
(reinos inimigos e o Leo), `fases.dart` (70 fases e mapas).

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
| Madeireira (fase 4) | 60 madeira | 10 s | Depósito de madeira: construa perto de 2+ árvores (até 15 casas do Centro) |
| Muro (fase 7) | 6 madeira | 3 s | 260 de vida, barra o inimigo; seus aldeões e soldados passam (portão). Coloca vários seguidos |
| Mercado (fase 8) | 120 madeira | 18 s | Vender/comprar 100 de comida ou madeira por ouro; +0,12 ouro/s de comércio |
| Forja (fase 9) | 110 madeira | 16 s | Pesquisa tecnologias (uma por vez em cada forja) |
| Mina de ouro (fase 12) | 80 madeira | 12 s | Encostada num veio de ouro, **em qualquer lugar do mapa**: tira 0,45 ouro/s sozinha e guarda o ouro dos aldeões |
| Viveiro (fase 13) | 40 comida + 20 madeira | 8 s | Plantação de árvores: madeira sem fim com 1 aldeão (como a fazenda) |
| Poço (fase 14) | 30 madeira + 15 ouro | 6 s | Aldeões apagam incêndio ×2,5 até 7 casas dele; não pega fogo |
| Balista (fase 22) | 100 madeira + 60 ouro | 14 s | Torre anti-catapulta: alcance 7, dano 12 (×3,5 em catapulta, ×1,5 em cavaleiro), mira primeiro nelas |
| Quartel General (fase 7) | 160 madeira + 80 ouro | 22 s | Guarda até 30 soldados escondidos (veja abaixo) |
| Centro de pesquisa (fase 15) | 150 madeira + 50 ouro | 20 s | Pesquisa as tecnologias da economia |
| Centro de batalha (fase 16) | 150 madeira + 80 ouro | 22 s | Pesquisa as tecnologias do exército |
| Estacas (fase 17) | 30 madeira | 3 s | Armadilha: 45 de dano em quem pisa, depois some |
| Buraco (fase 17) | 15 madeira + 20 comida | 4 s | Armadilha: 20 de dano e o inimigo fica preso 6 s |
| Fogo (fase 17) | 40 madeira + 20 ouro | 3 s | Armadilha: acende por 6 s e queima (9/s) quem estiver a 1,5 casa |
| Areia movediça (fase 19) | 20 madeira + 40 ouro | 6 s | 2×2, fica para sempre: inimigo anda a 35% e perde 2 de vida/s |
| Torre eólica (fase 61) | 90 madeira + 60 ouro | 14 s | +1 de energia |
| Estação de água (fase 62) | 140 madeira + 80 ouro | 20 s | 2×2. Água potável: +10 de população e de teto (até 2 estações contam); cura na base ×2 |
| Usina solar (fase 66) | 100 madeira + 160 ouro | 22 s | 2×2, +2 de energia |

**Energia e água (Era Moderna, `energia`, `tetoDe`, `temAgua` em `mundo.dart`):** a energia é a soma das eólicas (+1)
e usinas solares (+2) prontas, até 6 (`energiaMaxima`). Cada ponto deixa o treino e a pesquisa 10% mais rápidos
(`ritmoDaEnergia`), e o **tanque só sai de um quartel de vila com energia**. Casas param no teto de sempre (50; 80 no
modo livre); cada estação de água sobe esse teto em 10 (até +20). Com água, a cura perto da base é de 6/s em vez de 3/s.

**Mercado:** o preço começa em 100 ouro por 100 (vender paga 80%). Cada venda baixa 6 e cada compra sobe 6
(entre 25 e 300) — vender muito da mesma coisa rende cada vez menos.

**Tecnologias (Forja):**
| Tecnologia | Custo | Tempo | Efeito |
|---|---|---|---|
| Armas | 100 comida + 60 ouro | 30 s | Soldados batem ×1,2 |
| Armaduras | 100 comida + 60 ouro | 30 s | Soldados com +20% de vida |
| Torres fortes | 120 madeira + 80 ouro | 35 s | Torre e Centro: +50% de vida, ×1,5 de dano, +1 de alcance (bandeira dourada) |
| Muros de pedra | 100 madeira + 40 ouro | 25 s | Muros com o dobro de vida (desenho de pedra) |
| Ferramentas | 80 comida + 80 madeira | 25 s | Aldeões coletam ×1,2 |

**Tecnologias do Centro de pesquisa e do Centro de batalha** (uma por vez em cada prédio):
| Tecnologia | Onde | Custo | Tempo | Efeito |
|---|---|---|---|---|
| Agricultura | pesquisa | 60 comida + 100 madeira | 25 s | Fazendas e viveiros rendem ×1,25 |
| Mineração | pesquisa | 80 comida + 120 madeira | 30 s | Minas de ouro ×1,5; aldeões cavam ×1,15 |
| Comércio | pesquisa | 100 comida + 100 madeira | 30 s | Mercado paga 90% na venda e o comércio dá o dobro |
| Engenharia | pesquisa | 150 madeira + 50 ouro | 35 s | Obras ×1,5 mais rápidas |
| Treinamento | batalha | 150 comida + 80 ouro | 35 s | Soldados nascem Veteranos (1★) |
| Disciplina | batalha | 250 comida + 150 ouro | 45 s | Soldados nascem Elite (2★); precisa do Treinamento |
| Marcha | batalha | 120 comida + 60 madeira | 30 s | Soldados andam ×1,15 |
| Balística | batalha | 150 madeira + 100 ouro | 40 s | Arqueiros e catapultas: +1 de alcance |

**Armadilhas** (`_passoArmadilhas` em `mundo.dart`): não bloqueiam o caminho, só disparam com inimigos (os seus passam
por cima). Podem ser postas mais longe do Centro (até 16 casas), uma atrás da outra; o "lugar que brilha" escolhe a
frente da vila. Estacas, buraco e fogo somem depois de disparar; a areia fica.

**Saque:** derrubar um prédio inimigo dá 40% do custo dele; matar um aldeão inimigo dá a carga que ele levava;
derrubar o último Centro de um reino **conquista o reino** (`Mundo._conquistar`): o Centro fica de pé com 40% da
vida, agora seu, e todos os prédios, aldeões e soldados que sobraram (até os do QG) passam para o seu lado, mais
metade do estoque dele. Com dois ou mais Centros, constrói-se perto de qualquer um. Na campanha isso também vence a
fase de derrubar o Centro.
O Centro conquistado vira uma **vila que trabalha para você** (`Predio.conquistado`): se sobraram menos de 4
aldeões, os moradores voltam (`moradoresDaConquista`); a cada 5 s ela treina sozinha um aldeão (pagando do seu
estoque) até ter 8 trabalhando (`aldeoesDaVila`, contados por `Unidade.vila`); e paga impostos o tempo todo
(`impostos`: 0,4 de comida e madeira e 0,2 de ouro por segundo).

Aldeões escolhidos + toque na **Mina** (ou na **Madeireira**): vão tirar ouro do veio (ou madeira da árvore) mais
perto dela.

Construir: **Construir → prédio → toque no mapa** (ou "Pôr no lugar que brilha"). Só perto do seu Centro (9 casas),
nunca em cima de árvore, mina ou outro prédio. Os aldeões escolhidos (ou o mais perto) vão erguer o prédio.

## Unidades
| Unidade | Custo | Vida | Ataque | Forte contra |
|---|---|---|---|---|
| Aldeão | 50 comida | 25 | 2 | — (trabalha) |
| Guerreiro | 50 comida + 20 madeira | 60 | 6 | Cavaleiro (×1,7) |
| Arqueiro | 40 madeira + 20 ouro | 35 | 4,5 (alcance 4,5) | Guerreiro (×1,5) |
| Cavaleiro | 70 comida + 50 ouro | 100 | 8 (rápido) | Arqueiro e catapulta (×2) |
| Catapulta | 120 madeira + 80 ouro | 70 | 18 (alcance 6) | Prédios (×4), tanque (×2) |
| Tanque (fase 63) | 120 madeira + 200 ouro | 360 | 15 (alcance 3,5; lento) | Guerreiro e arqueiro (×1,5), prédios (×2,5) |

- **Tanque:** precisa de energia na vila (eólica ou usina solar). É fraco contra as armas antitanque: a **balista** faz
  ×3 nele e a catapulta ×2. A balística não aumenta o alcance do canhão.

- O treino cobra na hora e a unidade sai quando a barra enche (quem está na fila já conta na população).
- **Atacar!** manda todo o exército ao Centro inimigo, lutando com quem aparecer. Toque num soldado (duas vezes =
  todos do tipo) ou **segure o dedo e arraste** para escolher um grupo; depois toque no mapa (ir) ou num inimigo (atacar).
- **Andar pelo mapa:** arraste o dedo (um dedo move, dois dedos dão zoom). No mapa grande aparece o mapinha no canto
  (tocar ou arrastar nele leva a câmera) e o botão da casinha volta para a sua vila. Com o mapinha aberto dá para
  arrastar o mapa um pouco além das bordas de cima e da direita (`Disposicao.folgaDoMapinha`), assim o reino do canto
  sai de baixo dele; o botão ao lado da casinha fecha e abre o mapinha. Com mais de 6 prédios liberados, o menu Construir se divide em abas: **Economia**, **Exército** e **Defesa** (`_categoriaDe`). Ao escolher um prédio para construir
  ou seguir o conselho do Leo, a câmera vai sozinha até o lugar.
- Soldado parado guarda o lugar: briga com quem chega perto e volta.
- **Veteranos (seus soldados):** ganham experiência batendo (+0,15), derrubando (+1,15) e batendo em prédios (+2).
  4 xp = **Veterano** (1★), 10 = **Elite** (2★), 20 = **Herói** (3★, rosa); cada estrela dá +15% de vida e de dano.
  Elite escolhe o inimigo contra o qual é forte; arqueiro de elite recua de quem luta de perto; herói se cura (1/s).
- Muro inimigo no caminho: o soldado derruba e depois retoma o ataque de onde parou (aldeão procura outro caminho).

## Cura na base
Ferido que fica a até 3 casas do Centro, do quartel ou do Quartel General (barco e navio: 3,5 do porto) se cura
3 de vida por segundo (`Mundo.curaNaBase`), se não apanhou nos últimos 5 s e não está brigando. Quem está guardado
no QG também se cura. Vale para todos os reinos.

## Partida salva
A partida em andamento fica salva no aparelho (`Progresso.partidaSalva`, uma por vez): a cada 5 s de jogo, ao pausar,
ao sair da fase e quando o app vai para o fundo ou é fechado. O tempo de jogo também volta, então as estrelas contam o
tempo total. Na tela inicial o botão grande vira **CONTINUAR** (fase e tempo) e no mapa de fases a fase salva tem um
selinho; abrir essa fase continua de onde parou. Vencer, perder ou "Recomeçar a fase" apaga o salvo. O tutorial (fase 1)
não salva. O terreno (rio, pontes) é refeito pela fase; o resto (prédios, unidades, recursos, fontes, reinos inimigos)
vem do salvo (`Jogo.salvar` / `Jogo.continuar`).

## Modo automático (botão Auto, a partir da fase 2)
A barra acima do mapa tem velocidade (1x/2x), **Auto** e os poderes. No Auto o jogador liga o que a vila faz sozinha:
- **Aldeões**: cria aldeões (até 16) e põe os parados para trabalhar onde falta recurso.
- **Construções**: casa quando a população vai lotar, fazenda quando a comida acaba, quartel, retoma obra parada.
- **Soldados**: treina no quartel o melhor soldado que dá para pagar.

Atacar e defender continuam com o jogador. A escolha fica salva para as próximas fases e não vale no tutorial.
Código: `Automatico` em `comandante.dart`, que usa a lista de conselhos do Leo (`Conselheiro.todos`).

## Conselhos de economia do Leo
Com a floresta a mais de 6 casas do Centro e 3+ lenhadores, ele sugere a **Madeireira**; sem árvores, o **Viveiro**;
com mercado e muita comida/madeira mas pouco ouro, **vender**; com 8+ soldados e nenhum invasor, **pesquisar** na Forja
(armas, armaduras, ferramentas, e torres/muros se você tiver). Os reinos inimigos das fases não usam mercado, forja nem
mina (o equilíbrio das fases continua o mesmo); no modo livre eles constroem madeireira e mina.

## Estratégias de ataque (a partir da fase 2; explicadas na 6)
**Atacar!** abre o painel "Como atacar?" (vale para os soldados escolhidos ou para o exército todo, com o QG):
| Estratégia | O que fazem |
|---|---|
| Pela frente | Vão ao Centro inimigo brigando com o que aparecer (o de sempre) |
| Aldeões | Caçam os aldeões inimigos, um atrás do outro, sem parar para derrubar prédios |
| Casas e prédios | Derrubam a vila: casas primeiro, o Centro por último (muros só se estiverem no caminho) |
| Direto ao Centro | Vão no Centro da Vila (brigam só com soldado que encostar) |
| Atear fogo (fase 14) | Põem fogo nos prédios inimigos, um atrás do outro (arqueiro acende de longe, com flecha de fogo) |
| Recuar | Voltam para casa sem parar para brigar e entram no QG, se tiver vaga |

Em qualquer estratégia as **catapultas** miram primeiro muros, torres e balistas e não param para brigar.
Cada soldado guarda a estratégia (`Unidade.foco`, vai no salvo) e escolhe o próximo alvo sozinho depois de cada
briga; mandar o soldado para outro lugar apaga a estratégia. No tutorial o botão ataca direto. Os reinos inimigos e o
Leo continuam com o ataque "pela frente".

## Formação dos soldados (no painel do Atacar!)
- Quatro formações: **Linha** (até 8 lado a lado), **Bloco** (quadrado), **Cunha** (em V, ponta para a frente) e
  **Espalhada** (vão afastados, bom contra catapulta). Tocar de novo na escolhida desliga (volta ao jeito antigo).
- Vale para 2 ou mais soldados do jogador: quem luta de perto (cavaleiro, depois guerreiro) vai na frente, arqueiros
  atrás e catapultas no fundo, virados para onde vão. Todos andam no passo do mais lento (`Unidade.ritmo`) até a briga.
- A escolha fica guardada no progresso e na partida salva. Os reinos inimigos e o Leo não usam formação (o equilíbrio
  das fases não muda).

## Fogo (a partir da fase 14 e no modo livre)
- **Atear:** tocar num prédio inimigo → "Atear fogo" (os soldados escolhidos ou os 4 mais perto) ou a estratégia
  "Atear fogo" do Atacar!. O fogo começa em 0,35, cresce 0,05/s até 1 e tira até 2,2% da vida por segundo; prédio
  encostado pega fogo (chance de 12%/s com o fogo no máximo). Quem pôs o fogo leva o crédito (saque, fim da paz).
- **Não queimam:** armadilhas, poço, mina e muro de pedra.
- **Apagar:** tocar no prédio em chamas → "Apagar o fogo" (os 3 aldeões mais perto); cada um apaga 0,09/s
  (×2,5 com poço perto). O Leo avisa ("Fogo na vila!") e o modo automático manda apagar. Os reinos inimigos apagam
  sozinhos; no modo livre (a partir do Bronze) eles também atacam com fogo um ataque sim, outro não.

## Quartel General e exército escondido
- **Quartel General (QG, fase 7):** soldado novo vai direto para dentro dele, e soldado parado na cidade (até 12 casas
  do Centro) sem inimigo perto volta sozinho depois de 5 s. Guardados somem do mapa (a cidade fica arrumada), não
  levam dano e o inimigo não os vê; contam na população. Saem sozinhos quando um inimigo chega a 8 casas do QG (ou a 6
  do Centro), com **Atacar!**, ao tocar num inimigo, com **Soltar** no painel e se o QG cair. **Guardar** no painel
  recolhe o exército. Só o jogador usa (os reinos inimigos não constroem QG).
- **Exército inimigo escondido:** soldado inimigo parado na vila dele (até 12 casas do Centro) não aparece no mapa
  nem no mapinha; aparece quando sai para atacar ou defender, ou quando um dos seus chega a 7 casas
  (`Mundo.escondido`, só o desenho: a briga é a mesma). O Leo continua sabendo o tamanho do exército inimigo.

## Modo livre (`ModoLivre` em `fases.dart`, tela `livre_tela.dart`)
Botão **MODO LIVRE** na tela inicial. Sem vitória nem relógio: viver no reino. O jogador escolhe 0 a 3 reinos
vizinhos, **em paz** ou **em guerra**, e a era (só as já liberadas nas fases). Mapa grande, tudo liberado, poderes
valem. Partida salva à parte (`Progresso.partidaLivre`); "Novo reino" sorteia outro mapa. Ao abrir o modo livre com
  reino salvo, a tela pergunta logo: **Continuar** ou **Começar de novo** (que só fecha a pergunta; o salvo só some
  ao tocar em "Novo reino").
- **Em paz:** os vizinhos não atacam; se os seus soldados chegarem perto do Centro deles (9 casas) ou se alguém ferir
  alguém, entram em guerra (`Mundo.emPaz`, `hostis`). Torres não atiram em quem está em paz.
- **Em guerra:** ataques a partir de 6 min, a cada ~2 min, ondas que crescem até um teto pela era.
- **Ninguém é amigo:** os reinos brigam entre si (`hostis`; a paz é só com o jogador). O comandante escolhe o alvo mais
  fácil entre o jogador e os outros reinos; os guardas defendem a própria vila mas não ficam se gastando na fronteira
  (`_brigaDeFronteira`: só brigam com outro reino a até 5 casas dos prédios deles). Reino recém-chegado tem 150 s para
  crescer sem ser atacado por outro reino (`Mundo.nasceuEm`, `tempoDeCrescer`), e nasce a 13+ casas dos outros.
- Perder o Centro acaba com aquele reino (apaga o salvo).
- **Sem nada engessado:** o jogador constrói em qualquer canto do mapa (`Mundo.obraLivre`), só não a menos de 7 casas
  de um Centro inimigo (`distanciaDoInimigo`); a madeireira ainda precisa de árvores e a mina de um veio de ouro.
  Os vizinhos seguem a regra de sempre.
- **Auto e Leo no modo livre:** querem 24 aldeões (mais 8 por Centro a mais, até 60; `Conselheiro.metaDeAldeoes`)
  em vez de 16, e mantêm gente no ouro: se há menos aldeões no ouro que o peso dele pede, mandam mais
  (`Conselho.ouro`); com menos de 200 de ouro e comida ou madeira sobrando, o peso do ouro sobe de 0,22 para 0,35.
- **População até 80** (`populacaoMaximaDoLivre`, `Mundo.tetoDePopulacao`): como os vizinhos, o jogador precisa de
  casas (+5 cada; o Centro +5) e o teto é 80, mais 40 por vila conquistada, até 4 reinos = 200
  (`Mundo.tetoDasCasas`, `reinosQueContam`, `populacaoPorReino`; mais que isso pesa no celular). Vale para os vizinhos
  também. Nas fases o teto é 50. No topo aparece população/limite.
- **Exército até 60% da população** (`Mundo.parteDoExercito`, `limiteDoExercito`, `cabeSoldado`; só no modo livre): o
  resto fica para os aldeões. Soldados em campo, guardados, a bordo e na fila contam; cães e barcos não. Tentar treinar
  com o exército cheio mostra um aviso, e o Leo não sugere treinar.
- **O ouro volta:** a cada 180 s (`Jogo.voltaDoOuro`), se há menos de 6 veios de ouro por reino no mapa, aparece um
  veio novo (3–4 pedaços) num lugar livre a 8+ casas dos Centros (`Mundo.veioNovo`), com aviso.
- **Terras novas** (`ModoLivre.terras`, ligado nos reinos novos em Enorme e Gigante; Grande e reinos salvos antes
  ficam como eram): o mundo é maior (Enorme 70x80, Gigante 90x100), mas só o miolo de 30x40 (com você e os vizinhos)
  começa aberto. O resto é **névoa roxa** em blocos de 10x10 (`Mundo.blocoDeTerra`): ninguém anda nem constrói nela.
  O bloco se abre (`Mundo.abrirTerras`, a cada 1 s em `_passoDeTerras`) quando **uma vila conquistada** tem o bloco a
  até 24 casas (`raioDaConquista`) ou quando **um soldado seu** chega colado na borda (explorador). Aparece o aviso
  "Terras novas!" e cada bloco ganha bosques, minas, frutas e bichos (`aoAbrirTerra` → `_espalhar` com `fino`),
  sorteados pela semente do reino (sem lagos). As terras abertas ficam no salvo (`'terras'`); o bloco aberto nunca fecha.
  Reinos novos e bandos de bichos só aparecem em terra aberta (`areaAberta` dosa os bichos).
- **Limites para o celular não travar** (só no modo livre): cada reino tem no máximo 120 prédios
  (`maximoDePrediosDoLivre`, muros e armadilhas contam; `Mundo.obrasNoLimite`) e o mundo todo comporta 240 pessoas
  vivas (`maximoDeGenteNoMundo`, reinos e bichos; `Mundo.mundoCheio`): passou disso ninguém treina até alguém cair.
  O jogador vê os avisos "prédios demais" e "mundo lotado"; os vizinhos simplesmente esperam.
- **Tamanho do mapa** (`ModoLivre.tamanho`, `tamanhosDoLivre`): Grande 30x40, Enorme 46x64 (padrão), Gigante 64x90
  (os dois últimos, nos reinos novos, são o tamanho do mundo com terras novas: veja acima).
  Nos mapas novos há bosques, minas e frutas espalhados pelo mapa todo (`_espalhar`).
- **Cenário** (`Cenario`): Campo; Deserto (areia, palmeiras e cactos, metade das árvores, mais ouro, oásis com
  frutas); Gelo (neve, pinheiros, lagos, metade das frutas). Só muda o mapa e o desenho, não as regras.
- **Mar** (`ModoLivre.mar`): um mar de ponta a ponta no meio, sem ponte. **Porto** (2x2, 150 madeira) encostado
  na água faz **Barco** (140 madeira, 240 de vida, não briga, leva 10). Mandou alguém para a outra terra? Ele vai
  até a margem, o barco busca, atravessa e deixa todos seguindo a ordem (`Tarefa.embarcar/buscar/levar`,
  `Mundo.abordo`). Barco afundado leva quem está dentro. Sem barco, ninguém anda na água e aparece um aviso. O passo de quem é de terra nunca entra na água (e o do barco nunca sai dela): sem caminho, a unidade desliza pela margem ou para ali (`Mundo._passo`). O barco só espera numa margem aonde dá para chegar a pé (`_chaoAlcancavel`); se não der, quem ia embarcar procura outro barco. Os
  vizinhos também fazem porto e barco quando o mar os separa do jogador.
- **Navio de guerra** (`TipoUnidade.navio`, no Porto: 160 madeira e 60 ouro; 320 de vida, ataque 9, alcance 7):
  anda só na água, vigia perto do porto e atira em barcos, em quem está na margem e nos prédios da costa (dano dobrado
  em prédios e barcos, mais forte contra catapulta e arqueiro). Fica parado quando já alcança o alvo, então derruba
  torres sem entrar no alcance delas. Não entra no exército de terra (escolha o navio e toque no alvo).
- **Da terra contra barcos:** quem briga de perto não alcança a água (desiste); arqueiro vai até a margem e atira;
  torre atira; **balista** faz 2,5 vezes o dano em barcos e navios e alcança 7 (mesmo que o navio); catapulta faz o
  dobro. Os vizinhos com nível 1 ou mais fazem navios para proteger a travessia.
- Reinos salvos antes dessas opções continuam com o mapa de antes (grande, campo, sem mar).
- **Bichos selvagens** (lado `Lado.natureza`, só nos mapas novos): bandos de 2–3 **lobos** (55 de vida, ataque 5,
  rápidos) e **ursos** (170 de vida, ataque 13; mais no gelo, nenhum no deserto) vivem longe das vilas, passeiam e
  atacam quem chega perto (de qualquer reino). Caçados dão comida: lobo 40, urso 110 (`carneDo`). A cada 150 s
  (`Jogo.voltaDosBichos`), se sobrou pouco bicho, chega um bando novo (`Mundo.soltarBando`).
- **Domesticar lobo:** com aldeão escolhido, toque num lobo selvagem: o aldeão mais perto leva 30 de comida
  (`Mundo.comidaParaDomar`), chega perto e, depois de 4 s ao lado dele (`tempoParaDomar`), o lobo vira **cão** do
  reino (lenço na cor do dono). Desde que o aldeão sai para domesticar, o **bando todo** (lobos a até 5 casas) fica manso por 30 s (`Mundo.tempoManso`, renovado enquanto há alguém domesticando): não morde, e soldados, cães e torres não o atacam sozinhos, então dá para domar o bando inteiro. Mandar atacar um lobo manso, ou ele apanhar, faz ele voltar a brigar. O cão briga
  como soldado, não ocupa vaga na população e o máximo é 5 (`maximoDeCaes`). Urso não se domestica. Só o jogador
  domestica (`Tarefa.domesticar`).
  Quando um lobo chega a 14 casas da vila e dá para domesticar, o **Leo sugere** ("Lobo perto da vila!") e o botão
  **Fazer** manda o aldeão mais perto (`Conselho.domar`). Com só lobos chegando, essa dica vem antes de "defender".
- **Florestas cheias:** bosques grandes (26–39 árvores) e pequenos pelo mapa todo (metade no deserto).
- **O mapa não fica vazio:** cada vizinho que perde o Centro volta 90 s depois (`Jogo.esperaPorReinoNovo`), sem
  esperar os outros caírem, como **reino novo** no lugar livre mais longe do jogador (`Mundo.novoReino`: Centro,
  aldeões, guardas e recursos; se o mato tomou o mapa, derruba as árvores do lugar), em paz ou em guerra como no começo.
- **Cada reino novo tem um jeito** (`Jeito`, sorteado, nunca igual ao anterior; cérebro em `comandanteDoLivre`, guardas
  em `exercitoDoJeito`). O aviso diz qual chegou:

  | Jeito | Exército | Ataca |
  |---|---|---|
  | Cavaleiros | cavalaria e guerreiros | cedo (2,5 min) e a cada 80 s |
  | Arqueiros | arqueiros (catapulta da era imperial) e 2+ torres | 4 min, a cada 100 s |
  | Fortaleza | 3+ torres, catapultas; grupos grandes | 6 min, a cada 160 s |
  | Mercador | +300 de ouro e renda; exército variado e grande | 5 min, a cada 120 s |
  | Horda bárbara (só na guerra) | chega com 5+ guardas | 90 s depois de chegar |

- **Os vizinhos evoluem** (`Comandante` com `economiaCompleta`, só no modo livre): mais aldeões com o tempo (até 32),
  até duas obras ao mesmo tempo, e o plano `_planoDoReino` (forja, mercado, armadilhas, centro de pesquisa, balista,
  quartéis, buraco, centro de batalha...), mais fazendas e torres. Vendem a sobra no mercado por ouro e pesquisam
  melhorias (`_pesquisar`). O exército que fica em casa cresce com o tempo, mesmo em paz.
- **Atacam com inteligência:** escolhem a vila do jogador mais fácil (perto, pouco defendida, vila conquistada antes da
  principal: `_alvoMaisFraco`) e juntam gente para vencer quem a defende (soldados perto + torres e balistas valendo 2).
  Sozinhos fracos demais, esperam o exército crescer; depois de esperar 3 intervalos vão assim mesmo.
- **Tomam vilas:** reino inimigo que derruba o Centro de uma vila que o jogador conquistou fica com ela (Centro,
  prédios em volta e aldeões da vila: `Mundo._tomarVila`); aviso na tela. Retoma-se derrubando o Centro de novo.
- Briga com bicho não acaba a paz com o jogador (`_quebrarPaz`).

## Inteligência dos personagens

- **Aldeão foge do perigo** (do jogador sempre; de todos no modo livre): a cada 0,4 s olha em volta (`Mundo.ameaca`):
  soldado ou bicho bravo inimigo a até 4,5 casas (arqueiro: alcance + 1,5) ou torre/Centro inimigo que alcança ali.
  Larga o serviço e corre para o Centro (ou quartel/QG) mais perto que não esteja ameaçado; sem casa segura, corre
  para o lado contrário. Passado o perigo, volta ao que fazia se o lugar estiver seguro, ou procura outra fonte
  (`_fugir`, `_voltarDaFuga`). Ordem do jogador vale por 3 s antes de ele fugir de novo. Na hora de escolher onde
  trabalhar, pula fontes perto de soldados e bichos bravos inimigos (`fonteMaisPerto`), além das perto de prédios
  inimigos.
- **Soldado continua a briga:** acabou com o inimigo que você tocou e há outro soldado inimigo a até 6 casas? Ataca
  esse (não volta deixando os outros). Mandar atacar alguém muda o ponto de guarda para lá.
- **Saem do alcance da torre:** soldado de guarda (parado) que leva flechada de torre ou Centro inimigo recua para fora
  do alcance (`_sairDoAlcance`).
- **Escolta para domesticar:** aldeão indo domesticar um lobo de um bando chama até 4 soldados parados a até 18 casas,
  que ficam de guarda ao lado dele (`_escoltar`). O bando quieto ninguém mata: só brigam com lobo que avançar.
- **Cão tem faro:** lobo domesticado vê o inimigo a 9 casas (os outros a 6) e corre para morder.
 (`Mundo.geracao`, salva): a era sobe uma a cada dois reinos novos, os guardas e os
  grupos de ataque crescem (até a 8ª geração). A cada dois reinos novos chega **um vizinho a mais** (até 3: vermelho,
  laranja, roxo), que também é salvo e volta ao continuar.
- Depois de tomar um Centro, os soldados que o atacavam se espalham em volta dele (`_lugarDeGuarda`) em vez de ficar
  embolados, e ninguém continua atacando o que já é seu.
- **Recursos no começo** (`ModoLivre.riqueza`): Poucos (metade), Normal ou Muitos (5 vezes). Salvos antigos ficam Normal.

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

Na Era Moderna o Leo também: manda pôr uma **balista na frente da vila quando um tanque inimigo chega** a 16 casas
(até 2 balistas; `Conselho.antitanque`, logo depois de defender); pede a **torre eólica** quando o tanque está liberado
e a vila não tem energia, e mais energia (usina solar, se liberada) com o exército formado, até 4 (`Conselho.energia`,
`predioDeEnergia`); e a **estação de água** quando as casas chegaram ao teto e a vila está cheia (`Conselho.agua`).
O Auto (Construções) segue esses três conselhos. Ele treina tanque (no máximo um em cada três soldados) quando há energia.

Os reinos inimigos com tanque na lista (`Comandante.tipos`) fazem a eólica logo depois do quartel, a estação de água
quando lotam as casas e, no modo livre, mais energia (usina solar e eólica) até 4.

O **Comandante** joga pelos reinos inimigos com os mesmos comandos que você: põe aldeões para trabalhar, treina mais,
constrói casa, quartel, fazendas e torres, guarda um exército em casa e, de tempos em tempos, manda uma leva contra você.

| Nível | Aldeões | Comportamento |
|---|---|---|
| 0 | 4 | Quase parado; no tutorial nunca ataca |
| 1 | 6 | Ataques pequenos e espaçados |
| 2 | 9 | Ataques maiores, mais tipos de soldado, torres |
| 3 (imperador) | 12 | Exército misto, ataques frequentes |

## Fases (`fases.dart`)
Com um rival (ou nenhum), o mapa tem 20×28 casas e cabe inteiro na tela: sua vila embaixo, o inimigo em cima.
Com 2 ou 3 rivais o **mapa é grande (30×40)**: os rivais ficam nos cantos de cima (com três, o roxo no alto do meio e
os outros dois dos lados), há mais bosques, uma mina de cada lado e frutas no caminho. Cada base tem frutinhas, mina e
mata; há mais madeira e ouro no meio. O mesmo número de fase sempre gera o mesmo mapa.

**Rio** (eras do Ouro, Lendária e Moderna): duas faixas de água no meio do mapa que ninguém atravessa; só se passa pelas pontes
(uma no meio e outra de um lado; no mapa grande, uma de cada lado). Não nascem árvores nem dá para construir em cima
das pontes nem logo na saída delas.

**Eras:** Pedra (1–10), Bronze (11–20), Idade Média (21–30), Imperial (31–40), **Era do Ouro** (41–50, outono, rio em
fases alternadas, até 3 reinos na fase 48) e **Era Lendária** (51–60, terra mágica roxa, rio em quase todas, 3 reinos
a partir da 56) e **Era Moderna** (61–70, cidade verde: energia, água potável e tanque; rio em todas menos as de
juntar; inimigo nível 2 nas fases 61–62 e 3 reinos no fim). Nas três últimas as ondas param de crescer como antes (o rio
já atrasa a defesa); na Moderna a última onda traz um tanque no lugar de um cavaleiro, e os reinos inimigos fazem
tanques nas batalhas com 2+ reinos e no chefe.
Libera na Era Moderna: torre eólica na 61, estação de água na 62, tanque na 63 e usina solar na 66.
Libera: fazenda na fase 2, torre na 3, madeireira na 4, arqueiro na 6, muro, veteranos e Quartel General na 7, mercado na 8,
forja na 9, cavaleiro na 11, mina de ouro na 12, viveiro na 13, centro de pesquisa na 15, centro de batalha na 16,
estacas, buraco e fogo na 17, areia movediça na 19, catapulta na 21, balista na 22; fogo e poço na 14. Fase 10 de cada era é o chefe
(inimigo com quartel, guardas e torre).

| Fase | Era | Objetivo | Inimigos (nível) | Mapa | Meta 3★ | Novidade |
|---|---|---|---|---|---|---|
| 1 | pedra | Derrubar o Centro | n0 | 20×28 | 4:40 | tutorial |
| 2 | pedra | Juntar 300 comida + 200 madeira | — | 20×28 | 2:20 | juntar, fazenda |
| 3 | pedra | Sobreviver a 3 ondas | — | 20×28 | 5:30 | sobreviver, torre |
| 4 | pedra | Derrubar o Centro | n0 | 20×28 | 5:40 | madeireira |
| 5 | pedra | Juntar 200 ouro + 200 madeira | n1 | 20×28 | 2:40 | poderes |
| 6 | pedra | Derrubar o Centro | n1 | 20×28 | 5:50 | arqueiro, estratégias de ataque |
| 7 | pedra | Sobreviver a 3 ondas | — | 20×28 | 5:30 | muro, veteranos, Quartel General |
| 8 | pedra | Derrubar o Centro | n1 | 20×28 | 6:20 | mercado |
| 9 | pedra | Sobreviver a 3 ondas | — | 20×28 | 5:30 | forja |
| 10 | pedra | Derrubar o Centro | n1 | 20×28 | 9:30 | chefe |
| 11 | bronze | Derrubar o Centro | n1 | 20×28 | 5:10 | cavaleiro |
| 12 | bronze | Juntar 500 comida + 380 madeira | n1 | 20×28 | 3:00 | mina de ouro |
| 13 | bronze | Sobreviver a 4 ondas | — | 20×28 | 6:30 | viveiro |
| 14 | bronze | Derrubar o Centro | n1 | 20×28 | 5:10 | fogo e poço |
| 15 | bronze | Juntar 280 ouro + 280 madeira | n1 | 20×28 | 3:00 | centro de pesquisa |
| 16 | bronze | Derrubar o Centro | n2 | 20×28 | 11:20 | centro de batalha |
| 17 | bronze | Sobreviver a 4 ondas | — | 20×28 | 6:30 | armadilhas |
| 18 | bronze | Derrubar o Centro | n2 | 20×28 | 6:00 |  |
| 19 | bronze | Sobreviver a 4 ondas | — | 20×28 | 6:30 | areia movediça |
| 20 | bronze | Derrubar o Centro | n2 | 20×28 | 12:00 | chefe |
| 21 | medieval | Derrubar o Centro | n2 | 20×28 | 9:10 | catapulta |
| 22 | medieval | Juntar 600 comida + 460 madeira | n1 | 20×28 | 3:30 | balista |
| 23 | medieval | Sobreviver a 4 ondas | — | 20×28 | 6:20 |  |
| 24 | medieval | Derrubar o Centro | n2 | 20×28 | 5:10 |  |
| 25 | medieval | Juntar 360 ouro + 360 madeira | n1 | 20×28 | 3:40 |  |
| 26 | medieval | Derrubar os 2 Centros | n2, n2 | 30×40 | 6:10 | dois inimigos |
| 27 | medieval | Sobreviver a 4 ondas | — | 20×28 | 6:20 |  |
| 28 | medieval | Derrubar os 2 Centros | n2, n2 | 30×40 | 7:50 |  |
| 29 | medieval | Sobreviver a 4 ondas | — | 20×28 | 6:30 |  |
| 30 | medieval | Derrubar os 2 Centros | n2, n2 | 30×40 | 7:30 | chefe |
| 31 | imperial | Derrubar o Centro | n2 | 20×28 | 4:40 |  |
| 32 | imperial | Juntar 700 comida + 540 madeira | n1 | 20×28 | 3:30 |  |
| 33 | imperial | Sobreviver a 5 ondas | — | 20×28 | 7:30 |  |
| 34 | imperial | Derrubar os 2 Centros | n2, n2 | 30×40 | 5:00 |  |
| 35 | imperial | Juntar 440 ouro + 440 madeira | n1, n1 | 30×40 | 4:00 |  |
| 36 | imperial | Derrubar os 2 Centros | n3, n3 | 30×40 | 5:20 | imperador |
| 37 | imperial | Sobreviver a 5 ondas | — | 20×28 | 7:20 |  |
| 38 | imperial | Derrubar os 2 Centros | n3, n3 | 30×40 | 6:00 |  |
| 39 | imperial | Sobreviver a 5 ondas | — | 20×28 | 7:30 |  |
| 40 | imperial | Derrubar o Centro | n3 | 20×28 | 15:00 | chefe |
| 41 | ouro | Derrubar o Centro | n2 | 20×28 + rio | 4:50 | rio |
| 42 | ouro | Juntar 800 comida + 620 madeira | n1 | 20×28 | 3:50 |  |
| 43 | ouro | Sobreviver a 5 ondas | — | 20×28 + rio | 7:30 |  |
| 44 | ouro | Derrubar os 2 Centros | n3, n3 | 30×40 | 5:10 |  |
| 45 | ouro | Juntar 520 ouro + 520 madeira | n1, n1 | 30×40 + rio | 3:50 |  |
| 46 | ouro | Derrubar os 2 Centros | n3, n3 | 30×40 | 6:30 |  |
| 47 | ouro | Sobreviver a 5 ondas | — | 20×28 | 9:30 |  |
| 48 | ouro | Derrubar os 3 Centros | n3, n3, n3 | 30×40 | 5:20 | três inimigos |
| 49 | ouro | Sobreviver a 5 ondas | — | 20×28 + rio | 8:20 |  |
| 50 | ouro | Derrubar o Centro | n3 | 20×28 + rio | 10:30 | chefe |
| 51 | lendaria | Derrubar o Centro | n3 | 20×28 + rio | 9:30 |  |
| 52 | lendaria | Juntar 900 comida + 700 madeira | n1 | 20×28 | 4:00 |  |
| 53 | lendaria | Sobreviver a 5 ondas | — | 20×28 + rio | 8:10 |  |
| 54 | lendaria | Derrubar os 2 Centros | n3, n3 | 30×40 + rio | 5:50 |  |
| 55 | lendaria | Juntar 600 ouro + 600 madeira | n1, n1 | 30×40 | 4:00 |  |
| 56 | lendaria | Derrubar os 3 Centros | n3, n3, n3 | 30×40 + rio | 6:20 |  |
| 57 | lendaria | Sobreviver a 5 ondas | — | 20×28 + rio | 12:30 |  |
| 58 | lendaria | Derrubar os 3 Centros | n3, n3, n3 | 30×40 + rio | 6:10 |  |
| 59 | lendaria | Sobreviver a 5 ondas | — | 20×28 + rio | 11:50 |  |
| 60 | lendaria | Derrubar os 3 Centros | n3, n3, n3 | 30×40 + rio | 6:00 | chefe |
| 61 | moderna | Derrubar o Centro | n2 | 20×28 + rio | 4:30 | energia (torre eólica) |
| 62 | moderna | Juntar 1000 comida + 780 madeira | n1 | 20×28 | 4:20 | água (estação de água) |
| 63 | moderna | Sobreviver a 5 ondas | — | 20×28 + rio | 8:40 | tanque |
| 64 | moderna | Derrubar os 2 Centros | n3, n3 | 30×40 + rio | 5:20 |  |
| 65 | moderna | Juntar 680 ouro + 680 madeira | n1, n1 | 30×40 | 4:10 |  |
| 66 | moderna | Derrubar os 2 Centros | n3, n3 | 30×40 + rio | 5:50 | usina solar |
| 67 | moderna | Sobreviver a 5 ondas | — | 20×28 + rio | 9:30 |  |
| 68 | moderna | Derrubar os 3 Centros | n3, n3, n3 | 30×40 + rio | 5:20 |  |
| 69 | moderna | Sobreviver a 5 ondas | — | 20×28 + rio | 8:10 |  |
| 70 | moderna | Derrubar os 3 Centros | n3, n3, n3 | 30×40 + rio | 6:30 | chefe |

A meta de 3 estrelas vem da simulação (`metaSimulada` em `fases.dart`): o maior tempo do piloto automático seguindo o
Leo a cada 1,5 s e a cada 4 s, mais 15%. Recalcular depois de mexer em regra, fase ou inteligência:
`flutter test test/equilibrio_test.dart --dart-define=PROCURAR=true` e copiar a lista impressa.
`test/equilibrio_test.dart` confere que toda fase é vencida seguindo o Leo e que as 3 estrelas são alcançáveis.

## Tutorial (fase 1)
O Leo guia 10 passos, com a mãozinha apontando no mapa ou no botão: tocar no Centro → criar aldeão → tocar numa árvore
→ tocar nas frutinhas → Construir → Casa → Construir → Quartel → tocar no quartel → treinar 4 guerreiros → Atacar!
O inimigo da fase 1 tem só 2 aldeões e um Centro mais fraco, e nunca ataca. Cada novidade (fazenda, torre, ondas,
juntar, arqueiro, cavaleiro, catapulta, dois inimigos, imperador, rio, três inimigos, poderes, nova era) aparece num balão do Leo, uma vez,
com o tempo parado.

## Sons e música
- Tudo é **gerado por código** (`app/tool/gerar_sons.dart`, sem banco de sons nem serviço externo, então sem direitos de terceiros). Para refazer: `cd app && dart run tool/gerar_sons.dart`.
- 13 efeitos (clique, construir, moeda, treinar, espada, flecha, catapulta, canhão, vitória, derrota, terra nova, conquista, alerta) e uma trilha de ~29 s em laço, que toca durante a partida.
- Em Opções: **Sons** e **Música** ligam/desligam cada um (e a Vibração continua à parte). Efeitos iguais têm intervalo mínimo de 90 ms; falha de áudio nunca derruba o jogo.

## Variedade no modo livre
- **Acontecimentos:** a cada 140 s algo bom acontece no seu reino, sempre diferente do último: colheita farta (comida), lenhadores amigos (madeira), mercador viajante (ouro) ou refugiados (2 aldeões). O prêmio cresce com as gerações de reinos conquistados.
- **Ataques variados:** os vizinhos do modo livre alternam o jeito de atacar você (de frente, saque de aldeões, golpe nos prédios; os que incendeiam também botam fogo), em vez de repetir a mesma investida.
- **Recuo:** se um grupo atacante fica com menos de 40% do tamanho, os que sobram voltam para casa e o reino junta gente para a próxima. As 70 fases não mudam.
