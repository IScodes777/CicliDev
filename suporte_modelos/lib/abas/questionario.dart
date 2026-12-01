import 'dart:convert';

import 'resultado_api.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class OpcaoCriterio {
  final String rotulo;

  const OpcaoCriterio({required this.rotulo});
}

class CriterioPergunta {
  final String titulo;
  final String pergunta;
  final List<OpcaoCriterio> opcoes;

  const CriterioPergunta({
    required this.titulo,
    required this.pergunta,
    required this.opcoes,
  });
}

class Questionario extends StatefulWidget {
  final String apiUrl;
  final void Function(
      String modeloRecomendado,
      ResultadoAnaliseApi? resultadoApi,
      )? onConcluir;

  const Questionario({
    super.key,
    required this.apiUrl,
    this.onConcluir,
  });

  @override
  State<Questionario> createState() => _QuestionarioState();
}

class _QuestionarioState extends State<Questionario> {
  final Map<int, int> _respostas = {};
  String? _modeloRecomendado;
  ResultadoAnaliseApi? _respostaApi;
  bool _enviando = false;

  static const List<CriterioPergunta> criterios = [
    CriterioPergunta(
      titulo: '1. Estabilidade dos Requisitos',
      pergunta: 'Os requisitos do projeto tendem a mudar ao longo do tempo?',
      opcoes: [
        OpcaoCriterio(
          rotulo: 'Estáveis e bem definidos desde o início',
        ),
        OpcaoCriterio(
          rotulo: 'Parcialmente definidos, com ajustes esperados',
        ),
        OpcaoCriterio(
          rotulo: 'Dinâmicos e em constante evolução',
        ),
        OpcaoCriterio(
          rotulo: 'Não sei informar.',
        ),
      ],
    ),
    CriterioPergunta(
      titulo: '2. Risco do Projeto',
      pergunta: 'Qual o nível de risco técnico, de prazo ou de incerteza?',
      opcoes: [
        OpcaoCriterio(
          rotulo: 'Baixo risco (tecnologia e domínio já dominados)',
        ),
        OpcaoCriterio(
          rotulo: 'Risco moderado (integrações ou requisitos parciais)',
        ),
        OpcaoCriterio(
          rotulo: 'Alto risco (novas tecnologias, incerteza ou falhas críticas)',
        ),
        OpcaoCriterio(
          rotulo: 'Não sei informar.',
        ),
      ],
    ),
    CriterioPergunta(
      titulo: '3. Tamanho do Projeto',
      pergunta: 'Qual o porte e a complexidade estimada do sistema?',
      opcoes: [
        OpcaoCriterio(
          rotulo: 'Pequeno / escopo enxuto',
        ),
        OpcaoCriterio(
          rotulo: 'Médio / módulos independentes',
        ),
        OpcaoCriterio(
          rotulo: 'Grande / alta complexidade ou múltiplos times',
        ),
        OpcaoCriterio(
          rotulo: 'Não sei informar.',
        ),
      ],
    ),
    CriterioPergunta(
      titulo: '4. Experiência da Equipe',
      pergunta: 'Qual o nível de experiência do time com o domínio e métodos ágeis?',
      opcoes: [
        OpcaoCriterio(
          rotulo: 'Equipe sênior e autônoma em ciclos curtos',
        ),
        OpcaoCriterio(
          rotulo: 'Experiência mista / adaptando-se ao processo',
        ),
        OpcaoCriterio(
          rotulo: 'Equipe mais alinhada a processos formais e documentados',
        ),
        OpcaoCriterio(
          rotulo: 'Não sei informar.',
        ),
      ],
    ),
    CriterioPergunta(
      titulo: '5. Envolvimento do Cliente',
      pergunta: 'Com que frequência o cliente poderá validar entregas e dar feedback?',
      opcoes: [
        OpcaoCriterio(
          rotulo: 'Apenas no levantamento inicial e na entrega final',
        ),
        OpcaoCriterio(
          rotulo: 'Em marcos periódicos (a cada fase ou incremento)',
        ),
        OpcaoCriterio(
          rotulo: 'Contínuo e próximo (a cada Sprint / semana)',
        ),
        OpcaoCriterio(
          rotulo: 'Não sei informar.',
        ),
      ],
    ),
    CriterioPergunta(
      titulo: '6. Exigências Contratuais',
      pergunta: 'Como é o contrato em relação a escopo, prazo e orçamento?',
      opcoes: [
        OpcaoCriterio(
          rotulo: 'Escopo, prazo e preço fechados (ex.: licitação / contrato rígido)',
        ),
        OpcaoCriterio(
          rotulo: 'Entregas faseadas com revisões formais de escopo',
        ),
        OpcaoCriterio(
          rotulo: 'Contrato flexível / tempo e materiais com foco em valor',
        ),
        OpcaoCriterio(
          rotulo: 'Não sei informar.',
        ),
      ],
    ),
  ];

