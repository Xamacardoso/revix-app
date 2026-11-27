# Handoff do projeto

## Estado revisado

- Revisão registrada em 2026-11-27. Branch `main`, cujo commit-base é `a2489c3` (`fix (vehicle-details): preserva os detalhes e permite editar cards de manutenção`).
- Aplicativo Flutter/Dart com SQLite local e separação de domínio, repositório e apresentação para veículos e manutenções. Banco na versão 3, migrações incrementais, `mock_user_default`, histórico preservado ao arquivar e transação conjunta quando uma manutenção atualiza o odômetro.
- Há alterações locais do trabalho de onboarding Linux e da refatoração de formulários. A refatoração foi interrompida a pedido do usuário antes de completar a suíte focada; código e testes adicionados foram mantidos para continuidade.
- O usuário solicitou commit local incluindo este handoff. Não foi feito push.

## OpenSpec e trabalho pendente

Existem oito changes em `openspec/changes/`, incluindo `enable-linux-desktop-development` e `vehicle-entry-action-modals`; nenhum foi arquivado. O change de formulários tem tarefas abertas porque a implementação e a suíte focada foram interrompidas. `setup-vehicle-management` ainda aguarda validação offline em Android/iOS. `openspec/specs/` contém apenas `.gitkeep`, sem especificações consolidadas. Não arquive changes sem solicitação explícita.

## Validação neste ambiente

- SDK disponível: Flutter 3.50.1 e Dart 3.14.0; o requisito do projeto é Dart `^3.9.2`.
- Preparação feita em 2026-11-27: runner Linux criado com Flutter, `flutter pub get` concluiu e `flutter build linux --debug` gerou `build/linux/x64/debug/bundle/revix`.
- O host desta sessão é Ubuntu 26.04.1. `flutter run -d linux` iniciou o app; hot reload foi confirmado. O serviço Dart VM/DevTools ficou disponível durante a sessão.
- O primeiro acesso criou o banco local em `/home/xama-ssp/.local/share/com.example.revix/revix/revix.db`. Linux e Windows usam SQLite FFI; Android/iOS continuam usando `sqflite`.
- O Flutter lista um AVD Android (`Medium_Phone_API_37.0`), mas iniciá-lo não o tornou disponível em `flutter devices`. `flutter doctor -v` aponta `cmdline-tools` ausente e licenças Android não aceitas; Chrome também não está instalado. O único dispositivo detectado continua sendo Linux desktop.
- `flutter analyze` encontrou 14 informações `deprecated_member_use` sobre `package:flutter/material.dart`, distribuídas entre arquivos de app e teste. O comando encadeado não prosseguiu para os testes depois da análise.
- `flutter test --no-pub` executou 39 testes: 34 passaram e 5 falharam em `vehicle_dashboard_test.dart`. Os testes falhos esperam a interface antiga — textos “Visão rápida”, “Listagem rápida”, “Todos os veículos”, `ListTile` e a quilometragem repetida. A implementação atual usa o título “Sua garagem” e cards de veículo, conforme as mudanças de interface documentadas. Atualizar os testes para os critérios vigentes é uma pendência de manutenção da suíte.
- Na refatoração, o desenvolvedor confirmou testes isolados passando para modais mobile, desktop e edição de veículo. Não há resultado confirmado para o conjunto focado completo. A revisão independente não encontrou bloqueios, mas observou que `adaptive_entry_modal.dart` pode calcular altura negativa em janela desktop extremamente baixa com teclado aberto; limitar a altura mínima é a próxima correção recomendada.
- Os formulários de veículo e manutenção foram convertidos para modais adaptativos; os campos de km usam agrupamento brasileiro e convertem de volta para inteiro. Fabricação e ano-modelo rejeitam valores acima do ano atual. O fluxo de confirmação/transação do odômetro foi preservado.
- O lockfile contém atualizações transitivas e suporte a assets nativos gerados pela resolução do Flutter 3.50.1 para o alvo Linux.
- O CLI `openspec` não está instalado/disponível nesta sessão, então não foi possível validar os changes com ele.

O README registra resultados de validações anteriores; eles não substituem os resultados desta revisão nem a validação pendente de Android/iOS.

Para iniciar a sessão de desenvolvimento Linux:

```sh
flutter pub get
flutter run -d linux
```

No terminal do Flutter, use `r` para hot reload, `R` para hot restart e `q` para encerrar. Para gerar um bundle, use `flutter build linux`. Revise as expectativas de `test/features/vehicle_management/vehicle_dashboard_test.dart` para alinhá-las com os requisitos atuais antes de usar a suíte como gate. Termine a suíte focada dos modais, limite a altura mínima do diálogo desktop e rode `flutter analyze` e testes pertinentes. Valide os changes OpenSpec quando o CLI estiver disponível. Para Android, ainda faltam `cmdline-tools` e licenças aceitas; iOS exige macOS/Xcode.

## Lacunas e cuidados

- `/home/xama/.codex/RTK.md` não existe nesta sessão. O arquivo `/home/xama-ssp/.codex/RTK.md` existe e instrui prefixar comandos de terminal com `rtk`.
- As especificações normativas detalhadas ainda estão nos changes; `openspec/specs/` não contém specs vigentes consolidadas.
- O change `enable-linux-desktop-development` foi criado e permanece sem arquivamento.
- Arquivos-chave da refatoração: `adaptive_entry_modal.dart`, `entry_form_components.dart`, `brazilian_odometer.dart`, os formulários de veículo/manutenção, os pontos de entrada na garagem/detalhes e seus testes.
