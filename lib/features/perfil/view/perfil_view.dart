import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/perfil_cultivo_model.dart';
import '../viewmodel/perfil_viewmodel.dart';

class PerfilCultivoPreset {
  final String id;
  final String nome;
  final IconData icon;
  int umidadeSoloMin;
  int temperaturaMax;

  PerfilCultivoPreset({
    required this.id,
    required this.nome,
    required this.icon,
    required this.umidadeSoloMin,
    required this.temperaturaMax,
  });

  String get resumo => 'Solo ≥ $umidadeSoloMin% • Temp ≤ $temperaturaMax°C';
}

class PerfilView extends StatefulWidget {
  const PerfilView({super.key});

  @override
  State<PerfilView> createState() => _PerfilViewState();
}

class _PerfilViewState extends State<PerfilView> {
  static const Color _primary = Color(0xFF006C49);
  static const Color _secondaryContainer = Color(0xFF82F5C1);
  static const Color _onSecondaryContainer = Color(0xFF00714E);
  static const Color _surface = Color(0xFFF9F9FF);
  static const Color _surfaceLowest = Color(0xFFFFFFFF);
  static const Color _surfaceLow = Color(0xFFF1F3FF);
  static const Color _surfaceHigh = Color(0xFFE1E8FD);
  static const Color _tertiary = Color(0xFF416656);
  static const Color _tertiaryFixed = Color(0xFFC3ECD7);
  static const Color _onTertiaryFixed = Color(0xFF002115);
  static const Color _onSurface = Color(0xFF141B2B);
  static const Color _onSurfaceVariant = Color(0xFF3C4A42);

  final List<PerfilCultivoPreset> _perfis = [
    PerfilCultivoPreset(
      id: 'hortalicas',
      nome: 'Hortaliças',
      icon: Icons.eco,
      umidadeSoloMin: 55,
      temperaturaMax: 26,
    ),
    PerfilCultivoPreset(
      id: 'suculentas',
      nome: 'Suculentas',
      icon: Icons.wb_sunny,
      umidadeSoloMin: 25,
      temperaturaMax: 32,
    ),
    PerfilCultivoPreset(
      id: 'mudas',
      nome: 'Mudas',
      icon: Icons.spa,
      umidadeSoloMin: 70,
      temperaturaMax: 24,
    ),
    PerfilCultivoPreset(
      id: 'personalizado',
      nome: 'Personalizado',
      icon: Icons.tune,
      umidadeSoloMin: 50,
      temperaturaMax: 27,
    ),
  ];

  String _perfilSelecionadoId = 'hortalicas';
  double _limiteUmidadeSoloMin = 55;
  double _limiteTemperaturaMax = 26;
  bool _inicializado = false;
  bool _ativadoSucesso = false;

  PerfilCultivoPreset get _presetSelecionado =>
      _perfis.firstWhere((p) => p.id == _perfilSelecionadoId);

  /// Preenche a tela com o perfil que está no Supabase (só na primeira carga).
  void _carregarDoRemoto(PerfilCultivoModel remoto) {
    _inicializado = true;
    _limiteUmidadeSoloMin = remoto.limiteUmidadeSoloMin.clamp(15, 85).toDouble();
    _limiteTemperaturaMax = remoto.limiteTemperaturaMax.clamp(18, 38).toDouble();

    final preset = _perfis.where(
      (p) =>
          p.nome == remoto.nomeCultivo &&
          p.umidadeSoloMin == _limiteUmidadeSoloMin.round() &&
          p.temperaturaMax == _limiteTemperaturaMax.round(),
    );
    if (preset.isNotEmpty) {
      _perfilSelecionadoId = preset.first.id;
    } else {
      _perfilSelecionadoId = 'personalizado';
      final custom = _perfis.firstWhere((p) => p.id == 'personalizado');
      custom.umidadeSoloMin = _limiteUmidadeSoloMin.round();
      custom.temperaturaMax = _limiteTemperaturaMax.round();
    }
  }

