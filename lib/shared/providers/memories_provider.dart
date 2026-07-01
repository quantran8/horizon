import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/living_memory.dart';

const _uuid = Uuid();

/// In-memory store of Living Memories, newest first.
class MemoriesNotifier extends Notifier<List<LivingMemory>> {
  @override
  List<LivingMemory> build() => _seed();

  void add(String goalId, String text) {
    if (text.trim().isEmpty) return;
    state = [
      LivingMemory(
        id: _uuid.v4(),
        goalId: goalId,
        createdAt: DateTime.now(),
        text: text.trim(),
      ),
      ...state,
    ];
  }
}

final memoriesProvider = NotifierProvider<MemoriesNotifier, List<LivingMemory>>(MemoriesNotifier.new);

final memoriesForGoalProvider = Provider.family<List<LivingMemory>, String>((ref, goalId) {
  return ref.watch(memoriesProvider).where((m) => m.goalId == goalId).toList();
});

List<LivingMemory> _seed() {
  final now = DateTime.now();
  return [
    LivingMemory(
      id: 'seed-book-mem1',
      goalId: 'seed-book',
      createdAt: now.subtract(const Duration(days: 3)),
      text: 'The first chapter finally sounds like my own voice.',
    ),
    LivingMemory(
      id: 'seed-garden-mem1',
      goalId: 'seed-garden',
      createdAt: now.subtract(const Duration(days: 21)),
      text: 'Picked the first tomato. It was warm from the sun.',
    ),
  ];
}
