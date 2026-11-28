import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';

import '../plataforma/cena3d.dart';
import '../tema/tokens.dart';
import 'estantes_3d.dart';
import 'galpao_3d_partes.dart';
import 'mapa_calor.dart';

export 'galpao_3d_partes.dart' show LegendaVolumes;

/// Galpão em 3D de verdade (Three.js): gira, aproxima e anda pelos
/// corredores. Os botões levam a câmera a um corredor ou ao que precisa de
/// atenção; a busca acha o item; o raio-x mostra a situação de cada posição;
/// o tour passa por tudo sozinho. Clique numa posição para operar nela.
/// Sem WebGL (e nos testes) mostra as [Estantes3D] desenhadas.
class Galpao3D extends StatefulWidget {
  const Galpao3D({super.key, required this.corredores, required this.niveis, required this.celula, this.temas = const [], this.aoMover, this.altura = 620, this.telaCheia = false, this.aoTelaCheia, this.compacto = false});

  final List<String> corredores;
  final int niveis;
  final CelulaMapa Function(int corredor, int nivel) celula;
  final List<TemaCorredor?> temas;

  /// Só na versão desenhada (arrastar e soltar).
  final void Function(String chave, int corredor, int nivel)? aoMover;
  final double altura;

  /// Já está em tela cheia (o botão vira "sair").
  final bool telaCheia;
  final VoidCallback? aoTelaCheia;

  /// Celular: a cena ocupa tudo, sem a barra de ferramentas; por cima só os
  /// corredores, o "Precisa de atenção" e o cartão da posição embaixo.
  final bool compacto;

  @override
  State<Galpao3D> createState() => _Galpao3DState();
}

class _Galpao3DState extends State<Galpao3D> {
  late final Future<bool> _pronto = prepararCena3d();
  Cena3d? _cena;
  String? _enviado;
  String? _selecionada;
  String? _sobre;
  String _foco = 'geral';
  bool _escuro = false;
  bool _raiox = false;
  bool _rota = true;
  int _atencao = -1;
  Timer? _tour;
  int _passo = 0;
  ({String titulo, String texto})? _faixaTour;

  @override
  void dispose() {
    _tour?.cancel();
    _cena?.destruir();
    super.dispose();
  }

  String _sigla(String nome) => nome.replaceFirst(RegExp(r'^corredor\s*', caseSensitive: false), '');

  (int, int) _cn(String chave) {
    final p = chave.split(':');
    return (int.parse(p[0]), int.parse(p[1]));
  }

  CelulaMapa _cel(String chave) {
    final (c, n) = _cn(chave);
    return widget.celula(c, n);
  }

  Iterable<(String, CelulaMapa)> get _todas sync* {
    for (var c = 0; c < widget.corredores.length; c++) {
      for (var n = 0; n < widget.niveis; n++) {
        yield ('$c:$n', widget.celula(c, n));
      }
    }
  }

  static String _status(CelulaMapa d) => d.vazia
      ? 'livre'
      : d.cor == Cores.perigo
      ? 'perigo'
      : d.cor == Cores.alerta
      ? 'alerta'
      : 'ok';

  Map<String, Object?> _posicao(String chave, CelulaMapa d) {
    final (c, n) = _cn(chave);
    final st = _status(d);
    return {
      'c': c,
      'n': n,
      'sigla': d.sigla ?? '',
      'nome': d.titulo ?? '',
      'forma': d.forma.name,
      'volumes': d.vazia ? 0 : d.volumes,
      'status': st,
      'selo': d.selo == null
          ? null
          : d.selo == Icons.schedule_rounded
          ? 'validade'
          : st == 'alerta'
          ? 'baixo'
          : 'falta',
    };
  }

  String _dados() => jsonEncode({
    'niveis': widget.niveis,
    'escuro': _escuro,
    'raiox': _raiox,
    'rota': _rota,
    'corredores': [
      for (var i = 0; i < widget.corredores.length; i++) {'letra': _sigla(widget.corredores[i]), 'tema': i < widget.temas.length ? widget.temas[i]?.texto ?? '' : ''},
    ],
    'posicoes': [for (final (chave, d) in _todas) _posicao(chave, d)],
  });

