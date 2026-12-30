import 'package:dwelling_iq/models/buyer_question_journey.dart';
import 'package:dwelling_iq/widgets/discover_question_journey.dart';
import 'package:dwelling_iq/widgets/learning_reading_passage.dart';
import 'package:dwelling_iq/services/learning_profile_service.dart';
import 'package:dwelling_iq/widgets/webinar_learning_sections.dart';
import 'package:dwelling_iq/widgets/cal_booking_panel.dart';
import 'package:dwelling_iq/models/webinar_schedule.dart';
import 'package:dwelling_iq/services/requested_pactus_logo_update.dart';
import 'package:dwelling_iq/widgets/transaction_room_panel.dart';
import 'package:dwelling_iq/widgets/learning_track_lesson.dart';
import 'package:dwelling_iq/models/learning_track_content.dart';
import 'package:dwelling_iq/widgets/site_section.dart';
import 'package:dwelling_iq/widgets/site_image.dart';
import 'dart:convert';
import 'package:dwelling_iq/widgets/brand_logo.dart';
import 'package:dwelling_iq/services/requested_logo_update.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dwelling_iq/services/backend_service.dart';
import 'package:dwelling_iq/services/site_content_service.dart';
import 'package:dwelling_iq/widgets/site_inline_editor.dart';
import 'package:dwelling_iq/widgets/site_text.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final published = <String, String>{};
  var rejectWrites = false;
  var uploads = 0;
  const userId = '00000000-0000-0000-0000-000000000001';
  final mock = MockClient((request) async {
    final path = request.url.path;
    Object? result;
    var status = 200;
    if (path.endsWith('/token')) {
      final payload = base64Url
          .encode(
            utf8.encode(
              jsonEncode({
                'sub': userId,
                'exp': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
              }),
            ),
          )
          .replaceAll('=', '');
      result = {
        'access_token': 'e30.$payload.signature',
        'refresh_token': 'test-refresh',
        'token_type': 'bearer',
        'expires_in': 3600,
        'user': {
          'id': userId,
          'aud': 'authenticated',
          'role': 'authenticated',
          'email': 'rw0882308@gmail.com',
          'created_at': '2026-09-11T00:00:00Z',
          'app_metadata': {'provider': 'google'},
          'user_metadata': {},
        },
      };
    } else if (path.endsWith('/is_affinity_content_editor')) {
      result = true;
    } else if (path.endsWith('/save_site_content_v2')) {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final key = body['target_key'] as String;
      if (rejectWrites || body['expected_value'] != published[key]) {
        status = 409;
        result = {
          'code': 'P0001',
          'message': 'This content changed since you opened it',
        };
      } else if (body['target_value'] == null) {
        published.remove(key);
      } else {
        published[key] = body['target_value'] as String;
      }
    } else if (path.endsWith('/site_content')) {
      result = published.entries
          .map((e) => {'content_key': e.key, 'content_value': e.value})
          .toList();
    } else if (path.contains('/storage/v1/object/site-media/')) {
      uploads++;
      result = {'Key': path.split('/object/').last};
    } else if (path.endsWith('/logout')) {
      result = {};
    } else {
      status = 404;
      result = {'message': 'Unexpected test request: $path'};
    }
    return http.Response(
      jsonEncode(result),
      status,
      headers: {'content-type': 'application/json'},
      request: request,
    );
  });
  setUpAll(() async {
    if (!BackendService.configured) return;
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: BackendService.supabaseUrl,
      publishableKey: 'test-public-key',
      httpClient: mock,
      authOptions: const FlutterAuthClientOptions(
        autoRefreshToken: false,
        detectSessionInUri: false,
      ),
    );
    await Supabase.instance.client.auth.signInWithPassword(
      email: 'rw0882308@gmail.com',
      password: 'fixture',
    );
  });
  tearDown(() {
    SiteContentService.editing.value = false;
    rejectWrites = false;
  });
  tearDownAll(() async {
    if (BackendService.configured) await Supabase.instance.dispose();
  });

  testWidgets(
    'publishes multiline text, loads partner edits, restores defaults and revokes toolbar on sign-out',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => SiteEditorShell(child: child!),
          home: const Scaffold(
            body: SiteText(
              'Original heading',
              contentKey: 'copy.integration.title',
              literal: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Edit this page'), findsOneWidget);
      await tester.tap(find.text('Edit this page'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Original heading'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField),
        'New heading\nWith a second line',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(
        published['copy.integration.title'],
        'New heading\nWith a second line',
      );
      expect(find.text('New heading\nWith a second line'), findsOneWidget);
      published['copy.integration.title'] = 'Partner changed the heading';
      await tester.runAsync(SiteContentService.initialize);
      await tester.pump();
      expect(find.text('Partner changed the heading'), findsOneWidget);
      await tester.runAsync(
        () => SiteContentService.save('copy.integration.title', ''),
      );
      await tester.pump();
      expect(find.text('Empty text · click to edit'), findsOneWidget);
      await tester.tap(find.text('Empty text · click to edit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Restore original'));
      await tester.pumpAndSettle();
      expect(published.containsKey('copy.integration.title'), false);
      expect(find.text('Original heading'), findsOneWidget);
      await tester.runAsync(() => Supabase.instance.client.auth.signOut());
      await tester.pumpAndSettle();
      expect(find.text('Edit this page'), findsNothing);
      expect(find.text('Done editing'), findsNothing);
      expect(SiteContentService.editing.value, false);
      await tester.pumpWidget(const SizedBox.shrink());
    },
    skip: !BackendService.configured,
  );

  test(
    'a rejected write cannot change the published local cache',
    () async {
      await Supabase.instance.client.auth.signInWithPassword(
        email: 'rw0882308@gmail.com',
        password: 'fixture',
      );
      await SiteContentService.save('copy.integration.failure', 'Published');
      rejectWrites = true;
      await expectLater(
        SiteContentService.save('copy.integration.failure', 'Uncommitted'),
        throwsA(isA<PostgrestException>()),
      );
      expect(
        SiteContentService.text('copy.integration.failure', 'fallback'),
        'Published',
      );
      expect(uploads, 0);
    },
    skip: !BackendService.configured,
  );
  testWidgets(
    'existing custom Content Studio headings restore without reloading their parent',
    (tester) async {
      await tester.runAsync(
        () => SiteContentService.save(
          'blueprint.title',
          'Custom blueprint heading',
        ),
      );
      final captured = SiteContentService.text(
        'blueprint.title',
        'Acquisition Blueprint',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SiteText(captured, contentKey: 'copy.test.legacy'),
          ),
        ),
      );
      expect(find.text('Custom blueprint heading'), findsOneWidget);
      await tester.runAsync(
        () => SiteContentService.reset(
          'blueprint.title',
          expected: 'Custom blueprint heading',
        ),
      );
      await tester.pump();
      expect(find.text('Acquisition Blueprint'), findsOneWidget);
    },
    skip: !BackendService.configured,
  );

  testWidgets(
    'published text and pictures survive changing bundled defaults and remounting the app',
    (tester) async {
      await tester.runAsync(() async {
        await SiteContentService.save('copy.test.permanent', 'Owner wording');
        final bytes = base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+a5p8AAAAASUVORK5CYII=',
        );
        final url = await SiteContentService.uploadImage(bytes, 'png');
        await SiteContentService.save('image.test.permanent', url);
      });
      final savedUrl = SiteContentService.published('image.test.permanent')!;
      Widget page(String fallback, String image) => MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              SiteText(
                fallback,
                contentKey: 'copy.test.permanent',
                literal: true,
              ),
              SiteImage(
                contentKey: 'image.test.permanent',
                original: Image.asset(image, width: 100, height: 80),
              ),
            ],
          ),
        ),
      );
      await tester.pumpWidget(
        page('Old default', 'assets/brand/pact-logo-dark.png'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Owner wording'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        page(
          'Completely redesigned default',
          'assets/brand/pact-logo-light.png',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Owner wording'), findsOneWidget);
      expect(find.text('Completely redesigned default'), findsNothing);
      final picture = tester.widget<Image>(
        find.byWidgetPredicate((w) => w is Image && w.image is NetworkImage),
      );
      expect((picture.image as NetworkImage).url, savedUrl);
      expect(uploads, 1);
      await tester.runAsync(SiteContentService.initialize);
      expect(SiteContentService.published('image.test.permanent'), savedUrl);
    },
    skip: !BackendService.configured,
  );
  testWidgets(
    'section visibility persists, restores and survives rejected saves',
    (tester) async {
      await tester.runAsync(
        () => Supabase.instance.client.auth.signInWithPassword(
          email: 'rw0882308@gmail.com',
          password: 'fixture',
        ),
      );
      const page = MaterialApp(
        home: Scaffold(
          body: SiteSection(
            id: 'test.consulting',
            label: 'Approach',
            child: Text('Saved section content'),
          ),
        ),
      );
      await tester.pumpWidget(page);
      SiteContentService.editing.value = true;
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hide section'));
      await tester.pumpAndSettle();
      expect(published['section.test.consulting.hidden'], 'true');
      expect(find.text('Saved section content'), findsNothing);
      SiteContentService.editing.value = false;
      await tester.pumpAndSettle();
      expect(find.text('Restore section'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(page);
      await tester.pumpAndSettle();
      expect(find.text('Saved section content'), findsNothing);
      SiteContentService.editing.value = true;
      await tester.pumpAndSettle();
      rejectWrites = true;
      await tester.tap(find.text('Restore section'));
      await tester.pumpAndSettle();
      expect(find.text('Saved section content'), findsNothing);
      rejectWrites = false;
      await tester.tap(find.text('Restore section'));
      await tester.pumpAndSettle();
      expect(find.text('Saved section content'), findsOneWidget);
      expect(published['section.test.consulting.hidden'], 'false');
    },
    skip: !BackendService.configured,
  );
  testWidgets(
    'Prepare keeps published overview and guide copy under their original keys',
    (tester) async {
      const overviewKey = 'learning.track.buying.prepare.body';
      final stage = prepareQuestionStage;
      final section = stage.questionById[stage.firstQuestion(null)]!.articleId;
      final articleKey = '${stage.articleKey(section)}.body';
      published[overviewKey] = 'Owner’s Prepare introduction';
      published[articleKey] = 'Owner’s revised Prepare guidance';
      await tester.runAsync(SiteContentService.initialize);

      final controller = LearningProfileController(
        SupabaseLearningProfileRepository(),
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LearningTrackLesson(
              track: LearningTrack.buying,
              section: 'prepare',
              videoOnLeft: false,
              questionDriven: true,
              profileController: controller,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(published[overviewKey]!), findsOneWidget);
      await tester.tap(find.byKey(const Key('discover-reading-help')));
      await tester.pumpAndSettle();
      expect(find.text(published[articleKey]!), findsOneWidget);
      expect(
        SiteContentService.text(articleKey, 'New bundled fallback'),
        published[articleKey],
      );
      published.remove(overviewKey);
      published.remove(articleKey);
      await tester.runAsync(SiteContentService.initialize);
    },
    skip: !BackendService.configured,
  );

  testWidgets(
    'learning track overrides remain separate when switching tracks',
    (tester) async {
      published['learning.track.buying.roadmap.body'] = 'Owner buying roadmap';
      published['learning.track.succession.roadmap.body'] =
          'Owner succession roadmap';
      published['learning.home.title'] =
          'Retired welcome card remains recoverable';
      await tester.runAsync(SiteContentService.initialize);
      Future<void> showTrack(LearningTrack track) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: LearningTrackLesson(
                track: track,
                section: 'roadmap',
                videoOnLeft: false,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await showTrack(LearningTrack.buying);
      expect(find.text('Owner buying roadmap'), findsOneWidget);
      expect(find.text('Owner succession roadmap'), findsNothing);
      await showTrack(LearningTrack.succession);
      expect(find.text('Owner succession roadmap'), findsOneWidget);
      expect(find.text('Owner buying roadmap'), findsNothing);
      await showTrack(LearningTrack.transfer);
      expect(
        find.text(learningTrackCopy['learning.track.transfer.roadmap.body']!),
        findsOneWidget,
      );
      await showTrack(LearningTrack.buying);
      expect(find.text('Owner buying roadmap'), findsOneWidget);
      expect(
        SiteContentService.published('learning.home.title'),
        'Retired welcome card remains recoverable',
      );
      expect(tester.takeException(), isNull);
    },
    skip: !BackendService.configured,
  );
  testWidgets(
    'new lesson template retains published Discover overview and question slots',
    (tester) async {
      published['learning.track.buying.discover.body'] =
          'Published owner Discover introduction';
      published['learning.curriculum.buying.discover.ownership-pathways.body'] =
          'Published pathway lesson';
      await tester.runAsync(SiteContentService.initialize);
      final controller = LearningProfileController(
        SupabaseLearningProfileRepository(),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LearningTrackLesson(
              track: LearningTrack.buying,
              section: 'discover',
              videoOnLeft: false,
              profileController: controller,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Published owner Discover introduction'),
        findsOneWidget,
      );
      expect(find.text('Published pathway lesson'), findsOneWidget);
      expect(
        find.text(learningTrackCopy['learning.track.buying.discover.body']!),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
    },
    skip: !BackendService.configured,
  );
  testWidgets(
    'interleaved bubbles retain the entire published body and question title',
    (tester) async {
      const bodyKey = 'learning.curriculum.buying.discover.motivations.body';
      const ownerCopy =
          'Our first reason. Our life priorities. Our current interest. Our plans may change.';
      published[bodyKey] = ownerCopy;
      published['learning.question.discover.life_priorities.title'] =
          'Our saved priorities question';
      await tester.runAsync(SiteContentService.initialize);
      final controller = LearningProfileController(
        SupabaseLearningProfileRepository(),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LearningTrackLesson(
              track: LearningTrack.buying,
              section: 'discover',
              videoOnLeft: false,
              lessonId: 'motivations',
              profileController: controller,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final rendered = tester
          .widgetList<Text>(
            find.descendant(
              of: find.byType(LearningReadingPassage),
              matching: find.byType(Text),
            ),
          )
          .map((text) => text.data ?? '')
          .join();
      expect(rendered, ownerCopy);
      expect(find.text('Our saved priorities question'), findsOneWidget);
      expect(SiteContentService.published(bodyKey), ownerCopy);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
    },
    skip: !BackendService.configured,
  );
  testWidgets(
    'question-led reading help retains published article and canonical question edits',
    (tester) async {
      tester.view.physicalSize = const Size(1300, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const articleKey =
          'learning.curriculum.buying.discover.ownership-models.body';
      published[articleKey] =
          'Our published ownership article survives the question-led redesign.';
      published['learning.question.discover.ownership_models.title'] =
          'Our saved ownership question';
      await tester.runAsync(SiteContentService.initialize);
      final controller = LearningProfileController(
        SupabaseLearningProfileRepository(),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DiscoverQuestionJourney(
              controller: controller,
              screenId: 'ownership-models',
              onNavigate: (_) {},
              onPrepare: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Our saved ownership question'), findsOneWidget);
      await tester.tap(find.byKey(const Key('discover-reading-help')));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Our published ownership article survives the question-led redesign.',
        ),
        findsOneWidget,
      );
      expect(
        SiteContentService.published(articleKey),
        'Our published ownership article survives the question-led redesign.',
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
    },
    skip: !BackendService.configured,
  );
  testWidgets(
    'Transaction Room retains the original owner heading ID',
    (tester) async {
      published['transaction.library.title'] = 'Our saved document workspace';
      await tester.runAsync(SiteContentService.initialize);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: TransactionRoomPanel()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Our saved document workspace'), findsOneWidget);
      expect(find.text('Transaction Room'), findsNothing);
      expect(find.text('DOWNLOAD EDITABLE TEMPLATE'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
    skip: !BackendService.configured,
  );
  test(
    'requested logo replacement preserves conflicts, other edits and later restorations',
    () async {
      await Supabase.instance.client.auth.signInWithPassword(
        email: 'rw0882308@gmail.com',
        password: 'fixture',
      );
      published.addAll(RequestedLogoUpdate.previous);
      published.remove(RequestedLogoUpdate.marker);
      published['owner.unrelated.copy'] = 'Keep this';
      await SiteContentService.initialize();
      rejectWrites = true;
      await RequestedLogoUpdate.publishIfNeeded();
      expect(
        published['image.brand_logo.m1'],
        RequestedLogoUpdate.previous['image.brand_logo.m1'],
      );
      expect(published.containsKey(RequestedLogoUpdate.marker), false);
      expect(
        RequestedLogoUpdate.usesRequestedArtwork(
          'image.brand_logo.m1',
          published['image.brand_logo.m1'],
        ),
        isTrue,
      );
      expect(
        RequestedLogoUpdate.usesRequestedArtwork(
          'image.brand_logo.m1',
          'https://example.com/later-owner-logo.png',
        ),
        isFalse,
      );
      rejectWrites = false;
      await RequestedLogoUpdate.publishIfNeeded();
      final replacement = published[RequestedLogoUpdate.marker];
      expect(replacement, contains(RequestedLogoUpdate.filePrefix));
      expect(published['image.brand_logo.m1'], replacement);
      expect(published['image.brand_logo.m2'], replacement);
      expect(published['owner.unrelated.copy'], 'Keep this');
      published['image.brand_logo.m1'] =
          RequestedLogoUpdate.previous['image.brand_logo.m1']!;
      await SiteContentService.initialize();
      final before = uploads;
      await RequestedLogoUpdate.publishIfNeeded();
      expect(uploads, before);
      expect(
        RequestedLogoUpdate.usesRequestedArtwork(
          'image.brand_logo.m1',
          published['image.brand_logo.m1'],
        ),
        isFalse,
      );
      expect(
        published['image.brand_logo.m1'],
        RequestedLogoUpdate.previous['image.brand_logo.m1'],
      );
    },
    skip: !BackendService.configured,
  );
  testWidgets(
    'calendar uses saved link and only published replay URLs become watch buttons',
    (tester) async {
      published['consulting.booking.cal_url'] =
          'https://cal.com/owner/saved-event';
      published['webinars.replay.0.title'] = 'An actual owner recording';
      published['webinars.replay.0.url'] =
          'https://video.example.com/approved-session';
      published['webinars.replay.1.url'] = 'javascript:alert(1)';
      await SiteContentService.initialize();
      final opened = <Uri>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  CalBookingPanel(
                    openCalendar: (uri) async {
                      opened.add(uri);
                      return true;
                    },
                  ),
                  WebinarResourceLibrary(
                    open: (uri) async {
                      opened.add(uri);
                      return true;
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final chat = find.byKey(const ValueKey('consulting-chat-button'));
      await tester.ensureVisible(chat);
      await tester.tap(chat);
      await tester.pumpAndSettle();
      final replay = find.byKey(const ValueKey('webinar-replay-0'));
      expect(replay, findsOneWidget);
      expect(find.byKey(const ValueKey('webinar-replay-1')), findsNothing);
      expect(find.text('An actual owner recording'), findsOneWidget);
      await tester.ensureVisible(replay);
      await tester.tap(replay);
      await tester.pumpAndSettle();
      expect(opened.map((u) => u.toString()), [
        'https://cal.com/owner/saved-event',
        'https://video.example.com/approved-session',
      ]);
      await tester.pumpWidget(const SizedBox.shrink());
    },
    skip: !BackendService.configured,
  );

  testWidgets(
    'confirmed session keeps its own speaker and three takeaways',
    (tester) async {
      const id = '11111111-1111-4111-8111-111111111111';
      published['webinars.session.$id.speaker'] = 'Confirmed speaker';
      for (var i = 0; i < 3; i++)
        published['webinars.session.$id.takeaway.$i'] = 'Confirmed takeaway $i';
      await SiteContentService.initialize();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: WebinarFeaturedSession(
                next: ScheduledWebinar(
                  id: id,
                  title: 'Confirmed session',
                  startsAt: DateTime.now().add(const Duration(days: 1)),
                  endsAt: DateTime.now().add(const Duration(days: 1, hours: 1)),
                  scheduleLabel: 'Confirmed date',
                ),
                loading: false,
                failed: false,
                onJoin: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Confirmed speaker'), findsOneWidget);
      expect(find.text('Daniela Fischer'), findsNothing);
      for (var i = 0; i < 3; i++)
        expect(find.text('Confirmed takeaway $i'), findsOneWidget);
      expect(find.text('PROPOSED 2027 PROGRAMME'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    },
    skip: !BackendService.configured,
  );

  test(
    'requested Pactus header logo retains footer and later owner uploads',
    () async {
      published.addAll(RequestedPactusLogoUpdate.previous);
      published.remove(RequestedPactusLogoUpdate.marker);
      published['image.brand_logo.m2'] = 'https://example.com/owner-footer.png';
      await SiteContentService.initialize();
      rejectWrites = true;
      await RequestedPactusLogoUpdate.publishIfNeeded();
      expect(
        published['image.brand_logo.m1'],
        RequestedPactusLogoUpdate.previous['image.brand_logo.m1'],
      );
      expect(
        SiteContentService.published('image.brand_logo.m1'),
        published['image.brand_logo.m1'],
      );
      expect(published.containsKey(RequestedPactusLogoUpdate.marker), false);
      rejectWrites = false;
      await RequestedPactusLogoUpdate.publishIfNeeded();
      expect(
        published['image.brand_logo.m1'],
        contains(RequestedPactusLogoUpdate.filePrefix),
      );
      expect(
        published['image.brand_logo.m2'],
        'https://example.com/owner-footer.png',
      );
      published['image.brand_logo.m1'] =
          'https://example.com/later-pactus-logo.png';
      await SiteContentService.initialize();
      final before = uploads;
      await RequestedPactusLogoUpdate.publishIfNeeded();
      expect(uploads, before);
      expect(
        published['image.brand_logo.m1'],
        'https://example.com/later-pactus-logo.png',
      );
    },
    skip: !BackendService.configured,
  );
  testWidgets(
    'Pactus fallback preserves published logos under their permanent slots',
    (tester) async {
      published.addAll(RequestedLogoUpdate.previous);
      published.remove(RequestedLogoUpdate.marker);
      await SiteContentService.initialize();
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: AffinityLogo(size: 100, dark: false)),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is NetworkImage &&
              (widget.image as NetworkImage).url ==
                  RequestedLogoUpdate.previous['image.brand_logo.m1'],
        ),
        findsOneWidget,
      );

      expect(
        published['image.brand_logo.m1'],
        RequestedLogoUpdate.previous['image.brand_logo.m1'],
      );
      expect(
        published['image.brand_logo.m2'],
        RequestedLogoUpdate.previous['image.brand_logo.m2'],
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
    skip: !BackendService.configured,
  );
}
