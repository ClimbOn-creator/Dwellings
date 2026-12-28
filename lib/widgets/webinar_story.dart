import 'package:flutter/material.dart';
import '../models/webinar_content.dart';
import '../services/webinar_signup_service.dart';
import '../theme/pact_brand.dart';
import 'marketing_motion.dart';
import 'site_copy_text.dart';

class WebinarStory extends StatefulWidget {
  const WebinarStory({
    super.key,
    required this.controller,
    required this.onConsulting,
  });
  final ScrollController controller;
  final VoidCallback onConsulting;
  @override
  State<WebinarStory> createState() => _WebinarStoryState();
}

class _WebinarStoryState extends State<WebinarStory> {
  final _signup = GlobalKey();
  ScrollController get controller => widget.controller;
  VoidCallback get onConsulting => widget.onConsulting;
  Widget _copy(
    String key, {
    double size = 18,
    FontWeight weight = FontWeight.w400,
    Color color = PactBrand.navy,
  }) => SiteCopyText(
    key,
    webinarCopy[key]!,
    style: TextStyle(
      fontFamily: 'PactInter',
      color: color,
      fontSize: size,
      fontWeight: weight,
      height: size > 32 ? 1.12 : 1.6,
    ),
  );
  Widget _reveal(Widget child) =>
      MarketingReveal(controller: controller, child: child);
  void _showSignup(BuildContext context) {
    final target = _signup.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 650),
        alignment: .08,
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final compact = box.maxWidth < 800;
      final hero = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _copy('webinars.public.eyebrow', size: 13, weight: FontWeight.w600),
          const SizedBox(height: 28),
          _copy(
            'webinars.public.title',
            size: compact ? 46 : 76,
            weight: FontWeight.w500,
          ),
          const SizedBox(height: 28),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: _copy('webinars.public.intro', size: 20),
          ),
          const SizedBox(height: 32),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            children: [
              FilledButton(
                onPressed: () => _showSignup(context),
                child: _copy(
                  'webinars.public.action',
                  size: 16,
                  weight: FontWeight.w500,
                  color: PactBrand.white,
                ),
              ),
              TextButton(
                onPressed: onConsulting,
                child: _copy(
                  'webinars.public.consulting.action',
                  size: 16,
                  weight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      );
      final rhythm = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '06',
            semanticsLabel: 'Six',
            style: TextStyle(
              fontFamily: 'PactInter',
              fontSize: 116,
              fontWeight: FontWeight.w300,
              color: PactBrand.blue,
              height: 1,
            ),
          ),
          const SizedBox(height: 20),
          _copy('webinars.public.frequency', size: 25, weight: FontWeight.w500),
          const SizedBox(height: 10),
          _copy('webinars.public.format', size: 15),
        ],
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
          child: DefaultTextStyle(
            style: const TextStyle(
              fontFamily: 'PactInter',
              color: PactBrand.navy,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _reveal(
                  compact
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [hero, const SizedBox(height: 64), rhythm],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(flex: 3, child: hero),
                            const SizedBox(width: 72),
                            Expanded(child: rhythm),
                          ],
                        ),
                ),
                const SizedBox(height: 104),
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
                      _copy(
                        'webinars.public.next.title',
                        size: compact ? 30 : 42,
                        weight: FontWeight.w500,
                      ),
                      const SizedBox(height: 18),
                      _copy('webinars.public.next.body'),
                    ],
                  ),
                ),
                const SizedBox(height: 104),
                _reveal(
                  _copy(
                    'webinars.public.benefits.title',
                    size: compact ? 30 : 42,
                    weight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 40),
                for (var i = 0; i < 3; i++)
                  _reveal(
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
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
                const SizedBox(height: 80),
                _reveal(
                  Container(
                    key: _signup,
                    padding: EdgeInsets.all(compact ? 24 : 48),
                    decoration: BoxDecoration(
                      color: PactBrand.white.withValues(alpha: .78),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: const WebinarSignupForm(),
                  ),
                ),
                const SizedBox(height: 104),
                _reveal(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _copy(
                        'webinars.public.consulting.title',
                        size: compact ? 32 : 46,
                        weight: FontWeight.w500,
                      ),
                      const SizedBox(height: 24),
                      _copy('webinars.public.consulting.body'),
                      const SizedBox(height: 28),
                      OutlinedButton.icon(
                        key: const ValueKey('webinar-consulting-link'),
                        onPressed: onConsulting,
                        icon: const Icon(Icons.arrow_forward),
                        label: _copy(
                          'webinars.public.consulting.action',
                          size: 16,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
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
    this.submit = WebinarSignupService.signup,
  });
  final Future<bool> Function() checkAvailability;
  final Future<void> Function({
    required String name,
    required String email,
    required String phone,
  })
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
      await widget.submit(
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
      _copy('webinars.public.signup.title', size: 30),
      const SizedBox(height: 16),
      _copy('webinars.public.signup.body'),
      const SizedBox(height: 28),
      if (_available == null) const LinearProgressIndicator(),
      if (_available == false) _copy('webinars.public.signup.unavailable'),
      if (_sent)
        Semantics(
          liveRegion: true,
          child: _copy('webinars.public.signup.success'),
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
                title: _copy('webinars.public.signup.consent'),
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
                          'webinars.public.signup.submit',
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
      _copy('webinars.public.signup.privacy', size: 13),
    ],
  );
}
