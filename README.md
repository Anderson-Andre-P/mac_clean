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
  <img alt="Repository size" src="https://img.shields.io/github/repo-size/Anderson-Andre-P/mac_clean?style=for-the-badge&label=Repo%20Size:&labelColor=1d4fc4&color=1d4fc4">
</p>

<p align="center">
  <img alt="Upload date" src="https://img.shields.io/badge/mac_clean-02.12.26-1d4fc4?style=for-the-badge&labelColor=1d4fc4">
  <img alt="GitHub last commit" src="https://img.shields.io/github/last-commit/Anderson-Andre-P/mac_clean?style=for-the-badge&label=last%20commit:&labelColor=1d4fc4&color=1d4fc4">
  <img alt="License" src="https://img.shields.io/badge/license-MIT-1d4fc4?style=for-the-badge&labelColor=1d4fc4&color=1d4fc4">
  <a href="https://github.com/Anderson-Andre-P/mac_clean/actions/workflows/ci.yml">
    <img alt="CI" src="https://img.shields.io/github/actions/workflow/status/Anderson-Andre-P/mac_clean/ci.yml?branch=main&style=for-the-badge&label=CI&labelColor=1d4fc4">
  </a>
</p>

<p align="center">
  <a href="#about">About</a> &#xa0; | &#xa0;
  <a href="#technologies">Technologies</a> &#xa0; | &#xa0;
  <a href="#how-to-contribute">How to Contribute</a> &#xa0; | &#xa0;
  <a href="#executing-project">Executing Project</a> &#xa0; | &#xa0;
  <a href="#license">License</a> &#xa0; | &#xa0;
  <a href="https://github.com/Anderson-Andre-P" target="_blank">Author</a>
</p>

<p align="center"><b>English</b> &#xa0; | &#xa0; <a href="README-pt-BR.md">Português (Brasil)</a></p>

## Demo

![Home](docs/screenshots/home.png)

| Review before cleaning | Space map |
| --- | --- |
| ![Review](docs/screenshots/review.png) | ![Space map](docs/screenshots/map.png) |

| Large files | Projects and builds |
| --- | --- |
| ![Large files](docs/screenshots/files.png) | ![Projects](docs/screenshots/projects.png) |

| Dark theme |
| --- |
| ![Dark theme](docs/screenshots/home-dark.png) |

The screenshots use demo data.

## About

A Mac fills up quietly: app caches, builds of old projects, emulators,
installers that were used once. Most cleaners hide what they remove, or charge
for it. Mac Clean was made to do the opposite: it shows exactly what takes up
space and how safe each item is to remove, and lets you decide.

It is free, open source and runs entirely on your Mac: no account, no
administrator password, no telemetry and no network access.

#### How it works

1. **Scan.** The app looks for what can be recovered. Nothing is removed in this step.
2. **Review.** Every item shows its path, size and risk. Only the safe ones come selected.
3. **Clean.** The app checks each path again and moves it to the Trash, where you can restore it.

| Risk | What it means | Behavior |
| --- | --- | --- |
| Safe | The system or the app creates it again | Comes selected in Cleanup |
| Review | It depends on you | Never comes selected |
| Blocked | Personal or protected data | Cannot be selected |

#### Functionalities Implemented

| Section | What it does |
| --- | --- |
| **Cleanup** | App caches, browser caches and logs: all at once, by category or one by one. Passwords, cookies and history stay |
| **Applications** | Clears only the cache of an app, or uninstalls it showing every file first |
| **Files** | Large files, exact duplicates (one copy always stays), installers and old downloads, with Quick Look |
| **Space map** | The biggest folders first, hidden ones included, with search. Read-only |
| **Dev Mode** | Tool caches, builds and dependencies of projects, APKs and AABs |
| **Emulators** | Android: delete, reset to factory state or clear only the cache, without Android Studio. iOS: delete simulators |
| **Settings** | Light and dark themes, Portuguese and English, limits and protected folders |

Dev Mode, which includes the emulators, is off by default.

#### Safety

- Everything goes to the **Trash**. The only exception are iOS simulators, deleted for good by Apple's tool, one at a time and with confirmation.
- Builds, large files and emulators are removed one by one, never in a batch.
- Source control, the lock files of your projects and signing keys are never removed.
- A folder called `build` is only a candidate beside a project file, and never if Git tracks it.
- Only your home folder and the apps you installed can be touched; symbolic links are not followed.
- The app never removes itself, nor anything inside the folders you protect.

