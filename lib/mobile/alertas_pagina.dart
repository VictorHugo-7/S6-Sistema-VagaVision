import 'package:flutter/material.dart';

import '../app_state.dart';
import 'quadro_tela.dart';
import 'theme.dart';

/// Tela "Ativar alertas" (celular): um cartão por bloco, com o interruptor de ligar/desligar
/// e o botão que abre os limites daquele bloco.
///
/// É a mesma configuração da versão web (`lib/alertas_page.dart`), lendo e gravando no
/// mesmo [AppState] — o que muda é só a moldura do Figma.
class AlertasPagina extends StatelessWidget {
  const AlertasPagina({super.key, required this.app});

  final AppState app;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return QuadroTela(
      titulo: 'Alertas',
      preenchido: true,
      icone: const Icon(Icons.notifications_active_rounded, size: 20, color: Colors.white),
      child: ListenableBuilder(
        listenable: app,
        builder: (context, _) => Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(15, 12, 15, 12),
                children: [
                  Text('Ativar alertas', style: textoMono(20, cor: p.texto)),
                  const SizedBox(height: 4),
                  Text(
                    'Escolha os blocos que podem te avisar quando as vagas estiverem acabando.',
                    style: textoMono(11, peso: FontWeight.w400, cor: p.textoSuave),
                  ),
                  const SizedBox(height: 14),
                  for (final entrada in app.blocos.entries)
                    _CartaoBloco(
                      nome: entrada.key,
                      ativo: entrada.value.ativo,
                      onAlternar: () => app.alternarAlerta(entrada.key),
                      onEditar: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => LimitesBlocoPagina(app: app, bloco: entrada.key),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const _BotaoVoltar(),
          ],
        ),
      ),
    );
  }
}

class _CartaoBloco extends StatelessWidget {
  const _CartaoBloco({
    required this.nome,
    required this.ativo,
    required this.onAlternar,
    required this.onEditar,
  });