  /// A tela bate com o que está salvo e o modo automático está ligado?
  bool _estaSincronizado(PerfilCultivoModel? remoto) {
    if (remoto == null) return false;
    return remoto.modoAutomatico &&
        remoto.nomeCultivo == _presetSelecionado.nome &&
        remoto.limiteUmidadeSoloMin.round() == _limiteUmidadeSoloMin.round() &&
        remoto.limiteTemperaturaMax.round() == _limiteTemperaturaMax.round();
  }

  void _selecionarPerfil(PerfilCultivoPreset perfil) {
    setState(() {
      _perfilSelecionadoId = perfil.id;
      _limiteUmidadeSoloMin = perfil.umidadeSoloMin.toDouble();
      _limiteTemperaturaMax = perfil.temperaturaMax.toDouble();
      _ativadoSucesso = false;
    });
  }

  void _atualizarPersonalizado({double? umidade, double? temperatura}) {
    setState(() {
      if (umidade != null) {
        _limiteUmidadeSoloMin = umidade;
      }
      if (temperatura != null) {
        _limiteTemperaturaMax = temperatura;
      }

      _perfilSelecionadoId = 'personalizado';
      final custom = _perfis.firstWhere((p) => p.id == 'personalizado');
      custom.umidadeSoloMin = _limiteUmidadeSoloMin.round();
      custom.temperaturaMax = _limiteTemperaturaMax.round();

      _ativadoSucesso = false;
    });
  }

