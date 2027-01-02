# Changelog

## 2027/01/02 - app/gaming-07

Add human player registration to setup and a guided final scoring flow for completed games. Player names, barber colors, and scoring progress are saved with the match so players can resume counting, revise answers, and compare their final scores.

1. **`lib/domain/setup` and `lib/ui/pages/setup`**

   * Added the `HumanPlayer` model and placed name and barber color selection above the bot controls. Setup requires a nonblank name and a color for each human player, and prevents color conflicts among humans, app bots, and the neutral barber.
   * Restored saved names and colors when reopening setup, included them in the setup summary, and cleared them when resetting setup.

2. **`lib/domain/scoring`**

   * Added per-player scoring models that calculate category subtotals and totals independently of the UI. The rules cover track points, book and stall multiplication, position-weighted instruments, cumulative apprentice points, owl multipliers for letters, gold and silver Rods, unused favor cards, and one point per pair of remaining coins and remedies.
   * Added the Specialist bonus of five points per instrument type with at least three copies when the Specialist owl is present. Instrument stacks preserve entry order, accept up to seven distinct types, and allow only the first or last stack to be removed at zero copies.
   * Added scoring state for nine question stages, independent player answers, and the completion status.

3. **`lib/data/services/game` and `lib/domain/setup/initial_game_state.dart`**

   * Extended the active game state and bumped the snapshot format to version 11 to persist human identities, scoring inputs, the current stage, and completion status. Earlier snapshots remain readable without the new fields.
   * Added decoding validation for player identities and colors, scoring counts, instrument stacks, and stage bounds.

4. **`lib/app`, `lib/ui/pages/game`, and `lib/ui/pages/splash`**

   * Registered `/scoring` and wired `ScoringViewModel` to the existing active game repository. Replaced the finished-game notice with a **Calculate points** action.
   * Updated startup navigation to reopen scoring when the saved match contains scoring state.

5. **`lib/ui/pages/scoring` and `lib/ui/pages/game/widgets/instrument_dialog.dart`**

   * Added a scoring page that shows every human player at each stage, with independent inputs and calculated subtotals. Shared token counters support bounded inputs and accelerated press-and-hold adjustments that submit once on release. The apprentice token uses the player’s barber color when available.
   * Added a horizontally scrollable instrument bar with quantity indicators and per-stack controls. The shared instrument dialog disables types already present in the bar.
   * Added a horizontally scrollable results grid with vertical player names, category subtotals, and totals. Selecting a player header reopens the question sequence with the saved answers intact.
   * Restricted scoring to finished games and saved changes before updating the displayed state. Added load retry and error feedback for invalid inputs and failed saves.

6. **`assets` and `pubspec.yaml`**

   * Added and registered a coin image for track points and eight category icons used in the scoring questions and results grid.

7. **`docs/ARCHITECTURE.md` and `docs/backlogs`**

   * Added the final scoring backlog and task checklist, documenting registration, scoring rules, controls, results, and acceptance criteria. Removed final scoring support from the architecture document’s open decisions.

8. **`test/final_scoring_test.dart` and `test/setup_page_test.dart`**

   * Added tests for scoring formulas and limits, instrument order and removal, accelerated counters, shared resource entry, snapshot compatibility, scoring resumption and revision, failed saves, and results-grid rendering.
   * Updated setup widget tests to enter human names and colors and check color exclusivity across participants.

### Conclusion

Completed matches now have an in-app scoring workflow for human players. The app can resume an interrupted count or reopen a completed result, with subtotals and totals derived from the saved answers.
## 2026/12/30 - app/gaming-06

Added the Neutral Barber from the rulebook as a match option, with setup instructions, a saved movement deck, and reversible dispute outcomes. Updated app bot scoring so prestige comes from completed actions, and added on-screen cues for adjusting prestige and collecting Rods of Asclepius.

1. **`lib/domain/setup`**

   * Added `NeutralBarberSetup` to store the selected color, starting city, and shuffled seven-city movement deck. Preserved it when updating bot setup or game progress.
   * Added two match configurations with the Neutral Barber. One human can play with one app bot and the Neutral Barber, and two humans can play with the Neutral Barber alone. Both configurations run for eight rounds because the Neutral Barber is excluded from the active participant count.
   * Validated the Neutral Barber’s color against the app bot colors and drew its starting city from the cities left after placing the Medicus and app bots.

2. **`lib/domain/game`**

   * Changed app bots to start at zero prestige and removed the automatic round bonus. Each delivered letter awards one prestige. The second apprentice awards one prestige, and each subsequent apprentice awards two. Training is limited to six apprentices, including the initial placement, with one apprentice per city.
   * Added `BotPrestigePreview` to calculate running totals for completed recipe books, letter deliveries, instrument purchases, and apprentice training. Added training previews for eligible apprentice and prestige Rods. The apprentice Rod counts the initial placement toward the five-apprentice threshold.
   * Added Neutral Barber round and dispute state. The Neutral Barber starts at two prestige, gains two per later round, and moves according to its saved deck. Recording a dispute win deducts one prestige and records a knowledge marker in its city. Reversing the win restores prestige and removes the marker if that win added it.
   * Added a direct transition from the opening instructions to disputes for matches without app bots.

3. **`lib/data/services/game`**

   * Bumped the snapshot format to version 9 and added persistence for the Neutral Barber’s color, starting city, movement deck, prestige, and dispute state.
   * Validated deck contents, participant combinations, colors, and progress for matches with zero app bots. Preserved active progress from version 7 onward and retained support for reopening legacy matches with two humans and two app bots. Version 8 saves without a recognized Neutral Barber color receive an available color.

4. **`lib/ui/pages/setup` and `lib/ui/components`**

   * Updated participant selection, color dialogs, and match summaries for the new configurations. Color selection prevents the Neutral Barber and app bots from sharing a color, and setup skips bot preparation when no app bots are selected.
   * Replaced the setup-only `SetupMedicusSection` with the shared `MedicusPlacement` component and added `NeutralBarberPlacement`. Both setup and the opening round use these components to show where to place the figures, apprentices, and prestige markers.

5. **`lib/ui/pages/game` and `lib/ui/components/prestige_change.dart`**

   * Added round instructions for the Medicus and Neutral Barber. From round two, the Neutral Barber instructions show the destination, remedy placement, when to return a full market stall to the box, apprentice payments, and the updated prestige total.
   * Connected the game view model to the direct dispute transition and to recording or reversing a Neutral Barber win. The dispute screen shows each figure in its current city, including when the Neutral Barber and an app bot share a city.
   * Added a shared prestige indicator for action gains, dispute deductions, and updated totals. Bot turn and dispute screens now show when apprentice training earns a Rod and which physical Rod to collect.

6. **`docs/BOT_RULES.md` and `lib/ui/pages/setup/AGENT.md`**

   * Documented the supported match configurations, round counts, Neutral Barber setup and dispute rules, revised app bot prestige awards, and the apprentice Rod threshold.
   * Removed setup guidance that referred to the deleted `SetupMedicusSection`.

