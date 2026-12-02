# Contribuindo

A arquitetura e as regras do código estão no [CLAUDE.md](CLAUDE.md).

## Antes de abrir um PR

```bash
flutter pub get
git config core.hooksPath .githooks
bash scripts/analyze.sh
bash scripts/test.sh
```

## Segurança

Remover arquivos é o risco deste app. Uma mudança não pode enfraquecer as
proteções: tudo passa pelo `SafeTrash`, com testes que usam só pastas
temporárias e Lixeira falsa, nunca o disco real.

## Adicionar uma regra de limpeza

As regras ficam em
[`assets/rules/cleanup_rules.json`](assets/rules/cleanup_rules.json). Cada uma tem:

| Campo | O que é |
| --- | --- |
| `id` | Nome único |
| `category` | `appCaches`, `browserCaches`, `logs` ou `devCaches` |
| `risk` | `green` se o app recria sozinho; `amber` se depende de quem usa; `red` para bloquear |
| `reasons` | Motivo em `pt` e `en`, em linguagem simples |
| `paths` | Pastas dentro de `~`; `*` vale por um nível |
| `closeApps`, `closeProcesses` | O que precisa estar fechado (opcional) |

Na dúvida sobre o risco, use `amber`: itens âmbar nunca vêm marcados.

## Textos

Todo texto novo vai para os dois arquivos em `lib/core/l10n/arb/`.

## Commits

`tipo(escopo): mensagem curta`, em português, no imperativo, um por mudança
lógica. Exemplo: `feat(apps): adiciona busca por nome`.

## Issues e pull requests

Os comandos abaixo abrem o formulário do GitHub já preenchido:

```bash
bash scripts/github.sh issue bug "título"       # ou feature, rule
bash scripts/github.sh pr <branch-de-destino>
```

## Builds e versões

- Cada PR gera um `.dmg` de teste, na página da execução do GitHub Actions.
- Uma tag `vX.Y.Z`, igual à versão do `pubspec.yaml`, publica o `.dmg` em Releases.
