import 'dart:convert';

import 'package:flutter/material.dart';

import '../plataforma/cena3d.dart';
import '../tema/tokens.dart';
import 'estantes_3d.dart';
import 'mapa_calor.dart';

/// Galpão em 3D de verdade (Three.js): gira, aproxima e anda pelos
/// corredores. Os botões levam a câmera para um corredor ou para o que
/// precisa de atenção. Clique numa posição para ver o cartão dela.
/// Sem WebGL (e nos testes) mostra as [Estantes3D] desenhadas.
class Galpao3D extends StatefulWidget {
  const Galpao3D({super.key, required this.corredores, required this.niveis, required this.celula, this.temas = const [], this.aoMover, this.altura = 620});

  final List<String> corredores;
  final int niveis;
  final CelulaMapa Function(int corredor, int nivel) celula;
  final List<TemaCorredor?> temas;

  /// Só na versão desenhada (arrastar e soltar).
  final void Function(String chave, int corredor, int nivel)? aoMover;
  final double altura;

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
  int _atencao = -1;

  @override
  void dispose() {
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

  static String _status(CelulaMapa d) => d.vazia
      ? 'livre'
      : d.cor == Cores.perigo
      ? 'perigo'
      : d.cor == Cores.alerta
      ? 'alerta'
      : 'ok';

  String _dados() {
    final posicoes = <Map<String, Object?>>[];
    for (var c = 0; c < widget.corredores.length; c++) {
      for (var n = 0; n < widget.niveis; n++) {
        final d = widget.celula(c, n);
        final st = _status(d);
        posicoes.add({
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
        });
      }
    }
    return jsonEncode({
      'niveis': widget.niveis,
      'escuro': _escuro,
      'corredores': [
        for (var i = 0; i < widget.corredores.length; i++) {'letra': _sigla(widget.corredores[i]), 'tema': i < widget.temas.length ? widget.temas[i]?.texto ?? '' : ''},
      ],
      'posicoes': posicoes,
    });
  }

  /// O que precisa de atenção, do mais vazio para o menos.
  List<String> _fila() {
    final lista = <(int, String)>[];
    for (var c = 0; c < widget.corredores.length; c++) {
      for (var n = 0; n < widget.niveis; n++) {
        final d = widget.celula(c, n);
        if (!d.vazia && d.volumes <= 2) lista.add((d.volumes, '$c:$n'));
      }
    }
    lista.sort((a, b) => a.$1.compareTo(b.$1));
    return [for (final e in lista) e.$2];
  }

  void _evento(String tipo, String chave) {
    if (!mounted) return;
    switch (tipo) {
      case 'clique':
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
    setState(() {
      _foco = alvo;
      _selecionada = null;
    });
    _cena?.selecionar(null);
    _cena?.focar(alvo);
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

  Widget _cena3d(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final fila = _fila();
    final sel = _selecionada == null ? null : _cel(_selecionada!);
    final sobre = _sobre == null ? null : _cel(_sobre!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: Espaco.p,
          runSpacing: Espaco.p,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ChoiceChip(avatar: const Icon(Icons.zoom_out_map_rounded, size: 16), label: const Text('Visão geral'), selected: _foco == 'geral', onSelected: (_) => _focar('geral')),
            for (var i = 0; i < widget.corredores.length; i++)
              ChoiceChip(label: Text('Corredor ${_sigla(widget.corredores[i])}'), selected: _foco == 'corredor:$i', onSelected: (_) => _focar('corredor:$i')),
            if (fila.isNotEmpty)
              FilledButton.tonalIcon(
                onPressed: () {
                  _atencao = (_atencao + 1) % fila.length;
                  _ir(fila[_atencao]);
                },
                icon: const Icon(Icons.priority_high_rounded, size: 18),
                label: Text(_atencao < 0 || _atencao >= fila.length ? 'Precisa de atenção (${fila.length})' : 'Precisa de atenção · ${_atencao + 1} de ${fila.length}'),
              ),
            IconButton(
              tooltip: _escuro ? 'Galpão claro' : 'Galpão escuro',
              onPressed: () => setState(() => _escuro = !_escuro),
              icon: Icon(_escuro ? Icons.light_mode_outlined : Icons.dark_mode_outlined, size: 20),
            ),
          ],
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
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: .92), borderRadius: BorderRadius.circular(Raio.m), boxShadow: Sombras.leve),
                      child: Text(
                        sobre == null || sobre.vazia
                            ? (sobre?.vazia ?? false)
                                  ? 'Posição livre · clique para guardar um item'
                                  : 'Arraste para girar · botão direito para andar · roda para aproximar'
                            : sobre.dica.split('\n').first,
                        style: t.bodySmall?.copyWith(color: Cores.texto, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
                if (sel != null)
                  Positioned(
                    right: Espaco.g,
                    bottom: Espaco.g,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        sel.cartao ?? Text(sel.dica),
                        const SizedBox(height: Espaco.p),
                        Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(Raio.m),
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextButton(onPressed: () => _evento('fundo', ''), child: const Text('Fechar')),
                                const SizedBox(width: Espaco.p),
                                FilledButton.icon(onPressed: sel.aoTocar, icon: const Icon(Icons.open_in_new_rounded, size: 18), label: const Text('Abrir posição')),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Espaco.m),
        const LegendaVolumes(),
      ],
    );
  }
}

/// Como ler as prateleiras: a quantidade de volumes é um padrão visual.
class LegendaVolumes extends StatelessWidget {
  const LegendaVolumes({super.key});

  static const _itens = [(5, 'Tudo certo', Cores.sucesso), (3, 'Diminuindo', Cores.sucesso), (2, 'Atenção', Cores.alerta), (1, 'Acabando', Cores.perigo), (0, 'Acabou', Cores.perigo)];

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Wrap(
      spacing: Espaco.g,
      runSpacing: Espaco.m,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Como ler a prateleira:', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
        for (final (n, rotulo, cor) in _itens)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 22,
                padding: const EdgeInsets.fromLTRB(3, 3, 3, 0),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: cor, width: 3)),
                  color: Cores.fundo,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var k = 0; k < n; k++)
                      Container(
                        width: 10,
                        height: 13,
                        margin: const EdgeInsets.only(right: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFC99D6A),
                          borderRadius: BorderRadius.circular(1.5),
                          border: Border.all(color: const Color(0xFF9E7343), width: .6),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Text(n == 0 ? 'vazia · $rotulo' : '$n · $rotulo', style: t.bodySmall),
            ],
          ),
      ],
    );
  }
}