7. **`test/`**

   * Added setup coverage for the Neutral Barber configurations, color conflicts, city draws, deck contents, and the setup flow without app bots.
   * Added persistence coverage for version 7 progress, Neutral Barber color and deck round-tripping, and rejection of invalid colors.
   * Added game-flow and widget coverage for Neutral Barber movement, reversible disputes, shared dispute cities, prestige previews, apprentice limits, and the fifth apprentice qualifying for both Rods when the thresholds are met. Updated existing expectations for the revised scoring and Medicus instructions.

### Conclusion

The app now guides players through Neutral Barber matches from setup through dispute resolution, with saved state preserving where play should resume. App bot turns also show how completed actions affect the physical prestige track and when players should collect a Rod.
## 2026/12/30 - app/gaming-05

Refactored dependency injection for the splash, setup, and game screens so routes resolve ViewModel instances and pages manage their lifecycle. Updated the game screen’s presentation and clarified how players place and move the Medicus on the physical board.

1. **`lib/app/dependencies/`**

   * Added `register_services.dart`, `register_repositories.dart`, and `register_viewmodels.dart`. `AppContainer` now calls these registration functions before committing the injector.
   * Kept the SQLite service, snapshot codec, and active-game repository as singletons, with support for a supplied repository override. Splash, setup, and game ViewModels remain factory registrations.

2. **`lib/app/routing/router.dart`**

   * Updated the splash, setup, and game route builders to resolve ViewModel instances through `AppContainer.get<T>()` and pass them directly to page constructors.

3. **`lib/ui/pages/`**

   * Replaced ViewModel factory parameters with injected instances. When an instance changes, each page detaches its listeners, disposes the previous ViewModel, and attaches listeners to the replacement.
   * On replacement, the splash page reruns initialization and restarts its animation, the setup page resets its presentation state and reloads, and the game page clears pending inputs and loads the active game when needed.
   * Reused the splash artwork and `SmokedGlass` overlay behind the game screen, with transparent scaffolds and app bar. Added an icon to the restart menu item.
   * Added first-round instructions to place the Medicus in the city drawn during setup and set its marker to 2 prestige points. From round two, the instructions tell players to add 2 prestige points and move the Medicus to the next adjacent city clockwise.

4. **`docs/` and `lib/**/AGENT.md`**

   * Updated `ARCHITECTURE.md` and the affected project guides to document the registration files, route-level injection, and page ownership of ViewModel disposal and listener replacement.
   * Updated `BOT_RULES.md` to document first-round Medicus placement and the prestige gain and clockwise movement in later rounds.

5. **`test/`**

   * Updated persistence, setup page, and game widget tests to pass ViewModel instances directly.
   * Added a widget test for first-round Medicus placement and updated the round-two test to verify the revised prestige and movement instructions.

### Conclusion

The splash, setup, and game routes now use a consistent ViewModel injection and lifecycle model. The game screen gives players explicit Medicus instructions for both the opening round and subsequent rounds.
## 2026/12/30 - app/gaming-04

Resolve end-of-round disputes directly on the game screen. The Medicus and bots can record separate wins in the same city, and players can reverse those wins before closing the round. The update covers game rules, saved progress, interface controls, and regression tests.

1. **`lib/domain/game/`**

   * Select a bot’s extra action when its win is recorded, excluding its original main action and treating the dispute as confirmation that another figure is present. Apply actions immediately unless the player must record instrument types.
   * Add `DisputeBotCheckpoint` to capture the bot’s prior state and Rod supply. Reversing a bot win cancels a pending action or restores the bot’s prior state and returns any Rod claimed by the extra action.
   * Track whether the Medicus win added a knowledge marker so reversal restores prestige and removes only the marker added by that win. Reset dispute tracking at the start of the next round.

2. **`lib/data/services/game/game_progress_codec.dart`**

   * Persist bot checkpoints, completed extra actions, and whether the Medicus win added a knowledge marker. Reuse bot and Rod serialization helpers and validate that the new fields match the recorded winners.
   * Migrate older saves with a pending extra-action plan into the disputes phase and create a checkpoint when one is missing.

3. **`lib/ui/pages/game/`**

   * List cities occupied by the Medicus or bots in clockwise order, starting at the Medicus city. Give each figure independent yes/no controls and show the knowledge-marker placement instruction beneath the Medicus win.
   * Add `DisputeExtraAction` to show the action beneath the winning bot. Instrument purchases show the bot’s collection, prompt for the types obtained, and display a Rod instruction when the selection qualifies. Round completion is disabled while an extra action is pending.
   * Connect victory reversal and instrument registration to the game view model. On load, resume older extra actions that were awaiting the presence answer and complete saved actions that require no instrument input.

4. **`lib/ui/components/buttons/`**

   * Add `BarbersButton`, which displays the bot’s image above its name. Use it for bot selection and progression to the next bot, and lay out the start buttons in an overflow-aware row.
   * Add `YesNoButtons` for dispute outcomes, market completion, and the regular bot presence question. The presence question now opens with neither answer selected.

5. **`docs/BOT_RULES.md`**

   * Document clockwise city order, independent wins that can include disputes against human players, and how the app records outcomes without inferring the opponent. Describe inline extra actions, instrument registration, and reversal before the dispute phase closes.

6. **`test/`**

   * Extend game-flow tests to cover legacy save migration, checkpoint persistence, immediate money actions, same-city wins, and reversal of pending and completed actions, including restoration of prestige, instruments, Rods, and the Medicus knowledge marker.
   * Add widget coverage for inline action placement, round-completion gating, independent winner controls, and unanswered yes/no controls. Update existing widget expectations for the presence prompt and next-bot button.

### Conclusion

The dispute phase now keeps board instructions and result entry in one place. Saved progress can carry an unfinished extra action across sessions and retain the state needed to correct a recorded win before the round closes.
## 2026/12/29 - app/gaming-03

This update makes bot turns easier to follow by showing cumulative recipe book progress and presenting money collection as a brief status line. It also replaces the horizontally scrolling instrument collection with a seven-column grid.

1. **`lib/ui/pages/game/widgets/book_fill_cue.dart` and `lib/ui/pages/game/widgets/bot_section.dart`**

   * Updated each recipe book cue to combine previously filled slots with slots filled by earlier steps of the same turn in that book, while highlighting the current target slot.
   * Replaced the icon and instruction block for the bot’s take-money action with a text line that names the bot and states the action.

2. **`lib/ui/pages/game/widgets/instrument_collection.dart`**

   * Replaced the horizontal scrolling row with a seven-column grid that sizes itself to its content and has no independent scrolling.
   * Centered instrument icons and reserved a consistent area beneath each icon for prestige stars, preserving quantity badges and existing star placement rules.

