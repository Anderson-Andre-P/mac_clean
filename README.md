# Mac Clean

Limpador de disco gratuito e open source para macOS. Mostra o que ocupa espaço
e move para a Lixeira só o que pode ser recuperado. Não exige conta nem senha de
administrador, e não tem telemetria.

## O que faz

- **Limpeza:** caches de apps e navegadores e logs, todos juntos, por categoria
  ou um a um.
- **Aplicativos:** limpa só o cache de um app ou o desinstala, mostrando cada
  arquivo antes.
- **Arquivos:** grandes, duplicados e instaladores, um a um.
- **Mapa de espaço:** mostra o que ocupa sua pasta, sem remover nada.
- **Modo Dev** (desligado por padrão): caches de ferramentas, builds e
  dependências de projetos, APKs/AABs e emuladores Android.
- **Pastas protegidas:** o app nunca remove nada delas.

## Segurança

- Tudo vai para a **Lixeira**. A única exceção são os simuladores iOS, apagados
  definitivamente pela ferramenta da Apple, um por vez e com confirmação.
- Código-fonte com `.git`, arquivos de lock e chaves de assinatura são bloqueados.
- Só a pasta do usuário e apps que ele instalou podem ser tocados; links
  simbólicos não são seguidos.
- Toda remoção passa por `lib/core/system/safe_trash.dart`, que confere tudo de
  novo na hora de mover. A ponte Swift repete a checagem de local.
- As regras de limpeza ficam em `assets/rules/cleanup_rules.json`.

## Requisitos

- macOS 12 ou superior
- Para compilar: Flutter 3.47+ (stable), Xcode e Python 3.9+ (scripts)

## Desenvolvimento

```bash
flutter pub get
git config core.hooksPath .githooks   # valida as mensagens de commit
bash scripts/run.sh                   # abre o app
bash scripts/analyze.sh               # formatação + análise
bash scripts/test.sh                  # testes + resumo por feature
bash scripts/build.sh                 # app de release
```

## Estrutura

```
lib/
  app/               App, janela e rotas
  core/
    system/          ponte nativa, leitura do disco e Lixeira
    theme/ widgets/  design system (claro e escuro)
    utils/           trava de caminhos e formatação
    di/ error/ ...   base compartilhada
  features/
    cleanup/         escanear, revisar e limpar
    apps/            aplicativos instalados
    inventory/       projetos, APKs, emuladores e arquivos, um a um
    space_map/       mapa de espaço (só leitura)
    welcome/         primeira abertura
    home/            barra lateral
    settings/        configurações
macos/Runner/        janela e ponte Swift
```

O `CLAUDE.md` traz as regras do código e o `AGENTS.md`, um resumo para outras
ferramentas de IA.

## Abrindo pela primeira vez

O app não é notarizado pela Apple. Se o macOS bloquear, abra **Ajustes >
Privacidade e Segurança > Abrir mesmo assim**.

## Licenças

A fonte Inter está sob a SIL Open Font License (`assets/fonts/OFL.txt`).
