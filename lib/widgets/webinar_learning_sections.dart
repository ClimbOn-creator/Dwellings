import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/webinar_content.dart';
import '../models/webinar_programme.dart';
import '../models/webinar_schedule.dart';
import '../services/site_content_service.dart';
import '../theme/pact_brand.dart';
import 'site_copy_text.dart';
import 'site_text.dart';

Widget webinarCopyText(
  String key, {
  double size = 18,
  FontWeight? weight,
  Color color = PactBrand.navy,
}) => SiteCopyText(
  key,
  webinarCopy[key]!,
  style: TextStyle(
    fontFamily: 'PactInter',
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: size > 30 ? 1.2 : 1.55,
  ),
);

/// Only explicit public HTTPS replay links can be launched from saved copy.
Uri? webinarReplayUri(String value) {
  final uri = Uri.tryParse(value.trim());
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty ||
      (uri.hasPort && uri.port != 443)) {
    return null;
  }
  return uri;
}

Uri webinarWorksheetUri(String id) {
  if (!webinarWorksheetIds.contains(id)) throw ArgumentError.value(id);
  final path = '/worksheets/pactus-$id.pdf';
  return kIsWeb ? Uri.base.resolve(path) : Uri.https('pactus.ca', path);
}

Future<bool> openWebinarResource(Uri uri) => launchUrl(
  uri,
  mode: LaunchMode.externalApplication,
  webOnlyWindowName: '_blank',
);
Future<void> _openResource(
  BuildContext context,
  Uri uri,
  Future<bool> Function(Uri) open,
) async {
  try {
    if (!await open(uri)) throw StateError('Could not open resource');
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This resource could not open. Please try again.'),
        ),
      );
    }
  }
}

