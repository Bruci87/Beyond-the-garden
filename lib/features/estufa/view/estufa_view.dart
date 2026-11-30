import 'package:flutter/material.dart';

class EstufaView extends StatefulWidget {
  const EstufaView({super.key});

  @override
  State<EstufaView> createState() => _EstufaViewState();
}

class _EstufaViewState extends State<EstufaView> {
  // Estados locais provisórios para testar a UI antes de ligar ao ViewModel
  bool _modoManual = true;
  String _perfilAtivo = 'Manjericão Genovês';
  bool _bombaLigada = false;
  bool _coolerLigado = true;
  double _anguloJanela = 90;
  bool _irrigacaoRapida = false;
  bool _ventilacaoMaxima = false;
  bool _modoEconomico = false;

  static const Color _verdePrincipal = Color(0xFF0B6E4F);
  static const Color _verdeSuave = Color(0xFFE6F4EE);
  static const Color _fundoTela = Color(0xFFF6F8F7);

  @override
  Widget build(BuildContext context) {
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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildCabecalhoModoPerfil(),
          const SizedBox(height: 20),
          _buildSecaoTelemetria(),
          const SizedBox(height: 20),
          _buildSecaoAtuadores(),
          const SizedBox(height: 20),
          _buildSecaoFuncoesEspeciais(),
          const SizedBox(height: 20),
          _buildCardComandoVoz(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildCabecalhoModoPerfil() {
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
                  color: _verdeSuave,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '● Conectado',
                  style: TextStyle(
                    color: _verdePrincipal,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
              const Text(
                'Telemetria ativa',
                style: TextStyle(color: Colors.grey, fontSize: 12),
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
                  selecionado: !_modoManual,
                  onTap: () => setState(() => _modoManual = false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _BotaoModo(
                  label: 'Modo Manual',
                  icon: Icons.touch_app,
                  selecionado: _modoManual,
                  onTap: () => setState(() => _modoManual = true),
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
                  'Perfil ativo: $_perfilAtivo',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecaoTelemetria() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Telemetria em Tempo Real',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text('Agora', style: TextStyle(color: Colors.grey, fontSize: 12)),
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
          children: const [
            _CardSensor(
              titulo: 'Temperatura ambiente',
              valor: '24.5 °C',
              badge: 'Ideal',
              icon: Icons.thermostat,
            ),
            _CardSensor(
              titulo: 'Umidade do ar',
              valor: '68 %',
              badge: 'Normal',
              icon: Icons.water_drop_outlined,
            ),
            _CardSensor(
              titulo: 'Umidade do solo',
              valor: '54 %',
              badge: 'Adequada',
              icon: Icons.water_drop,
            ),
            _CardSensor(
              titulo: 'Luminosidade',
              valor: '12.400 lux',
              badge: 'Alta',
              icon: Icons.wb_sunny_outlined,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSecaoAtuadores() {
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
                  _modoManual ? 'Ativo' : 'Auto',
                  style: const TextStyle(
                    color: _verdePrincipal,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Bomba de água', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(_bombaLigada ? 'Ligado' : 'Desligado'),
            value: _bombaLigada,
            activeColor: _verdePrincipal,
            onChanged: _modoManual
                ? (val) => setState(() => _bombaLigada = val)
                : null,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Cooler', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(_coolerLigado ? 'Ligado' : 'Desligado'),
            value: _coolerLigado,
            activeColor: _verdePrincipal,
            onChanged: _modoManual
                ? (val) => setState(() => _coolerLigado = val)
                : null,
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
                '${_anguloJanela.round()}°',
                style: const TextStyle(
                  color: _verdePrincipal,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          Slider(
            value: _anguloJanela,
            min: 0,
            max: 180,
            divisions: 180,
            activeColor: _verdePrincipal,
            onChanged: _modoManual
                ? (val) => setState(() => _anguloJanela = val)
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

  Widget _buildSecaoFuncoesEspeciais() {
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
          ativo: _irrigacaoRapida,
          icon: Icons.shower_outlined,
          onTap: () => setState(() => _irrigacaoRapida = !_irrigacaoRapida),
        ),
        _TileFuncaoEspecial(
          titulo: 'Ventilação Máxima',
          subtitulo: 'Resfriamento de emergência',
          ativo: _ventilacaoMaxima,
          icon: Icons.air,
          onTap: () => setState(() => _ventilacaoMaxima = !_ventilacaoMaxima),
        ),
        _TileFuncaoEspecial(
          titulo: 'Modo Econômico / Noturno',
          subtitulo: 'Redução de consumo e ruído',
          ativo: _modoEconomico,
          icon: Icons.nightlight_round,
          onTap: () => setState(() => _modoEconomico = !_modoEconomico),
        ),
      ],
    );
  }

  Widget _buildCardComandoVoz() {
    const comandos = [
      'Ligar bomba',
      'Desligar bomba',
      'Ativar ventilação',
      'Abrir janela',
      'Modo automático',
      'Modo manual',
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _verdeSuave,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              CircleAvatar(
                backgroundColor: _verdePrincipal,
                foregroundColor: Colors.white,
                child: Icon(Icons.mic),
              ),
              SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Comando de Voz',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    'Toque para falar com a Miniestufa',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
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
              onPressed: () {},
              icon: const Icon(Icons.graphic_eq),
              label: const Text('Falar / Ouvir'),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Comandos rápidos:',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: comandos
                .map(
                  (cmd) => Chip(
                label: Text(cmd, style: const TextStyle(fontSize: 12)),
                backgroundColor: Colors.white,
                side: BorderSide.none,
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
  final String badge;
  final IconData icon;

  const _CardSensor({
    required this.titulo,
    required this.valor,
    required this.badge,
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: verdeSuave,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge,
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