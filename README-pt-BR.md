<!---
Titulo: Mac Clean
Nome do repositório: mac_clean
Data do upload: 02.12.26
Cor do badge: 1d4fc4
-->

<h1 align="center" id="top">Mac Clean</h1>

<p align="center">
  <a href="https://github.com/Anderson-Andre-P/mac_clean">
    <img alt="Made by Anderson André" src="https://img.shields.io/badge/-Github-1d4fc4?style=for-the-badge&logo=Github&logoColor=white&link=https://github.com/Anderson-Andre-P" />
  </a>
  <a href="https://www.linkedin.com/in/anderson-andre-pereira/">
    <img alt="Anderson André" src="https://img.shields.io/badge/-Anderson%20André-1d4fc4?style=for-the-badge&logo=Linkedin&logoColor=white" />
  </a>
  <img alt="Tamanho do repositório" src="https://img.shields.io/github/repo-size/Anderson-Andre-P/mac_clean?style=for-the-badge&label=Repo%20Size:&labelColor=1d4fc4&color=1d4fc4">
</p>

<p align="center">
  <img alt="Data do upload" src="https://img.shields.io/badge/mac_clean-02.12.26-1d4fc4?style=for-the-badge&labelColor=1d4fc4">
  <img alt="Último commit" src="https://img.shields.io/github/last-commit/Anderson-Andre-P/mac_clean?style=for-the-badge&label=last%20commit:&labelColor=1d4fc4&color=1d4fc4">
  <img alt="Licença" src="https://img.shields.io/badge/license-MIT-1d4fc4?style=for-the-badge&labelColor=1d4fc4&color=1d4fc4">
  <a href="https://github.com/Anderson-Andre-P/mac_clean/actions/workflows/ci.yml">
    <img alt="CI" src="https://img.shields.io/github/actions/workflow/status/Anderson-Andre-P/mac_clean/ci.yml?branch=main&style=for-the-badge&label=CI&labelColor=1d4fc4">
  </a>
</p>

<p align="center">
  <a href="#sobre">Sobre</a> &#xa0; | &#xa0;
  <a href="#tecnologias">Tecnologias</a> &#xa0; | &#xa0;
  <a href="#como-contribuir">Como Contribuir</a> &#xa0; | &#xa0;
  <a href="#executando-o-projeto">Executando o Projeto</a> &#xa0; | &#xa0;
  <a href="#licença">Licença</a> &#xa0; | &#xa0;
  <a href="https://github.com/Anderson-Andre-P" target="_blank">Autor</a>
</p>

<p align="center"><a href="README.md">English</a> &#xa0; | &#xa0; <b>Português (Brasil)</b></p>

## Demonstração

![Início](docs/screenshots/home.png)

| Revisão antes de limpar | Mapa de espaço |
| --- | --- |
| ![Revisão](docs/screenshots/review.png) | ![Mapa de espaço](docs/screenshots/map.png) |

| Arquivos grandes | Projetos e builds |
| --- | --- |
| ![Arquivos grandes](docs/screenshots/files.png) | ![Projetos](docs/screenshots/projects.png) |

| Tema escuro |
| --- |
| ![Tema escuro](docs/screenshots/home-dark.png) |

As capturas de tela usam dados de demonstração.

## Sobre

Um Mac enche em silêncio: caches de apps, builds de projetos antigos,
emuladores, instaladores usados uma única vez. A maioria dos limpadores esconde
o que remove, ou cobra por isso. O Mac Clean foi feito para fazer o contrário:
ele mostra exatamente o que ocupa espaço e o quão seguro é remover cada item, e
deixa a decisão com você.

É gratuito, de código aberto e roda inteiramente no seu Mac: sem conta, sem
senha de administrador, sem telemetria e sem acesso à rede.

#### Como funciona

1. **Analisar.** O app procura o que pode ser recuperado. Nada é removido nesta etapa.
2. **Revisar.** Cada item mostra o caminho, o tamanho e o risco. Só os seguros vêm selecionados.
3. **Limpar.** O app confere cada caminho de novo e o move para a Lixeira, de onde você pode restaurá-lo.

| Risco | O que significa | Comportamento |
| --- | --- | --- |
| Seguro | O sistema ou o app cria de novo | Vem selecionado na Limpeza |
| Revisar | Depende de você | Nunca vem selecionado |
| Bloqueado | Dados pessoais ou protegidos | Não pode ser selecionado |

#### Funcionalidades Implementadas

| Seção | O que faz |
| --- | --- |
| **Limpeza** | Caches de apps, caches de navegadores e logs: tudo de uma vez, por categoria ou um a um. Senhas, cookies e histórico ficam |
| **Aplicativos** | Limpa só o cache de um app, ou o desinstala mostrando antes cada arquivo |
| **Arquivos** | Arquivos grandes, duplicatas exatas (uma cópia sempre fica), instaladores e downloads antigos, com Quick Look |
| **Mapa de espaço** | As maiores pastas primeiro, incluindo as ocultas, com busca. Somente leitura |
| **Modo Dev** | Caches de ferramentas, builds e dependências de projetos, APKs e AABs |
| **Emuladores** | Android: apagar, restaurar ao estado de fábrica ou limpar só o cache, sem o Android Studio. iOS: apagar simuladores |
| **Configurações** | Temas claro e escuro, português e inglês, limites e pastas protegidas |

O Modo Dev, que inclui os emuladores, vem desligado por padrão.

#### Segurança

