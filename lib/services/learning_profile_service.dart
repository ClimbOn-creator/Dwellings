import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/learning_track_content.dart';
import 'backend_service.dart';

class LearningProfile {
  const LearningProfile({
    this.answers = const {},
    this.completed = const [],
    this.personalize = false,
    this.revision = 0,
  });
  final Map<String, dynamic> answers;
  final List<String> completed;
  final bool personalize;
  final int revision;
  factory LearningProfile.fromJson(Map<String, dynamic> row) => LearningProfile(
    answers: Map<String, dynamic>.from(row['answers'] as Map? ?? {}),
    completed: List<String>.from(row['completed_lessons'] as List? ?? []),
    personalize: row['personalisation_enabled'] == true,
    revision: (row['revision'] as num?)?.toInt() ?? 0,
  );
  LearningProfile copy({
    Map<String, dynamic>? answers,
    List<String>? completed,
    bool? personalize,
  }) => LearningProfile(
    answers: answers ?? this.answers,
    completed: completed ?? this.completed,
    personalize: personalize ?? this.personalize,
    revision: revision,
  );
  List<String> choices(String id) {
    final value = answers[id];
    return value is Map && value['value'] is List
        ? (value['value'] as List).whereType<String>().toList()
        : [];
  }

  String note(String id) {
    final value = answers[id];
    return value is Map && value['value'] is String
        ? value['value'] as String
        : '';
  }
}

abstract class LearningProfileRepository {
  String? get userId;
  Stream<String?> get accountChanges;
  Future<LearningProfile> load(LearningTrack track);
  Future<LearningProfile> save(LearningTrack track, LearningProfile draft);
}

class SupabaseLearningProfileRepository implements LearningProfileRepository {
  @override
  String? get userId =>
      BackendService.hasGoogleAccount ? BackendService.user?.id : null;
  @override
  Stream<String?> get accountChanges =>
      BackendService.authChanges?.map((_) => userId) ??
      const Stream<String?>.empty();
  SupabaseClient get _client => Supabase.instance.client;
  @override
  Future<LearningProfile> load(LearningTrack track) async {
    final uid = userId;
    if (uid == null) {
      throw StateError('Sign in with Google to save your learning profile.');
    }
    final row = await _client
        .from('learning_profile_responses')
        .select()
        .eq('user_id', uid)
        .eq('track', track.name)
        .maybeSingle()
        .timeout(const Duration(seconds: 20));
    if (userId != uid) throw StateError('Account changed.');
    return row == null
        ? const LearningProfile()
        : LearningProfile.fromJson(row);
  }

  @override
  Future<LearningProfile> save(
    LearningTrack track,
    LearningProfile draft,
  ) async {
    final uid = userId;
    if (uid == null) {
      throw StateError('Sign in with Google to save your learning profile.');
    }
    final row = await _client.rpc(
      'save_learning_profile_responses',
      params: {
        'p_track': track.name,
        'p_expected_revision': draft.revision,
        'p_answers': draft.answers,
        'p_completed_lessons': draft.completed,
        'p_personalisation_enabled': draft.personalize,
      },
    );
    if (userId != uid) throw StateError('Account changed.');
    return LearningProfile.fromJson(Map<String, dynamic>.from(row as Map));
  }
}

