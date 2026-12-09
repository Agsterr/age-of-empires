import 'package:material_ui/material_ui.dart';

import '../jogo/fases.dart';
import '../jogo/mundo.dart';
import '../l10n/l10n.dart';
import '../servicos/servicos.dart';
import '../tema.dart';
import '../widgets/botoes.dart';
import '../widgets/cabecalho.dart';
import '../widgets/fundo.dart';
import '../widgets/campo.dart';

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
  final _relogio = ValueNotifier<double>(0.4);

  @override
  void dispose() {
    _controle.dispose();
    _relogio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final paginas = [
      (t.ajuda1Titulo, t.ajuda1Texto, _exemplo(0)),
      (t.ajuda2Titulo, t.ajuda2Texto, _exemplo(1)),
      (t.ajuda3Titulo, t.ajuda3Texto, _exemplo(2)),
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
                                    child: SizedBox(height: (c.maxHeight * 0.42).clamp(150, 380), child: exemplo),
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

  /// Pedacinho de mapa de verdade para cada página.
  Widget _exemplo(int pagina) {
    final m = Mundo(largura: 10, altura: 9, objetivo: Objetivo.destruir);
    Unidade un(
      Lado l,
      TipoUnidade t,
      double x,
      double y, {
      Recurso? oficio,
      bool trabalhando = false,
      double dir = 1,
    }) => m.porUnidade(l, t, x, y)
      ..oficio = oficio
      ..tarefa = oficio == null ? Tarefa.parado : Tarefa.coletar
      ..trabalhando = trabalhando
      ..direcao = dir;
    Offset? dedo;
    switch (pagina) {
      case 0:
        m.porPredio(Lado.jogador, TipoPredio.centro, 4, 5);
        for (final (x, y) in [(0, 1), (1, 1), (0, 2), (1, 0), (2, 0), (0, 3)]) {
          m.porFonte(TipoFonte.arvore, x, y);
        }
        for (final (x, y) in [(7, 1), (8, 1), (8, 2)]) {
          m.porFonte(TipoFonte.frutas, x, y);
        }
        for (final (x, y) in [(8, 6), (9, 6), (9, 7)]) {
          m.porFonte(TipoFonte.mina, x, y);
        }
        un(Lado.jogador, TipoUnidade.aldeao, 2.4, 1.6, oficio: Recurso.madeira, trabalhando: true, dir: -1);
        un(Lado.jogador, TipoUnidade.aldeao, 7.0, 2.6, oficio: Recurso.comida, trabalhando: true);
        un(Lado.jogador, TipoUnidade.aldeao, 7.6, 6.8, oficio: Recurso.ouro, trabalhando: true);
        un(Lado.jogador, TipoUnidade.aldeao, 3.5, 4.2, oficio: Recurso.madeira).cargaQtd = 0;
        dedo = const Offset(1.5, 2.5);
      case 1:
        m.porPredio(Lado.jogador, TipoPredio.centro, 1, 5);
        m.porPredio(Lado.jogador, TipoPredio.casa, 5, 6);
        m.porPredio(Lado.jogador, TipoPredio.fazenda, 1, 1);
        m.porPredio(Lado.jogador, TipoPredio.quartel, 6, 2, pronto: false).obra = 0.55;
        final a = un(Lado.jogador, TipoUnidade.aldeao, 5.6, 3.6, trabalhando: true)..tarefa = Tarefa.construir;
        a.alvo = 0;
        un(Lado.jogador, TipoUnidade.aldeao, 2.0, 2.0, oficio: Recurso.comida, trabalhando: true);
        for (final (x, y) in [(9, 8), (9, 0), (0, 8)]) {
          m.porFonte(TipoFonte.arvore, x, y);
        }
        dedo = const Offset(7, 3);
      case 2:
        m.porPredio(Lado.jogador, TipoPredio.quartel, 4, 5);
        un(Lado.jogador, TipoUnidade.guerreiro, 2.0, 3.0);
        un(Lado.jogador, TipoUnidade.arqueiro, 5.0, 3.0);
        un(Lado.jogador, TipoUnidade.cavaleiro, 8.0, 3.0, dir: -1);
        un(Lado.jogador, TipoUnidade.catapulta, 2.0, 6.5);
        for (final (x, y) in [(0, 0), (9, 0), (9, 8), (0, 8)]) {
          m.porFonte(TipoFonte.arvore, x, y);
        }
      case 3:
        m.porPredio(Lado.vermelho, TipoPredio.casa, 6, 0);
        m.porPredio(Lado.jogador, TipoPredio.torre, 1, 7);
        for (var i = 0; i < 4; i++) {
          un(
            Lado.jogador,
            i.isEven ? TipoUnidade.guerreiro : TipoUnidade.arqueiro,
            2.0 + i * 0.8,
            5.5 - i * 0.3,
          ).tarefa = Tarefa.atacarMovendo;
        }
        un(Lado.vermelho, TipoUnidade.guerreiro, 6.5, 3.2, dir: -1);
        un(Lado.vermelho, TipoUnidade.arqueiro, 7.6, 2.8, dir: -1);
        for (final (x, y) in [(0, 0), (1, 0), (0, 1), (9, 8), (9, 7)]) {
          m.porFonte(TipoFonte.arvore, x, y);
        }
        dedo = const Offset(6.8, 3.0);
      default:
        final c = m.porPredio(Lado.vermelho, TipoPredio.centro, 5, 1);
        c.vida = c.dados.vida * 0.25;
        for (var i = 0; i < 5; i++) {
          un(
            Lado.jogador,
            i.isEven ? TipoUnidade.guerreiro : TipoUnidade.cavaleiro,
            3.6 + i * 0.9,
            5.0 + (i % 2) * 0.6,
            dir: 1,
          ).trabalhando = true;
        }
        for (final (x, y) in [(0, 0), (1, 0), (0, 1), (0, 8), (1, 8), (9, 8)]) {
          m.porFonte(TipoFonte.arvore, x, y);
        }
        m.projeteis.add(Projetil(2, 7, 6, 2.5, 1)..t = 0.5);
    }
    return Campo(mundo: m, era: Era.values[pagina % Era.values.length], relogio: _relogio, dedo: dedo);
  }
}
