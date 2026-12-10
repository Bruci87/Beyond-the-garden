import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/estufa_model.dart';
import '../viewmodel/comando_voz.dart';
import '../viewmodel/estufa_viewmodel.dart';

import '../model/estufa_model.dart';
import '../viewmodel/estufa_viewmodel.dart';

class EstufaView extends StatefulWidget {
  /// Permite injetar um ViewModel (útil em testes).
  final EstufaViewModel? viewModel;

  const EstufaView({super.key, this.viewModel});

  @override
  State<EstufaView> createState() => _EstufaViewState();
}

class _EstufaViewState extends State<EstufaView> {
  late final EstufaViewModel _vm;
  late final bool _ownsViewModel;

  /// Valor do slider enquanto o usuário arrasta (só envia ao soltar).
  double? _anguloArrastando;

  static const Color _verdePrincipal = Color(0xFF0B6E4F);
  static const Color _verdeSuave = Color(0xFFE6F4EE);
  static const Color _fundoTela = Color(0xFFF6F8F7);
  static const Color _alertaFundo = Color(0xFFFFF3E0);
  static const Color _alertaTexto = Color(0xFFB45309);
  static const Color _erroFundo = Color(0xFFFDECEC);
  static const Color _erroTexto = Color(0xFFB3261E);

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _vm = widget.viewModel ?? EstufaViewModel();
  }

  @override
  void dispose() {
    if (_ownsViewModel) _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EstufaViewModel>();
    final estufa = vm.estufa;

    return Scaffold(
      backgroundColor: _fundoTela,
      appBar: AppBar(
        backgroundColor: _fundoTela,
        elevation: 0,
        title: const Text(
          'Estufa',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
      ),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          if (_vm.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final estufa = _vm.estufa;
          return RefreshIndicator(
            onRefresh: _vm.recarregar,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ..._buildAlertas(estufa),
                if (estufa == null)
                  _buildSemDados()
                else ...[
                  _buildCabecalhoModoPerfil(estufa),
                  const SizedBox(height: 20),
                  _buildSecaoTelemetria(estufa),
                  const SizedBox(height: 20),
                  _buildSecaoAtuadores(estufa),
                  const SizedBox(height: 20),
                  _buildSecaoFuncoesEspeciais(estufa),
                  const SizedBox(height: 20),
                  _buildCardComandoVoz(),
                ],
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Alertas
  // ---------------------------------------------------------------------------

  List<Widget> _buildAlertas(EstufaModel? estufa) {
    final alertas = <Widget>[];

    if (!_vm.isOnline) {
      alertas.add(_Alerta(
        icon: Icons.wifi_off,
        texto: 'Sem conexão com a internet. Os comandos não serão enviados.',
        fundo: _erroFundo,
        cor: _erroTexto,
      ));
    }
    if (_vm.errorMessage != null) {
      alertas.add(_Alerta(
        icon: Icons.error_outline,
        texto: _vm.errorMessage!,
        fundo: _erroFundo,
        cor: _erroTexto,
        onClose: _vm.limparErro,
      ));
    }
    if (estufa != null && estufa.alertaReservatorioVazio) {
      alertas.add(const _Alerta(
        icon: Icons.water_damage_outlined,
        texto: 'Reservatório de água vazio! Reabasteça para a irrigação funcionar.',
        fundo: _alertaFundo,
        cor: _alertaTexto,
      ));
    }
    if (estufa != null && estufa.falhaSensor) {
      alertas.add(const _Alerta(
        icon: Icons.sensors_off,
        texto: 'Falha em um sensor da estufa. As leituras podem estar incorretas.',
        fundo: _alertaFundo,
        cor: _alertaTexto,
      ));
    }
    return [
      for (final a in alertas) ...[a, const SizedBox(height: 10)],
    ];
  }

  Widget _buildSemDados() {
    return Padding(
      padding: const EdgeInsets.only(top: 60),
      child: Column(
        children: [
          const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
          const SizedBox(height: 12),
          const Text('Não foi possível carregar a estufa.'),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _vm.recarregar,
            icon: const Icon(Icons.refresh),
            label: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Cabeçalho
  // ---------------------------------------------------------------------------

  String _tempoDesde(DateTime? data) {
    if (data == null) return 'Sem leituras';
    final diff = DateTime.now().difference(data);
    if (diff.inSeconds < 60) return 'Atualizado agora';
    if (diff.inMinutes < 60) return 'Atualizado há ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Atualizado há ${diff.inHours} h';
    return 'Atualizado há ${diff.inDays} dia(s)';
  }

  Widget _buildCabecalhoModoPerfil(EstufaModel estufa) {
    final (String status, Color cor, Color fundo) = !_vm.isOnline
        ? ('● Offline', _erroTexto, _erroFundo)
        : _vm.estufaRespondendo
            ? ('● Conectado', _verdePrincipal, _verdeSuave)
            : ('● ESP32 sem resposta', _alertaTexto, _alertaFundo);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: fundo,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: cor,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
              Text(
                _tempoDesde(estufa.ultimaAtualizacao),
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _BotaoModo(
                  label: 'Modo Automático',
                  icon: Icons.autorenew,
                  selecionado: !estufa.isManual,
                  onTap: () => _vm.definirModo(ModoOperacao.automatico),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _BotaoModo(
                  label: 'Modo Manual',
                  icon: Icons.touch_app,
                  selecionado: estufa.isManual,
                  onTap: () => _vm.definirModo(ModoOperacao.manual),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F5F8),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CULTURA EM MONITORAMENTO',
                  style: TextStyle(
                    color: _verdePrincipal,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Perfil ativo: ${estufa.perfilAtivo}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Solo ≥ ${estufa.limiteUmidadeSoloMin.round()}% • '
                  'Temp ≤ ${estufa.limiteTemperaturaMax.round()}°C',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Telemetria
  // ---------------------------------------------------------------------------

  static String _fmt(double? v, String unidade, {int casas = 1}) =>
      v == null ? '--' : '${v.toStringAsFixed(casas)} $unidade';

  Widget _buildSecaoTelemetria(EstufaModel e) {
    final t = e.temperatura;
    final ar = e.umidadeAr;
    final solo = e.umidadeSolo;
    final lux = e.luminosidade;

    final badgeTemp = t == null
        ? 'Sem dados'
        : t > e.limiteTemperaturaMax
            ? 'Alta'
            : 'Ideal';
    final badgeAr = ar == null
        ? 'Sem dados'
        : ar < 40
            ? 'Baixa'
            : ar > 85
                ? 'Alta'
                : 'Normal';
    final badgeSolo = solo == null
        ? 'Sem dados'
        : solo < e.limiteUmidadeSoloMin
            ? 'Baixa'
            : 'Adequada';
    final badgeLux = lux == null ? 'Sem dados' : 'Leitura';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Telemetria em Tempo Real',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              e.temLeituras ? 'Ao vivo' : 'Aguardando ESP32',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.25,
          children: [
            _CardSensor(
              titulo: 'Temperatura ambiente',
              valor: _fmt(t, '°C'),
              badge: badgeTemp,
              alerta: badgeTemp == 'Alta',
              icon: Icons.thermostat,
            ),
            _CardSensor(
              titulo: 'Umidade do ar',
              valor: _fmt(ar, '%', casas: 0),
              badge: badgeAr,
              alerta: badgeAr == 'Baixa' || badgeAr == 'Alta',
              icon: Icons.water_drop_outlined,
            ),
            _CardSensor(
              titulo: 'Umidade do solo',
              valor: _fmt(solo, '%', casas: 0),
              badge: badgeSolo,
              alerta: badgeSolo == 'Baixa',
              icon: Icons.water_drop,
            ),
            _CardSensor(
              titulo: 'Luminosidade',
              valor: _fmt(lux, 'lux', casas: 0),
              badge: badgeLux,
              icon: Icons.wb_sunny_outlined,
            ),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Atuadores
  // ---------------------------------------------------------------------------

  Widget _buildSecaoAtuadores(EstufaModel e) {
    final manual = e.isManual;
    final angulo = _anguloArrastando ?? e.anguloJanela.toDouble();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: Text(
                  'Controle Manual e Atuadores',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _verdeSuave,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  manual ? 'Ativo' : 'Auto',
                  style: const TextStyle(
                    color: _verdePrincipal,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (!manual)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'No modo automático a estufa controla os atuadores. '
                'Mude para o modo manual para operá-los.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Bomba de água',
                style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(e.bomba ? 'Ligado' : 'Desligado'),
            value: e.bomba,
            activeThumbColor: _verdePrincipal,
            onChanged: manual ? _vm.setBomba : null,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Cooler',
                style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(e.cooler ? 'Ligado' : 'Desligado'),
            value: e.cooler,
            activeThumbColor: _verdePrincipal,
            onChanged: manual ? _vm.setCooler : null,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ângulo da janela (servomotor)',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                '${angulo.round()}°',
                style: const TextStyle(
                  color: _verdePrincipal,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          Slider(
            value: angulo.clamp(0, 180),
            min: 0,
            max: 180,
            divisions: 180,
            activeColor: _verdePrincipal,
            onChanged: manual
                ? (val) => setState(() => _anguloArrastando = val)
                : null,
            onChangeEnd: manual
                ? (val) async {
                    await _vm.setAnguloJanela(val);
                    if (mounted) setState(() => _anguloArrastando = null);
                  }
                : null,
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0°', style: TextStyle(fontSize: 12, color: Colors.grey)),
              Text('90°', style: TextStyle(fontSize: 12, color: Colors.grey)),
              Text('180°', style: TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Funções especiais
  // ---------------------------------------------------------------------------

  Widget _buildSecaoFuncoesEspeciais(EstufaModel e) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Funções Especiais',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        _TileFuncaoEspecial(
          titulo: 'Irrigação Rápida',
          subtitulo: 'Pulso de água',
          ativo: e.irrigacaoRapida,
          icon: Icons.shower_outlined,
          onTap: _vm.toggleIrrigacaoRapida,
        ),
        _TileFuncaoEspecial(
          titulo: 'Ventilação Máxima',
          subtitulo: 'Resfriamento de emergência',
          ativo: e.ventilacaoMaxima,
          icon: Icons.air,
          onTap: _vm.toggleVentilacaoMaxima,
        ),
        _TileFuncaoEspecial(
          titulo: 'Modo Econômico / Noturno',
          subtitulo: 'Redução de consumo e ruído',
          ativo: e.modoEconomico,
          icon: Icons.nightlight_round,
          onTap: _vm.toggleModoEconomico,
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Comando de voz
  // ---------------------------------------------------------------------------

  Widget _buildCardComandoVoz() {
    const comandos = [
      'Ligar bomba',
      'Desligar bomba',
      'Ativar ventilação',
      'Abrir janela',
      'Fechar janela',
      'Modo automático',
      'Modo manual',
    ];

  Future<void> _falar(EstufaViewModel vm) async {
    _mostrarMensagem(await vm.ouvirComandoVoz());
  }

  Future<void> _executarAtalho(EstufaViewModel vm, String texto) async {
    _mostrarMensagem(await vm.executarTexto(texto));
  }

  Widget _buildCardComandoVoz(EstufaViewModel vm) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _verdeSuave,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: _verdePrincipal,
                foregroundColor: Colors.white,
                child: Icon(vm.ouvindo ? Icons.hearing : Icons.mic),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Comando de Voz',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    vm.ouvindo
                        ? 'Ouvindo… fale o comando'
                        : 'Toque para falar com a Miniestufa',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: _verdePrincipal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _vm.ouvirComandoVoz,
              icon: Icon(_vm.ouvindo ? Icons.stop : Icons.graphic_eq),
              label: Text(_vm.ouvindo ? 'Ouvindo... (toque para parar)' : 'Falar / Ouvir'),
            ),
          ),
          if (_vm.feedbackVoz != null) ...[
            const SizedBox(height: 10),
            Text(
              _vm.feedbackVoz!,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _verdePrincipal,
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Text(
            'Comandos rápidos (toque para enviar):',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: InterpretadorComandoVoz.exemplos
                .map(
                  (cmd) => ActionChip(
                    label: Text(cmd, style: const TextStyle(fontSize: 12)),
                    backgroundColor: Colors.white,
                    side: BorderSide.none,
                    onPressed: () => _vm.executarTexto(cmd),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _Alerta extends StatelessWidget {
  final IconData icon;
  final String texto;
  final Color fundo;
  final Color cor;
  final VoidCallback? onClose;

  const _Alerta({
    required this.icon,
    required this.texto,
    required this.fundo,
    required this.cor,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: cor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              texto,
              style: TextStyle(color: cor, fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          if (onClose != null)
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: Icon(Icons.close, color: cor, size: 18),
              onPressed: onClose,
            )
          else
            const SizedBox(width: 8),
        ],
      ),
    );
  }
}

class _BotaoModo extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selecionado;
  final VoidCallback onTap;

  const _BotaoModo({
    required this.label,
    required this.icon,
    required this.selecionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const verdePrincipal = Color(0xFF0B6E4F);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          color: selecionado ? verdePrincipal : const Color(0xFFF3F5F4),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selecionado ? Colors.white : Colors.black87,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selecionado ? Colors.white : Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardSensor extends StatelessWidget {
  final String titulo;
  final String valor;
  final String? badge;
  final IconData icon;
  final bool alerta;

  const _CardSensor({
    required this.titulo,
    required this.valor,
    this.badge,
    required this.icon,
    this.alerta = false,
  });

  @override
  Widget build(BuildContext context) {
    const verdePrincipal = Color(0xFF0B6E4F);
    const verdeSuave = Color(0xFFE6F4EE);
    final corBadge = alerta ? const Color(0xFFB45309) : verdePrincipal;
    final fundoBadge = alerta ? const Color(0xFFFFF3E0) : verdeSuave;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: verdeSuave,
                foregroundColor: verdePrincipal,
                child: Icon(icon, size: 18),
              ),
              if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: fundoBadge,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 11,
                    color: corBadge,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          Text(
            titulo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
          Text(
            valor,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _TileFuncaoEspecial extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final bool ativo;
  final IconData icon;
  final VoidCallback onTap;

  const _TileFuncaoEspecial({
    required this.titulo,
    required this.subtitulo,
    required this.ativo,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const verdePrincipal = Color(0xFF0B6E4F);
    const verdeSuave = Color(0xFFE6F4EE);

    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: ativo ? verdePrincipal : verdeSuave,
          foregroundColor: ativo ? Colors.white : verdePrincipal,
          child: Icon(icon, size: 20),
        ),
        title: Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitulo, style: const TextStyle(fontSize: 12)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: ativo ? verdeSuave : const Color(0xFFF1F3F5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            ativo ? 'Ativo' : 'Inativo',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: ativo ? verdePrincipal : Colors.black54,
            ),
          ),
        ),
      ),
    );
  }
}