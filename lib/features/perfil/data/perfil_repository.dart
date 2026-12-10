import 'package:beyondtgarden/features/estufa/data/estufa_repository.dart';
import 'package:beyondtgarden/features/estufa/model/estufa_model.dart';

/// O perfil de cultivo vive na própria linha da tabela `estufa`
/// (`perfil_ativo`, `limite_umidade_solo_min`, `limite_temperatura_max`).
class PerfilRepository {
  final EstufaRepository _estufaRepository;

  PerfilRepository({EstufaRepository? estufaRepository})
      : _estufaRepository = estufaRepository ?? EstufaRepository();

  Stream<EstufaModel?> watchEstufa() => _estufaRepository.watchEstufa();

  Future<void> salvarPerfilEAtivarAutomatico({
    required String nomePerfil,
    required int limiteUmidadeSoloMin,
    required int limiteTemperaturaMax,
  }) {
    return _estufaRepository.salvarPerfil(
      nomePerfil: nomePerfil,
      limiteUmidadeSoloMin: limiteUmidadeSoloMin,
      limiteTemperaturaMax: limiteTemperaturaMax,
    );
  }
}
