import 'package:flutter/material.dart';
import 'modelos.dart';

class ModelosPage extends StatefulWidget {
  const ModelosPage({super.key});

  @override
  State<ModelosPage> createState() => _ModelosPageState();
}

class _ModelosPageState extends State<ModelosPage> {
  CategoriaModelo _categoriaSelecionada = CategoriaModelo.todos;
  String _textoBusca = '';
  final TextEditingController _buscaController = TextEditingController();

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
  }

  List<ModeloEngenhariaSoftware> get _modelosFiltrados {
    return modelosMock.where((modelo) {
      final correspondeCategoria =
          _categoriaSelecionada == CategoriaModelo.todos ||
              modelo.categoria == _categoriaSelecionada;

      final termo = _textoBusca.trim().toLowerCase();
      final correspondeBusca =
          termo.isEmpty ||
              modelo.titulo.toLowerCase().contains(termo) ||
              (modelo.descricao?.toLowerCase().contains(termo) ?? false) ||
              modelo.etiquetaDestaque.toLowerCase().contains(termo) ||
              modelo.tags.any((t) => t.toLowerCase().contains(termo));

      return correspondeCategoria && correspondeBusca;
    }).toList();
  }

  IconData _iconeCategoria(CategoriaModelo categoria) {
    switch (categoria) {
      case CategoriaModelo.todos:
        return Icons.grid_view_rounded;
      case CategoriaModelo.ageis:
        return Icons.sync;
      case CategoriaModelo.sequenciais:
        return Icons.account_tree_outlined;
      case CategoriaModelo.iterativos:
        return Icons.refresh;
      case CategoriaModelo.hibridos:
        return Icons.swap_horiz;
    }
  }

  void _mostrarDetalhesModelo(
      BuildContext context,
      ModeloEngenhariaSoftware modelo,
      ) {
    final colorScheme = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      backgroundColor: colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      modelo.etiquetaDestaque,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.secondary,
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: colorScheme.onSurface),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                modelo.titulo,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              if (modelo.descricao != null) ...[
                const SizedBox(height: 10),
                Text(
                  modelo.descricao!,
                  style: TextStyle(
                    fontSize: 14,
                    color: colorScheme.onSurface.withValues(alpha: 0.8),
                    height: 1.4,
                  ),
                ),
              ],
              if (modelo.tags.isNotEmpty) ...[
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: modelo.tags
                      .map(
                        (tag) => Chip(
                      label: Text(tag),
                      backgroundColor: colorScheme.primary.withValues(
                        alpha: 0.15,
                      ),
                      side: BorderSide(color: colorScheme.outline),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        color: colorScheme.secondary,
                      ),
                    ),
                  )
                      .toList(),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/chat', arguments: modelo);
                  },
                  icon: const Icon(Icons.chat_outlined),
                  label: const Text('Perguntar ao ChatBot sobre este modelo'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final modelos = _modelosFiltrados;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Modelos de Engenharia',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Ir para o ChatBot',
            icon: Icon(Icons.chat_outlined, color: colorScheme.secondary),
            onPressed: () => Navigator.pushNamed(context, '/chat'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          Text(
            'Guia de Ciclos de Vida & Metodologias',
            style: TextStyle(
              fontSize: 13,
              color: colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 14),

          // Campo de busca
          TextField(
            controller: _buscaController,
            onChanged: (valor) => setState(() => _textoBusca = valor),
            style: TextStyle(color: colorScheme.onSurface, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Buscar modelos (ex: Cascata, Scrum)...',
              hintStyle: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.45),
                fontSize: 14,
              ),
              prefixIcon: Icon(
                Icons.search,
                color: colorScheme.onSurface.withValues(alpha: 0.5),
              ),
              suffixIcon: _textoBusca.isNotEmpty
                  ? IconButton(
                icon: Icon(
                  Icons.clear,
                  size: 18,
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                ),
                onPressed: () {
                  _buscaController.clear();
                  setState(() => _textoBusca = '');
                },
              )
                  : null,
              filled: true,
              fillColor: colorScheme.surface,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colorScheme.outline),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colorScheme.secondary, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Filtros de categoria
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: CategoriaModelo.values.map((categoria) {
                final selecionada = _categoriaSelecionada == categoria;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(categoria.rotulo),
                    avatar: Icon(
                      _iconeCategoria(categoria),
                      size: 16,
                      color: selecionada
                          ? colorScheme.onSecondary
                          : colorScheme.onSurface.withValues(alpha: 0.75),
                    ),
                    selected: selecionada,
                    onSelected: (_) =>
                        setState(() => _categoriaSelecionada = categoria),
                    selectedColor: colorScheme.secondary,
                    backgroundColor: colorScheme.surface,
                    labelStyle: TextStyle(
                      color: selecionada
                          ? colorScheme.onSecondary
                          : colorScheme.onSurface,
                      fontWeight:
                      selecionada ? FontWeight.bold : FontWeight.w500,
                      fontSize: 13,
                    ),
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: selecionada
                            ? colorScheme.secondary
                            : colorScheme.outline,
                      ),
                    ),
                    showCheckmark: false,
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Lista de modelos ou estado vazio
          if (modelos.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Column(
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 48,
                    color: colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Nenhum modelo encontrado',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface.withValues(alpha: 0.75),
                    ),
                  ),
                ],
              ),
            )
          else
            ...modelos.map(
                  (modelo) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ModeloCard(
                  modelo: modelo,
                  onTap: () => _mostrarDetalhesModelo(context, modelo),
                ),
              ),
            ),

          const SizedBox(height: 8),
          Text(
            'Recursos Práticos',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _RecursoCard(
                  titulo: 'Comparar Modelos',
                  subtitulo: 'Compare prós, contras e uso recomendado',
                  icone: Icons.compare_arrows,
                  corDestaque: colorScheme.secondary,
                  onTap: () => Navigator.pushNamed(context, '/comparador'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _RecursoCard(
                  titulo: 'Quiz de Engenharia',
                  subtitulo: 'Teste seus conhecimentos sobre ciclos de vida',
                  icone: Icons.emoji_events_outlined,
                  corDestaque: colorScheme.primary,
                  onTap: () => Navigator.pushNamed(context, '/quiz'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _ModeloCard extends StatelessWidget {
  final ModeloEngenhariaSoftware modelo;
  final VoidCallback onTap;

  const _ModeloCard({required this.modelo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colorScheme.outline),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: colorScheme.outline.withValues(alpha: 0.6),
                ),
              ),
              child: Image.asset(
                modelo.caminhoIlustracao,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.schema_outlined,
                  color: colorScheme.secondary,
                  size: 36,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        modelo.etiquetaDestaque,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.secondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    modelo.titulo,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  if (modelo.descricao != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      modelo.descricao!,
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurface.withValues(alpha: 0.72),
                        height: 1.35,
                      ),
                    ),
                  ],
                  if (modelo.tags.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: modelo.tags
                          .map(
                            (tag) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primary.withValues(
                              alpha: 0.14,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              fontSize: 11,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                      )
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecursoCard extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final IconData icone;
  final Color corDestaque;
  final VoidCallback onTap;

  const _RecursoCard({
    required this.titulo,
    required this.subtitulo,
    required this.icone,
    required this.corDestaque,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colorScheme.outline),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: corDestaque.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icone, color: corDestaque, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitulo,
                    style: TextStyle(
                      fontSize: 11,
                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}