3. **`test/game_viewmodel_test.dart` and `test/instrument_choice_test.dart`**

   * Added a widget test that verifies an earlier remedy remains fully visible while the next slot is shown as a suggestion.
   * Extended the instrument-choice widget test to verify that the instrument collection renders a grid.

### Conclusion

The game UI now communicates progress within a bot turn and fits the instrument collection into the surrounding layout without horizontal scrolling.
## 2026/12/29 - app/gaming-02

Refined the bot turn and end-of-round flows. The game now calculates prestige from recipe books and instruments, tracks the Medicus across rounds, and lets players correct market completion during a turn. The game and setup screens were updated to reflect these rules.

1. **`lib/domain/game`**

   * Removed instrument availability from bot action selection. Buying instruments has a weight of 40, rising to 60 when another figure is present. A purchase can include an optional second instrument in that case, and both instruments may be of the same type.
   * Added `InstrumentRules` to count copies by type and order distinct types by first acquisition. Positions 2, 4, and 6 award 1, 2, and 1 prestige per copy, respectively. Each purchase applies only the additional prestige it earns. The instrument Rod still requires six distinct types.
   * Made recipe completion award one prestige for different remedies or two for matching remedies. Removed manual book prestige input, action rerolls for unavailable actions, and the option to skip a planned book fill.
   * Made market completion optional and reversible during the turn. Reversing a confirmation decrements the stall count and restores the market Rod to the supply when that confirmation awarded it. Repeating the same response leaves the count unchanged.
   * Added Medicus prestige and a per-round win flag to game progress. The Medicus starts each round with a gain of two prestige, moves one city clockwise from round to round, and loses one prestige when a win is recorded. The win makes a knowledge marker available in that city and can be recorded once per round.

2. **`lib/data/services/game/game_progress_codec.dart`**

   * Persisted the Medicus prestige and win flag. For older snapshots, derived these values from the round number and recorded Medicus victories. Added validation for negative Medicus prestige.

3. **`lib/ui/pages/game` and `lib/ui/components/recipe_book.dart`**

   * Moved the round counter into the app bar and restart into a settings menu with a confirmation dialog. Updated turn navigation to identify the transition to disputes.
   * Added a bot summary with eight icon-based counters and compact previews of open recipe books. Made book scale and unfilled-slot opacity configurable, updated the fill cue to point to the highlighted slot, and displayed completed books with their calculated prestige. Deleted the unused `NumberChoice` widget.
   * Replaced instrument dropdowns with a seven-icon dialog and added a collection preview with copy counts and prestige markers. Players can clear the optional second instrument, and the screen prompts for an available Rod when the selection reaches six distinct types. Updated the instrument and apprentice action icons.
   * Kept the market controls visible with incomplete selected by default. Changing the response preserves the current letter, recipe, and instrument selections. Updated the other-figure prompt to highlight the selected response.
   * Displayed the Medicus’s calculated city and each eligible figure’s prestige on the dispute screen. Replaced manual Medicus city selection with a direct win action and a knowledge-marker instruction. Players can close the round with zero recorded wins.
   * Updated the view model to remove the action rejection and book-fill skip intents and to register Medicus wins using the game state.

4. **`assets/instruments` and `lib/ui/pages/setup/widgets`**

   * Added `tool-00.png` as the generic instrument icon and updated the seven instrument-type images.
   * Removed numbered labels from bot selection, preparation, and the setup summary. Added barber icons to the preparation buttons and an arrow for the transition to final instructions.

5. **`docs/BOT_RULES.md`**

   * Updated the rules for Medicus prestige and dispute recording, duplicate instrument purchases and collection scoring, automatic recipe prestige, and reversible market completion.

6. **`test`**

   * Updated action-selection tests for the revised eligibility rules. Added coverage for recipe prestige, duplicate instrument purchases, Medicus prestige across rounds and snapshot restoration, and market confirmation, reversal, and reconfirmation.
   * Added instrument scoring and widget tests for acquisition order, copy counts, and icon selection. Updated gameplay, setup, and persistence widget tests for the bot summary, restart dialog, market controls, optional dispute recording, and revised setup labels.

### Conclusion

The game now derives prestige from recorded play and keeps round state synchronized with board actions. Players can record the outcomes that occur, correct a market result during the turn, and resume with those decisions preserved.
## 2026/12/28 - app/gaming-01

Reworked the match flow around the physical board. Players can activate bots in either order after the Medicus opens the round, confirm what is present in the destination city, and proceed directly to disputes after the final bot. The game screen now uses component artwork to guide physical actions and saves decisions and confirmations as play progresses.

1. **`lib/domain/game/`**

   * Track which bots have completed their regular turn, prevent repeat activation within a round, and reset the completion list when the next round starts. Remove the human-turn confirmation and human Rod withdrawal commands.
   * Save the destination before asking whether another barber or the Medicus is present. Use that answer to weight instrument purchases during regular turns, dispute actions, and rerolls. Dispute actions exclude the bot’s regular main action.
   * Give movement a 70% chance to place one remedy from the game supply into the leftmost available market slot. Use the same placement when the secondary action falls back to the market. Track occupied slots in the bot’s two-slot reserve separately.
   * Require an explicit market response before advancing. A positive response immediately increments the market count and records the available market Rod at five completed markets, with gold taken before silver. Both responses are saved and can only be applied once.
   * Require the next letter’s destination and both remedy symbols for a new book when applicable. Keep the option to skip a book placement when its remedy is unavailable. Reject instrument types the bot already owns and allow an optional second distinct instrument only when the purchase weight is 60.

2. **`lib/data/services/game/`**

   * Bump the match snapshot to version 7 while retaining support for earlier versions. Persist completed bots, pending destinations and dispute actions, reserve occupancy, figure presence, and market responses and Rod awards.
   * Migrate the former human-confirmation phase to disputes and infer completed bots and market placement state from older snapshots. Validate reserve capacity, bot indices, and pending-phase consistency when restoring a match.

3. **`lib/ui/pages/game/`**

   * Add portrait buttons for available bots and show the Medicus movement and two-prestige instruction from round two. The advance button can save the current turn and start the remaining bot in one command, or open disputes after the last bot.
   * Add visual cues for movement, recipe placement, and main actions, along with yes/no controls for figure presence and market completion. Show one market instruction when movement and the secondary action overlap. On confirmation, show the updated count and prompt the player to collect the token and any awarded market Rod.
   * Reuse the setup selectors for letters and recipe books, add an illustrated picker for missing instrument types, and keep advancement disabled until all required inputs are supplied. Use bot portraits, city flags, and the knowledge marker in dispute controls.
   * Remove the standalone remedy selector, human Rod controls, and on-screen history. Keep technical logs in saved progress and print the latest entry in debug builds after a successful save.

4. **`lib/ui/components/recipe_book.dart` and `pubspec.yaml`**

   * Extend `RecipeBook` to show filled slots and render the suggested remedy at 20% opacity. Register the instrument, favor card, knowledge marker, market stall, and Rod artwork directories as Flutter assets.

