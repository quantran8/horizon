import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/future_you_capsule.dart';

const _uuid = Uuid();

/// In-memory store of Light Capsules (Future You letters).
class FutureYouNotifier extends Notifier<List<FutureYouCapsule>> {
  @override
  List<FutureYouCapsule> build() => _seed();

  void add(String goalId, String letter, DateTime openAt) {
    if (letter.trim().isEmpty) return;
    final now = DateTime.now();
    state = [
      FutureYouCapsule(
        id: _uuid.v4(),
        goalId: goalId,
        letter: letter.trim(),
        createdAt: now,
        openAt: openAt,
        status: openAt.isAfter(now) ? CapsuleStatus.scheduled : CapsuleStatus.readyToOpen,
      ),
      ...state,
    ];
  }

  void open(String id) {
    state = [
      for (final c in state)
        if (c.id == id) c.copyWith(status: CapsuleStatus.opened) else c,
    ];
  }
}

final futureYouProvider = NotifierProvider<FutureYouNotifier, List<FutureYouCapsule>>(FutureYouNotifier.new);

final capsulesForGoalProvider = Provider.family<List<FutureYouCapsule>, String>((ref, goalId) {
  return ref.watch(futureYouProvider).where((c) => c.goalId == goalId).toList();
});

List<FutureYouCapsule> _seed() {
  final now = DateTime.now();
  return [
    FutureYouCapsule(
      id: 'seed-book-cap1',
      goalId: 'seed-book',
      letter: 'By the time you read this, I hope the draft is done — '
          'and that you were gentle with yourself getting here.',
      createdAt: now.subtract(const Duration(days: 90)),
      openAt: now.add(const Duration(days: 30)),
      status: CapsuleStatus.scheduled,
    ),
    FutureYouCapsule(
      id: 'seed-run-cap1',
      goalId: 'seed-run',
      letter: 'Remember why you started running. It was never about the time.',
      createdAt: now.subtract(const Duration(days: 40)),
      openAt: now.subtract(const Duration(days: 1)),
      status: CapsuleStatus.readyToOpen,
    ),
  ];
}
