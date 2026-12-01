import 'package:flutter/material.dart';
import 'questionario.dart';
import 'resultado_api.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final ScrollController _scrollController = ScrollController();

  final List<_MensagemChat> _mensagens = [
    const _MensagemChat(
      autorBot: true,
      titulo: 'CicloDev',
      corpo:
      'Olá! Responda aos 6 critérios do projeto abaixo para eu analisar e recomendar a melhor metodologia.',
    ),
  ];

  bool _mostrarQuestionario = true;
  int _tentativaKey = 0;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _rolarParaOFim() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _adicionarRespostaNoChat(
      String modeloRecomendado,
      ResultadoAnaliseApi? resultadoApi,
      ) {
    final modelo =
    (resultadoApi != null && resultadoApi.modeloRecomendado.isNotEmpty)
        ? resultadoApi.modeloRecomendado
        : modeloRecomendado;

    final buffer = StringBuffer()..writeln('Modelo recomendado: $modelo');

    if (resultadoApi != null) {
      if (resultadoApi.nivelConfianca != null &&
          resultadoApi.nivelConfianca!.isNotEmpty) {
        buffer.writeln('Confiança: ${resultadoApi.nivelConfianca}');
      }
      if (resultadoApi.justificativa.isNotEmpty) {
        buffer.writeln('\n${resultadoApi.justificativa}');
      }
      if (resultadoApi.pontosDeAtencao.isNotEmpty) {
        buffer.writeln('\nPontos de atenção:');
        for (final ponto in resultadoApi.pontosDeAtencao) {
          buffer.writeln('• $ponto');
        }
      }
      if (resultadoApi.modelosDescartados.isNotEmpty) {
        buffer.writeln('\nModelos descartados:');
        for (final desc in resultadoApi.modelosDescartados) {
          buffer.writeln('• ${desc.modelo}: ${desc.motivo}');
        }
      }
    }

    setState(() {
      _mensagens.add(
        const _MensagemChat(
          autorBot: false,
          titulo: 'Você',
          corpo: 'Critérios do projeto enviados para análise.',
        ),
      );
      _mensagens.add(
        _MensagemChat(
          autorBot: true,
          titulo: 'CicloDev',
          corpo: buffer.toString().trim(),
        ),
      );
      _mostrarQuestionario = false;
    });

    _rolarParaOFim();
  }

  void _iniciarNovaAnalise() {
    setState(() {
      _tentativaKey++;
      _mostrarQuestionario = true;
      _mensagens.add(
        const _MensagemChat(
          autorBot: true,
          titulo: 'CicloDev',
          corpo: 'Certo! Preencha os 6 critérios do novo projeto abaixo.',
        ),
      );
    });

    _rolarParaOFim();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: colorScheme.primary.withValues(alpha: 0.25),
              child: Icon(
                Icons.smart_toy_outlined,
                size: 18,
                color: colorScheme.secondary,
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Assistente CicloDev',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Online • Recomendação de Processos',
                  style: TextStyle(fontSize: 11, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                ..._mensagens.map((msg) => _BolhaChat(mensagem: msg)),
                if (_mostrarQuestionario) ...[
                  const SizedBox(height: 8),
                  Questionario(
                    key: ValueKey(_tentativaKey),
                    apiUrl:
                    'https://recomendador-modelo-desenvolvimento.onrender.com/api/analisar/',
                    onConcluir: (modeloRecomendado, resultadoApi) {
                      _adicionarRespostaNoChat(modeloRecomendado, resultadoApi);
                    },
                  ),
                ],
              ],
            ),
          ),
          if (!_mostrarQuestionario)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                border: Border(
                  top: BorderSide(color: colorScheme.outline),
                ),
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _iniciarNovaAnalise,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text(
                      'Fazer outra análise',
                      style: TextStyle(fontWeight: FontWeight.w600),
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

class _BolhaChat extends StatelessWidget {
  final _MensagemChat mensagem;

  const _BolhaChat({required this.mensagem});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isBot = mensagem.autorBot;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
        isBot ? MainAxisAlignment.start : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isBot) ...[
            CircleAvatar(
              radius: 15,
              backgroundColor: colorScheme.primary.withValues(alpha: 0.25),
              child: Icon(
                Icons.auto_awesome,
                size: 16,
                color: colorScheme.secondary,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isBot
                    ? colorScheme.surface
                    : colorScheme.primary.withValues(alpha: 0.28),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isBot ? 4 : 16),
                  bottomRight: Radius.circular(isBot ? 16 : 4),
                ),
                border: Border.all(
                  color: isBot ? colorScheme.outline : colorScheme.secondary,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mensagem.titulo,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.secondary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    mensagem.corpo,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.45,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MensagemChat {
  final bool autorBot;
  final String titulo;
  final String corpo;

  const _MensagemChat({
    required this.autorBot,
    required this.titulo,
    required this.corpo,
  });
}