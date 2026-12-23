import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../screens/auth_page.dart';
import '../services/backend_service.dart';
import '../services/consultation_service.dart';
import '../theme/pact_brand.dart';
import 'site_copy_text.dart';

class ConsultationBookingControls extends StatefulWidget {
  const ConsultationBookingControls({super.key});
  @override
  State<ConsultationBookingControls> createState() =>
      _ConsultationBookingControlsState();
}

class _ConsultationBookingControlsState
    extends State<ConsultationBookingControls> {
  StreamSubscription<dynamic>? _auth;
  Map<String, dynamic>? _status;
  String? _error, _selected;
  List<String> _slots = [];
  bool _busy = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _auth = BackendService.authChanges?.listen((_) => _refresh());
    _refresh();
  }

  @override
  void dispose() {
    _generation++;
    _auth?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    final generation = ++_generation;
    setState(() {
      _status = null;
      _error = null;
      _slots = [];
      _selected = null;
      _busy = BackendService.user != null;
    });
    if (BackendService.user == null) return;
    try {
      final result = await ConsultationService.request('status');
      if (mounted && generation == _generation) {
        setState(() => _status = result);
      }
    } catch (e) {
      if (mounted && generation == _generation) {
        setState(() => _error = _message(e));
      }
    } finally {
      if (mounted && generation == _generation) setState(() => _busy = false);
    }
  }

  String _message(Object e) => e.toString().replaceFirst('Bad state: ', '');
  String _time(String value) {
    final date = DateTime.tryParse(value)?.toLocal();
    return date == null
        ? value
        : DateFormat('EEE, MMM d · h:mm a').format(date);
  }

  Future<void> _chooseDate() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 179)),
    );
    if (day == null || !mounted) return;
    final generation = _generation;
    setState(() {
      _busy = true;
      _error = null;
      _slots = [];
      _selected = null;
    });
    try {
      final result = await ConsultationService.request(
        'slots',
        query: {
          'start': day.toUtc().toIso8601String(),
          'end': DateTime(
            day.year,
            day.month,
            day.day + 1,
          ).toUtc().toIso8601String(),
        },
      );
      if (mounted && generation == _generation) {
        setState(() {
          _slots = List<String>.from(result['slots'] as List);
          if (_slots.isEmpty) {
            _error = 'No times are available that day. Try another date.';
          }
        });
      }
    } catch (e) {
      if (mounted && generation == _generation) {
        setState(() => _error = _message(e));
      }
    } finally {
      if (mounted && generation == _generation) setState(() => _busy = false);
    }
  }

  Future<void> _book() async {
    final start = _selected;
    if (start == null) return;
    final generation = _generation;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ConsultationService.request('book', body: {'start': start});
      if (mounted && generation == _generation) await _refresh();
    } catch (e) {
      // Do not offer another attempt after an ambiguous provider response.
      if (mounted && generation == _generation) {
        await _refresh();
        if (mounted) setState(() => _error = _message(e));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = BackendService.user != null;
    final state = _status?['state'];
    return DefaultTextStyle(
      style: const TextStyle(
        fontFamily: 'PactInter',
        color: PactBrand.navy,
        fontSize: 16,
        height: 1.5,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SiteCopyText(
            'consulting.booking.allowance',
            'One complimentary 30-minute introduction per client. Sign in with a verified email to book.',
          ),
          const SizedBox(height: 20),
          if (!signedIn)
            FilledButton.icon(
              key: const ValueKey('consultation-sign-in'),
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (routeContext) => AuthPage(
                      onAuthenticated: () => Navigator.of(routeContext).pop(),
                    ),
                  ),
                );
                if (mounted) await _refresh();
              },
              icon: const Icon(Icons.calendar_month_outlined),
              label: const SiteCopyText(
                'consulting.booking.sign_in',
                'Sign in to find a time',
              ),
            ),
          if (_busy)
            const Padding(
              padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(),
            ),
          if (signedIn &&
              !_busy &&
              state == 'available' &&
              _status?['available'] == true) ...[
            OutlinedButton.icon(
              onPressed: _chooseDate,
              icon: const Icon(Icons.calendar_month_outlined),
              label: const SiteCopyText(
                'consulting.booking.action',
                'Find a time with Daniela',
              ),
            ),
            if (_slots.isNotEmpty) ...[
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Available times · your local time',
                ),
                initialValue: _selected,
                items: [
                  for (final slot in _slots)
                    DropdownMenuItem(value: slot, child: Text(_time(slot))),
                ],
                onChanged: (value) => setState(() => _selected = value),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _selected == null ? null : _book,
                child: const SiteCopyText(
                  'consulting.booking.confirm',
                  'Confirm my introduction',
                ),
              ),
            ],
          ],
          if (signedIn &&
              !_busy &&
              _status != null &&
              _status?['available'] != true)
            const SiteCopyText(
              'consulting.booking.pending',
              'Online appointments will be available here soon.',
            ),
          if (state == 'reserved') ...[
            const SiteCopyText(
              'consulting.booking.reserved',
              'Your introduction is reserved. A second free session cannot be booked.',
            ),
            for (final session in (_status?['sessions'] as List? ?? []))
              if (session['status'] != 'cancelled')
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    '${_time(session['starts_at'] as String)} · ${session['status']}',
                  ),
                ),
            const SizedBox(height: 12),
            const SiteCopyText(
              'consulting.booking.manage',
              'Use your Cal.com confirmation email to cancel or reschedule. If your booking is still being checked, please contact us before trying again.',
            ),
          ],
          if (state == 'review')
            const SiteCopyText(
              'consulting.booking.review',
              'Your consultation record needs a quick review. Please contact us before booking.',
            ),
          if (state == 'consumed')
            const SiteCopyText(
              'consulting.booking.completed',
              'Your introduction is complete. Continue the conversation with a one-hour follow-up when paid appointments open.',
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_error!),
            ),
          if (signedIn && !_busy)
            TextButton.icon(
              onPressed: _refresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh consultation status'),
            ),
          const SizedBox(height: 28),
          const Divider(),
          const SizedBox(height: 20),
          const SiteCopyText(
            'consulting.follow_up.title',
            'A little more time, when you need it.',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 10),
          const SiteCopyText(
            'consulting.follow_up.details',
            'Follow-up consultations · 60 minutes · CAD\nPricing will be announced before paid bookings open.',
          ),
          const SizedBox(height: 16),
          const OutlinedButton(
            onPressed: null,
            child: SiteCopyText(
              'consulting.follow_up.pending',
              'Follow-ups coming soon',
            ),
          ),
          if (_status?['is_staff'] == true) const _ConsultationStaffPanel(),
        ],
      ),
    );
  }
}

