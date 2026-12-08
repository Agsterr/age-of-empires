import 'package:material_ui/material_ui.dart';

import '../jogo/fases.dart';
import '../jogo/mapa.dart';
import '../jogo/partida.dart';
import '../l10n/l10n.dart';
import '../servicos/servicos.dart';
import '../tema.dart';
import '../widgets/botoes.dart';
import '../widgets/cabecalho.dart';
import '../widgets/fundo.dart';
import '../widgets/tabuleiro.dart';

/// Como jogar: 5 páginas, cada uma com um pedacinho de mapa de verdade.
class AjudaTela extends StatefulWidget {
  const AjudaTela({super.key, required this.servicos, this.paginaInicial = 0});

  final Servicos servicos;
  final int paginaInicial;

  static const paginas = 5;

  @override
  State<AjudaTela> createState() => _AjudaTelaState();
}

class _AjudaTelaState extends State<AjudaTela> {
  late final _controle = PageController(initialPage: widget.paginaInicial);
  late int _pagina = widget.paginaInicial;

  @override
  void dispose() {
    _controle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final paginas = [
      (t.ajuda1Titulo, t.ajuda1Texto, _exemplo(0)),
      (t.ajuda2Titulo, t.ajuda2Texto, _exemplo(1)),
      (t.ajuda3Titulo, t.ajuda3Texto(Partida.tropasTreino, Partida.custoTreino), _exemplo(2)),
      (t.ajuda4Titulo, t.ajuda4Texto, _exemplo(3)),
      (t.ajuda5Titulo, t.ajuda5Texto, _exemplo(4)),
    ];
    final ultima = _pagina == paginas.length - 1;
    return Scaffold(
      body: FundoReino(
        montanhas: false,
        child: SafeArea(
          child: Column(
            children: [
              Cabecalho(titulo: t.comoJogar, subtitulo: '${_pagina + 1} / ${paginas.length}'),
              Expanded(
                child: PageView(
                  controller: _controle,
                  onPageChanged: (p) => setState(() => _pagina = p),
                  children: [
                    for (final (titulo, texto, exemplo) in paginas)
                      LayoutBuilder(
                        builder: (context, c) => SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 480),
                              child: Column(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(26),
                                    child: SizedBox(height: (c.maxHeight * 0.5).clamp(200, 380), child: exemplo),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    titulo,
                                    textAlign: TextAlign.center,
                                    style: estilo(26, cor: Cores.ouro).copyWith(shadows: sombraTexto),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    texto,
                                    textAlign: TextAlign.center,
                                    style: estilo(17, peso: FontWeight.w500, altura: 1.3),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                child: Row(
                  children: [
                    for (var i = 0; i < paginas.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 6),
                        width: i == _pagina ? 22 : 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: i == _pagina ? Cores.ouro : Colors.white30,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    const Spacer(),
                    SizedBox(
                      width: 170,
                      child: BotaoGrande(
                        texto: ultima ? t.vamosJogar : t.proximo,
                        icone: ultima ? Icons.play_arrow_rounded : Icons.arrow_forward_rounded,
                        altura: 50,
                        tamanhoTexto: 19,
                        cores: BotaoGrande.verde,
                        corTexto: const Color(0xFF053B22),
                        onTap: () => ultima
                            ? Navigator.of(context).maybePop()
                            : _controle.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Mapa pequeno para cada página.
  Widget _exemplo(int pagina) {
    Terra terra(int id, double x, double y, Tipo tipo, Dono dono, int tropas, {int nivel = 1}) =>
        Terra(id: id, x: x, y: y, tipo: tipo, dono: dono, tropas: tropas, nivel: nivel);
    final mapa = switch (pagina) {
      0 => Mapa(
        [
          terra(0, 0.3, 0.75, Tipo.castelo, Dono.jogador, 8),
          terra(1, 0.75, 0.62, Tipo.aldeia, Dono.jogador, 3),
          terra(2, 0.5, 0.18, Tipo.fazenda, Dono.neutro, 2),
        ],
        const [(0, 1), (0, 2), (1, 2)],
      ),
      1 => Mapa(
        [
          terra(0, 0.5, 0.8, Tipo.castelo, Dono.jogador, 9),
          terra(1, 0.15, 0.3, Tipo.aldeia, Dono.neutro, 3),
          terra(2, 0.85, 0.3, Tipo.castelo, Dono.vermelho, 9),
        ],
        const [(0, 1), (0, 2)],
      ),
      2 => Mapa(
        [
          terra(0, 0.25, 0.6, Tipo.castelo, Dono.jogador, 6, nivel: 2),
          terra(1, 0.78, 0.4, Tipo.fazenda, Dono.jogador, 2, nivel: 3),
        ],
        const [(0, 1)],
      ),
      3 => Mapa(
        [
          terra(0, 0.2, 0.75, Tipo.castelo, Dono.jogador, 5),
          terra(1, 0.55, 0.5, Tipo.aldeia, Dono.jogador, 4),
          terra(2, 0.85, 0.2, Tipo.aldeia, Dono.vermelho, 3),
        ],
        const [(0, 1), (1, 2)],
      ),
      _ => Mapa(
        [terra(0, 0.25, 0.78, Tipo.aldeia, Dono.jogador, 12), terra(1, 0.7, 0.25, Tipo.castelo, Dono.vermelho, 4)],
        const [(0, 1)],
      ),
    };
    if (pagina == 3) mapa[1].cansada = true;
    final partida = Partida(mapa: mapa, inimigos: const [Dono.vermelho]);
    return Tabuleiro(
      partida: partida,
      era: Era.values[pagina % Era.values.length],
      semente: pagina + 3,
      selecionada: switch (pagina) {
        1 => 0,
        4 => 0,
        _ => null,
      },
      dedo: switch (pagina) {
        1 => 1,
        4 => 1,
        _ => null,
      },
    );
  }
}
