import 'package:material_ui/material_ui.dart';

import '../jogo/partida.dart';
import '../l10n/l10n.dart';
import '../servicos/servicos.dart';
import '../tema.dart';
import '../widgets/botoes.dart';
import '../widgets/cabecalho.dart';
import '../widgets/fundo.dart';

/// Tesouro: comprar poderes com moedas, baú grátis do dia e moedas por anúncio.
class LojaTela extends StatefulWidget {
  const LojaTela({super.key, required this.servicos});

  final Servicos servicos;

  static const precoReforco = 40;
  static const precoCatapulta = 60;
  static const moedasDoBau = 30;
  static const moedasDoAnuncio = 25;

  @override
  State<LojaTela> createState() => _LojaTelaState();
}

class _LojaTelaState extends State<LojaTela> {
  Servicos get s => widget.servicos;

  void _aviso(String texto) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _comprar(int preco, Future<void> Function() entregar) async {
    final t = context.t;
    if (!await s.progresso.gastar(preco)) return _aviso(t.faltamMoedas);
    await entregar();
    if (!mounted) return;
    setState(() {});
    _aviso(t.comprado);
  }

  Future<void> _anuncio(Future<void> Function() premio) async {
    final ganhou = await s.anuncios.mostrarPremiado();
    if (!mounted) return;
    if (!ganhou) return _aviso(context.t.anuncioFalhou);
    await premio();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final p = s.progresso;
    final bauFechado = p.bauAberto != s.diaDeHoje;
    return Scaffold(
      body: FundoReino(
        montanhas: false,
        child: SafeArea(
          child: Column(
            children: [
              Cabecalho(
                titulo: t.tesouro,
                subtitulo: t.tesouroSub,
                direita: Selo(icone: Icons.monetization_on_rounded, valor: '${p.moedas}', cor: const Color(0xFFF59E0B)),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Column(
                        children: [
                          _Cartao(
                            icone: Icons.card_giftcard_rounded,
                            cor: const Color(0xFFFF4F8B),
                            titulo: t.bauDoDia,
                            texto: t.bauTexto(LojaTela.moedasDoBau),
                            botao: BotaoGrande(
                              texto: bauFechado ? t.abrir : t.volteAmanha,
                              icone: bauFechado ? Icons.lock_open_rounded : Icons.schedule_rounded,
                              altura: 48,
                              tamanhoTexto: 18,
                              cores: BotaoGrande.rosa,
                              corTexto: Colors.white,
                              onTap: bauFechado
                                  ? () async {
                                      await p.abrirBau(s.diaDeHoje);
                                      await p.somarMoedas(LojaTela.moedasDoBau);
                                      await p.somarReforco(1);
                                      if (!mounted) return;
                                      setState(() {});
                                      _aviso(t.bauAberto);
                                    }
                                  : null,
                            ),
                          ),
                          _Cartao(
                            icone: Icons.add_moderator_rounded,
                            cor: const Color(0xFF3BE08A),
                            titulo: t.reforco,
                            texto: t.reforcoTexto(Partida.tropasReforco),
                            quantidade: p.reforcos,
                            botao: _Compra(
                              preco: LojaTela.precoReforco,
                              onComprar: () => _comprar(LojaTela.precoReforco, () => p.somarReforco(1)),
                              onAnuncio: () => _anuncio(() => p.somarReforco(1)),
                            ),
                          ),
                          _Cartao(
                            icone: Icons.local_fire_department_rounded,
                            cor: const Color(0xFFFF6B4A),
                            titulo: t.catapulta,
                            texto: t.catapultaTexto,
                            quantidade: p.catapultas,
                            botao: _Compra(
                              preco: LojaTela.precoCatapulta,
                              onComprar: () => _comprar(LojaTela.precoCatapulta, () => p.somarCatapulta(1)),
                              onAnuncio: () => _anuncio(() => p.somarCatapulta(1)),
                            ),
                          ),
                          _Cartao(
                            icone: Icons.monetization_on_rounded,
                            cor: const Color(0xFFF59E0B),
                            titulo: t.moedasGratis,
                            texto: t.moedasGratisTexto(LojaTela.moedasDoAnuncio),
                            botao: BotaoGrande(
                              texto: t.assistir,
                              icone: Icons.ondemand_video_rounded,
                              altura: 48,
                              tamanhoTexto: 18,
                              cores: BotaoGrande.roxo,
                              corTexto: Colors.white,
                              selo: const SeloAnuncio(),
                              onTap: () => _anuncio(() => p.somarMoedas(LojaTela.moedasDoAnuncio)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              s.anuncios.banner(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Cartao extends StatelessWidget {
  const _Cartao({
    required this.icone,
    required this.cor,
    required this.titulo,
    required this.texto,
    required this.botao,
    this.quantidade,
  });

  final IconData icone;
  final Color cor;
  final String titulo;
  final String texto;
  final Widget botao;
  final int? quantidade;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xCC3D2A94), Color(0xCC2A1A6E)]),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: cor.withValues(alpha: 0.7), width: 2),
      boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 10, offset: Offset(0, 5))],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [cor, Color.lerp(cor, Colors.black, 0.3)!]),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Icon(icone, color: Colors.white, size: 30),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo, style: estilo(21, cor: Cores.ouro)),
                  Text(
                    texto,
                    style: estilo(15, cor: Cores.textoSuave, peso: FontWeight.w500, altura: 1.2),
                  ),
                ],
              ),
            ),
            if (quantidade != null) ...[const SizedBox(width: 8), Text('×$quantidade', style: estilo(24))],
          ],
        ),
        const SizedBox(height: 10),
        botao,
      ],
    ),
  );
}

class _Compra extends StatelessWidget {
  const _Compra({required this.preco, required this.onComprar, required this.onAnuncio});
  final int preco;
  final VoidCallback onComprar;
  final VoidCallback onAnuncio;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Row(
      children: [
        Expanded(
          child: BotaoGrande(
            texto: '$preco',
            icone: Icons.monetization_on_rounded,
            altura: 48,
            tamanhoTexto: 20,
            onTap: onComprar,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: BotaoGrande(
            texto: t.gratis,
            icone: Icons.ondemand_video_rounded,
            altura: 48,
            tamanhoTexto: 18,
            cores: BotaoGrande.roxo,
            corTexto: Colors.white,
            selo: const SeloAnuncio(),
            onTap: onAnuncio,
          ),
        ),
      ],
    );
  }
}