  Map<String, String> _montarRespostasJson() {
    final chaves = [
      'estabilidade_requisitos',
      'risco',
      'tamanho',
      'experiencia_equipe',
      'envolvimento_cliente',
      'exigencias_contratuais',
    ];

    final respostas = <String, String>{};
    for (var i = 0; i < criterios.length; i++) {
      respostas[chaves[i]] = criterios[i].opcoes[_respostas[i]!].rotulo;
    }
    return respostas;
  }

  Future<ResultadoAnaliseApi?> _enviarParaUrl(Map<String, String> respostas) async {
    final response = await http
        .post(
      Uri.parse(widget.apiUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'texto': respostas.values.join('. '),
        'respostas': respostas,
      }),
    )
        .timeout(const Duration(seconds: 120));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Falha HTTP ${response.statusCode}: ${response.body}');
    }

    if (response.body.isEmpty) return null;

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is Map<String, dynamic>) {
      return ResultadoAnaliseApi.fromJson(decoded);
    }

    return null;
  }

  Future<void> _calcularResultado() async {

    final respostasJson = _montarRespostasJson();

    setState(() {
      _respostaApi = null;
      _enviando = true;
    });

    ResultadoAnaliseApi? retornoApi;
    try {
      retornoApi = await _enviarParaUrl(respostasJson);
      if (!mounted) return;
      setState(() {
        _respostaApi = retornoApi;
        if (retornoApi != null && retornoApi.modeloRecomendado.isNotEmpty) {
          _modeloRecomendado = retornoApi.modeloRecomendado;
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao enviar para a URL: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _enviando = false);
      }
    }
    widget.onConcluir?.call(_modeloRecomendado!, retornoApi);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final todosRespondidos = _respostas.length == criterios.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Progresso: ${_respostas.length} de ${criterios.length} critérios',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: colorScheme.secondary,
          ),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: _respostas.length / criterios.length,
          backgroundColor: colorScheme.surface,
          color: colorScheme.secondary,
          borderRadius: BorderRadius.circular(8),
          minHeight: 7,
        ),
        const SizedBox(height: 16),
        ...List.generate(criterios.length, (indexCriterio) {
          final criterio = criterios[indexCriterio];
          final selecionada = _respostas[indexCriterio];

          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colorScheme.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  criterio.titulo,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.secondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  criterio.pergunta,
                  style: TextStyle(
                    fontSize: 13,
                    color: colorScheme.onSurface.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 10),
                ...List.generate(criterio.opcoes.length, (indexOpcao) {
                  final opcao = criterio.opcoes[indexOpcao];
                  final marcada = selecionada == indexOpcao;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        setState(() {
                          _respostas[indexCriterio] = indexOpcao;
                          _modeloRecomendado = null;
                          _respostaApi = null;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: marcada
                              ? colorScheme.primary.withValues(alpha: 0.22)
                              : Theme.of(context).scaffoldBackgroundColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: marcada
                                ? colorScheme.secondary
                                : colorScheme.outline.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              marcada
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              size: 18,
                              color: marcada
                                  ? colorScheme.secondary
                                  : colorScheme.onSurface.withValues(alpha: 0.5),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                opcao.rotulo,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: marcada
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        }),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: (todosRespondidos && !_enviando) ? _calcularResultado : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              disabledBackgroundColor: colorScheme.surface,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: _enviando
                ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Icon(Icons.send_outlined),
            label: Text(
              _enviando
                  ? 'Enviando para a API (até 120s)...'
                  : todosRespondidos
                  ? 'Calcular e Enviar Respostas'
                  : 'Responda os 6 critérios para enviar',
            ),
          ),
        ),
        if (_modeloRecomendado != null) ...[
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colorScheme.secondary, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MODELO INDICADO',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                    color: colorScheme.secondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _modeloRecomendado!,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                if (_respostaApi != null && _respostaApi!.justificativa.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Justificativa da API:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.secondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _respostaApi!.justificativa,
                    style: TextStyle(
                      fontSize: 13,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/model'),
                    icon: const Icon(Icons.account_tree_outlined),
                    label: const Text('Ver Detalhes na Tela de Modelos'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}