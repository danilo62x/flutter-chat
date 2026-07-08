# Flutter Chat

[Read in English](./README.md)

[![Licença: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE) ![Grátis](https://img.shields.io/badge/price-free-brightgreen)

O Flutter Chat é um template gratuito de app de mensagens feito com Flutter 3.44 e Material 3. São 8 telas: lista de conversas com faixa de ativos agora, filtros e conversas fixadas; thread de chat com bolhas de texto, áudio e localização e status de leitura; perfil do contato; nova mensagem; grupos; histórico de chamadas; galeria de mídia; e configurações. A navegação é um shell de 4 abas mais rotas empilhadas do go_router. Os dados vêm de uma camada de serviço mockada, então o app roda sem backend; as classes de repositório e serviço indicam onde uma API real se encaixa.

## Telas

8 telas. Quatro delas são abas dentro do `HomeShell` (uma `NavigationBar` do Material 3 com badges de não lidas e chamadas perdidas); as demais são rotas empilhadas do go_router:

- Conversas (aba): lista de chats com faixa de ativos agora, filtros, conversas fixadas e badges de não lidas.
- Conversa (`/chat/:id`): thread de mensagens com bolhas de texto, áudio e localização e status de leitura.
- Perfil do contato (`/profile/:id`): detalhes do contato.
- Nova mensagem (`/new`): seletor de contatos para iniciar uma conversa.
- Grupos (aba): lista de grupos.
- Chamadas (aba): histórico de chamadas recebidas, feitas e perdidas.
- Galeria de mídia (`/media`): grade de mídias compartilhadas.
- Configurações (aba): preferências do app.

## Capturas de tela

A pasta `screenshots/` contém 16 PNGs: uma captura clara e uma escura de cada tela, geradas por `test/print_test.dart`. Uma amostra:

![Conversas](screenshots/chat.png)
![Conversa](screenshots/chat-2.png)
![Perfil do contato](screenshots/chat-3.png)
![Nova mensagem](screenshots/chat-4.png)
![Grupos](screenshots/chat-5.png)
![Chamadas](screenshots/chat-6.png)

## Stack

| Pacote | Versão |
| --- | --- |
| Flutter | 3.44 (stable) |
| Dart SDK | `^3.12.2` |
| go_router | `^17.3.0` |
| provider | `^6.1.5+1` |
| http | `^1.6.0` |
| intl | `^0.20.3` |
| cupertino_icons | `^1.0.8` |
| flutter_lints (dev) | `^6.0.0` |

O Material 3 é habilitado via `useMaterial3: true` com esquema de cores baseado em seed.

## Requisitos

- Flutter SDK, canal stable. O template foi construído com Flutter 3.44; o `pubspec.lock` resolve com Flutter 3.38.0 ou mais novo e Dart `>=3.12.2 <4.0.0`.
- Sem backend, chaves de API ou variáveis de ambiente.
- As toolchains de cada plataforma que você for compilar: Android SDK para APKs, Xcode no macOS para iOS, Chrome para web, Visual Studio com o workload de C++ para Windows. O repositório inclui as pastas `android/`, `ios/`, `web/` e `windows/`.

## Como rodar

```bash
flutter pub get
flutter run
```

O `flutter run` usa o dispositivo conectado. Liste os alvos com `flutter devices` e escolha um com `-d`, por exemplo `flutter run -d chrome` para web ou `flutter run -d windows` para desktop.

## Builds

```bash
flutter build apk        # Android
flutter build ipa        # iOS (requer macOS e Xcode)
flutter build web        # saída web em build/web
flutter build windows    # desktop Windows
```

## Testes

`flutter test` executa os testes de widget em `test/widget_test.dart`. O `test/print_test.dart` (com utilitários em `test/golden_utils.dart`) renderiza cada tela nos dois temas e grava os PNGs em `screenshots/`.

## Estrutura do projeto

```
lib/
  main.dart                 # ponto de entrada
  app.dart                  # MaterialApp.router com temas claro e escuro
  core/
    router.dart             # tabela de rotas do go_router (shell + rotas empilhadas)
    theme.dart              # AppTheme: cor seed e temas de componentes
  data/
    models/                 # modelos de API (thread, contato, grupo, chamada, mídia)
    services/               # ChatApiService via http (mockado)
    repositories/           # ChatRepository consumido pelos view models
  domain/
    models/                 # ChatThread, Contact, Group, CallEntry, MediaItem
  ui/
    core/widgets/           # widgets compartilhados
    features/shell/         # HomeShell com a NavigationBar de 4 abas
    features/<feature>/
      views/                # uma tela por feature
      view_models/          # view models ChangeNotifier (MVVM)
```

## Arquitetura e gerenciamento de estado

O código segue arquitetura em camadas (data, domain, ui) com MVVM. Cada tela tem um view model `ChangeNotifier` injetado via `provider`; os view models chamam o `ChatRepository`, que converte os modelos de API da camada de serviço em modelos de domínio. A navegação é declarativa com go_router: `/` renderiza o `HomeShell` com as quatro abas, enquanto conversa, perfil do contato, nova mensagem e galeria de mídia são empilhadas por cima.

## Tema e customização

O tema está centralizado em `lib/core/theme.dart`. As cores derivam de uma única cor seed (`AppTheme.seed`, `0xFF1466D6`); troque essa cor e o `ColorScheme.fromSeed` regenera as paletas clara e escura. O mesmo arquivo define a fonte (Roboto) e os temas de componentes de botões, inputs (campos arredondados e preenchidos, usados pelo compositor de mensagens) e cards. O app segue o brilho do sistema porque o `app.dart` passa `theme` e `darkTheme` ao `MaterialApp.router`.

## Mais templates

Este template faz parte do catálogo em https://template.dev.br, que lista os templates gratuitos e pagos com previews.

## Apoie o projeto

As doações mantêm os templates gratuitos atualizados e compatíveis com as novas versões do Flutter. Se este template foi útil para você, contribua com qualquer valor em https://template.dev.br/doar?template=flutter-chat.

## Licença

MIT, veja [LICENSE](./LICENSE). Copyright 2026 Danilo Quinelato.
