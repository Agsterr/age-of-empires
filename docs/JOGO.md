# Como o jogo funciona

## Regras (`app/lib/jogo/mapa.dart`, `partida.dart`)
- O mapa é feito de **territórios** ligados por **estradas**. Cada território tem dono (você em azul, reino vermelho,
  reino laranja ou ninguém, em cinza) e um número de **tropas**.
- Três tipos de território:

| Tipo | Tropas por turno | Ouro por turno | Muralha (defesa extra) |
|---|---|---|---|
| Aldeia | 1 | 1 | 0 |
| Fazenda | 0 | 3 | 0 |
| Castelo | 2 | 2 | +2 |

  Evoluir (nível 2 e 3) soma +1 em tudo. Custa 8 ouro (nível 1→2) e 12 (2→3).
- **Marchar**: toque num território seu e depois num vizinho. Vão todas as tropas menos uma (ou **metade**, com o
  alternador). Se forem mais que a defesa (tropas + muralha), conquista e fica com a diferença; senão, só enfraquece.
  Território que recebeu ou mandou tropas fica cansado até o próximo turno (um movimento por território por turno).
- **Treinar**: +3 tropas num território seu por 5 ouro (máximo 99).
- **Vencer**: tome o castelo de todos os reinos inimigos. Castelo tomado = reino eliminado (as terras dele ficam sem dono).
  Perdeu o seu castelo, perdeu a fase.
- **Estrelas** pelo número de turnos: 3 até a meta da fase, 2 até meta + metade, 1 só por vencer.
- **Moedas** da vitória: `20 + 10 × era` (+30 no chefe) + 5 por estrela. O anúncio premiado dobra.
- **Segunda chance** (anúncio premiado, uma vez por partida): volta ao começo do seu último turno com +5 tropas no castelo.

## Poderes
| Poder | Libera na fase | O que faz | Preço no Tesouro |
|---|---|---|---|
| Reforço | 5 | +5 tropas num território seu, na hora | 40 moedas ou 1 anúncio |
| Catapulta | 5 | Um território inimigo ou neutro perde metade das tropas | 60 moedas ou 1 anúncio |

Começa com 1 de cada. Quando acaba, o botão oferece um grátis por anúncio.

## Conselho do Leo
O botão **Conselho** usa o mesmo robô do nível mais esperto para sugerir a melhor jogada do jogador e mostra no mapa.
É o "jogo inteligente que ensina": dá para vencer qualquer fase só seguindo os conselhos (teste `equilibrio_test.dart`).

## Os reinos inimigos (`app/lib/jogo/robo.dart`)
O robô dá nota a cada jogada possível (atacar com tudo ou metade, mandar socorro, levar tropas do interior para a
fronteira, treinar, evoluir) e escolhe a melhor, com um pouco de sorte para não ser previsível.

| Nível | Nome | Como joga |
|---|---|---|
| 0 | Aprendiz | Um movimento por turno, só em terras sem dono e com folga; nunca ataca você |
| 1 | Guerreiro | Ataca quando vence, defende o que está ameaçado, treina |
| 2 | General | Também evolui fazendas/castelos, protege o castelo de ameaças a 2 estradas, guarda ouro |
| 3 | Imperador | Soma todas as ameaças, combina ataques de vários territórios e mira o último castelo rival |

## Fases (`app/lib/jogo/fases.dart`)
Fases 1 e 2 são feitas à mão (tutorial); as outras são geradas por semente (grade com buracos, estradas e castelos
afastados). `ajusteSemente` e `metaSimulada` saíram da simulação (`equilibrio_test.dart --dart-define=PROCURAR=true`):
o Conselheiro vence toda fase em pelo menos 5 de 6 partidas, e a meta de 3 estrelas é o que ele consegue.

| Fase | Era | Nível do robô | Inimigos | Territórios | Ouro inicial | Meta (3★) | Novidade |
|---|---|---|---|---|---|---|---|
| 1 | Pedra | 0 | 1 | 4 | 0 | 3 | Conquistar (tutorial guiado) |
| 2 | Pedra | 0 | 1 | 6 | 10 | 5 | Treinar |
| 3 | Pedra | 0 | 1 | 11 | 8 | 4 | Fazendas |
| 4 | Pedra | 0 | 1 | 11 | 8 | 5 | Evoluir |
| 5 | Pedra | 0 | 1 | 11 | 8 | 4 | Poderes |
| 6 | Pedra | 0 | 1 | 14 | 8 | 6 | Mandar metade |
| 7–9 | Pedra | 1 | 1 | 14–15 | 8 | 6–11 | |
| 10 | Pedra | 1 | 1 | 16 | 8 | 7 | Chefe |
| 11 | Bronze | 1 | 1 | 16 | 10 | 7 | Inimigo esperto |
| 12–15 | Bronze | 1 | 1 | 17–19 | 10 | 7–8 | |
| 16–19 | Bronze | 2 | 1 | 15–19 | 10 | 8–13 | |
| 20 | Bronze | 2 | 1 | 19 | 10 | 6 | Chefe |
| 21–22 | Medieval | 2 | 1 | 18–20 | 12 | 9–10 | |
| 23 | Medieval | 2 | 2 | 20 | 12 | 13 | Dois inimigos |
| 24–29 | Medieval | 2 | 2 | 19–24 | 12 | 11–14 | |
| 30 | Medieval | 2 | 2 | 19 | 12 | 12 | Chefe |
| 31–33 | Imperial | 2 | 1 | 26–27 | 14 | 5–13 | |
| 34–35 | Imperial | 2 | 2 | 24–27 | 14 | 14–15 | |
| 36 | Imperial | 3 | 2 | 26 | 14 | 7 | Imperador |
| 37–39 | Imperial | 3 | 2 | 23–27 | 14 | 13–19 | |
| 40 | Imperial | 3 | 2 | 26 | 14 | 13 | Chefe final |

Tropas iniciais: você `9 + 2 × era`; inimigo `3 + era + fase_na_era ÷ 3` (+3 no chefe).

## Tutorial
- Fase 1: passo a passo com o Leo (toque no castelo → aldeia → fim do turno → castelo vermelho). Só os toques certos
  funcionam, com a mãozinha apontando.
- Cada novidade (tabela acima) e cada era nova mostra uma dica uma vez. "Rever tutorial" nos Ajustes mostra de novo.
- "Como jogar" (5 páginas com mapas de exemplo) fica no Início.
