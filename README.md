# Reinos Max

Jogo de estratégia **em tempo real** para Android, em Flutter: aldeões juntam comida, madeira e ouro, você constrói
casas, fazendas, quartel e torres, treina guerreiros, arqueiros, cavaleiros e catapultas e derruba o Centro da Vila
inimigo. Sem turnos: tudo acontece sozinho e você só dá as ordens com toques. 70 fases em 7 eras (Pedra, Bronze,
Idade Média, Imperial, Ouro, Lendária e Moderna, com energia, água potável e tanques), mapa grande que se anda arrastando o dedo (com mapinha) nas batalhas contra
2 ou 3 reinos, rios com pontes, partida salva sozinha (dá para sair e continuar depois), objetivos de derrubar, sobreviver a ondas e juntar recursos, reinos inimigos com 4 níveis de
inteligência, tutorial passo a passo com o Leo (o leão conselheiro, que também dá conselhos com o botão "Fazer"),
3 idiomas (português, inglês e espanhol) e anúncios (banner, intersticial de 3 em 3 fases e premiados).

> O repositório se chama `age-of-empires`, mas o jogo se chama **Reinos Max**: "Age of Empires" é marca registrada
> (Microsoft) e a Play Store recusa apps com nome ou arte de outro jogo. O jogo é original: usa só as ideias comuns ao
> gênero (aldeões, recursos, quartel, exército), com regras, arte e personagens próprios.

| Início | Partida | Tutorial | Vitória |
|---|---|---|---|
| ![](docs/telas/01-inicio.png) | ![](docs/telas/03-partida.png) | ![](docs/telas/10-tutorial-07-lugar.png) | ![](docs/telas/07-vitoria.png) |

- Regras, fases e inteligência dos reinos: [docs/JOGO.md](docs/JOGO.md)
- Anúncios e moedas: [docs/MONETIZACAO.md](docs/MONETIZACAO.md)
- Publicar na Play Store (pipeline automática): [docs/PUBLICAR.md](docs/PUBLICAR.md)
- Telas, artes e textos da loja: [docs/TELAS.md](docs/TELAS.md), [docs/LOJA.md](docs/LOJA.md)

## Rodar
```bash
cd app
flutter pub get
flutter test          # regras, inteligência, equilíbrio das 70 fases, telas e fluxo dos anúncios
flutter run           # num celular Android ligado no computador
```
