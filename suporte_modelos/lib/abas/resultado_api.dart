class ModeloDescartado {
  final String modelo;
  final String motivo;

  const ModeloDescartado({required this.modelo, required this.motivo});

  factory ModeloDescartado.fromJson(Map<String, dynamic> json) {
    return ModeloDescartado(
      modelo: (json['modelo'] ?? '').toString(),
      motivo: (json['motivo'] ?? '').toString(),
    );
  }
}

class ResultadoAnaliseApi {
  final String modeloRecomendado;
  final String justificativa;
  final String? nivelConfianca;
  final String? justificativaConfianca;
  final String? alternativaOuCombinacao;
  final List<String> pontosDeAtencao;
  final List<ModeloDescartado> modelosDescartados;

  const ResultadoAnaliseApi({
    required this.modeloRecomendado,
    required this.justificativa,
    this.nivelConfianca,
    this.justificativaConfianca,
    this.alternativaOuCombinacao,
    this.pontosDeAtencao = const [],
    this.modelosDescartados = const [],
  });

  factory ResultadoAnaliseApi.fromJson(Map<String, dynamic> json) {
    final confianca = json['nivel_confianca'];
    final pontosRaw = json['pontos_de_atencao'];
    final descartadosRaw = json['modelos_descartados'];

    final List<ModeloDescartado> descartados = [];
    if (descartadosRaw is List) {
      for (final item in descartadosRaw) {
        if (item is Map<String, dynamic>) {
          descartados.add(ModeloDescartado.fromJson(item));
        } else if (item is Map) {
          descartados.add(
            ModeloDescartado.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    final List<String> pontos = [];
    if (pontosRaw is List) {
      for (final ponto in pontosRaw) {
        pontos.add(ponto.toString());
      }
    }

    return ResultadoAnaliseApi(
      modeloRecomendado: (json['modelo_recomendado'] ?? '').toString(),
      justificativa: (json['justificativa'] ?? '').toString(),
      nivelConfianca: confianca is Map
          ? confianca['nivel']?.toString()
          : confianca?.toString(),
      justificativaConfianca:
      confianca is Map ? confianca['justificativa']?.toString() : null,
      alternativaOuCombinacao: json['alternativa_ou_combinacao']?.toString(),
      pontosDeAtencao: pontos,
      modelosDescartados: descartados,
    );
  }
}