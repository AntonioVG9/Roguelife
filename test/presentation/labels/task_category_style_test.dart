import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/presentation/labels/task_category_style.dart';

void main() {
  test('cada categoría tiene un color distinto', () {
    final colors = TaskCategory.values.map((category) => category.color);

    expect(colors.toSet().length, TaskCategory.values.length);
  });

  test('cada categoría tiene un icono distinto', () {
    final icons = TaskCategory.values.map((category) => category.icon);

    expect(icons.toSet().length, TaskCategory.values.length);
  });
}