5. **`docs/` and UI guidance**

   * Update the bot rules for round order, market placement and confirmation, letter and book replacement, instrument collection, and bot Rod claims. Update the start-of-game backlog and checklist to remove human Rod tracking from the current scope.
   * Document the use of physical component artwork, semantic labels, shared setup selectors, and technical logs in the game UI.

6. **`test/`**

   * Expand domain and snapshot coverage for reverse bot order, legacy phase restoration, figure-dependent instrument weights, the 70% market boundary, reserve handling, and market responses that persist without being counted twice.
   * Update view-model and widget coverage for save failures and retries, bot selection and handoff, dispute entry, required-input gating, recipe cues, and market token and Rod instructions.

### Conclusion

The match flow now guides players from the Medicus opening through bot turns and disputes with prompts tied to the physical components on the board. Saved matches resume at the pending decision or action without replaying completed turns or applying a market confirmation again.
## 2026/12/28 - app/setup-11

Bot turns now guide players through collecting and selling remedies from a physical reserve. The app saves the 70% roll for an additional pickup and records completed market stalls for Rod tracking.

The change also separates game and setup types into dedicated files and moves the active-game repository contract into a feature-specific domain directory.

1. **`lib/domain/game/`**

   * Added a 70% roll for an additional sale remedy during movement. The pending turn stores the roll and its outcome, logs the decision, and carries both fields forward when the main action is replanned or recipe placement is skipped.
   * Made selling the fallback secondary action when the bot has no matching letter to deliver and cannot take a recipe book because its book slots are full or the player reports that no book is available. The market stall count increases only when the player confirms completion.
   * Extracted action and destination decisions, action context, the main action enum, bot and recipe progress, turn input and plans, game phases, and Rod types into dedicated files. Existing entry points re-export the extracted types.

2. **`lib/ui/pages/game/`**

   * Added movement instructions for collecting a sale remedy when the bot’s physical reserve is empty and collecting an additional remedy when the saved roll succeeds and the reserve has room. Clarified that recipe remedies go directly into book slots from the general supply.
   * Updated the sale prompt to allow one or more remedies from the bot’s physical reserve. Removed the market-unavailability field and kept a single checkbox for confirming stall completion and collecting its token.
   * Clarified that players record the city printed on a replacement letter and the symbols printed in a new recipe book.

3. **`lib/domain/setup/`**

   * Moved barber colors, bot setup and strategy, cities, remedies, initial game state, and setup rules into dedicated files. Converted `setup_state.dart` into a shared export entry point.

4. **`lib/domain/repositories/game/` and repository consumers**

   * Removed the combined repository file from `lib/domain/game/` and placed `ActiveGameRepository` and `ActiveGameLoad` in separate files under `lib/domain/repositories/game/`.
   * Updated the app container, app entry point, SQLite repository, and game, setup, and splash view models to import the relocated contract.

5. **`lib/data/services/game/`**

   * Added the pickup decision and roll to pending-turn serialization. Older snapshots default to no additional pickup and no recorded roll when those fields are absent.
   * Bumped the snapshot format to version 6 and retained decoding support for versions 1 through 5. Reformatted the SQLite service constructor while preserving its optional database opener.

6. **`docs/` and domain guidance**

   * Updated the architecture and domain guidance to document the repository layout, dependency injection through `AppContainer`, and the one-class-per-file convention.
   * Documented each bot’s two-slot physical sale reserve, the movement sequence, the general supply as the source of recipe remedies, and the priority for secondary actions. Specified that players manage physical inventory and stall spaces and report whether a sale completed the stall.

7. **`test/`**

   * Updated deterministic turn fixtures for the additional roll and added coverage for the 699 and 700 boundary values, snapshot round-trip preservation, and market stall counting when a sale completes the stall, including the fallback when no book is available.
   * Updated dependency injection, persistence, game view model, setup page, and app widget tests to use the relocated repository contract.

### Conclusion

A resumed game can restore the bot’s additional pickup decision while players manage remedy inventory on the physical board. Completed stalls feed Rod tracking, and the domain layout gives game types, setup types, and persistence contracts dedicated locations.
## 2026/12/28 - app/setup-10

Refactored the setup and game screens so each independent widget lives in a named file and is imported directly where it is used. Updated the UI guidelines to document this structure and aligned Dart formatting and import conventions across the affected code.

1. **`lib/ui/pages/setup/`**

   * Replaced `setup_controls.dart` and `setup_sections.dart` with dedicated widgets for participant selection, bot selection and preparation, component review, summary, completion, navigation, and restart.
   * Extracted the bot section, Medicus section, and result tile into their own files for reuse within setup. Kept related dialogs together in `setup_dialogs.dart`.
   * Updated `SetupPage` to import its widgets directly and kept the game-ready navigation callback in the page. Standardized imports and constructor layout in the setup ViewModel and bot color dialog.

2. **`lib/ui/pages/game/`**

   * Removed `game_controls.dart` and moved `RodSection`, `CityChoice`, `NumberChoice`, and `RemedyChoice` into individual files.
   * Updated `GamePage`, `BotSection`, and `DisputeSection` to import the controls they use directly. Standardized imports and declaration layout in the game ViewModel.

3. **`lib/app/medico_app.dart`, `lib/ui/components/`, and `lib/ui/pages/splash/`**

   * Standardized library-root imports in the app entry point, the shared `DeliveryLetter` and `RecipeBook` widgets, and the splash ViewModel.
   * Aligned field ordering and constructor formatting in the shared widgets and splash classes.

4. **`lib/AGENT.md` and UI `AGENT.md` files**

   * Documented where shared and flow-specific widgets belong, how to name widget files in `snake_case`, and how to import them directly without `part` declarations.
   * Clarified that pages own composition, callbacks, and lifecycle. Documented the setup and game widget layouts, including the exception for closely related setup dialogs.

5. **`.vscode/settings.json` and `analysis_options.yaml`**

   * Added a VS Code workspace setting to trim trailing whitespace.
   * Configured the Dart formatter to preserve trailing commas and removed the boilerplate analyzer comments.

### Conclusion

The setup and game UI now have clearer component boundaries while preserving the existing interactions and navigation. The project guidelines and formatter settings support the same conventions for future changes.
## 2026/12/28 - app/setup-09

Centralized dependency injection and routing for the splash, setup, and game flows. The application supplies ViewModel factories through named routes, and each page owns the lifecycle of its ViewModel. Setup and gameplay now require an active-game repository for persistence.

1. **`lib/app/dependencies/` and `lib/app/medico_app.dart`**

   * Added `AppContainer` to register the SQLite service, snapshot codec, and active-game repository as singletons, and the splash, setup, and game ViewModels as factories.
   * Preserved support for supplying a replacement repository through `MedicoApp`. The app initializes the container, installs the router, and disposes both with the app widget.