/// Private drafts stay in memory across lessons, never in public copy or localStorage.
/// Revision checks protect two tabs; account generations discard late responses.
class LearningProfileController extends ChangeNotifier {
  LearningProfileController(this.repository) {
    _uid = repository.userId;
    _auth = repository.accountChanges.listen((uid) {
      if (uid == _uid) return;
      _uid = uid;
      _generation++;
      _drafts.clear();
      _confirmed.clear();
      _loading.clear();
      _saving.clear();
      _errors.clear();
      notifyListeners();
    });
  }
  final LearningProfileRepository repository;
  late final StreamSubscription<String?> _auth;
  String? _uid;
  int _generation = 0;
  bool _disposed = false;
  final _drafts = <LearningTrack, LearningProfile>{};
  final _confirmed = <LearningTrack, LearningProfile>{};
  final _loading = <LearningTrack>{};
  final _saving = <LearningTrack>{};
  final _errors = <LearningTrack, String>{};
  bool get signedIn => _uid != null;
  LearningProfile profile(LearningTrack track) =>
      _drafts[track] ?? const LearningProfile();
  bool ready(LearningTrack track) => signedIn && _confirmed.containsKey(track);
  bool busy(LearningTrack track) =>
      _loading.contains(track) || _saving.contains(track);
  String? error(LearningTrack track) => _errors[track];
  bool dirty(LearningTrack track) =>
      ready(track) &&
      jsonEncode(_serialize(profile(track))) !=
          jsonEncode(_serialize(_confirmed[track]!));
  Map<String, dynamic> _serialize(LearningProfile p) => {
    'answers': p.answers,
    'completed': p.completed,
    'personalize': p.personalize,
  };
  Future<void> load(LearningTrack track, {bool reload = false}) async {
    if (!signedIn || busy(track) || (ready(track) && !reload)) return;
    final generation = _generation;
    _loading.add(track);
    _errors.remove(track);
    notifyListeners();
    try {
      final saved = await repository.load(track);
      if (_disposed || generation != _generation) return;
      _confirmed[track] = saved;
      _drafts[track] = saved;
    } catch (_) {
      if (_disposed || generation != _generation) return;
      _errors[track] = 'Could not load your answers. Retry before editing.';
    } finally {
      if (!_disposed && generation == _generation) {
        _loading.remove(track);
        notifyListeners();
      }
    }
  }

  void answer(LearningTrack track, String id, dynamic value, String lesson) {
    if (!ready(track) || busy(track)) return;
    final p = profile(track);
    final answers = Map<String, dynamic>.from(p.answers);
    if (value == '' || value is List && value.isEmpty) {
      answers.remove(id);
    } else {
      answers[id] = {
        'question_version': 1,
        'source_lesson': lesson,
        'value': value,
      };
    }
    _drafts[track] = p.copy(answers: answers);
    notifyListeners();
  }

  void personalize(LearningTrack track, bool enabled) {
    if (!ready(track) || busy(track)) return;
    _drafts[track] = profile(track).copy(personalize: enabled);
    notifyListeners();
  }

  void complete(LearningTrack track, String lesson, bool completed) {
    if (!ready(track) || busy(track)) return;
    final values = profile(track).completed.toSet();
    completed ? values.add(lesson) : values.remove(lesson);
    _drafts[track] = profile(track).copy(completed: values.toList());
    notifyListeners();
  }

  void clear(LearningTrack track) {
    if (!ready(track) || busy(track)) return;
    _drafts[track] = profile(track).copy(answers: {}, personalize: false);
    notifyListeners();
  }

  void discard(LearningTrack track) {
    if (!ready(track) || busy(track)) return;
    _drafts[track] = _confirmed[track]!;
    _errors.remove(track);
    notifyListeners();
  }

  Future<bool> save(LearningTrack track) async {
    if (!ready(track) || busy(track)) return false;
    final generation = _generation;
    _saving.add(track);
    _errors.remove(track);
    notifyListeners();
    try {
      final saved = await repository.save(track, profile(track));
      if (_disposed || generation != _generation) return false;
      _confirmed[track] = saved;
      _drafts[track] = saved;
      return true;
    } catch (error) {
      if (_disposed || generation != _generation) return false;
      _errors[track] = error.toString().contains('learning_profile_conflict')
          ? 'Your profile changed in another tab. Your draft is still here. Reload the saved version to review it before saving again.'
          : 'Could not confirm the save. Your draft is still here. Retry, or reload if another tab changed your profile.';
      return false;
    } finally {
      if (!_disposed && generation == _generation) {
        _saving.remove(track);
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _auth.cancel();
    super.dispose();
  }
}
