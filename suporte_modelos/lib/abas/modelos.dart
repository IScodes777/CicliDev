enum CategoriaModelo {
  todos('Todos'),
  ageis('Ágeis'),
  sequenciais('Sequenciais'),
  iterativos('Iterativos'),
  hibridos('Híbridos');

  final String rotulo;
  const CategoriaModelo(this.rotulo);
}

class ModeloEngenhariaSoftware {
  final String id;
  final String titulo;
  final String? descricao;
  final String etiquetaDestaque;
  final CategoriaModelo categoria;
  final String caminhoIlustracao;
  final List<String> tags;

  const ModeloEngenhariaSoftware({
    required this.id,
    required this.titulo,
    this.descricao,
    required this.etiquetaDestaque,
    required this.categoria,
    required this.caminhoIlustracao,
    this.tags = const [],
  });

  factory ModeloEngenhariaSoftware.fromJson(Map<String, dynamic> json) {
    return ModeloEngenhariaSoftware(
      id: json['id'] as String,
      titulo: json['titulo'] as String,
      descricao: json['descricao'] as String?,
      etiquetaDestaque: json['etiquetaDestaque'] as String,
      categoria: CategoriaModelo.values.firstWhere(
            (e) => e.name == json['categoria'],
        orElse: () => CategoriaModelo.todos,
      ),
      caminhoIlustracao: json['caminhoIlustracao'] as String,
      tags: List<String>.from(json['tags'] ?? const []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titulo': titulo,
      'descricao': descricao,
      'etiquetaDestaque': etiquetaDestaque,
      'categoria': categoria.name,
      'caminhoIlustracao': caminhoIlustracao,
      'tags': tags,
    };
  }

  ModeloEngenhariaSoftware copyWith({
    String? id,
    String? titulo,
    String? descricao,
    String? etiquetaDestaque,
    CategoriaModelo? categoria,
    String? caminhoIlustracao,
    List<String>? tags,
  }) {
    return ModeloEngenhariaSoftware(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      descricao: descricao ?? this.descricao,
      etiquetaDestaque: etiquetaDestaque ?? this.etiquetaDestaque,
      categoria: categoria ?? this.categoria,
      caminhoIlustracao: caminhoIlustracao ?? this.caminhoIlustracao,
      tags: tags ?? this.tags,
    );
  }
}

final List<ModeloEngenhariaSoftware> modelosMock = [
  const ModeloEngenhariaSoftware(
    id: 'cascata',
    titulo: 'Modelo Cascata',
    descricao:
    'Abordagem linear e sequencial. Cada fase depende do término da anterior. Ideal para requisitos bem definidos.',
    etiquetaDestaque: 'Sequencial · Tradicional',
    categoria: CategoriaModelo.sequenciais,
    caminhoIlustracao: 'assets/ilustracoes/cascata.png',
    tags: ['Previsível', 'Requisitos Fixos', 'Fase a Fase'],
  ),
  const ModeloEngenhariaSoftware(
    id: 'ageis',
    titulo: 'Metodologias Ágeis',
    descricao:
    'Desenvolvimento iterativo em ciclos curtos (Sprints). Alta flexibilidade, feedback rápido e foco no cliente.',
    etiquetaDestaque: 'Iterativo · Mais Utilizado',
    categoria: CategoriaModelo.ageis,
    caminhoIlustracao: 'assets/ilustracoes/ageis.png',
    tags: ['Sprints', 'Flexível', 'Feedback Rápido'],
  ),
  const ModeloEngenhariaSoftware(
    id: 'modelo-em-v',
    titulo: 'Modelo em V',
    descricao:
    'Extensão do Cascata com foco em verificação e validação. Cada fase de desenvolvimento tem um teste correspondente.',
    etiquetaDestaque: 'Validação · Qualidade',
    categoria: CategoriaModelo.sequenciais,
    caminhoIlustracao: 'assets/ilustracoes/modelo_v.png',
    tags: ['Testes', 'Qualidade', 'Verificação'],
  ),
  const ModeloEngenhariaSoftware(
    id: 'espiral',
    titulo: 'Modelo Espiral',
    descricao:
    'Orientado a riscos, combinando elementos iterativos e de prototipagem. Ideal para projetos complexos e incertos.',
    etiquetaDestaque: 'Análise de Riscos',
    categoria: CategoriaModelo.iterativos,
    caminhoIlustracao: 'assets/ilustracoes/espiral.png',
    tags: ['Gestão de Riscos', 'Prototipagem'],
  ),
  const ModeloEngenhariaSoftware(
    id: 'iterativo-incremental',
    titulo: 'Iterativo e Incremental',
    descricao:
    'O software é desenvolvido e refinado progressivamente em pequenos pedaços utilizáveis.',
    etiquetaDestaque: 'Evolutivo',
    categoria: CategoriaModelo.iterativos,
    caminhoIlustracao: 'assets/ilustracoes/iterativo_incremental.png',
    tags: [],
  ),
];