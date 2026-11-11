import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/domain/entities/task.dart';

void main() {
  group('Task', () {
    test('se crea correctamente con los valores proporcionados', () {
      final task = Task(
        id: '1',
        title: 'Estudiar Flutter',
        description: 'Repasar widgets básicos',
        createdAt: DateTime(2026, 1, 1),
      );

      expect(task.title, 'Estudiar Flutter');
      expect(task.description, 'Repasar widgets básicos');
      expect(task.isCompleted, false);
    });

    test('copyWith actualiza solo el campo indicado', () {
      final original = Task(
        id: '1',
        title: 'Estudiar Flutter',
        description: 'Repasar widgets básicos',
        createdAt: DateTime(2026, 1, 1),
      );

      final completed = original.copyWith(isCompleted: true);

      expect(completed.isCompleted, true);
      expect(completed.title, original.title);
      expect(completed.id, original.id);
    });
  });
}