2. **`lib/app/routing/`**

   * Moved `GoRouter` configuration out of `MedicoApp` and centralized the splash, setup, and game route names and paths in `AppRoute`.
   * Kept splash as the initial route and supplied each page with its ViewModel factory from the container.

3. **`lib/data/repositories/game/sqlite_active_game_repository.dart`**

   * Made the SQLite service and snapshot codec required constructor dependencies. The repository uses them to load, save, and clear the active game.

4. **`lib/ui/pages/`**

   * Updated `SetupPage` and `GamePage` to create their ViewModels through injected factories. Switched splash destination selection, setup completion, and game restart and recovery navigation to named routes.
   * Made `SetupViewModel` and `GameViewModel` use a required `ActiveGameRepository`. Setup saves before publishing a confirmed or started game, and gameplay saves before updating the displayed state. Repository failures propagate through the corresponding commands.

5. **`pubspec.yaml` and `pubspec.lock`**

   * Added `auto_injector` as a direct dependency, resolved to `2.2.0`, and recorded the transitive dependencies `fixnum` and `uuid`.

6. **`docs/ARCHITECTURE.md` and `lib/**/AGENT.md`**

   * Updated the architecture overview and guidance for app composition, data, UI, and individual pages to reflect constructor injection, named routes, and page-owned ViewModel lifecycles.
   * Added dedicated guidance for dependency registration, repository substitution in tests, and routing responsibilities.

7. **`test/`**

   * Added container coverage that verifies shared service and codec instances, repository substitution across all three ViewModels, and distinct instances from repeated setup ViewModel requests.
   * Updated persistence and widget tests to supply the required codec and construct ViewModels through page factories, retaining in-memory repositories and seeded randomness where used.

### Conclusion

The splash, setup, and game flows now share a single point of composition for navigation and persistence. Setup and gameplay publish new game progress only after the repository saves it successfully.
## 2026/12/28 - app/setup-08

Medico now starts the first round when setup is confirmed and resumes the saved phase when the app reopens. The new game screen guides players through Medicus, bot turns, human turn confirmation, and end-of-round disputes while recording the physical outcomes needed by the bot rules.

The change adds a round state model, extends SQLite snapshots to store in-progress play, and replaces the `boards_foundation` path dependency with local command, result, and error types.

1. **`lib/app` and `lib/ui/pages/splash`**

   * Registered `/game` and made the active-game repository injectable, with SQLite as the default.
   * Added a `SplashViewModel` that loads the active snapshot and selects `/setup` or `/game`. The splash page waits for both the animation and a successful load, and offers a retry if loading fails.

2. **`lib/ui/pages/setup` and `lib/domain/setup`**

   * Extended `InitialGameState` with optional round progress. Setup confirmation assigns bot strategies, initializes round one, and saves the snapshot before navigating to `/game`.
   * Added a start action for previously confirmed setups without round progress. It uses the saved bot strategies and persists the new round before opening the game screen.

3. **`lib/domain/game`**

   * Added state for the current round, phase, active bot, pending turn, resolved bot disputes, and knowledge markers on the board. Per-bot state tracks cities, delivery cards, recipe slots, apprentices, instruments, prestige, market progress, and Rod conditions.
   * Implemented destination selection for Standard and Deliverer bots. The Deliverer’s chance of following its card increases with deviations, and it switches to random valid destinations after six deliveries or when the delivery Rod is exhausted after round six.
   * Added weighted selection among eligible main actions and rerolls when players report unavailable components. Turn completion applies deliveries, book progress, market sales, instrument purchases, apprentice placement, and Rod awards.
   * Implemented round progression from Medicus through bots in order, human turn confirmation, and disputes. A bot that wins a dispute can take a different main action and loses one prestige. Reported Medicus wins place a knowledge marker in the selected city.
   * Added gold-first Rod withdrawals for humans and bots, with each bot’s qualifying condition handled once. Round transitions update prestige and check Rod conditions until the configured final round ends.

4. **`lib/data/services/game` and `lib/data/repositories/game`**

   * Bumped the snapshot format to version 5 and added `GameProgressCodec` to encode and validate round state, pending plans and their action rolls, Rod availability, dispute records, and logs.
   * Kept versions 1–4 readable as setup snapshots. Version 4 retains saved strategies, and earlier versions default to Standard. Updated the SQLite repository and its domain contract to use local result types.

5. **`lib/ui/pages/game`**

   * Added `GamePage`, `GameViewModel`, and widgets for bot turns, disputes, and Rod withdrawals. The page presents physical board instructions and collects component details, availability, and relevant dispute outcomes.
   * Added commands to load the game, apply transitions, and restart setup. The ViewModel saves plans and confirmed actions before publishing the new state. The page reports loading and save failures, shows recent or full decision history, and asks for confirmation before clearing the active game.

6. **`lib/core/foundation`, `pubspec.yaml`, and `pubspec.lock`**

   * Added observable `Command0` and `Command1`, typed `Result` outcomes, `Unit`, and application and backend error helpers. Commands suppress overlapping executions of the same command and convert exceptions into failure outcomes.
   * Migrated callers to the local types and removed `boards_foundation` from the manifest and lockfile.

7. **`AGENTS.md`, `lib/**/AGENT.md`, and `docs`**

   * Added project guidance for edit authorization and assisted implementation, plus layer- and page-specific guidance for navigation, persistence, domain rules, and ViewModels.
   * Updated the architecture guide with the local foundation, routes, persisted action flow, and division of responsibilities between the app and the board. Updated the bot rules with turn order, physical dispute handling, component shortages, secondary action priorities, instrument selection, and Rod reporting.
   * Updated the game-start backlog and marked its decision, implementation, and verification items complete.

8. **`test`**

   * Added deterministic tests for destination probabilities, exhausted delivery Rods, weighted action eligibility, and exclusion of the turn’s main action from dispute draws.
   * Added coverage for round transitions, bot order, snapshot round trips with pending regular and dispute turns, Rod availability, and rejection of duplicate turn completion.
   * Added ViewModel and widget coverage for save failure and retry, saved bot plans, and startup routing to an active round. Updated setup persistence assertions to check that confirmation saves the opening Medicus phase.

### Conclusion

A confirmed setup now leads into a resumable match. The saved snapshot carries forward the current phase and any pending bot decision, so reopening the app can continue play without repeating completed actions or drawing a new plan.
## 2026/12/28 - app/setup-07

Setup confirmation now assigns each bot an internal strategy and saves it with the active game. Each bot has an equal chance of receiving the Standard or Deliverer profile, with no additional player input. The change updates the setup state, snapshot format, and tests, and documents the remaining work for opening the first round and executing bot actions.

1. **`lib/domain/setup/setup_state.dart`**

   * Added the `BotStrategy` enum and an internal strategy field on `BotSetup`.
   * Added reproducible, equally weighted draws for bots that do not yet have a strategy. Existing assignments are preserved when assignment runs again or when the initial delivery card or recipe book data is edited.