  final String nome;
  final bool ativo;
  final VoidCallback onAlternar, onEditar;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final escuro = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.campo,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: (escuro ? Colors.white : Colors.black).withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: (ativo ? Cores.ativo : p.textoSuave).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.local_parking_rounded, size: 20, color: ativo ? Cores.ativo : p.textoSuave),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nome, style: textoMono(15, cor: p.texto), overflow: TextOverflow.ellipsis),
                Text(
                  ativo ? 'Alertas ligados' : 'Alertas desligados',
                  style: textoMono(10, peso: FontWeight.w400, cor: p.textoSuave),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: 'Configurar alertas do $nome',
            child: Material(
              color: Colors.transparent,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: p.textoSuave.withValues(alpha: 0.35)),
              ),
              child: InkWell(
                onTap: onEditar,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(Icons.tune_rounded, size: 20, color: p.texto),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            toggled: ativo,
            label: 'Alertas do $nome',
            child: Material(
              color: ativo ? Cores.ativo : p.textoSuave.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(99),
              child: InkWell(
                borderRadius: BorderRadius.circular(99),
                onTap: onAlternar,
                child: SizedBox(
                  width: 86,
                  height: 44,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: ativo ? Colors.white : p.textoSuave,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        ativo ? 'Ativo' : 'Inativo',
                        style: textoMono(12, cor: ativo ? Colors.white : p.texto),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Limites de um bloco: com quantas vagas livres cada nível de alerta dispara.
class LimitesBlocoPagina extends StatefulWidget {
  const LimitesBlocoPagina({super.key, required this.app, required this.bloco});

  final AppState app;
  final String bloco;

  @override
  State<LimitesBlocoPagina> createState() => _LimitesBlocoPaginaState();
}

class _LimitesBlocoPaginaState extends State<LimitesBlocoPagina> {
  late final Map<NivelAlerta, TextEditingController> _campos = {
    for (final n in NivelAlerta.values)
      n: TextEditingController(text: widget.app.blocos[widget.bloco]!.limite(n)?.toString() ?? ''),
  };

  static const _rotulos = {
    NivelAlerta.simples: 'Alerta Simples',
    NivelAlerta.medio: 'Alerta Médio',
    NivelAlerta.severo: 'Alerta Severo',
  };

  static const _descricoes = {
    NivelAlerta.simples: 'Primeiro aviso: as vagas começam a acabar.',
    NivelAlerta.medio: 'O bloco está quase cheio.',
    NivelAlerta.severo: 'Última chance: restam pouquíssimas vagas.',
  };

  static const _cores = {
    NivelAlerta.simples: Cores.alertaSimples,
    NivelAlerta.medio: Cores.alertaMedio,
    NivelAlerta.severo: Cores.ocupada,
  };

  @override
  void dispose() {
    for (final c in _campos.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _salvar(NivelAlerta nivel) {
    final texto = _campos[nivel]!.text.trim();
    final valor = int.tryParse(texto);
    if (texto.isNotEmpty && (valor == null || valor < 0)) {
      _aviso('Digite apenas números inteiros.');
      return;
    }
    widget.app.salvarLimite(widget.bloco, nivel, valor);
    _aviso(valor == null ? '${_rotulos[nivel]} removido.' : '${_rotulos[nivel]} salvo.');
  }

  void _aviso(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(msg, style: textoMono(13, cor: Colors.white)),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    final escuro = Theme.of(context).brightness == Brightness.dark;
    final borda = (escuro ? Colors.white : Colors.black).withValues(alpha: 0.08);
    return QuadroTela(
      titulo: 'Alertas',
      preenchido: true,
      icone: const Icon(Icons.notifications_active_rounded, size: 20, color: Colors.white),
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(15, 12, 15, 12),
              children: [
                Text(widget.bloco, style: textoMono(20, cor: p.texto)),
                const SizedBox(height: 4),
                Text(
                  'Limites dos alertas deste bloco',
                  style: textoMono(11, peso: FontWeight.w400, cor: p.textoSuave),
                ),
                const SizedBox(height: 14),
                for (final n in NivelAlerta.values)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borda),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(color: _cores[n], shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(_rotulos[n]!, style: textoMono(15, cor: p.texto))),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _descricoes[n]!,
                          style: textoMono(10, peso: FontWeight.w400, cor: p.textoSuave),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          height: 48,
                          padding: const EdgeInsets.fromLTRB(12, 0, 5, 0),
                          decoration: BoxDecoration(
                            color: p.campo,
                            border: Border.all(color: p.textoSuave.withValues(alpha: 0.25)),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.directions_car_outlined, size: 18, color: p.textoSuave),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _campos[n],
                                  keyboardType: TextInputType.number,
                                  style: textoMono(13, peso: FontWeight.w400, cor: p.texto),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                    hintText: 'Quantas vagas livres',
                                    hintStyle: textoMono(12, peso: FontWeight.w400, cor: p.textoSuave),
                                  ),
                                  onSubmitted: (_) => _salvar(n),
                                ),
                              ),
                              const SizedBox(width: 6),
                              SizedBox(
                                height: 36,
                                child: Material(
                                  color: Cores.azulBotao,
                                  borderRadius: BorderRadius.circular(10),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(10),
                                    onTap: () => _salvar(n),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 14),
                                      child: Center(
                                        child: Text('Salvar', style: textoMono(12, cor: Colors.white)),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, size: 16, color: p.textoSuave),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Os alertas disparam quando o número de vagas livres do bloco chega ao valor informado.',
                        style: textoMono(11, peso: FontWeight.w400, cor: p.textoSuave),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const _BotaoVoltar(),
        ],
      ),
    );
  }
}

/// Botão "Voltar" do rodapé, igual ao das outras telas do celular.
class _BotaoVoltar extends StatelessWidget {
  const _BotaoVoltar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 12, 15, 35),
      child: SizedBox(
        width: double.infinity,
        height: 35,
        child: Material(
          color: Cores.azulBotao,
          borderRadius: BorderRadius.circular(11),
          child: InkWell(
            borderRadius: BorderRadius.circular(11),
            onTap: () => Navigator.of(context).maybePop(),
            child: Center(child: Text('Voltar', style: textoMono(13, cor: Colors.white))),
          ),
        ),
      ),
    );
  }
}
