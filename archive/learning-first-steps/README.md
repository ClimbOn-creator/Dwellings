# First steps desk archive

The owner asked to keep the desk for possible reuse, without showing it in Learning for now.

`desk-source.zip` contains a restorable snapshot of the desk, filing cabinet, lamp, globe, calendar, pinboard, paper-sling game, arcade, team board, portal animations and activity helper. It also includes the previous dashboard wiring, lesson registry and desk integration tests for reference. Paths inside the ZIP match their original repository locations.

The reusable desk widgets remain in `lib/widgets/learning_discover*.dart` and are tested independently. They are not mounted in the active Learning dashboard. Old First steps links return to Home. The new Discover page is a teaching lesson, not the desk.

To restore later, compare/extract the snapshot into a temporary folder and bring back only the desired components; do not overwrite the current dashboard or copy registry wholesale. Restore the original content keys on every returning widget so published owner text and pictures continue to win. Published records, uploaded media and retired content keys have not been deleted or reset. Shared dependencies remain in the main repository; this archive is a component snapshot rather than a standalone app.

Snapshot contents:

- `lib/widgets/learning_discover_arcade.dart`
- `lib/widgets/learning_discover_calendar.dart`
- `lib/widgets/learning_discover_file_box.dart`
- `lib/widgets/learning_discover_office.dart`
- `lib/widgets/learning_discover_paper_sling.dart`
- `lib/widgets/learning_discover_pinboard.dart`
- `lib/widgets/learning_discover_portal.dart`
- `lib/widgets/learning_discover_team_board.dart`
- `lib/services/discover_activity.dart`
- `lib/screens/learning_dashboard_page.dart` (previous wiring)
- `lib/models/learning_track_content.dart` (previous lesson defaults)
- `test/learning_discover_file_box_test.dart`
- `test/learning_discover_portals_test.dart`
