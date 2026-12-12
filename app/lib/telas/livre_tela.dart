import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../jogo/fases.dart';
import '../jogo/regras.dart';
import '../l10n/l10n.dart';
import '../servicos/servicos.dart';
import '../tema.dart';
import '../widgets/botoes.dart';
import '../widgets/cabecalho.dart';
import '../widgets/fundo.dart';
import 'partida_tela.dart';
import 'textos_do_jogo.dart';

/// Modo livre: escolher os vizinhos (0 a 3), se ficam em paz ou em guerra e a era; ou continuar o reino salvo.
class LivreTela extends StatefulWidget {
  const LivreTela({super.key, required this.servicos});

  final Servicos servicos;

  @override
  State<LivreTela> createState() => _LivreTelaState();
}

class _LivreTelaState extends State<LivreTela> {
  Servicos get s => widget.servicos;

  late final List<Era> _eras = [
    for (final e in Era.values)
      if (e.index * fasesPorEra + 1 <= s.progresso.faseLiberada || e == Era.pedra) e,
  ];
  late Era era = _eras.last;
  int vizinhos = 2;
  bool guerra = false;
  int riqueza = 1;
  int tamanho = 1;
  Cenario cenario = Cenario.campo;
  bool mar = false;

  @override
  void initState() {
    super.initState();
    // Tem reino salvo: pergunta logo se continua ou começa de novo.
    if (s.progresso.partidaLivre != null) WidgetsBinding.instance.addPostFrameCallback((_) => _perguntar());
  }