class WebinarFeaturedSession extends StatelessWidget {
  const WebinarFeaturedSession({
    super.key,
    this.next,
    required this.loading,
    required this.failed,
    required this.onJoin,
  });
  final ScheduledWebinar? next;
  final bool loading, failed;
  final VoidCallback onJoin;
  Widget _live(String key, String value, double size) => SiteText(
    webinarCopy[key]!,
    contentKey: key,
    templateValues: {'value1': value},
    style: TextStyle(
      fontFamily: 'PactInter',
      fontSize: size,
      color: PactBrand.navy,
      height: 1.25,
    ),
  );
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: SiteContentService.revision,
    builder: (context, _, _) => ValueListenableBuilder<bool>(
      valueListenable: SiteContentService.editing,
      builder: (context, editing, _) {
        const planned = 'webinars.programme.first-acquisition';
        final actual = next;
        final prefix = actual == null
            ? planned
            : 'webinars.session.${actual.id}';
        final ready = actual != null || (!loading && !failed);
        final takeawaysReady =
            actual == null ||
            List.generate(
              3,
              (i) =>
                  SiteContentService.published(
                    '$prefix.takeaway.$i',
                  )?.trim().isNotEmpty ==
                  true,
            ).every((v) => v);
        return Container(
          key: const Key('webinar-featured-session'),
          padding: EdgeInsets.all(
            MediaQuery.sizeOf(context).width < 700 ? 26 : 44,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: .96),
                PactBrand.blueWash.withValues(alpha: .75),
              ],
            ),
            border: Border.all(color: Colors.white),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              webinarCopyText(
                actual == null
                    ? 'webinars.programme.status'
                    : 'webinars.public.next.eyebrow',
                size: 13,
                weight: FontWeight.w600,
                color: PactBrand.blue,
              ),
              const SizedBox(height: 24),
              if (ready) ...[
                if (actual == null)
                  webinarCopyText(
                    '$planned.title',
                    size: 36,
                    weight: FontWeight.w500,
                  )
                else
                  _live('webinars.public.next.event', actual.title, 36),
                const SizedBox(height: 18),
                if (actual == null) ...[
                  webinarCopyText('$planned.date', size: 23),
                  const SizedBox(height: 8),
                  webinarCopyText('webinars.programme.note', size: 15),
                ] else
                  _live('webinars.public.next.time', actual.scheduleLabel, 23),
                const SizedBox(height: 22),
                SiteCopyText(
                  '$prefix.speaker',
                  actual == null
                      ? webinarCopy['$planned.speaker']!
                      : webinarCopy['webinars.feature.speaker.pending']!,
                  style: const TextStyle(
                    fontFamily: 'PactInter',
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    color: PactBrand.navy,
                  ),
                ),
                const SizedBox(height: 28),
                webinarCopyText(
                  'webinars.feature.takeaways',
                  size: 22,
                  weight: FontWeight.w500,
                ),
                const SizedBox(height: 14),
                if (takeawaysReady || editing)
                  for (var i = 0; i < 3; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '0${i + 1}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: PactBrand.blue,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: SiteCopyText(
                              '$prefix.takeaway.$i',
                              actual == null
                                  ? webinarCopy['$planned.takeaway.$i']!
                                  : 'Add session takeaway ${i + 1}',
                              style: const TextStyle(
                                fontFamily: 'PactInter',
                                fontSize: 18,
                                height: 1.55,
                                color: PactBrand.navy,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                else
                  webinarCopyText(
                    'webinars.feature.takeaways.pending',
                    size: 16,
                  ),
              ] else
                webinarCopyText(
                  failed
                      ? 'webinars.public.next.unavailable'
                      : 'webinars.public.next.loading',
                  size: 26,
                ),
              if (actual == null && !loading && !failed) ...[
                const SizedBox(height: 16),
                webinarCopyText('webinars.public.next.pending', size: 15),
              ],
              const SizedBox(height: 28),
              FilledButton(
                key: const ValueKey('webinar-join-button'),
                onPressed: onJoin,
                child: webinarCopyText(
                  actual == null
                      ? 'webinars.programme.updates.action'
                      : 'webinars.public.action',
                  size: 16,
                  weight: FontWeight.w500,
                  color: PactBrand.white,
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

class WebinarProgramme extends StatelessWidget {
  const WebinarProgramme({super.key});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      webinarCopyText(
        'webinars.programme.title',
        size: 38,
        weight: FontWeight.w500,
      ),
      const SizedBox(height: 20),
      webinarCopyText('webinars.programme.body'),
      const SizedBox(height: 14),
      webinarCopyText('webinars.programme.note', size: 15),
      const SizedBox(height: 30),
      LayoutBuilder(
        builder: (context, box) {
          final columns = box.maxWidth >= 1000
              ? 3
              : box.maxWidth >= 620
              ? 2
              : 1;
          final width = (box.maxWidth - (columns - 1) * 20) / columns;
          return Wrap(
            spacing: 20,
            runSpacing: 20,
            children: [
              for (var i = 0; i < webinarProgrammeIds.length; i++)
                SizedBox(
                  width: width,
                  child: _ProgrammeCard(
                    id: webinarProgrammeIds[i],
                    number: i + 1,
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
}

class _ProgrammeCard extends StatelessWidget {
  const _ProgrammeCard({required this.id, required this.number});
  final String id;
  final int number;
  @override
  Widget build(BuildContext context) {
    final key = 'webinars.programme.$id';
    return Container(
      key: ValueKey('webinar-programme-$id'),
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .7),
        border: Border.all(color: Colors.white),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '0$number',
            style: const TextStyle(fontSize: 16, color: PactBrand.blue),
          ),
          const SizedBox(height: 18),
          webinarCopyText(
            '$key.stage',
            size: 13,
            weight: FontWeight.w600,
            color: PactBrand.blue,
          ),
          const SizedBox(height: 12),
          webinarCopyText('$key.title', size: 25, weight: FontWeight.w500),
          const SizedBox(height: 18),
          webinarCopyText('$key.body', size: 17),
          const SizedBox(height: 24),
          webinarCopyText('$key.date', size: 18, weight: FontWeight.w600),
          const SizedBox(height: 8),
          webinarCopyText('$key.speaker', size: 15),
        ],
      ),
    );
  }
}

class WebinarResourceLibrary extends StatelessWidget {
  const WebinarResourceLibrary({super.key, this.open = openWebinarResource});
  final Future<bool> Function(Uri) open;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: SiteContentService.revision,
    builder: (context, _, _) => ValueListenableBuilder<bool>(
      valueListenable: SiteContentService.editing,
      builder: (context, editing, _) {
        final replays = [
          for (var i = 0; i < 3; i++)
            if (webinarReplayUri(
                  SiteContentService.published('webinars.replay.$i.url') ?? '',
                ) !=
                null)
              i,
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            webinarCopyText(
              'webinars.library.title',
              size: 38,
              weight: FontWeight.w500,
            ),
            const SizedBox(height: 20),
            webinarCopyText('webinars.library.body'),
            const SizedBox(height: 36),
            webinarCopyText(
              'webinars.library.worksheets',
              size: 26,
              weight: FontWeight.w500,
            ),
            const SizedBox(height: 22),
            for (final id in webinarWorksheetIds)
              _ResourceCard(
                title: 'webinars.worksheet.$id.title',
                body: 'webinars.worksheet.$id.body',
                action: 'webinars.library.download',
                actionKey: 'webinar-worksheet-$id',
                onPressed: () =>
                    _openResource(context, webinarWorksheetUri(id), open),
              ),
            const SizedBox(height: 32),
            webinarCopyText(
              'webinars.library.replays',
              size: 26,
              weight: FontWeight.w500,
            ),
            const SizedBox(height: 22),
            if (replays.isEmpty)
              webinarCopyText('webinars.library.replays.pending'),
            for (final i in replays)
              _ResourceCard(
                title: 'webinars.replay.$i.title',
                body: 'webinars.replay.$i.body',
                action: 'webinars.library.watch',
                actionKey: 'webinar-replay-$i',
                onPressed: () {
                  final uri = webinarReplayUri(
                    SiteContentService.published('webinars.replay.$i.url') ??
                        '',
                  );
                  if (uri != null) _openResource(context, uri, open);
                },
              ),
            if (editing) ...[
              const SizedBox(height: 24),
              const Text(
                'Replay links · publish only recordings approved for public viewing. Add an HTTPS recording URL; the replay appears automatically.',
              ),
              for (var i = 0; i < 3; i++)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SiteCopyText(
                        'webinars.replay.$i.title',
                        'Replay ${i + 1} title',
                      ),
                      SiteCopyText(
                        'webinars.replay.$i.body',
                        'Replay ${i + 1} summary',
                      ),
                      SiteCopyText('webinars.replay.$i.url', ''),
                    ],
                  ),
                ),
            ],
          ],
        );
      },
    ),
  );
}

class _ResourceCard extends StatelessWidget {
  const _ResourceCard({
    required this.title,
    required this.body,
    required this.action,
    required this.actionKey,
    required this.onPressed,
  });
  final String title, body, action, actionKey;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(26),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .75),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SiteCopyText(
          title,
          webinarCopy[title]?.isNotEmpty == true
              ? webinarCopy[title]!
              : 'Session replay',
          style: const TextStyle(
            fontFamily: 'PactInter',
            fontSize: 23,
            fontWeight: FontWeight.w500,
            color: PactBrand.navy,
          ),
        ),
        const SizedBox(height: 12),
        webinarCopyText(body, size: 17),
        const SizedBox(height: 22),
        OutlinedButton(
          key: ValueKey(actionKey),
          onPressed: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: webinarCopyText(action, size: 16, weight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

class WebinarFaq extends StatelessWidget {
  const WebinarFaq({super.key});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      webinarCopyText('webinars.faq.title', size: 38, weight: FontWeight.w500),
      const SizedBox(height: 24),
      for (var i = 0; i < 4; i++)
        ExpansionTile(
          key: ValueKey('webinar-faq-$i'),
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: 24),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          title: webinarCopyText(
            'webinars.faq.$i.question',
            size: 21,
            weight: FontWeight.w500,
          ),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: webinarCopyText('webinars.faq.$i.answer', size: 18),
            ),
          ],
        ),
    ],
  );
}