class _ConsultationStaffPanel extends StatefulWidget {
  const _ConsultationStaffPanel();
  @override
  State<_ConsultationStaffPanel> createState() =>
      _ConsultationStaffPanelState();
}

class _ConsultationStaffPanelState extends State<_ConsultationStaffPanel> {
  final _uid = TextEditingController();
  Map<String, dynamic>? _data;
  String? _error;
  bool _busy = false;
  @override
  void dispose() {
    _uid.dispose();
    super.dispose();
  }

  Future<void> _load({Map<String, dynamic>? body}) async {
    setState(() {
      _busy = true;
      _error = null;
      _data = null;
    });
    try {
      if (body != null) await ConsultationService.request('staff', body: body);
      final data = await ConsultationService.request('staff');
      if (mounted) setState(() => _data = data);
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString().replaceFirst('Bad state: ', ''));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ExpansionTile(
    title: const Text('Consultation management'),
    onExpansionChanged: (open) {
      if (open) _load();
    },
    children: [
      if (_busy) const CircularProgressIndicator(),
      if (_error != null) Text(_error!),
      if (_data?['totals'] case final Map totals)
        Text(
          'Clients consulted: ${totals['clients_consulted']} · Introductions completed: ${totals['completed']} · Reserved: ${totals['reserved']}',
        ),
      for (final session in (_data?['sessions'] as List? ?? []))
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(session['email'] as String),
          subtitle: Text('${session['starts_at']} · ${session['status']}'),
          isThreeLine: true,
          trailing: session['status'] == 'confirmed'
              ? PopupMenuButton<String>(
                  enabled: !_busy,
                  onSelected: (status) =>
                      _load(body: {'id': session['id'], 'status': status}),
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'completed',
                      child: Text('Mark completed'),
                    ),
                    PopupMenuItem(
                      value: 'no_show',
                      child: Text('Mark no-show'),
                    ),
                  ],
                )
              : null,
        ),
      TextField(
        controller: _uid,
        decoration: const InputDecoration(
          labelText: 'Existing Cal.com booking UID',
        ),
      ),
      TextButton(
        onPressed: _busy
            ? null
            : () => _load(
                body: {'action': 'import', 'cal_uid': _uid.text.trim()},
              ),
        child: const Text('Import existing introduction'),
      ),
    ],
  );
}
