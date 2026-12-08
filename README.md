# Reinos Max

Jogo de estratégia por turnos para Android, em Flutter: conquiste o mapa território por território, treine tropas,
evolua aldeias, fazendas e castelos e derrube o castelo dos reinos rivais. 40 fases em 4 eras (Pedra, Bronze, Idade
Média e Imperial), reinos inimigos com 4 níveis de inteligência, tutorial passo a passo com o Leo (o leão conselheiro),
3 idiomas (português, inglês e espanhol) e anúncios (banner, intersticial de 3 em 3 fases e premiados).

> O repositório se chama `age-of-empires`, mas o jogo se chama **Reinos Max**: "Age of Empires" é marca registrada
> (Microsoft) e a Play Store recusa apps com nome ou arte de outro jogo. O jogo é original: mapa de territórios,
> regras, arte e personagens próprios.

| Início | Partida | Tutorial | Vitória |
|---|---|---|---|
| ![](docs/telas/01-inicio.png) | ![](docs/telas/03-partida.png) | ![](docs/telas/10-tutorial-4-aldeia.png) | ![](docs/telas/06-vitoria.png) |

- Regras, fases e inteligência dos reinos: [docs/JOGO.md](docs/JOGO.md)
- Anúncios e moedas: [docs/MONETIZACAO.md](docs/MONETIZACAO.md)
- Publicar na Play Store (pipeline automática): [docs/PUBLICAR.md](docs/PUBLICAR.md)
- Telas, artes e textos da loja: [docs/TELAS.md](docs/TELAS.md), [docs/LOJA.md](docs/LOJA.md)

## Rodar
```bash
cd app
flutter pub get
flutter test          # regras, inteligência, equilíbrio das 40 fases, telas e fluxo dos anúncios
flutter run           # num celular Android ligado no computador
```