  /// O que precisa de atenção, do mais vazio para o menos.
  List<String> _fila({int? corredor}) {
    final lista = [
      for (final (chave, d) in _todas)
        if (!d.vazia && d.volumes <= 2 && (corredor == null || _cn(chave).$1 == corredor)) (d.volumes, chave),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    return [for (final e in lista) e.$2];
  }

  void _evento(String tipo, String chave) {
    if (!mounted) return;
    switch (tipo) {
      case 'clique':
        _pararTour();
        final d = _cel(chave);
        if (d.vazia) {
          d.aoTocar?.call();
          return;
        }
        _ir(chave);
      case 'fundo':
        setState(() => _selecionada = null);
        _cena?.selecionar(null);
      case 'sobre':
        setState(() => _sobre = chave.isEmpty ? null : chave);
    }
  }

  void _ir(String chave) {
    final (c, n) = _cn(chave);
    setState(() {
      _selecionada = chave;
      _foco = 'posicao';
    });
    _cena?.selecionar(chave);
    _cena?.focar('posicao:${c}_$n');
  }

  void _focar(String alvo) {
    _pararTour();
    setState(() {
      _foco = alvo;
      _selecionada = null;
    });
    _cena?.selecionar(null);
    _cena?.focar(alvo);
  }

  // ----- tour: visão geral e depois cada corredor, mostrando o pior item -----
  void _alternarTour() {
    if (_tour != null) return _pararTour();
    _passo = 0;
    _passoTour();
    _tour = Timer.periodic(const Duration(milliseconds: 4500), (_) {
      _passo = (_passo + 1) % (widget.corredores.length + 1);
      _passoTour();
    });
  }

  void _passoTour() {
    if (!mounted) return;
    if (_passo == 0) {
      final ocupadas = _todas.where((e) => !e.$2.vazia).length;
      setState(() {
        _foco = 'geral';
        _selecionada = null;
        _faixaTour = (titulo: 'Visão geral do galpão', texto: '${widget.corredores.length} corredores · $ocupadas posições ocupadas · ${_fila().length} pedem atenção');
      });
      _cena?.selecionar(null);
      _cena?.focar('geral');
      return;
    }
    final c = _passo - 1;
    final ruins = _fila(corredor: c);
    final tema = c < widget.temas.length ? widget.temas[c]?.texto : null;
    setState(() {
      _faixaTour = (
        titulo: [widget.corredores[c], ?tema].join(' · '),
        texto: ruins.isEmpty ? 'Tudo em ordem neste corredor.' : '${ruins.length} ${ruins.length == 1 ? 'posição pede' : 'posições pedem'} atenção. Mostrando a mais vazia.',
      );
    });
    if (ruins.isEmpty) {
      setState(() {
        _foco = 'corredor:$c';
        _selecionada = null;
      });
      _cena?.selecionar(null);
      _cena?.focar('corredor:$c');
    } else {
      _ir(ruins.first);
    }
  }

  void _pararTour() {
    if (_tour == null) return;
    _tour!.cancel();
    _tour = null;
    if (mounted) setState(() => _faixaTour = null);
  }

  void _sincronizar() {
    final dados = _dados();
    if (_cena != null && dados != _enviado) {
      _enviado = dados;
      _cena!.atualizar(dados);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
    future: _pronto,
    builder: (context, s) {
      if (s.connectionState != ConnectionState.done) {
        return SizedBox(
          height: widget.altura,
          child: const Center(child: CircularProgressIndicator()),
        );
      }
      if (s.data != true) {
        if (widget.compacto) {
          // celular sem WebGL: a versão desenhada, rolando dentro da altura da tela
          return SizedBox(
            height: widget.altura,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Estantes3D(corredores: widget.corredores, niveis: widget.niveis, celula: widget.celula, temas: widget.temas),
                  const SizedBox(height: Espaco.m),
                  const LegendaVolumes(),
                ],
              ),
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Estantes3D(corredores: widget.corredores, niveis: widget.niveis, celula: widget.celula, temas: widget.temas, aoMover: widget.aoMover),
            const SizedBox(height: Espaco.m),
            const LegendaVolumes(),
          ],
        );
      }
      WidgetsBinding.instance.addPostFrameCallback((_) => _sincronizar());
      return _cena3d(context);
    },
  );

  bool _existe(String? chave) {
    if (chave == null) return false;
    final (c, n) = _cn(chave);
    return c < widget.corredores.length && n < widget.niveis && !widget.celula(c, n).vazia;
  }

