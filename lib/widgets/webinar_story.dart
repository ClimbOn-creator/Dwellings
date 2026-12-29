import 'site_parallax_image.dart';
import 'webinar_admin_link.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../models/webinar_content.dart';
import '../models/webinar_schedule.dart';
import '../services/webinar_signup_service.dart';
import '../theme/pact_brand.dart';
import 'gentle_entrance.dart';
import 'site_copy_text.dart';
import 'site_text.dart';

class WebinarStory extends StatefulWidget {
  const WebinarStory({
    super.key,
    required this.controller,
    this.loadSnapshot = WebinarSignupService.snapshot,
  });
  final ScrollController controller;
  final Future<WebinarSnapshot> Function() loadSnapshot;
  @override
  State<WebinarStory> createState() => _WebinarStoryState();
}

class _WebinarStoryState extends State<WebinarStory> {
  WebinarSnapshot? _snapshot;
  Timer? _timer;
  bool _refreshing = false, _failed = false;
  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted && TickerMode.valuesOf(context).enabled) _refresh();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (_refreshing) return;
    _refreshing = true;
    try {
      final data = await widget.loadSnapshot();
      if (mounted) {
        setState(() {
          _snapshot = data;
          _failed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      _refreshing = false;
    }
  }

  Widget _copy(
    String key, {
    double size = 18,
    FontWeight weight = FontWeight.w400,
    Color color = PactBrand.navy,
    double? lineHeight,
  }) => SiteCopyText(
    key,
    webinarCopy[key]!,
    style: TextStyle(
      fontFamily: 'PactInter',
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: lineHeight ?? (size > 32 ? 1.12 : 1.6),
    ),
  );
  Widget _live(
    String key,
    String value, {
    double size = 24,
    Color color = PactBrand.navy,
  }) => SiteText(
    webinarCopy[key]!,
    contentKey: key,
    templateValues: {'value1': value},
    style: TextStyle(
      fontFamily: 'PactInter',
      fontSize: size,
      color: color,
      height: 1.3,
    ),
  );
  Widget _reveal(Widget child, {int delay = 0, bool picture = false}) =>
      GentleEntrance(
        controller: widget.controller,
        delay: Duration(milliseconds: delay),
        picture: picture,
        child: child,
      );
  Widget _stat(String label, int? value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _live(
        'webinars.public.stats.value',
        value?.toString() ?? '—',
        size: 72,
        color: PactBrand.blue,
      ),
      const SizedBox(height: 8),
      _copy(label, size: 20, weight: FontWeight.w500),
    ],
  );
  Widget _explanation() => LayoutBuilder(
    builder: (context, box) {
      final sideBySide = box.maxWidth >= 760;
      final photoWidth = sideBySide
          ? (box.maxWidth * .29).clamp(220.0, 300.0)
          : 230.0;
      final photo = GentleEntrance(
        controller: widget.controller,
        picture: true,
        delay: const Duration(milliseconds: 180),
        child: SizedBox(
          key: const ValueKey('webinar-explanation-photo'),
          width: photoWidth,
          child: Padding(
            padding: EdgeInsets.only(top: sideBySide ? 76 : 0),
            child: Stack(
              children: [
                Positioned.fill(
                  left: 14,
                  top: 14,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: PactBrand.navy.withValues(alpha: .16),
                      ),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 14, bottom: 14),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: SiteParallaxImage(
                      controller: widget.controller,
                      contentKey: 'image.webinars.explanation',
                      asset: 'assets/images/commercial-atrium.jpg',
                      maxTravel: 0,
                      scrollFactor: 0,
                      child: SizedBox(
                        height: photoWidth * 1.25,
                        width: double.infinity,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      final words = ConstrainedBox(
        key: const ValueKey('webinar-explanation-copy'),
        constraints: const BoxConstraints(maxWidth: 600),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _reveal(
              _copy(
                'webinars.public.explanation.title',
                size: sideBySide ? 36 : 30,
                weight: FontWeight.w500,
                lineHeight: 1.2,
              ),
            ),
            const SizedBox(height: 36),
            _reveal(
              _copy(
                'webinars.public.explanation.body',
                size: 18,
                lineHeight: 1.95,
              ),
              delay: 160,
            ),
            const SizedBox(height: 36),
            _reveal(
              _copy(
                'webinars.public.explanation.audience',
                size: 18,
                lineHeight: 1.95,
              ),
              delay: 220,
            ),
          ],
        ),
      );
      if (!sideBySide) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [photo, const SizedBox(height: 44), words],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          photo,
          SizedBox(width: (box.maxWidth * .07).clamp(48.0, 88.0)),
          Expanded(
            child: Align(alignment: Alignment.topLeft, child: words),
          ),
        ],
      );
    },
  );

  Future<void> _join() async {
    unawaited(_refresh());
    if (!mounted) return;
    final scheduled = _snapshot?.next;
    final event =
        scheduled != null && scheduled.startsAt.isAfter(DateTime.now())
        ? scheduled
        : null;
    await showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: PactBrand.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 580),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      tooltip: 'Close registration',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ),
                  WebinarSignupForm(webinar: event),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final compact = box.maxWidth < 800;
      final next = _snapshot?.next;
      final upcoming = next != null && next.startsAt.isAfter(DateTime.now());
      final hero = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _reveal(
            _copy('webinars.public.eyebrow', size: 13, weight: FontWeight.w600),
          ),
          const SizedBox(height: 28),
          _reveal(
            _copy(
              'webinars.public.title',
              size: compact ? 46 : 76,
              weight: FontWeight.w500,
            ),
            delay: 80,
          ),
          const SizedBox(height: 28),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: _reveal(
              _copy('webinars.public.intro', size: 20),
              delay: 180,
            ),
          ),
          const SizedBox(height: 20),
          _reveal(_copy('webinars.public.format', size: 15), delay: 260),
        ],
      );
      final stats = _reveal(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stat('webinars.public.stats.webinars', _snapshot?.webinarsOffered),
            const SizedBox(height: 32),
            _stat('webinars.public.stats.people', _snapshot?.peopleHelped),
          ],
        ),
        delay: 180,
      );
      return Theme(
        data: Theme.of(context).copyWith(
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: PactBrand.navy,
              foregroundColor: PactBrand.white,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
            ),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            compact ? 24 : box.maxWidth * .09,
            180,
            compact ? 24 : box.maxWidth * .09,
            100,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              compact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [hero, const SizedBox(height: 48), stats],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(flex: 3, child: hero),
                        const SizedBox(width: 72),
                        Expanded(flex: 2, child: stats),
                      ],
                    ),
              const SizedBox(height: 80),
              _reveal(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _copy(
                      'webinars.public.next.eyebrow',
                      size: 13,
                      weight: FontWeight.w600,
                    ),
                    const SizedBox(height: 18),
                    if (upcoming) ...[
                      _live(
                        'webinars.public.next.event',
                        next.title,
                        size: compact ? 28 : 38,
                      ),
                      const SizedBox(height: 12),
                      _live(
                        'webinars.public.next.time',
                        next.scheduleLabel,
                        size: compact ? 21 : 26,
                      ),
                    ] else
                      _copy(
                        _failed
                            ? 'webinars.public.next.unavailable'
                            : _snapshot == null
                            ? 'webinars.public.next.loading'
                            : 'webinars.public.next.pending',
                        size: compact ? 26 : 34,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 80),
              _explanation(),
              const SizedBox(height: 64),
              _reveal(
                _copy(
                  'webinars.public.benefits.title',
                  size: compact ? 30 : 42,
                  weight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 32),
              for (var i = 0; i < 3; i++)
                _reveal(
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 22),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 6, right: 24),
                          child: Text(
                            '0${i + 1}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: PactBrand.blue,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _copy(
                                'webinars.public.benefit.$i.title',
                                size: 25,
                                weight: FontWeight.w500,
                              ),
                              const SizedBox(height: 12),
                              _copy('webinars.public.benefit.$i.body'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 52),
              _reveal(
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton(
                    key: const ValueKey('webinar-join-button'),
                    onPressed: _join,
                    child: _copy(
                      'webinars.public.action',
                      size: 16,
                      weight: FontWeight.w500,
                      color: PactBrand.white,
                    ),
                  ),
                ),
              ),
              const WebinarAdminLink(),
            ],
          ),
        ),
      );
    },
  );
}

