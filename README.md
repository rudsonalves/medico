# Medico

A Flutter companion app for **Medico**, the board game designed by Stefan Feld. The project aims to build a bot that follows the game, accepts player choices, and presents actions to carry out on the physical board.

## Project status

The app is currently in the architecture and bot rules design stage. Its opening animation grows the game's medallion on a dark background, fades in the illustrated landscape, and lowers a smoked glass layer before showing the app. The interface uses the game's color palette and the UnifrakturCook and Source Sans 3 fonts; the game interface and rules have not been implemented yet.

The [architecture document](docs/ARCHITECTURE.md) outlines the initial structure and planned responsibilities. The [game rulebook](docs/manual/medico_rulebook_347449.pdf) is the reference for official rules. Any additional bot behavior will be specified separately before implementation.

## Current structure

```text
assets/        Directories for game images and other assets
docs/          Architecture and rulebook
lib/           Flutter source code
test/          Tests
```

## Development

Flutter is required. From the project root:

```sh
flutter pub get
flutter run
```

To check the code:

```sh
flutter analyze
flutter test
```

## Third-party materials

Medico, its rulebook, and its artwork belong to their respective rights holders. Including the rulebook in this repository does not change the rights to that material.
