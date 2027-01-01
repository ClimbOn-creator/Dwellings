import '../widgets/home_brand_button.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/webinar_admin_service.dart';
import '../theme/pact_brand.dart';
import 'auth_page.dart';

/// Private operational records are deliberately plain text, outside site copy.
class WebinarAdminPage extends StatefulWidget {
  const WebinarAdminPage({
    super.key,
    this.repository = const SupabaseWebinarAdminRepository(),
  });
  final WebinarAdminRepository repository;
  @override
  State<WebinarAdminPage> createState() => _WebinarAdminPageState();
}

class _WebinarAdminPageState extends State<WebinarAdminPage> {
  StreamSubscription<void>? _auth;
  Timer? _timer;
  int _generation = 0, _accessGeneration = 0;
  bool? _allowed;
  bool _busy = false, _editing = false;
  String? _error, _notice, _selected;
  List<Map<String, dynamic>> _events = [], _rows = [];
  Map<String, dynamic> _totals = {};
  int _count = 0, _offset = 0;
  final _search = TextEditingController();
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController(),
      _zone = TextEditingController(),
      _link = TextEditingController();
  DateTime? _start, _end;
  String _status = 'draft';
  Map<String, dynamic>? _editEvent;
  WebinarAdminRepository get _repo => widget.repository;
  Map<String, dynamic>? get _event {
    for (final e in _events) {
      if (e['id'] == _selected) return e;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _check();
    _auth = _repo.authChanges?.listen((_) {
      if (!mounted) return;
      ++_generation;
      setState(() {
        _allowed = null;
        _clearPrivate();
      });
      _check();
    });
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!_busy) _check(refresh: false);
    });
  }

  void _clearPrivate() {
    _events = [];
    _rows = [];
    _totals = {};
    _selected = null;
    _editing = false;
    _busy = false;
    _count = 0;
    _offset = 0;
    _error = null;
    _notice = null;
    _search.clear();
    _title.clear();
    _zone.clear();
    _link.clear();
    _editEvent = null;
  }

  Future<void> _check({bool refresh = true}) async {
    final generation = _generation,
        accessGeneration = ++_accessGeneration,
        identity = _repo.userId;
    bool allowed = false;
    try {
      allowed = await _repo.allowed();
    } catch (_) {}
    if (!mounted ||
        generation != _generation ||
        accessGeneration != _accessGeneration ||
        identity != _repo.userId) {
      return;
    }
    setState(() {
      _allowed = allowed;
      if (!allowed) {
        ++_generation;
        _clearPrivate();
      }
    });
    if (allowed && refresh) await _load();
  }

  bool _valid(int generation, String? identity) =>
      mounted &&
      generation == _generation &&
      identity == _repo.userId &&
      _allowed == true;
  Future<void> _load({
    String? action,
    Map<String, dynamic> data = const {},
  }) async {
    if (_busy || _allowed != true) return;
    final generation = _generation, identity = _repo.userId;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    bool mutationSaved = false;
    try {
      Map<String, dynamic>? saved;
      if (action != null) {
        saved = await _repo.request(action, data);
        mutationSaved = true;
      }
      if (!_valid(generation, identity)) return;
      if (action == 'save') {
        setState(() {
          _editing = false;
          _selected = saved!['id'] as String;
        });
      }
      final overview = await _repo.request('overview');
      if (!_valid(generation, identity)) return;
      final events = (overview['events'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      var selected = action == 'save' ? saved!['id'] as String : _selected;
      if (!events.any((e) => e['id'] == selected)) {
        selected = events.isEmpty ? null : events.first['id'] as String;
      }
      final registrations = selected == null
          ? {'rows': [], 'total': 0}
          : await _repo.request('registrations', {
              'webinar_id': selected,
              'query': _search.text.trim(),
              'offset': _offset,
            });
      if (!_valid(generation, identity)) return;
      setState(() {
        _events = events;
        _selected = selected;
        _totals = Map<String, dynamic>.from(overview['totals'] as Map);
        _rows = (registrations['rows'] as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        _count = registrations['total'] as int;
        if (action != null) {
          _notice = action == 'attendance'
              ? 'Attendance saved. The public totals will refresh within 30 seconds.'
              : 'Webinar saved. The public schedule will refresh within 30 seconds.';
        }
        if (action == 'save') _editing = false;
      });
    } catch (e) {
      if (!_valid(generation, identity)) return;
      final forbidden =
          e is PostgrestException &&
          (e.code == '42501' || e.code == 'PGRST301');
      setState(() {
        if (forbidden) {
          _allowed = false;
          _clearPrivate();
        } else {
          _error = mutationSaved
              ? 'Your change was saved, but the list could not refresh. Use Refresh to load the latest records.'
              : e is PostgrestException
              ? e.message
              : 'Could not complete this request. Your form has been kept. Try again.';
        }
      });
    } finally {
      if (_valid(generation, identity)) setState(() => _busy = false);
    }
  }

  void _edit(Map<String, dynamic>? event) {
    setState(() {
      _editEvent = event == null ? null : Map.of(event);
      _editing = true;
      _error = null;
      _notice = null;
      _title.text = event?['title'] as String? ?? '';
      _zone.text = event?['timezone'] as String? ?? 'America/Toronto';
      _link.text = event?['join_url'] as String? ?? '';
      _status = event?['status'] as String? ?? 'draft';
      _start = event == null
          ? null
          : DateTime.parse(
              "${(event['start_local'] as String).replaceFirst(' ', 'T')}Z",
            );
      _end = event == null
          ? null
          : DateTime.parse(
              "${(event['end_local'] as String).replaceFirst(' ', 'T')}Z",
            );
    });
  }

  Future<void> _pick(bool start) async {
    final generation = _generation;
    final initial =
        (start ? _start : _end) ??
        _start ??
        DateTime.now().add(const Duration(days: 1));
    final day = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (!mounted ||
        generation != _generation ||
        _allowed != true ||
        day == null) {
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (!mounted ||
        generation != _generation ||
        _allowed != true ||
        time == null) {
      return;
    }
    setState(() {
      final value = DateTime.utc(
        day.year,
        day.month,
        day.day,
        time.hour,
        time.minute,
      );
      if (start) {
        _start = value;
        _end ??= value.add(const Duration(hours: 1));
      } else {
        _end = value;
      }
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_start == null || _end == null || !_end!.isAfter(_start!)) {
      setState(() => _error = 'Choose an end time after the start time.');
      return;
    }
    _offset = 0;
    _search.clear();
    await _load(
      action: 'save',
      data: {
        'id': _editEvent?['id'],
        'revision': _editEvent?['revision'],
        'title': _title.text.trim(),
        'timezone': _zone.text.trim(),
        'join_url': _link.text.trim(),
        'status': _status,
        'start_local': DateFormat('yyyy-MM-dd HH:mm').format(_start!),
        'end_local': DateFormat('yyyy-MM-dd HH:mm').format(_end!),
      },
    );
  }

  @override
  void dispose() {
    ++_generation;
    _auth?.cancel();
    _timer?.cancel();
    for (final c in [_search, _title, _zone, _link]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _card(Widget child) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
      side: BorderSide(color: PactBrand.navy.withValues(alpha: .08)),
    ),
    clipBehavior: Clip.antiAlias,
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: PactBrand.blueWash,
    appBar: AppBar(
      title: const Text('Webinar manager'),
      leading: Navigator.canPop(context)
          ? null
          : const HomeBrandButton(size: 32, dark: false),
      backgroundColor: PactBrand.blueWash,
      actions: [
        if (_allowed == true)
          IconButton(
            tooltip: 'Refresh webinars',
            onPressed: _busy ? null : () => _load(),
            icon: const Icon(Icons.refresh),
          ),
        const SizedBox(width: 12),
      ],
    ),
    body: _allowed == null
        ? const Center(child: CircularProgressIndicator())
        : _allowed == false
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_outline, size: 38),
                  const SizedBox(height: 20),
                  const Text(
                    'Pactus administrators only',
                    style: TextStyle(fontSize: 26),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Sign in with an account on the Pactus administrator list.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const AuthPage(),
                        ),
                      );
                      if (mounted) _check();
                    },
                    child: const Text('Sign in'),
                  ),
                ],
              ),
            ),
          )
        : SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Free webinars, thoughtfully managed.',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Create a session, welcome your registrants and record who attended. Only completed webinars and recorded attendees count toward the public totals.',
                    ),
                    const SizedBox(height: 24),
                    Wrap(
                      spacing: 24,
                      runSpacing: 12,
                      children: [
                        Text(
                          '${_totals['webinars_offered'] ?? '—'} webinars offered',
                          style: const TextStyle(fontSize: 20),
                        ),
                        Text(
                          '${_totals['people_helped'] ?? '—'} unique attendees',
                          style: const TextStyle(fontSize: 20),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    if (_busy) const LinearProgressIndicator(),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            _error!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      ),
                    if (_notice != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(_notice!),
                        ),
                      ),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        FilledButton.icon(
                          key: const ValueKey('webinar-create'),
                          onPressed: _busy ? null : () => _edit(null),
                          icon: const Icon(Icons.add),
                          label: const Text('Create webinar'),
                        ),
                        if (_event != null)
                          OutlinedButton.icon(
                            onPressed: _busy ? null : () => _edit(_event),
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('Edit selected webinar'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    if (_editing) ...[
                      _card(_editor()),
                      const SizedBox(height: 24),
                    ],
                    LayoutBuilder(
                      builder: (context, box) {
                        final sessions = _card(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Your webinars',
                                style: TextStyle(fontSize: 24),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Latest 200 sessions · select one to view registrations.',
                              ),
                              const SizedBox(height: 16),
                              if (_events.isEmpty)
                                const Text(
                                  'No webinars yet. Create your first draft above.',
                                ),
                              for (final e in _events)
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  selected: e['id'] == _selected,
                                  selectedTileColor: PactBrand.lilac.withValues(
                                    alpha: .3,
                                  ),
                                  title: Text(e['title'] as String),
                                  subtitle: Text(
                                    '${e['start_local']} · ${e['timezone']}\n${e['status']} · ${e['confirmed']} confirmed · ${e['pending']} pending · ${e['attended']} attended',
                                  ),
                                  isThreeLine: true,
                                  onTap: _busy
                                      ? null
                                      : () {
                                          setState(() {
                                            _selected = e['id'] as String;
                                            _rows = [];
                                            _editing = false;
                                            _offset = 0;
                                            _search.clear();
                                          });
                                          _load();
                                        },
                                ),
                            ],
                          ),
                        );
                        final attendees = _card(_attendees());
                        return box.maxWidth < 850
                            ? Column(
                                children: [
                                  sessions,
                                  const SizedBox(height: 24),
                                  attendees,
                                ],
                              )
                            : Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 2, child: sessions),
                                  const SizedBox(width: 24),
                                  Expanded(flex: 3, child: attendees),
                                ],
                              );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
  );
  Widget _editor() => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _editEvent == null ? 'Create a webinar' : 'Edit webinar',
          style: const TextStyle(fontSize: 24),
        ),
        const SizedBox(height: 20),
        TextFormField(
          key: const ValueKey('webinar-admin-title'),
          controller: _title,
          enabled: !_busy,
          maxLength: 160,
          decoration: const InputDecoration(labelText: 'Webinar title'),
          validator: (s) =>
              s == null || s.trim().isEmpty ? 'Enter a title.' : null,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _zone,
          enabled: !_busy,
          decoration: const InputDecoration(
            labelText: 'Time zone',
            helperText:
                'IANA zone, e.g. America/Toronto, America/Vancouver or UTC',
          ),
          validator: (s) =>
              s == null || s.trim().isEmpty ? 'Enter a time zone.' : null,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _pick(true),
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(
                _start == null
                    ? 'Set start date & time'
                    : 'Start: ${DateFormat('MMM d, yyyy · HH:mm').format(_start!)}',
              ),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _pick(false),
              icon: const Icon(Icons.schedule),
              label: Text(
                _end == null
                    ? 'Set end date & time'
                    : 'End: ${DateFormat('MMM d, yyyy · HH:mm').format(_end!)}',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'Times use the zone above. On a clock-change date, use UTC if you need to distinguish a repeated hour.',
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _link,
          enabled: !_busy,
          maxLength: 2048,
          decoration: const InputDecoration(
            labelText: 'Private joining link',
            helperText: 'HTTPS meeting link; required before scheduling.',
          ),
          validator: (s) {
            final value = s?.trim() ?? '';
            final uri = Uri.tryParse(value);
            if ((_status == 'scheduled' || value.isNotEmpty) &&
                (uri == null || uri.scheme != 'https' || uri.host.isEmpty)) {
              return 'Enter a valid HTTPS meeting link.';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          key: ValueKey('status:$_status'),
          initialValue: _status,
          decoration: const InputDecoration(labelText: 'Status'),
          items: [
            for (final s in ['draft', 'scheduled', 'completed', 'cancelled'])
              DropdownMenuItem(
                value: s,
                child: Text(s[0].toUpperCase() + s.substring(1)),
              ),
          ],
          onChanged: _busy ? null : (s) => setState(() => _status = s!),
        ),
        const SizedBox(height: 16),
        const Text(
          'Scheduled sessions appear publicly. After the session ends, mark it completed, then record attendance below. Dates and joining details are locked after someone confirms, until an attendee-notification workflow is available.',
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          children: [
            FilledButton(
              onPressed: _busy ? null : _save,
              child: const Text('Save webinar'),
            ),
            TextButton(
              onPressed: _busy ? null : () => setState(() => _editing = false),
              child: const Text('Cancel editing'),
            ),
          ],
        ),
      ],
    ),
  );
  Widget _attendees() {
    final event = _event;
    final canMark = event?['status'] == 'completed';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Registrations & attendance',
          style: TextStyle(fontSize: 24),
        ),
        const SizedBox(height: 12),
        if (event == null)
          const Text('Choose a webinar to view its registrations.')
        else ...[
          Text(
            event['title'] as String,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          const Text(
            'Contact information is private. Pending email confirmations and cancellations are shown separately from confirmed registrations.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _search,
            enabled: !_busy,
            decoration: InputDecoration(
              labelText: 'Search name, email or phone',
              suffixIcon: IconButton(
                tooltip: 'Search registrations',
                onPressed: _busy
                    ? null
                    : () {
                        _offset = 0;
                        _load();
                      },
                icon: const Icon(Icons.search),
              ),
            ),
            onSubmitted: (_) {
              _offset = 0;
              _load();
            },
          ),
          const SizedBox(height: 16),
          Text('$_count matching registrations'),
          if (!canMark)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text(
                'Attendance opens after the webinar has ended and is marked completed.',
              ),
            ),
          if (_rows.isEmpty && !_busy)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text('No registrations to show.'),
            ),
          for (final r in _rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r['name'] as String,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  SelectableText(r['email'] as String),
                  if ((r['phone'] as String).isNotEmpty)
                    SelectableText(r['phone'] as String),
                  Text('Status: ${r['status']}'),
                  if (r['status'] == 'confirmed')
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Attended'),
                      subtitle: Text(
                        r['attendance_recorded_at'] == null
                            ? 'Not recorded yet'
                            : r['attended'] == true
                            ? 'Attendance recorded'
                            : 'Marked as did not attend',
                      ),
                      value: r['attended'] as bool,
                      onChanged: _busy || !canMark
                          ? null
                          : (v) => _load(
                              action: 'attendance',
                              data: {
                                'registration_id': r['id'],
                                'attended': v!,
                                'expected_attended': r['attended'],
                              },
                            ),
                    ),
                  const Divider(),
                ],
              ),
            ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _count == 0
                    ? '0 results'
                    : '${_offset + 1}–${_offset + _rows.length} of $_count',
              ),
              OutlinedButton(
                onPressed: _busy || _offset == 0
                    ? null
                    : () {
                        _offset -= 50;
                        _load();
                      },
                child: const Text('Previous'),
              ),
              OutlinedButton(
                onPressed: _busy || _offset + 50 >= _count
                    ? null
                    : () {
                        _offset += 50;
                        _load();
                      },
                child: const Text('Next'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
