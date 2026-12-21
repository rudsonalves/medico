# Changelog

## 2026/12/21 - start/base-02

Replaced the Flutter starter counter with a Medico theme preview that follows the system’s light or dark mode. Added board-game artwork and documented the proposed bot rules and the match state the companion app would need to track.

1. **`lib/main.dart` and `lib/app/`**

   * Replaced the starter app and counter with `MedicoApp`, which displays the Medico title in the app bar and in the center of the preview.
   * Added standard, medium-contrast, and high-contrast Material 3 color schemes for light and dark modes. The preview uses the standard schemes and follows the system appearance.
   * Added a typography helper that applies Source Sans 3 to body text and labels and UnifrakturCook to headings and display text.

2. **`pubspec.yaml` and `pubspec.lock`**

   * Added `google_fonts` as a direct dependency and recorded version 9.0.0 and its transitive dependencies in the lockfile.

3. **`assets/`**

   * Added seven city images, seven individual instrument images, a letter image, and open and closed artwork for market stalls and recipe books.
   * Added `instruments.png`, `letters.png`, `tolkens.png`, and the `material-theme.zip` archive.

4. **`docs/BOT_RULES.md`**

   * Drafted supported match configurations, bot setup, and round counts. Defined weighted destination selection, including how the current delivery letter affects the choice.
   * Specified how to filter eligible main actions and normalize their weights for each choice. Documented secondary actions, including remedy sales, recipe book progression, and letter delivery.
   * Defined end-of-round prestige disputes, including clockwise city order, tie-breaking by marker position, and the winner’s additional main action and prestige cost. Specified that a Medicus win places a knowledge marker at the city’s market stall.
   * Listed the state tracked for each bot and the seven Rods of Asclepius thresholds. Specified one request per condition per bot, with players checking physical availability and taking gold before silver. Excluded bots from final victory-point scoring and recorded open rules decisions.

5. **`docs/ARCHITECTURE.md`**

   * Linked the bot rules draft, replaced the planned neutral-barber module with a per-bot model, and added a planned module for Rod eligibility and duplicate request prevention.
   * Expanded the planned round flow to resolve prestige disputes in order. Defined the digital state needed for bot decisions, disputes, and Rod requests, with players managing the remaining components and checking Rod availability on the physical board.

6. **`test/widget_test.dart`**

   * Replaced the counter smoke test with a widget test that checks both Medico title instances and the configured primary colors for the light and dark themes.

7. **`README.md`, `CHANGELOG.md`, and `.gitignore`**

   * Updated the project status to describe the theme preview and identify the game interface and rules as still in design.
   * Initialized `CHANGELOG.md` with the `start/base-01` entry and added `.commit/` to the Git ignore list.

### Conclusion

Medico now opens with a branded preview. The bot rules draft and architecture define how the companion app would track match decisions while players manage the physical board.
## 2026/12/21 - start/base-01

Replaced the default Flutter counter screen with a Medico theme preview using the game’s color palette and typography. Added artwork files and documented the proposed bot rules and the match state needed to support them.

1. **`lib/main.dart` and `lib/app/`**

   * Replaced the starter app and counter with `MedicoApp`, which opens a preview featuring the Medico title in the app bar and body.
   * Added Material 3 light and dark palettes with standard, medium-contrast, and high-contrast variants. The preview uses the standard palettes and follows the system’s light or dark mode.
   * Added a typography helper that applies Source Sans 3 to body text and labels and UnifrakturCook to headings and display text.

2. **`pubspec.yaml` and `pubspec.lock`**

   * Added `google_fonts` as a direct dependency and recorded version 9.0.0 and its transitive dependencies in the lockfile.

3. **`assets/`**

   * Added seven city images, seven individual instrument images, a letter image, and images of market stalls and recipe books in their open and closed states.
   * Added `instruments.png`, `letters.png`, `tolkens.png`, and the `material-theme.zip` archive.

4. **`docs/BOT_RULES.md`**

   * Drafted match configurations, bot setup, round counts, weighted destination selection, and rules for resource use, prestige, and final scoring.
   * Specified weighted selection among eligible main actions and documented secondary actions, including remedy sales, recipe book progression, and letter delivery.
   * Defined the order of end-of-round prestige disputes, tie-breaking by marker position, the winner’s additional action and prestige cost, and knowledge marker placement when the Medicus wins.
   * Documented the state tracked for each bot, the seven Rods of Asclepius thresholds, and the procedure for requesting each Rod once per bot and checking availability on the physical board. Recorded open decisions for further refinement.

5. **`docs/ARCHITECTURE.md`**

   * Linked the bot rules draft, replaced the planned neutral-barber module with a per-bot model, and added a planned module for Rod eligibility and duplicate request prevention.
   * Expanded the planned round flow to cover ordered prestige disputes and clarified which match state the app tracks and which components players manage on the physical board.

6. **`README.md` and `CHANGELOG.md`**

   * Updated the project status to describe the theme preview and initialized `CHANGELOG.md`.

7. **`test/widget_test.dart`**

   * Replaced the counter smoke test with a widget test that checks both Medico titles and the primary colors configured for the light and dark themes.

### Conclusion

Medico now opens with a branded preview. The game interface and bot behavior remain at the design stage, with the draft specifying how the app will track decisions and disputes while players manage physical components.