  Widget _cena3d(BuildContext context) {
    if (_selecionada != null && !_existe(_selecionada)) _selecionada = null;
    if (_sobre != null && !_existe(_sobre)) _sobre = null;
    final fila = _fila();
    final sel = _selecionada == null ? null : _cel(_selecionada!);
    final sobre = _sobre == null ? null : _cel(_sobre!);
    final todas = _todas.toList();
    final ocupadas = [
      for (final e in todas)
        if (!e.$2.vazia) e,
    ];
    if (widget.compacto) return _compacto(context, fila, sel);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BarraGalpao(
          corredores: [for (final c in widget.corredores) _sigla(c)],
          foco: _foco,
          aoFocar: _focar,
          atencao: fila.length,
          posicaoAtencao: _atencao,
          aoAtencao: fila.isEmpty
              ? null
              : () {
                  _pararTour();
                  _atencao = (_atencao + 1) % fila.length;
                  _ir(fila[_atencao]);
                },
          opcoesBusca: [for (final (chave, d) in ocupadas) (chave: chave, texto: 'Nº ${d.sigla ?? ''} · ${d.titulo ?? ''}')],
          aoBuscar: (chave) {
            _pararTour();
            _ir(chave);
          },
          raiox: _raiox,
          aoRaiox: () => setState(() => _raiox = !_raiox),
          rota: _rota,
          aoRota: () => setState(() => _rota = !_rota),
          emTour: _tour != null,
          aoTour: _alternarTour,
          escuro: _escuro,
          aoEscuro: () => setState(() => _escuro = !_escuro),
          telaCheia: widget.telaCheia,
          aoTelaCheia: widget.aoTelaCheia,
        ),
        const SizedBox(height: Espaco.m),
        SizedBox(
          height: widget.altura,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Raio.g),
            child: Stack(
              children: [
                Positioned.fill(
                  child: vistaCena3d((el) {
                    final dados = _dados();
                    _enviado = dados;
                    _cena = Cena3d.criar(el, dados, _evento);
                  }),
                ),
                Positioned(
                  top: Espaco.m,
                  left: Espaco.m,
                  child: IgnorePointer(
                    child: DicaCena(
                      texto: sobre == null
                          ? 'Arraste para girar · botão direito ou WASD para andar · roda para aproximar'
                          : sobre.vazia
                          ? 'Posição livre · clique para guardar um item'
                          : sobre.dica.split('\n').first,
                    ),
                  ),
                ),
                Positioned(
                  top: Espaco.m,
                  right: Espaco.m,
                  child: IgnorePointer(
                    child: PainelNumeros(
                      ocupacao: todas.isEmpty ? 0 : ocupadas.length / todas.length,
                      saudaveis: ocupadas.where((e) => e.$2.volumes >= 3).length,
                      ocupadas: ocupadas.length,
                      alertas: fila.length,
                    ),
                  ),
                ),
                Positioned(
                  left: Espaco.m,
                  bottom: Espaco.m,
                  right: sel == null ? Espaco.m : 360,
                  child: const IgnorePointer(
                    child: Align(alignment: Alignment.bottomLeft, child: LegendaVolumes(vidro: true)),
                  ),
                ),
                if (_faixaTour != null)
                  Positioned(
                    left: Espaco.g,
                    bottom: 76,
                    child: FaixaTour(titulo: _faixaTour!.titulo, texto: _faixaTour!.texto, passo: _passo + 1, total: widget.corredores.length + 1),
                  ),
                if (sel != null)
                  Positioned(
                    right: Espaco.g,
                    bottom: Espaco.g,
                    child: CartaoPosicao(celula: sel, aoFechar: () => _evento('fundo', '')),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _compacto(BuildContext context, List<String> fila, CelulaMapa? sel) {
    final cor = Theme.of(context).colorScheme.primary;
    final siglas = [for (final c in widget.corredores) _sigla(c)];
    Widget chip(String rotulo, String alvo) {
      final ativo = _foco == alvo;
      return Padding(
        padding: const EdgeInsets.only(right: 6),
        child: Material(
          color: ativo ? cor : Colors.white.withValues(alpha: .94),
          shape: const StadiumBorder(),
          elevation: ativo ? 2 : 1,
          shadowColor: Colors.black26,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => _focar(alvo),
            child: Container(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 40),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              child: Text(rotulo, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: ativo ? Colors.white : Cores.texto)),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: widget.altura,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Raio.g),
        child: Stack(
          children: [
            Positioned.fill(
              child: vistaCena3d((el) {
                final dados = _dados();
                _enviado = dados;
                _cena = Cena3d.criar(el, dados, _evento);
              }),
            ),
            Positioned(
              top: Espaco.m,
              left: Espaco.m,
              right: Espaco.m,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    chip('Geral', 'geral'),
                    for (var i = 0; i < siglas.length; i++) chip(siglas[i], 'corredor:$i'),
                  ],
                ),
              ),
            ),
            if (sel == null && fila.isNotEmpty)
              Positioned(
                left: Espaco.m,
                right: Espaco.m,
                bottom: Espaco.m,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: Cores.perigo, minimumSize: const Size.fromHeight(48)),
                  onPressed: () {
                    _atencao = (_atencao + 1) % fila.length;
                    _ir(fila[_atencao]);
                  },
                  icon: const Icon(Icons.priority_high_rounded, size: 18),
                  label: Text('Precisa de atenção · ${fila.length}'),
                ),
              ),
            if (sel == null && fila.isEmpty)
              const Positioned(
                left: Espaco.m,
                bottom: Espaco.m,
                child: IgnorePointer(child: DicaCena(texto: 'Um dedo gira · dois dedos aproximam e arrastam')),
              ),
            if (sel != null)
              Positioned(
                left: Espaco.p,
                right: Espaco.p,
                bottom: Espaco.p,
                child: Center(child: CartaoPosicao(celula: sel, aoFechar: () => _evento('fundo', ''))),
              ),
          ],
        ),
      ),
    );
  }
}