class WebinarSignupForm extends StatefulWidget {
  const WebinarSignupForm({
    super.key,
    this.checkAvailability = WebinarSignupService.available,
    this.submit,
    this.webinar,
  });
  final ScheduledWebinar? webinar;
  final Future<bool> Function() checkAvailability;
  final Future<void> Function({
    required String name,
    required String email,
    required String phone,
  })?
  submit;
  @override
  State<WebinarSignupForm> createState() => _WebinarSignupFormState();
}

class _WebinarSignupFormState extends State<WebinarSignupForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(),
      _email = TextEditingController(),
      _phone = TextEditingController();
  bool? _available;
  bool _consent = false, _busy = false, _sent = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    try {
      final available = await widget.checkAvailability();
      if (mounted) setState(() => _available = available);
    } catch (_) {
      if (mounted) setState(() => _available = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Widget _copy(String key, {double size = 16, Color color = PactBrand.navy}) =>
      SiteCopyText(
        key,
        webinarCopy[key]!,
        style: TextStyle(
          fontFamily: 'PactInter',
          fontSize: size,
          color: color,
          height: 1.5,
        ),
      );
  Future<void> _submit() async {
    if (_busy || !_consent || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final submit =
          widget.submit ??
          ({
            required String name,
            required String email,
            required String phone,
          }) => WebinarSignupService.signup(
            name: name,
            email: email,
            phone: phone,
            webinarId: widget.webinar?.id,
          );
      await submit(
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
      );
      if (mounted) {
        _name.clear();
        _email.clear();
        _phone.clear();
        setState(() => _sent = true);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'Your request could not be sent. Please try again shortly.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _copy(
        widget.webinar == null
            ? 'webinars.public.signup.title'
            : 'webinars.registration.title',
        size: 30,
      ),
      const SizedBox(height: 16),
      if (widget.webinar == null)
        _copy('webinars.public.signup.body')
      else
        Text(
          '${widget.webinar!.title}\n${widget.webinar!.scheduleLabel}',
          style: const TextStyle(
            fontSize: 16,
            height: 1.5,
            color: PactBrand.navy,
          ),
        ),
      const SizedBox(height: 28),
      if (_available == null) const LinearProgressIndicator(),
      if (_available == false) _copy('webinars.public.signup.unavailable'),
      if (_sent)
        Semantics(
          liveRegion: true,
          child: _copy(
            widget.webinar == null
                ? 'webinars.public.signup.success'
                : 'webinars.registration.success',
          ),
        ),
      if (_available == true && !_sent)
        Form(
          key: _form,
          child: Column(
            children: [
              TextFormField(
                key: const ValueKey('webinar-signup-name'),
                controller: _name,
                maxLength: 100,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                decoration: InputDecoration(
                  label: _copy('webinars.public.signup.name'),
                  counterText: '',
                ),
                validator: (s) =>
                    s == null || s.trim().isEmpty ? 'Enter your name.' : null,
              ),
              const SizedBox(height: 18),
              TextFormField(
                key: const ValueKey('webinar-signup-email'),
                controller: _email,
                maxLength: 254,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(
                  label: _copy('webinars.public.signup.email'),
                  counterText: '',
                ),
                validator: (s) =>
                    s == null ||
                        !RegExp(
                          r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                        ).hasMatch(s.trim())
                    ? 'Enter a valid email.'
                    : null,
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _phone,
                maxLength: 40,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumber],
                decoration: InputDecoration(
                  label: _copy('webinars.public.signup.phone'),
                  counterText: '',
                ),
              ),
              const SizedBox(height: 20),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _consent,
                onChanged: _busy
                    ? null
                    : (value) => setState(() => _consent = value ?? false),
                title: _copy(
                  widget.webinar == null
                      ? 'webinars.public.signup.consent'
                      : 'webinars.registration.consent',
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  key: const ValueKey('webinar-signup-submit'),
                  onPressed: _busy || !_consent ? null : _submit,
                  child: _busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: PactBrand.white,
                          ),
                        )
                      : _copy(
                          widget.webinar == null
                              ? 'webinars.public.signup.submit'
                              : 'webinars.registration.submit',
                          color: PactBrand.white,
                        ),
                ),
              ),
            ],
          ),
        ),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Semantics(liveRegion: true, child: Text(_error!)),
        ),
      const SizedBox(height: 20),
      _copy(
        widget.webinar == null
            ? 'webinars.public.signup.privacy'
            : 'webinars.registration.privacy',
        size: 13,
      ),
    ],
  );
}