2. **`lib/ui/pages/setup/viewmodel/setup_viewmodel.dart`**

   * Assigns strategies after validating the starting resources and before saving the confirmed game. Keeps the assigned state in the view model so a save retry reuses the original draws.

3. **`lib/data/services/game/game_snapshot_codec.dart`**

   * Bumped the snapshot format to version 4 and stores each bot’s strategy by name. Encoding requires both a strategy and complete starting resources. Version 4 decoding rejects missing or unknown strategy values.
   * Retained support for snapshot versions 1–3, assigning Standard to every bot restored from those versions. Complete starting resources remain required when decoding versions 3 and 4.

4. **`test/setup_state_test.dart` and `test/game_persistence_test.dart`**

   * Added controlled draws to verify that each bot receives its own draw, both profiles can be assigned in the same game, seeded results are reproducible, and reassignment consumes no further draws. Verified that editing the initial delivery destination preserves the strategy.
   * Added coverage for strategy round-trips in bot order, rejection of unknown strategy values, the Standard fallback for older snapshots, and saving assigned strategies through setup confirmation.

5. **`docs/BOT_RULES.md`**

   * Documented the 50/50 assignment at setup confirmation, persistence across reopening, and the Standard fallback for older saves. Identified Standard as the profile that uses the existing destination weights and retained the open question of where the Deliverer should go after its sixth delivery.

6. **`docs/backlogs/`**

   * Added `03-estrategias-no-setup.md` and its completed task checklist to record the scope, acceptance criteria, and verification for strategy assignment.
   * Replaced `03-acoes-dos-bots.md` with the `04-inicio-da-partida.md` backlog and its task checklist. The new backlog covers opening and resuming the first round, tracking round state and Rod availability, resolving bot movement and actions, and logging decisions and saved transitions.
   * Removed the original preparation backlog and moved its task record to `closed/01-preparacao-inicial.md`. Moved the game-resumption backlog and its task checklist into `closed/`.

7. **`pubspec.lock`**

   * Updated the locked transitive dependencies `archive` to 4.8.3, `image` to 4.15.1, `petitparser` to 7.4.0, `sqlite3` to 3.9.4, `vector_math` to 2.4.4, and `xml` to 7.4.0, along with their checksums.

### Conclusion

Confirmed games now carry a durable strategy for each bot, and older saves retain their established destination behavior. The saved strategy gives future round logic a consistent starting point.
## 2026/12/28 - app/setup-06

Documented the Entregador bot’s destination rules and expanded the planned game state to track Rod availability and withdrawals. Added a backlog that puts strategy assignment and persistence ahead of round-by-round bot actions, alongside organizational cleanup in the setup UI code.

1. **docs/BOT_RULES.md**

   * Scoped the existing destination weights to bots without a defined strategy and documented how the Entregador pursues the six-delivery Rod. Its probability of following the current delivery card increases with each deviation, from 6/8 to 8/8 in eight-round games and from 6/9 to 9/9 in nine-round games.
   * Defined a deviation as the decision to draw a random valid destination, even if the draw lands on the card’s city. A draw made when there is no current card leaves the deviation count unchanged.
   * Specified that after round six, an Entregador with fewer than six deliveries switches to random valid destinations for the remaining rounds if both Rod pieces are gone, using the recorded availability.
   * Documented tracking gold and silver Rods by type and recording withdrawals by humans and bots. A bot requests each qualifying Rod once, takes gold before silver when available, and receives no victory points for the piece.
   * Recorded open decisions on Rod confirmations and human withdrawal entry, additional strategies and their assignment probabilities, and the Entregador’s behavior after six deliveries. Listed final scoring as a future consideration.

2. **docs/ARCHITECTURE.md**

   * Expanded the documented digital game state to include the availability of gold and silver Rods and withdrawals by human players and bots.

3. **docs/backlogs/03-acoes-dos-bots.md**

   * Added a backlog covering internal strategy assignment, round state, destination and movement decisions, secondary actions, and primary actions and disputes.
   * Set first-stage acceptance criteria for assigning each bot a strategy exactly once through reproducible randomness, keeping that strategy out of player-facing setup, and restoring it from the saved game before implementing round actions.
   * Specified that confirmed transitions are saved before advancing so a resumed game can restore the pending step without repeating draws or effects.

