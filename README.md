# CicloDev

Aplicativo mobile em **Flutter** desenvolvido para apoiar a escolha de modelos de processo e ciclo de vida de desenvolvimento de software com base nas características do projeto e na análise de uma API externa.

## Sobre a aplicação

O **CicloDev** combina um questionário estruturado em **6 critérios** (estabilidade dos requisitos, risco do projeto, tamanho do projeto, experiência da equipe, envolvimento do cliente e exigências contratuais) com o envio dos dados para um serviço backend via requisição HTTP `POST`.

A partir da resposta da API, a aplicação apresenta no chat:
- O **modelo recomendado**;
- O **nível de confiança** da análise;
- A **justificativa** detalhada;
- Os **pontos de atenção** para o projeto;
- Os **modelos descartados** e os motivos.

Além do fluxo de recomendação no chat, o aplicativo também conta com telas de apoio para navegação e consulta dos modelos de ciclo de vida (`HomePage`, `ModelosPage` e `ChatPage`), utilizando o tema escuro em **Material 3**.

---

## Como usar

### Pré-requisitos
- [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado e configurado;
- Conexão com a internet para comunicação com a API de análise.

### Executando o projeto

1. **Instale as dependências** (certifique-se de que o pacote `http` está no `pubspec.yaml`):
   ```bash
   flutter pub get

# Fluxo de uso no app

1. Abra a aba/tela de Chat (Assistente CicloDev). Responda às 6 perguntas do questionário de critérios do projeto. Toque em 'Calcular/Enviar Respostas' e aguarde o retorno da API (configurado com timeout de até 120 segundos).

2. Depois confira o resultado exibido no chat e, se desejar avaliar outro cenário, toque em Fazer outra análise na barra inferior.

# Equipe e responsabilidades
- Ítalo: Criação e desenvolvimento do aplicativo em Flutter.

- Gabriel Coelho: Criação e implementação da API de análise e recomendação.

- Thiago e Flávio: Organização e estruturação do questionário e dos critérios.

- Edcarlos e João Matheus: Levantamento e organização das informações sobre os modelos de ciclo de vida de software.