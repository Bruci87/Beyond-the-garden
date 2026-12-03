import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/estufa_model.dart';
import '../viewmodel/comando_voz.dart';
import '../viewmodel/estufa_viewmodel.dart';

class EstufaView extends StatefulWidget {
  const EstufaView({super.key});

  @override
  State<EstufaView> createState() => _EstufaViewState();
}

class _EstufaViewState extends State<EstufaView> {
  static const Color _verdePrincipal = Color(0xFF0B6E4F);
  static const Color _verdeSuave = Color(0xFFE6F4EE);
  static const Color _fundoTela = Color(0xFFF6F8F7);
  static const Color _alerta = Color(0xFFB3261E);
  static const Color _alertaSuave = Color(0xFFFDECEA);

  /// Sem telemetria por mais que isso = ESP32 considerado offline.
  static const Duration _limiteOffline = Duration(seconds: 60);

  // Redesenha periodicamente para atualizar "há X s" e o status de conexão.
  Timer? _relogio;

  @override
  void initState() {
    super.initState();
    _relogio = Timer.periodic(const Duration(seconds: 10), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _relogio?.cancel();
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
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : estufa == null
              ? _buildErroCentral(vm.errorMessage ?? 'Sem dados da estufa.')
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (vm.errorMessage != null) ...[
                      _buildAvisoErro(vm),
                      const SizedBox(height: 12),
                    ],
                    ..._buildAlertas(estufa),
                    _buildCabecalhoModoPerfil(vm, estufa),
                    const SizedBox(height: 20),
                    _buildSecaoTelemetria(estufa),
                    const SizedBox(height: 20),
                    _buildSecaoAtuadores(vm, estufa),
                    const SizedBox(height: 20),
                    _buildSecaoFuncoesEspeciais(vm, estufa),
                    const SizedBox(height: 20),
                    _buildCardComandoVoz(vm),
                    const SizedBox(height: 16),
                  ],
                ),
    );
  }

  Widget _buildErroCentral(String mensagem) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(mensagem, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildAvisoErro(EstufaViewModel vm) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
      decoration: BoxDecoration(
        color: _alertaSuave,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: _alerta, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              vm.errorMessage!,
              style: const TextStyle(color: _alerta, fontSize: 12),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            color: _alerta,
            onPressed: vm.limparErro,
          ),
        ],
      ),
    );
  }

  List<Widget> _buildAlertas(EstufaModel e) {
    final alertas = <String>[
      if (e.alertaReservatorioVazio) 'Reservatório de água vazio',
      if (e.falhaSensor) 'Falha em um dos sensores',
    ];
    return [
      for (final texto in alertas) ...[
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _alertaSuave,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: _alerta),
              const SizedBox(width: 8),
              Text(
                texto,
                style: const TextStyle(
                  color: _alerta,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
    ];
  }

  bool _online(EstufaModel e) {
    final ts = e.ultimaAtualizacao;
    return ts != null && DateTime.now().difference(ts) < _limiteOffline;
  }

  String _tempoDesde(DateTime? ts) {
    if (ts == null) return 'Sem dados';
    final d = DateTime.now().difference(ts);
    if (d.inSeconds < 10) return 'Agora';
    if (d.inMinutes < 1) return 'Há ${d.inSeconds} s';
    if (d.inHours < 1) return 'Há ${d.inMinutes} min';
    if (d.inDays < 1) return 'Há ${d.inHours} h';
    return 'Há ${d.inDays} dia(s)';
  }

  Widget _buildCabecalhoModoPerfil(EstufaViewModel vm, EstufaModel e) {
    final online = _online(e);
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
                  color: online ? _verdeSuave : const Color(0xFFF1F3F5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  online ? '● Conectado' : '● Estufa offline',
                  style: TextStyle(
                    color: online ? _verdePrincipal : Colors.black54,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
              Text(
                'Atualizado: ${_tempoDesde(e.ultimaAtualizacao)}',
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
                  selecionado: e.isAutomatico,
                  onTap: () => vm.definirModoManual(false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _BotaoModo(
                  label: 'Modo Manual',
                  icon: Icons.touch_app,
                  selecionado: e.isManual,
                  onTap: () => vm.definirModoManual(true),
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
                  'Perfil ativo: ${e.perfilAtivo ?? 'nenhum'}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Solo ≥ ${e.limiteUmidadeSoloMin.round()}% • '
                  'Temp ≤ ${e.limiteTemperaturaMax.round()}°C',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(double? v, String unidade, {int casas = 0}) =>
      v == null ? '-- $unidade' : '${v.toStringAsFixed(casas)} $unidade';

  Widget _buildSecaoTelemetria(EstufaModel e) {
    final temp = e.temperaturaAtual;
    final solo = e.umidadeSoloAtual;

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
              _tempoDesde(e.ultimaAtualizacao),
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
              valor: _fmt(temp, '°C', casas: 1),
              badge: temp == null
                  ? null
                  : temp > e.limiteTemperaturaMax
                      ? 'Acima do limite'
                      : 'Ideal',
              icon: Icons.thermostat,
            ),
            _CardSensor(
              titulo: 'Umidade do ar',
              valor: _fmt(e.umidadeArAtual, '%'),
              icon: Icons.water_drop_outlined,
            ),
            _CardSensor(
              titulo: 'Umidade do solo',
              valor: _fmt(solo, '%'),
              badge: solo == null
                  ? null
                  : solo < e.limiteUmidadeSoloMin
                      ? 'Seco'
                      : 'Adequada',
              icon: Icons.water_drop,
            ),
            _CardSensor(
              titulo: 'Luminosidade',
              valor: _fmt(e.luminosidadeAtual, '%'),
              icon: Icons.wb_sunny_outlined,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSecaoAtuadores(EstufaViewModel vm, EstufaModel e) {
    final manual = e.isManual;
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
              const Text(
                'Controle Manual e Atuadores',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
                'No modo automático o ESP32 controla os atuadores. '
                'Mude para o modo manual para acioná-los.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Bomba de água', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(e.bomba ? 'Ligado' : 'Desligado'),
            value: e.bomba,
            activeColor: _verdePrincipal,
            onChanged: manual ? vm.toggleBomba : null,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Cooler', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(e.cooler ? 'Ligado' : 'Desligado'),
            value: e.cooler,
            activeColor: _verdePrincipal,
            onChanged: manual ? vm.toggleCooler : null,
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
                '${e.anguloJanela}°',
                style: const TextStyle(
                  color: _verdePrincipal,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          Slider(
            value: e.anguloJanela.toDouble(),
            min: 0,
            max: 180,
            divisions: 180,
            activeColor: _verdePrincipal,
            onChanged: manual ? vm.alterarAnguloJanela : null,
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

  Widget _buildSecaoFuncoesEspeciais(EstufaViewModel vm, EstufaModel e) {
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
          onTap: () => vm.toggleIrrigacaoRapida(!e.irrigacaoRapida),
        ),
        _TileFuncaoEspecial(
          titulo: 'Ventilação Máxima',
          subtitulo: 'Resfriamento de emergência',
          ativo: e.ventilacaoMaxima,
          icon: Icons.air,
          onTap: () => vm.toggleVentilacaoMaxima(!e.ventilacaoMaxima),
        ),
        _TileFuncaoEspecial(
          titulo: 'Modo Econômico / Noturno',
          subtitulo: 'Redução de consumo e ruído',
          ativo: e.modoEconomico,
          icon: Icons.nightlight_round,
          onTap: () => vm.toggleModoEconomico(!e.modoEconomico),
        ),
      ],
    );
  }

  void _mostrarMensagem(String mensagem) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensagem)));
  }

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
              onPressed: vm.ouvindo ? null : () => _falar(vm),
              icon: const Icon(Icons.graphic_eq),
              label: Text(vm.ouvindo ? 'Ouvindo…' : 'Falar / Ouvir'),
            ),
          ),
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
                    onPressed: () => _executarAtalho(vm, cmd),
                  ),
                )
                .toList(),
          ),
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

  const _CardSensor({
    required this.titulo,
    required this.valor,
    this.badge,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    const verdePrincipal = Color(0xFF0B6E4F);
    const verdeSuave = Color(0xFFE6F4EE);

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
                  color: verdeSuave,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    fontSize: 11,
                    color: verdePrincipal,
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