Every removal goes through these layers:

```mermaid
flowchart LR
  A[Your choice] --> B[PathGuard: allowed path?] --> C[SafeTrash: checks the disk again] --> D[Swift: checks the location again] --> E[Trash]
```

#### Main Achievements

- [x] Clean Architecture by feature, with the layers checked by scripts
- [x] Removal protections proven by tests that use only temporary folders
- [x] Continuous integration and `.dmg` published by tag
- [ ] First public release

## Technologies

The project was developed using the following technologies and tools:

### Desktop

- [Flutter](https://flutter.dev/)
- [Dart](https://dart.dev/)
- [Swift](https://www.swift.org/)

### Architecture

Feature-first Clean Architecture: the domain is pure Dart, the interface is
Flutter, and Swift is used only for what Dart cannot do.

- [Bloc](https://bloclibrary.dev/)
- [GetIt](https://pub.dev/packages/get_it)
- [go_router](https://pub.dev/packages/go_router)
- [Equatable](https://pub.dev/packages/equatable)

### Test

- [flutter_test](https://docs.flutter.dev/testing)
- [bloc_test](https://pub.dev/packages/bloc_test)
- [mocktail](https://pub.dev/packages/mocktail)

### CI/CD

- [GitHub Actions](https://docs.github.com/actions)

## How to Contribute

If you want to contribute to the project, you can follow these steps:

#### Step 1

Fork this repository and clone it to your local machine using the code below.

```bash
git clone https://github.com/Anderson-Andre-P/mac_clean.git
```

#### Step 2

Create a new branch with a descriptive name for your contribution.

```bash
git checkout -b my-feature
```

#### Step 3

Implement your modifications or additions. The rules of the code are in
[CLAUDE.md](CLAUDE.md); the cleanup rules, in
[cleanup_rules.json](assets/rules/cleanup_rules.json).

#### Step 4

Perform the necessary tests to ensure that your changes work properly.

```bash
bash scripts/analyze.sh
bash scripts/test.sh
```

#### Step 5

Commit your changes and push them to your repository. Messages are in
Portuguese, in the format `tipo(escopo): mensagem`. See [CONTRIBUTING](CONTRIBUTING.md) for the details.

```bash
git config core.hooksPath .githooks
git commit -m "feat(apps): adiciona minha funcionalidade"
```

#### Step 6

Open a pull request against this repository, describing your changes and providing additional information if needed.

After your pull request is merged, you can delete your feature branch.

## Executing Project

### Installing

Download the `.dmg` from [Releases](https://github.com/Anderson-Andre-P/mac_clean/releases) and drag
Mac Clean to Applications. It needs macOS 12 or later, on Apple Silicon or Intel.

The app is not notarized by Apple. The first time, macOS blocks it: open
**System Settings > Privacy & Security > Open Anyway**, or run:

```bash
xattr -dr com.apple.quarantine "/Applications/Mac Clean.app"
```

### Developing

Before running, you need [Git](https://git-scm.com),
[Flutter](https://flutter.dev/) (the version in [.flutter-version](.flutter-version)),
[Xcode](https://developer.apple.com/xcode/) and Python 3.9+ installed.

```bash
# Cloning the repository
$ git clone https://github.com/Anderson-Andre-P/mac_clean.git

# Accessing the project directory
$ cd mac_clean

# Installing the dependencies
$ flutter pub get

# Running the project
$ bash scripts/run.sh

# Building the app and the .dmg
$ bash scripts/build.sh
$ bash scripts/dmg.sh
```

### Publishing a version

Update `version` in `pubspec.yaml` and push the matching tag. GitHub Actions
runs every check, builds the universal app and publishes the `.dmg` with its
SHA-256. Every pull request also leaves a test `.dmg` on its GitHub Actions run.

```bash
git tag v0.1.0
git push origin v0.1.0
```

## Contact

If you have any questions or suggestions about the project, open an
[issue](https://github.com/Anderson-Andre-P/mac_clean/issues) or get in touch. Thank you for your
interest and support for the project!

- [LinkedIn](https://www.linkedin.com/in/anderson-andre-pereira/)

## License

This project is licensed under the MIT License. Be sure to read the
[LICENSE](LICENSE.md) file for more details. The Inter font is under the
[SIL Open Font License](assets/fonts/OFL.txt).

<a href="#top">Back to top</a>