- Tudo vai para a **Lixeira**. A única exceção são os simuladores iOS, apagados de vez pela ferramenta da Apple, um por vez e com confirmação.
- Builds, arquivos grandes e emuladores são removidos um a um, nunca em lote.
- Controle de versão, os arquivos de lock dos seus projetos e as chaves de assinatura nunca são removidos.
- Uma pasta chamada `build` só é candidata ao lado de um arquivo de projeto, e nunca se o Git a rastreia.
- Só a sua pasta pessoal e os apps que você instalou podem ser tocados; links simbólicos não são seguidos.
- O app nunca remove a si mesmo, nem nada dentro das pastas que você protege.

Toda remoção passa por estas camadas:

```mermaid
flowchart LR
  A[Sua escolha] --> B[PathGuard: caminho permitido?] --> C[SafeTrash: confere o disco de novo] --> D[Swift: confere o local de novo] --> E[Lixeira]
```

#### Principais Conquistas

- [x] Clean Architecture por feature, com as camadas verificadas por scripts
- [x] Proteções de remoção comprovadas por testes que usam apenas pastas temporárias
- [x] Integração contínua e `.dmg` publicado por tag
- [ ] Primeira versão pública

## Tecnologias

O projeto foi desenvolvido com as seguintes tecnologias e ferramentas:

### Desktop

- [Flutter](https://flutter.dev/)
- [Dart](https://dart.dev/)
- [Swift](https://www.swift.org/)

### Arquitetura

Clean Architecture por feature: o domínio é Dart puro, a interface é Flutter,
e o Swift é usado só para o que o Dart não consegue fazer.

- [Bloc](https://bloclibrary.dev/)
- [GetIt](https://pub.dev/packages/get_it)
- [go_router](https://pub.dev/packages/go_router)
- [Equatable](https://pub.dev/packages/equatable)

### Testes

- [flutter_test](https://docs.flutter.dev/testing)
- [bloc_test](https://pub.dev/packages/bloc_test)
- [mocktail](https://pub.dev/packages/mocktail)

### CI/CD

- [GitHub Actions](https://docs.github.com/actions)

## Como Contribuir

Se você quiser contribuir com o projeto, pode seguir estes passos:

#### Passo 1

Faça um fork deste repositório e clone-o na sua máquina com o comando abaixo.

```bash
git clone https://github.com/Anderson-Andre-P/mac_clean.git
```

#### Passo 2

Crie uma nova branch com um nome descritivo para a sua contribuição.

```bash
git checkout -b minha-feature
```

#### Passo 3

Implemente suas modificações ou adições. As regras do código estão em
[CLAUDE.md](CLAUDE.md); as regras de limpeza, em
[cleanup_rules.json](assets/rules/cleanup_rules.json).

#### Passo 4

Rode os testes necessários para garantir que suas mudanças funcionam corretamente.

```bash
bash scripts/analyze.sh
bash scripts/test.sh
```

#### Passo 5

Faça o commit das mudanças e envie para o seu repositório. As mensagens são em
português, no formato `tipo(escopo): mensagem`. Veja o [CONTRIBUTING](CONTRIBUTING.md) para os detalhes.

```bash
git config core.hooksPath .githooks
git commit -m "feat(apps): adiciona minha funcionalidade"
```

#### Passo 6

Abra um pull request para este repositório, descrevendo suas mudanças e trazendo informações adicionais se necessário.

Depois que o seu pull request for aceito, você pode apagar a sua branch.

## Executando o Projeto

### Instalando

Baixe o `.dmg` em [Releases](https://github.com/Anderson-Andre-P/mac_clean/releases) e arraste
o Mac Clean para Aplicativos. Ele precisa do macOS 12 ou mais recente, em Apple Silicon ou Intel.

O app não é notarizado pela Apple. Na primeira vez, o macOS o bloqueia: abra
**Ajustes do Sistema > Privacidade e Segurança > Abrir Mesmo Assim**, ou rode:

```bash
xattr -dr com.apple.quarantine "/Applications/Mac Clean.app"
```

### Desenvolvendo

Antes de rodar, você precisa ter instalados o [Git](https://git-scm.com),
o [Flutter](https://flutter.dev/) (a versão em [.flutter-version](.flutter-version)),
o [Xcode](https://developer.apple.com/xcode/) e o Python 3.9+.

```bash
# Clonando o repositório
$ git clone https://github.com/Anderson-Andre-P/mac_clean.git

# Entrando na pasta do projeto
$ cd mac_clean

# Instalando as dependências
$ flutter pub get

# Rodando o projeto
$ bash scripts/run.sh

# Gerando o app e o .dmg
$ bash scripts/build.sh
$ bash scripts/dmg.sh
```

### Publicando uma versão

Atualize `version` no `pubspec.yaml` e envie a tag correspondente. O GitHub
Actions roda todas as verificações, gera o app universal e publica o `.dmg` com
o seu SHA-256. Cada pull request também deixa um `.dmg` de teste na sua
execução do GitHub Actions.

```bash
git tag v0.1.0
git push origin v0.1.0
```

## Contato

Se você tiver dúvidas ou sugestões sobre o projeto, abra uma
[issue](https://github.com/Anderson-Andre-P/mac_clean/issues) ou entre em contato. Obrigado pelo
interesse e pelo apoio ao projeto!

- [LinkedIn](https://www.linkedin.com/in/anderson-andre-pereira/)

## Licença

Este projeto está sob a licença MIT. Leia o arquivo [LICENSE](LICENSE.md) para
mais detalhes. A fonte Inter está sob a
[SIL Open Font License](assets/fonts/OFL.txt).

<a href="#top">Voltar ao topo</a>