  Future<void> _perguntar() async {
    final salva = s.progresso.partidaLivre;
    if (salva == null || !mounted) return;
    final t = context.t;
    final continuar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        key: const ValueKey('perguntaLivre'),
        title: Text(t.livreSalvoTitulo, style: estilo(26, cor: Cores.ouro)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              t.livreSalvoTexto,
              textAlign: TextAlign.center,
              style: estilo(16, cor: Colors.white, peso: FontWeight.w500, altura: 1.25),
            ),
            const SizedBox(height: 14),
            BotaoGrande(
              key: const ValueKey('perguntaContinuar'),
              texto: t.continuar,
              subtitulo: '${nomeDaEra(context, salva.modo.era)} · ${tempoEmTexto(salva.tempo)}',
              icone: Icons.restore_rounded,
              altura: 60,
              tamanhoTexto: 22,
              cores: BotaoGrande.verde,
              corTexto: const Color(0xFF053B22),
              onTap: () => Navigator.pop(context, true),
            ),
            const SizedBox(height: 10),
            BotaoGrande(
              key: const ValueKey('perguntaNovo'),
              texto: t.comecarDeNovo,
              icone: Icons.refresh_rounded,
              altura: 50,
              tamanhoTexto: 18,
              cores: BotaoGrande.azul,
              corTexto: Colors.white,
              onTap: () => Navigator.pop(context, false),
            ),
          ],
        ),
      ),
    );
    if (continuar == true && mounted) await _jogar(salva.modo);
  }

  Future<void> _jogar(ModoLivre modo) async {
    await Navigator.of(context).push(rota<void>(PartidaTela(servicos: s, fase: modo.fase)));
    if (mounted) setState(() {});
  }

  Future<void> _novo() async {
    await s.progresso.apagarPartidaLivre();
    final semente = Random().nextInt(1000000) + 1;
    await _jogar(
      ModoLivre(
        vizinhos: vizinhos,
        guerra: guerra,
        era: era,
        semente: semente,
        riqueza: riqueza,
        tamanho: tamanho,
        cenario: cenario,
        mar: mar,
        terras: tamanho > 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final salva = s.progresso.partidaLivre;
    return Scaffold(
      body: FundoReino(
        montanhas: false,
        child: SafeArea(
          child: Column(
            children: [
              Cabecalho(titulo: t.modoLivre, subtitulo: t.modoLivreSub),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            t.livreTexto,
                            textAlign: TextAlign.center,
                            style: estilo(15, cor: Cores.textoSuave, peso: FontWeight.w500, altura: 1.25),
                          ),
                          if (salva != null) ...[
                            const SizedBox(height: 14),
                            BotaoGrande(
                              key: const ValueKey('continuarLivre'),
                              texto: t.continuarGrande,
                              subtitulo:
                                  '${nomeDaEra(context, salva.modo.era)} · ${_resumo(t, salva.modo)} · '
                                  '${tempoEmTexto(salva.tempo)}',
                              icone: Icons.restore_rounded,
                              altura: 70,
                              tamanhoTexto: 28,
                              cores: BotaoGrande.verde,
                              corTexto: const Color(0xFF053B22),
                              onTap: () => _jogar(salva.modo),
                            ),
                          ],
                          const SizedBox(height: 16),
                          _Secao(
                            titulo: t.livreVizinhos,
                            child: Row(
                              children: [
                                for (var n = 0; n <= 3; n++) ...[
                                  Expanded(
                                    child: _Opcao(
                                      chave: ValueKey('vizinhos$n'),
                                      escolhida: vizinhos == n,
                                      onTap: () => setState(() => vizinhos = n),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text('$n', style: estilo(24, altura: 1)),
                                          const SizedBox(height: 4),
                                          FittedBox(
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                for (final l in [Lado.vermelho, Lado.laranja, Lado.roxo].take(n))
                                                  Icon(Icons.fort_rounded, size: 15, color: l.cor),
                                                if (n == 0)
                                                  const Icon(Icons.park_rounded, size: 15, color: Cores.menta),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (n < 3) const SizedBox(width: 8),
                                ],
                              ],
                            ),
                          ),
                          if (vizinhos > 0)
                            _Secao(
                              titulo: t.livreAtitude,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (final emGuerra in [false, true]) ...[
                                    Expanded(
                                      child: _Opcao(
                                        chave: ValueKey(emGuerra ? 'guerra' : 'paz'),
                                        escolhida: guerra == emGuerra,
                                        cor: emGuerra ? Cores.rosa : Cores.menta,
                                        onTap: () => setState(() => guerra = emGuerra),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              emGuerra ? Icons.local_fire_department_rounded : Icons.spa_rounded,
                                              size: 30,
                                              color: emGuerra ? Cores.rosa : Cores.menta,
                                            ),
                                            Text(emGuerra ? t.livreGuerra : t.livrePaz, style: estilo(18)),
                                            const SizedBox(height: 2),
                                            Text(
                                              emGuerra ? t.livreGuerraTexto : t.livrePazTexto,
                                              textAlign: TextAlign.center,
                                              style: estilo(
                                                13,
                                                cor: Cores.textoSuave,
                                                peso: FontWeight.w500,
                                                altura: 1.15,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    if (!emGuerra) const SizedBox(width: 10),
                                  ],
                                ],
                              ),
                            ),
                          _Secao(
                            titulo: t.livreEra,
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final e in _eras)
                                  _Opcao(
                                    chave: ValueKey('era_${e.name}'),
                                    escolhida: era == e,
                                    cor: e.degrade.first,
                                    onTap: () => setState(() => era = e),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(e.icone, size: 18, color: e.degrade.first),
                                        const SizedBox(width: 6),
                                        Flexible(child: Text(nomeDaEra(context, e), style: estilo(15))),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          _Secao(
                            titulo: t.livreCenario,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (final c in Cenario.values) ...[
                                  Expanded(
                                    child: _Opcao(
                                      chave: ValueKey('cenario_${c.name}'),
                                      escolhida: cenario == c,
                                      cor: _corDo(c),
                                      onTap: () => setState(() => cenario = c),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(_iconeDo(c), size: 28, color: _corDo(c)),
                                          FittedBox(child: Text(_nomeDo(t, c), style: estilo(17))),
                                          const SizedBox(height: 2),
                                          Text(
                                            _descDo(t, c),
                                            textAlign: TextAlign.center,
                                            style: estilo(
                                              12,
                                              cor: Cores.textoSuave,
                                              peso: FontWeight.w500,
                                              altura: 1.1,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (c != Cenario.values.last) const SizedBox(width: 8),
                                ],
                              ],
                            ),
                          ),
                          _Secao(
                            titulo: t.livreMar,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (final comMar in [false, true]) ...[
                                  Expanded(
                                    child: _Opcao(
                                      chave: ValueKey(comMar ? 'comMar' : 'semMar'),
                                      escolhida: mar == comMar,
                                      cor: comMar ? Cores.turquesa : Cores.menta,
                                      onTap: () => setState(() => mar = comMar),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            comMar ? Icons.sailing_rounded : Icons.landscape_rounded,
                                            size: 28,
                                            color: comMar ? Cores.turquesa : Cores.menta,
                                          ),
                                          Text(comMar ? t.comMar : t.semMar, style: estilo(17)),
                                          const SizedBox(height: 2),
                                          Text(
                                            comMar ? t.descComMar : t.descSemMar,
                                            textAlign: TextAlign.center,
                                            style: estilo(
                                              12,
                                              cor: Cores.textoSuave,
                                              peso: FontWeight.w500,
                                              altura: 1.1,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (!comMar) const SizedBox(width: 10),
                                ],
                              ],
                            ),
                          ),
                          _Secao(
                            titulo: t.livreTamanho,
                            child: Row(
                              children: [
                                for (var n = 0; n < tamanhosDoLivre.length; n++) ...[
                                  Expanded(
                                    child: _Opcao(
                                      chave: ValueKey('tamanho$n'),
                                      escolhida: tamanho == n,
                                      onTap: () => setState(() => tamanho = n),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.map_rounded, size: 18.0 + n * 6, color: Cores.ouro),
                                          FittedBox(
                                            child: Text(
                                              [t.tamanhoGrande, t.tamanhoEnorme, t.tamanhoGigante][n],
                                              style: estilo(16),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (n < tamanhosDoLivre.length - 1) const SizedBox(width: 8),
                                ],
                              ],
                            ),
                          ),
                          _Secao(
                            titulo: t.livreRiqueza,
                            child: Row(
                              children: [
                                for (var r = 0; r <= 2; r++) ...[
                                  Expanded(
                                    child: _Opcao(
                                      chave: ValueKey('riqueza$r'),
                                      escolhida: riqueza == r,
                                      onTap: () => setState(() => riqueza = r),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              for (var i = 0; i <= r; i++)
                                                const Icon(Icons.diamond_rounded, size: 18, color: Cores.ouro),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          FittedBox(
                                            child: Text(
                                              [t.riquezaPoucos, t.riquezaNormal, t.riquezaMuitos][r],
                                              style: estilo(16),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (r < 2) const SizedBox(width: 8),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          BotaoGrande(
                            key: const ValueKey('comecarLivre'),
                            texto: salva != null ? t.livreNovo : t.livreComecar,
                            icone: Icons.play_arrow_rounded,
                            altura: salva != null ? 54 : 68,
                            tamanhoTexto: salva != null ? 22 : 28,
                            cores: salva != null ? BotaoGrande.azul : BotaoGrande.verde,
                            corTexto: salva != null ? Colors.white : const Color(0xFF053B22),
                            onTap: _novo,
                          ),
                          if (salva != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              t.livreApagaAviso,
                              textAlign: TextAlign.center,
                              style: estilo(13, cor: Colors.white60, peso: FontWeight.w500),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static IconData _iconeDo(Cenario c) => switch (c) {
    Cenario.campo => Icons.park_rounded,
    Cenario.deserto => Icons.wb_sunny_rounded,
    Cenario.gelo => Icons.ac_unit_rounded,
  };

  static Color _corDo(Cenario c) => switch (c) {
    Cenario.campo => Cores.menta,
    Cenario.deserto => const Color(0xFFFFC857),
    Cenario.gelo => const Color(0xFF9FD8FF),
  };

  static String _nomeDo(Textos t, Cenario c) => switch (c) {
    Cenario.campo => t.cenarioCampo,
    Cenario.deserto => t.cenarioDeserto,
    Cenario.gelo => t.cenarioGelo,
  };

  static String _descDo(Textos t, Cenario c) => switch (c) {
    Cenario.campo => t.descCampo,
    Cenario.deserto => t.descDeserto,
    Cenario.gelo => t.descGelo,
  };

  String _resumo(Textos t, ModoLivre m) =>
      m.vizinhos == 0 ? t.objLivreSozinho : (m.guerra ? t.objLivreGuerra(m.vizinhos) : t.objLivrePaz(m.vizinhos));
}

class _Secao extends StatelessWidget {
  const _Secao({required this.titulo, required this.child});
  final String titulo;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(titulo, style: estilo(17, cor: Cores.ouro)),
        const SizedBox(height: 6),
        child,
      ],
    ),
  );
}

/// Cartão que se escolhe tocando (fica com a borda acesa).
class _Opcao extends StatelessWidget {
  const _Opcao({required this.escolhida, required this.onTap, required this.child, this.cor = Cores.ouro, this.chave});
  final bool escolhida;
  final VoidCallback onTap;
  final Widget child;
  final Color cor;
  final Key? chave;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: escolhida,
    child: GestureDetector(
      key: chave,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: escolhida ? cor.withValues(alpha: 0.22) : const Color(0x55000000),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: escolhida ? cor : Colors.white24, width: escolhida ? 2.5 : 1.5),
        ),
        child: Center(heightFactor: 1, child: child),
      ),
    ),
  );
}