  Future<void> _salvarEAtivarAutomatico(PerfilViewModel vm) async {
    if (vm.isSaving) return;
    setState(() => _ativadoSucesso = false);

    final ok = await vm.salvarEAtivarAutomatico(
      nomeCultivo: _presetSelecionado.nome,
      limiteUmidadeSoloMin: _limiteUmidadeSoloMin.roundToDouble(),
      limiteTemperaturaMax: _limiteTemperaturaMax.roundToDouble(),
    );
    if (!mounted) return;

    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.errorMessage ?? 'Erro ao salvar perfil.')),
      );
      return;
    }

    setState(() => _ativadoSucesso = true);

    await Future.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;

    setState(() {
      _ativadoSucesso = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PerfilViewModel>();
    final remoto = vm.perfil;
    if (!_inicializado && remoto != null) _carregarDoRemoto(remoto);

    return Scaffold(
      backgroundColor: _surface,
      appBar: AppBar(
        backgroundColor: _surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Perfis de Cultivo',
          style: TextStyle(
            color: _onSurface,
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          if (remoto == null && vm.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                vm.errorMessage!,
                style: const TextStyle(color: Color(0xFFB3261E)),
              ),
            ),
          _buildHeaderStatus(remoto),
          const SizedBox(height: 18),
          _buildSecaoPerfis(),
          const SizedBox(height: 20),
          _buildSecaoLimites(),
          const SizedBox(height: 20),
          _buildResumoAutomatico(),
          const SizedBox(height: 20),
          _buildBotaoSalvar(vm),
        ],
      ),
    );
  }

  Widget _buildHeaderStatus(PerfilCultivoModel? remoto) {
    final automatico = remoto?.modoAutomatico ?? false;
    final sincronizado = _estaSincronizado(remoto);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: automatico ? _secondaryContainer : _surfaceLow,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.circle, size: 8, color: automatico ? _primary : _onSurfaceVariant),
              const SizedBox(width: 6),
              Text(
                automatico ? 'Modo Automático' : 'Modo Manual',
                style: const TextStyle(
                  color: _onSecondaryContainer,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: _surfaceLow,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                sincronizado ? Icons.cloud_done : Icons.sync,
                size: 16,
                color: sincronizado ? _primary : _tertiary,
              ),
              const SizedBox(width: 4),
              Text(
                sincronizado ? 'Sincronizado' : 'Alterações pendentes',
                style: const TextStyle(
                  color: _onSurfaceVariant,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSecaoPerfis() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Perfis de Cultivo',
              style: TextStyle(
                color: _onSurface,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'Selecione um preset',
              style: TextStyle(color: _onSurfaceVariant, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          itemCount: _perfis.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.15,
          ),
          itemBuilder: (context, index) {
            final perfil = _perfis[index];
            final selecionado = perfil.id == _perfilSelecionadoId;

            return Material(
              color: selecionado
                  ? _secondaryContainer.withValues(alpha: 0.45)
                  : _surfaceLowest,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: () => _selecionarPerfil(perfil),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: selecionado ? 0.08 : 0.04),
                        blurRadius: selecionado ? 10 : 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: selecionado ? _primary : _surfaceLow,
                            foregroundColor: selecionado ? Colors.white : _primary,
                            child: Icon(perfil.icon, size: 22),
                          ),
                          if (selecionado)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: _primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                'Ativo',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            perfil.nome,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _onSurface,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            perfil.resumo,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSecaoLimites() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Limites para Automação',
          style: TextStyle(
            color: _onSurface,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _surfaceLowest,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: _secondaryContainer,
                          foregroundColor: _onSecondaryContainer,
                          child: Icon(Icons.water_drop, size: 20),
                        ),
                        SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            'Limite mínimo de umidade do solo (%)',
                            style: TextStyle(
                              color: _onSurface,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${_limiteUmidadeSoloMin.round()} %',
                    style: const TextStyle(
                      color: _primary,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Slider(
                value: _limiteUmidadeSoloMin,
                min: 15,
                max: 85,
                divisions: 70,
                activeColor: _primary,
                inactiveColor: _surfaceHigh,
                onChanged: (val) => _atualizarPersonalizado(umidade: val),
              ),
              const Text(
                'Aciona a irrigação quando a umidade do solo ficar abaixo deste valor.',
                style: TextStyle(color: _onSurfaceVariant, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _surfaceLowest,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: _tertiaryFixed,
                          foregroundColor: _onTertiaryFixed,
                          child: Icon(Icons.thermostat, size: 20),
                        ),
                        SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            'Limite máximo de temperatura (°C)',
                            style: TextStyle(
                              color: _onSurface,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${_limiteTemperaturaMax.round()} °C',
                    style: const TextStyle(
                      color: _primary,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Slider(
                value: _limiteTemperaturaMax,
                min: 18,
                max: 38,
                divisions: 20,
                activeColor: _primary,
                inactiveColor: _surfaceHigh,
                onChanged: (val) => _atualizarPersonalizado(temperatura: val),
              ),
              const Text(
                'Aciona o cooler e abre a janela quando a temperatura ultrapassar este valor.',
                style: TextStyle(color: _onSurfaceVariant, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResumoAutomatico() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surfaceLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: _primary.withValues(alpha: 0.15),
                foregroundColor: _primary,
                child: const Icon(Icons.psychology, size: 18),
              ),
              const SizedBox(width: 10),
              const Text(
                'Resumo do Comportamento Automático',
                style: TextStyle(
                  color: _onSurface,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'A miniestufa monitora os sensores locais em tempo real e aplica uma margem de segurança (histerese de ±3% / ±1°C e temporizadores de estabilização) para evitar acionamentos repetidos. As regras ficam gravadas na memória interna, mantendo o funcionamento automático mesmo sem conexão contínua com o aplicativo.',
            style: TextStyle(
              color: _onSurfaceVariant,
              fontSize: 12,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBotaoSalvar(PerfilViewModel vm) {
    final textoBotao = vm.isSaving
        ? 'Sincronizando...'
        : _ativadoSucesso
        ? 'Modo Automático Ativo!'
        : 'Salvar e Ativar Modo Automático';

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: vm.isSaving ? null : () => _salvarEAtivarAutomatico(vm),
        icon: const Icon(Icons.autorenew, size: 20),
        label: Text(
          textoBotao,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 3,
        ),
      ),
    );
  }
}