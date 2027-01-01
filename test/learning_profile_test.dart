import 'dart:async';
import 'package:dwelling_iq/models/learning_curriculum.dart';
import 'package:dwelling_iq/models/learning_track_content.dart';
import 'package:dwelling_iq/services/learning_profile_service.dart';
import 'package:dwelling_iq/services/site_copy_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryLearningRepository implements LearningProfileRepository {
  String? uid = 'account-a';
  final changes = StreamController<String?>.broadcast(sync: true);
  final records = <String, LearningProfile>{};
  Completer<LearningProfile>? pendingLoad, pendingSave;
  bool failSave = false;
  @override
  String? get userId => uid;
  @override
  Stream<String?> get accountChanges => changes.stream;
  void switchAccount(String? next) {
    uid = next;
    changes.add(next);
  }

  @override
  Future<LearningProfile> load(LearningTrack track) async =>
      pendingLoad?.future ??
      records['$uid-${track.name}'] ??
      const LearningProfile();
  @override
  Future<LearningProfile> save(
    LearningTrack track,
    LearningProfile draft,
  ) async {
    if (pendingSave != null) return pendingSave!.future;
    if (failSave) throw StateError('offline');
    final key = '$uid-${track.name}';
    if ((records[key]?.revision ?? 0) != draft.revision)
      throw StateError('learning_profile_conflict');
    final saved = LearningProfile(
      answers: draft.answers,
      completed: draft.completed,
      personalize: draft.personalize,
      revision: draft.revision + 1,
    );
    records[key] = saved;
    return saved;
  }
}

void main() {
  const track = LearningTrack.buying;
  test(
    'Discover has nine stable prompts, canonical choices and a three-priority limit',
    () {
      final prompts = discoverLessons.expand((l) => l.prompts).toList();
      expect(prompts.length, 9);
      expect(prompts.map((q) => q.id).toSet().length, 9);
      final life = prompts.firstWhere(
        (q) => q.id == 'discover.life_priorities',
      );
      var values = <String>[];
      for (final choice in life.choices.take(4)) {
        values = life.toggle(values, choice.id);
      }
      expect(values.length, 3);
      expect(life.toggle(values, 'still_exploring'), ['still_exploring']);
      expect(life.toggle(['still_exploring'], 'quality_of_life'), [
        'quality_of_life',
      ]);
      expect(life.toggle(['quality_of_life'], 'quality_of_life'), isEmpty);
      for (final prompt in prompts) {
        expect(
          prompt.choices.map((c) => c.id).toSet().length,
          prompt.choices.length,
        );
        expect(
          siteCopyCatalog['learning.question.${prompt.id}.title'],
          prompt.title,
        );
        for (final choice in prompt.choices) {
          expect(
            siteCopyCatalog['learning.question.${prompt.id}.option.${choice.id}'],
            choice.label,
          );
        }
      }
      for (final other in [LearningTrack.succession, LearningTrack.transfer]) {
        expect(lessonsFor(other, 'discover').expand((l) => l.prompts), isEmpty);
      }
    },
  );

  test(
    'saves, resumes, preserves unrelated answers and keeps progress distinct from consent',
    () async {
      final repo = MemoryLearningRepository();
      final c = LearningProfileController(repo);
      await c.load(track);
      expect(c.profile(track).personalize, isFalse);
      expect(c.profile(track).choices('discover.ownership_models'), isEmpty);
      c.answer(track, 'discover.ownership_models', [
        'unsure',
      ], 'discover.ownership-models');
      c.answer(
        track,
        'discover.motivations.next_action',
        'Explore my goals',
        'discover.motivations',
      );
      c.complete(track, 'discover.motivations', true);
      expect(await c.save(track), isTrue);
      c.dispose();
      final restored = LearningProfileController(repo);
      await restored.load(track);
      expect(restored.profile(track).choices('discover.ownership_models'), [
        'unsure',
      ]);
      expect(restored.profile(track).completed, ['discover.motivations']);
      expect(restored.profile(track).personalize, isFalse);
      restored.answer(track, 'discover.life_priorities', [
        'quality_of_life',
      ], 'discover.motivations');
      expect(await restored.save(track), isTrue);
      expect(
        restored.profile(track).note('discover.motivations.next_action'),
        'Explore my goals',
      );
      restored.personalize(track, true);
      restored.clear(track);
      expect(restored.profile(track).answers, isEmpty);
      expect(restored.profile(track).personalize, isFalse);
      expect(restored.profile(track).completed, ['discover.motivations']);
      expect(await restored.save(track), isTrue);
      await restored.load(track, reload: true);
      expect(restored.profile(track).answers, isEmpty);
      restored.dispose();
      await repo.changes.close();
    },
  );

  test(
    'offline and conflicting saves preserve drafts and the confirmed record',
    () async {
      final repo = MemoryLearningRepository();
      final first = LearningProfileController(repo),
          second = LearningProfileController(repo);
      await first.load(track);
      await second.load(track);
      first.answer(track, 'discover.ownership_models', [
        'owner_manager',
      ], 'discover.ownership-models');
      expect(await first.save(track), isTrue);
      second.answer(track, 'discover.ownership_models', [
        'absentee',
      ], 'discover.ownership-models');
      expect(await second.save(track), isFalse);
      expect(second.error(track), contains('another tab'));
      expect(second.profile(track).choices('discover.ownership_models'), [
        'absentee',
      ]);
      expect(
        repo.records['account-a-buying']!.choices('discover.ownership_models'),
        ['owner_manager'],
      );
      await second.load(track, reload: true);
      second.answer(track, 'discover.ownership_models', [
        'unsure',
      ], 'discover.ownership-models');
      repo.failSave = true;
      expect(await second.save(track), isFalse);
      expect(second.profile(track).choices('discover.ownership_models'), [
        'unsure',
      ]);
      expect(second.dirty(track), isTrue);
      expect(
        repo.records['account-a-buying']!.choices('discover.ownership_models'),
        ['owner_manager'],
      );
      first.dispose();
      second.dispose();
      await repo.changes.close();
    },
  );

  test(
    'account changes immediately clear drafts and ignore late load/save responses',
    () async {
      final repo = MemoryLearningRepository();
      final c = LearningProfileController(repo);
      repo.pendingLoad = Completer<LearningProfile>();
      final load = c.load(track);
      repo.switchAccount('account-b');
      repo.pendingLoad!.complete(
        const LearningProfile(
          answers: {
            'private': {'value': 'A secret'},
          },
        ),
      );
      await load;
      expect(c.profile(track).answers, isEmpty);
      expect(c.ready(track), isFalse);
      repo.pendingLoad = null;
      await c.load(track);
      c.answer(track, 'discover.ownership_models', [
        'owner_operator',
      ], 'discover.ownership-models');
      repo.pendingSave = Completer<LearningProfile>();
      final save = c.save(track);
      repo.switchAccount(null);
      expect(c.signedIn, isFalse);
      expect(c.profile(track).answers, isEmpty);
      repo.pendingSave!.complete(const LearningProfile(revision: 1));
      expect(await save, isFalse);
      expect(c.ready(track), isFalse);
      expect(c.profile(track).answers, isEmpty);
      c.dispose();
      await repo.changes.close();
    },
  );
}