4. **lib/ui/pages/setup/**

   * Switched the setup page and view model to root-relative domain imports and reordered the page’s widget imports.
   * Moved `SetupViewModel.dispose()` above the private command handlers, preserving cleanup for all four commands.

### Conclusion

The rules and backlog now define how saved bot strategies and shared Rod availability will guide bot decisions across rounds and resumed games. Runtime changes in this diff are limited to setup code organization.
## 2026/12/25 - app/setup-05

Reworked the four-step game setup so that the city draw leads to Medicus placement and then to each bot’s preparation on the setup page. Players record starting delivery destinations and remedies directly from the illustrated letters and recipe books, then review their choices before confirming.

The change also updates setup artwork, moves restart confirmation into the page, and revises widget tests for the new preparation and saved-game flows.

1. **`lib/ui/pages/setup/setup_page.dart`**

   * Replaced the centered card with a top-aligned, scrollable layout over the smoked-glass background.
   * Replaced the multi-step bot dialog with in-page preparation. Added navigation between Medicus and the bots, and let players reopen a specific bot from the review and return to it after making corrections.
   * Moved restart confirmation into the page for both completed setup and saved-game load failures. A successful restart resets the preparation view and reloads game state.

2. **`lib/ui/pages/setup/widgets/`**

   * Added `setup_sections.dart` for participant controls, bot selection, placement instructions, and final review. The bot color step includes the participant controls and displays a generic barber image until a color is selected.
   * Added Medicus placement instructions that specify two neutral apprentices for three total participants and one otherwise, with the prestige marker starting at 2. Bot preparation shows the active bot’s city and starting components alongside previously prepared bots, and requires a destination and both remedies before advancing.
   * Added `setup_dialogs.dart` with dedicated pickers for bot colors, destination banners, and individual remedy slots. The color picker disables colors assigned to other bots, and the destination picker excludes the origin city.
   * Added `setup_controls.dart` for navigation, restart confirmation, and the completed setup view. The completed view displays the component summary without the review-stage confirmation prompt. Final instructions direct human players to the remaining cities and the manual, and explain that bot remedy placement and letter delivery will be guided during play.

3. **`lib/ui/components/delivery_letter.dart` and `lib/ui/components/recipe_book.dart`**

   * Made the letter destination optional and added a selection callback to the destination banner. An empty editable destination displays a question mark and shows the selected city banner after selection.
   * Added optional selection callbacks for both recipe book slots. Editable slots display question marks until remedies are selected, then show the selected remedy artwork. Both components support read-only rendering in the review and completed views.

4. **`assets/barbers/`, `assets/market_stalls/`, and `assets/remedies/`**

   * Updated the apprentice artwork and added the generic barber image and blue, green, red, and yellow apprentice variants.
   * Added the market stall image and updated the artwork for alraunes, herbs, holy water, leeches, marigolds, mushrooms, and rose quartz.

5. **`test/setup_page_test.dart` and `test/game_persistence_test.dart`**

   * Added coverage for the top-aligned layout and updated the setup tests to exercise the barber placeholder, unique color selection, Medicus-first preparation, and direct interaction with delivery letters and remedy slots.
   * Updated assertions for the side-by-side component layout, selected remedy artwork, and final instructions. Revised saved-game tests to check the completion view and exercise cancellation and confirmation of the in-page restart.

### Conclusion

Setup now guides players through physical placement and resource selection in the same flow, with a review step for correcting bot choices before saving. Confirmed games reopen to a read-only setup summary with an explicit restart action.
## 2026/12/23 - app/setup-04

Delivery letters now show the sending bot’s city shield alongside the destination city’s banner. The completed setup screen labels its reset action `Reiniciar preparação`, with widget tests covering the letter artwork and both outcomes of the reset confirmation.

1. **`lib/ui/components/delivery_letter.dart`**

   * Added a required `originCity` parameter and used its shield asset on the letter. The banner continues to use the destination city’s asset.

2. **`lib/ui/pages/setup/setup_page.dart`**

   * Passed the bot’s city as the letter’s origin and the selected destination as its destination.
   * Renamed the reset button to `Reiniciar preparação` and updated the confirmation dialog title to match.

3. **`test/game_persistence_test.dart`**

   * Updated the widget test to use the renamed reset action. It checks that cancellation preserves the saved game and that confirmation clears it and returns to the human-player count prompt.

4. **`test/setup_page_test.dart`**

   * Added a widget test using two different cities to check that the letter loads the origin shield and the destination mini-banner.

### Conclusion

The setup screen now identifies each letter’s sender and destination through distinct city artwork and explicitly labels the action that restarts preparation.
## 2026/12/23 - app/setup-03

Bot setup now shows starting recipes as illustrated books on bot cards and in the remedy selection dialog. The dialog replaces text dropdowns with remedy icons and updates the book preview as each slot is selected. The delivery letter artwork and city banner placement were also updated.

1. **`lib/ui/components/recipe_book.dart` and `lib/domain/setup/setup_state.dart`**

   * Added a reusable `RecipeBook` widget that displays the first two remedy slots and leaves unfilled slots blank.
   * Added a `Remedy.asset` getter that derives the image path from the enum value.
   * Displayed one star for two different remedies and two stars for two matching remedies. Incomplete selections show no stars.

2. **`lib/ui/pages/setup/setup_page.dart`**

   * Replaced the text-only starting recipe summary on bot cards with the illustrated book.
   * Replaced the two dropdowns with labeled groups of image-based choice chips. Each chip shows the remedy name in a tooltip and indicates whether that remedy is selected for the slot.
   * Added a centered book preview that refreshes after each selection.

3. **`assets/recipe_books/` and `pubspec.yaml`**

   * Added the open-book and star images.
   * Registered the recipe book and remedy asset directories with Flutter.

4. **`assets/letters/letter-clear.png` and `lib/ui/components/delivery_letter.dart`**

   * Updated the clear letter image and shifted the destination city banner 10 pixels to the right.

5. **`test/setup_page_test.dart`**

   * Added widget coverage for the star counts of matching and different remedy pairs.
   * Updated the two-bot setup test to scroll the remedy chips into view and select them by bot, slot, and remedy keys.

### Conclusion

Players can now see each bot’s starting recipe take shape as they select remedies and recognize matching pairs at a glance. The same book display carries the selection from the setup dialog to the bot card.
## 2026/12/23 - app/setup-02

The setup flow now draws the Medicus and bot starting cities before human players choose from the remaining cities on the physical board. For each bot, the app guides physical component placement and records the initial delivery destination and the two remedies required by the initial recipe book before confirmation.

Active-game persistence now separates repository logic, SQLite access, and snapshot serialization. The new snapshot format stores the bot resource selections, while older saves can resume setup with their original city assignments.

1. **`lib/domain/setup/setup_state.dart`**

   * Removed human city selections from the digital setup state and changed the draw to assign the Medicus first, then assign each bot a distinct city from the remaining pool.
   * Added the remedy catalog and per-bot resource selections. A bot is ready when its delivery destination differs from its starting city and both recipe slots contain a remedy.

2. **`lib/ui/pages/setup/`**

   * Replaced the human city selection screen with a guided sequence for each bot. After the city draw, the dialog shows the starting city, asks for the delivery destination, and collects the two recipe remedies before advancing to the next bot.
   * Added delivery letter previews and recipe requirements to the setup summary, with controls to correct each bot’s selections before confirmation. The summary directs human players to choose from the remaining cities on the physical board.
   * Updated the view model to track the current bot and require complete resource selections before saving. Complete saves reopen on the confirmed summary. Older saves with missing resource selections reopen at bot setup with their original draw.

3. **`lib/ui/components/delivery_letter.dart`, `assets/letters/`, `assets/locations/`, and `pubspec.yaml`**

   * Added a reusable delivery letter preview that overlays the destination city’s shield and mini-banner on a blank letter.
   * Added the blank letter, mini-banners and city shields for all seven cities, and seven additional shield images. Registered the letters asset directory in Flutter.

4. **`lib/data/` and `lib/app/medico_app.dart`**

   * Replaced the former `data/game` implementation with a repository under `data/repositories/game` and a SQLite service and snapshot codec under `data/services/game`. Updated the app to use the relocated repository.
   * Moved single-record SQLite storage and transactional writes and deletes into the service. The repository continues to translate invalid snapshots and storage failures into application errors.
   * Introduced snapshot version 3 to store each bot’s delivery destination and recipe remedies alongside the existing setup data. New snapshots require complete bot resources and omit human cities. The decoder accepts versions 1 and 2, discards legacy human city data, and allows missing resource selections to be completed during setup.

5. **`docs/`**

   * Updated the architecture, setup and persistence backlogs, and task checklists to reflect the physical-board city choices, initial bot resource capture, and repository and service split.
   * Expanded the bot rules to specify how future turns should track recipe slots and delivery destinations, request the corresponding Rods once at four completed books or six deliveries, and save those transitions before play advances so they do not repeat after reopening.

6. **`test/`**

   * Updated setup rule and widget tests to cover the seeded Medicus-first draw, distinct bot cities, duplicate color rejection, sequential bot dialogs, and delivery letter previews in the summary.
   * Expanded persistence coverage for snapshot round trips, legacy saves without bot resources, and confirmation checks for the delivery destination and both recipe remedies. Updated the SQLite tests to inject the service and the restoration test to reflect the revised setup state.

### Conclusion

The confirmed setup now includes the starting information each bot needs while human city choices remain part of physical play. Versioned snapshots preserve the original draw across app restarts and let older saves continue through the new setup flow.
## 2026/12/23 - app/setup-01

Replaced the preview shown after the opening animation with a four-step game setup flow. Players configure participants, choose bot colors, mark cities occupied by humans, and draw starting cities for the Medicus and bots. The final step summarizes the setup and guides placement of components on the physical board.

Confirmed setups are saved in SQLite and restored to the completion screen when the app reopens, preserving the original draw.

1. **`lib/app/medico_app.dart` and `lib/ui/`**

   * Switched to `MaterialApp.router` and registered `/splash` and `/setup` with `go_router`. The splash completion callback opens setup, where the app injects the SQLite repository.
   * Removed the theme preview page. Moved the splash page, theme files, and `SmokedGlass` component into `lib/ui/`, retaining the illustrated backdrop and system theme.

2. **`lib/domain/setup/setup_state.dart`**

   * Added models for cities, barber colors, bot setup, and the initial game state. Each bot starts with a distinct name, an apprentice in its starting city, zero prestige, one delivery letter, and one open recipe book.
   * Defined the four valid participant combinations and set the duration to nine rounds for three participants and eight rounds for four.
   * Added a city draw with injectable randomness. It excludes cities occupied by humans and assigns unique starting cities to the Medicus and each bot.

3. **`lib/ui/pages/setup/`**

   * Added a setup page and observable ViewModel using `boards_foundation` commands. The page offers a bot count choice only for two human players, uses barber images and city flags for selection, and disables duplicate bot colors and human cities.
   * Added a review step showing drawn cities, participant counts, round count, and per-bot placement instructions. Players can return to earlier steps before confirming.
   * Made confirmation wait for a successful save and kept the draw available for retry after a save failure. On entry, the page loads any saved setup and shows loading and recovery controls. Starting another game or discarding an unreadable save requires explicit confirmation.

4. **`lib/domain/game/` and `lib/data/game/`**

   * Added the `ActiveGameRepository` contract for loading, saving, and clearing the active game, with typed results that distinguish an empty save slot from a failed load.
   * Added a SQLite implementation that transactionally saves or clears a single timestamped snapshot. The versioned JSON codec uses stable city and color identifiers, preserves bot order, and validates stored configurations before restoring them.
   * Mapped invalid snapshots and storage failures to application errors. Failed reads leave the stored record available for retry or explicit discard.

5. **`assets/locations/`, `pubspec.yaml`, and `pubspec.lock`**

   * Updated all seven city flag images and registered the barber and location asset directories.
   * Added the local `boards_foundation` package, `go_router`, `sqflite`, and `path` as runtime dependencies, plus `sqflite_common_ffi` for tests. Updated the lockfile and removed the default manifest comments.

6. **`docs/ARCHITECTURE.md`, `docs/backlogs/`, and `docs/tasks/`**

   * Updated the architecture guide to reflect the directory layout, MVVM and command conventions, routing, and the SQLite persistence boundary.
   * Added backlog specifications and task checklists for initial setup and resumption, including acceptance criteria, physical board responsibilities, and the scope of the saved snapshot.

7. **`test/`**

   * Added domain tests for participant combinations, round counts, reproducible draws, and rejection of duplicate selections.
   * Added widget tests for the setup sequence, disabled color choices, back navigation, rebuild behavior, and confirmation.
   * Added persistence tests for snapshot round trips, unsupported versions, save failure and retry, SQLite load and clear operations, and restoration of the completion screen. The tests also cover preserving an invalid snapshot on read failure and preserving a saved game when the replacement dialog is canceled.

### Conclusion

Medico now guides players from launch through physical board setup and can resume the last confirmed preparation after reopening. Game rules, interface state, and storage have separate responsibilities, and the saved state covers preparation through confirmation.
## 2026/12/23 - start/base-03

Medico now opens with a native splash screen on Android and iOS, then plays a Flutter animation that reveals the illustrated theme preview. This update also adds launcher artwork, reorganizes game component assets, and updates the startup widget test and project documentation.

1. **`lib/app/` and `lib/main.dart`**

   * Added a 4.2-second `SplashPage` that precaches the emblem and landscape, grows and fades the emblem, fades in the landscape, and lowers a smoked-glass overlay.
   * Made `MedicoApp` stateful so the animation’s completion callback switches the home view to the theme preview. Replaced the preview’s app bar and centered label with the full-screen landscape and a top-aligned Medico title.
   * Added `SmokedGlass` as a shared widget that applies a clipped backdrop blur and translucent tint in both views. Converted `main()` to a block body for the `runApp` call.

2. **`assets/`**

   * Added source artwork for the launcher icon, splash emblem, and illustrated landscape under `assets/ui/`.
   * Moved seven city illustrations from `assets/cities/` to `assets/locations/` without changing the images. Added barber, favor card, knowledge marker, letter, remedy, and gold and silver Rod of Asclepius artwork.
   * Replaced the previous market stall and recipe book images with numbered variants. Removed the standalone instrument, letter, and token images and the Material theme archive.

3. **`pubspec.yaml`, `pubspec.lock`, `flutter_launcher_icons.yaml`, and `flutter_native_splash.yaml`**

   * Added `flutter_launcher_icons` and `flutter_native_splash` as development dependencies, updated the lockfile, and registered the landscape and emblem as Flutter runtime assets.
   * Configured Android and iOS icon generation from shared artwork, including the Android adaptive icon and alpha removal for iOS. Configured a full-screen splash with the same dark background and emblem in light and dark modes, including Android 12-specific settings.

4. **`android/app/src/main/res/`**

   * Replaced the default launch backgrounds with layered drawables that center the emblem over a full-screen background. Added density-specific splash images and light and dark launch themes, including system splash resources for Android 12 and later.
   * Enabled full-screen launch and configured system bar and display cutout behavior. Replaced the launcher icons across densities and added an adaptive icon with an inset foreground and a dedicated background color.

5. **`ios/Runner/`**

   * Updated the app icon catalog with new artwork and additional iPhone and iPad sizes.
   * Added light and dark launch backgrounds and scaled emblem images. Updated the launch storyboard to display a centered emblem over a full-bleed background and configured the status bar to be hidden at launch.

6. **`ios/Podfile`, `ios/Podfile.lock`, `ios/Flutter/`, and the Runner Xcode project and workspace**

   * Added CocoaPods setup and locked the Flutter pod. Registered the Pods project in the workspace and wired CocoaPods frameworks, build configurations, and manifest checks into Runner and RunnerTests.
   * Updated the project’s Swift asset symbol extension setting for `AppIcon`.

7. **`test/widget_test.dart` and `README.md`**

   * Updated the widget test to verify that the title stays hidden during the animation and that the settled preview shows one title, the landscape, and a backdrop filter. Retained the light and dark theme color assertions.
   * Updated the project status in the README to describe the opening sequence and the current architecture and bot rules design stage.

### Conclusion

Medico has a consistent visual identity from the launcher through the native splash and into the Flutter preview. The startup flow and its transition are covered by a widget test, and game component artwork is organized by type.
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
