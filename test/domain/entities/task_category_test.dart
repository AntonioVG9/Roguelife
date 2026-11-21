import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/domain/entities/task_category.dart';

void main() {
  test('el juego tiene exactamente cuatro categorías', () {
    expect(TaskCategory.values, hasLength(4));
  });
}