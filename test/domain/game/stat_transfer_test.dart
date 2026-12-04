import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/game/game_rules.dart';
import 'package:roguelife/domain/game/stat_transfer.dart';
import 'package:roguelife/domain/game/week_outcome.dart';
import 'package:roguelife/domain/game/weekly_stats.dart';

void main() {
  group('shareOf', () {
    test('redondea la mitad hacia arriba', () {
      expect(shareOf(10, 150), 2);
    });

    test('redondea al entero más cercano', () {
      expect(shareOf(100, 75), 8);
      expect(shareOf(6, 150), 1);
      expect(shareOf(3, 150), 0);
    });

    test('un porcentaje exacto no se redondea', () {
      expect(shareOf(200, 150), 30);
    });

    test('cero XP traspasa cero', () {
      expect(shareOf(0, 150), 0);
    });
  });

  group('StatTransfer.fromWeek', () {
    final stats = WeeklyStats({
      TaskCategory.physical: 100,
      TaskCategory.intellect: 10,
      TaskCategory.willpower: 3,
    });

    test('victoria: traspasa su porcentaje de cada estadística', () {
      final transfer = StatTransfer.fromWeek(stats, WeekOutcome.victory);

      for (final category in TaskCategory.values) {
        expect(
          transfer.amountOf(category),
          shareOf(stats.xpOf(category), GameRules.victoryTransferPermille),
        );
      }
    });

    test('semana exenta: traspasa su porcentaje de cada estadística', () {
      final transfer = StatTransfer.fromWeek(stats, WeekOutcome.exempt);

      for (final category in TaskCategory.values) {
        expect(
          transfer.amountOf(category),
          shareOf(stats.xpOf(category), GameRules.exemptTransferPermille),
        );
      }
    });

    test('derrota: solo se traspasa la categoría elegida', () {
      final transfer = StatTransfer.fromWeek(
        stats,
        WeekOutcome.defeat,
        chosen: TaskCategory.physical,
      );

      expect(
        transfer.amountOf(TaskCategory.physical),
        shareOf(100, GameRules.defeatTransferPermille),
      );
      expect(transfer.amountOf(TaskCategory.intellect), 0);
      expect(transfer.amountOf(TaskCategory.willpower), 0);
      expect(transfer.amountOf(TaskCategory.spirit), 0);
    });

    test('derrota sin elegir categoría es un error', () {
      expect(
            () => StatTransfer.fromWeek(stats, WeekOutcome.defeat),
        throwsArgumentError,
      );
    });

    test('una semana sin XP no traspasa nada, sea cual sea el resultado', () {
      final empty = WeeklyStats({});

      expect(StatTransfer.fromWeek(empty, WeekOutcome.victory).total, 0);
      expect(StatTransfer.fromWeek(empty, WeekOutcome.exempt).total, 0);
      expect(
        StatTransfer.fromWeek(empty, WeekOutcome.defeat, chosen: TaskCategory.spirit)
            .total,
        0,
      );
    });

    test('ganar nunca traspasa menos que perder', () {
      final victory = StatTransfer.fromWeek(stats, WeekOutcome.victory);

      for (final category in TaskCategory.values) {
        final defeat = StatTransfer.fromWeek(
          stats,
          WeekOutcome.defeat,
          chosen: category,
        );
        expect(victory.total, greaterThanOrEqualTo(defeat.total));
      }
    });

    test('la semana exenta traspasa menos que una victoria', () {
      final victory = StatTransfer.fromWeek(stats, WeekOutcome.victory);
      final exempt = StatTransfer.fromWeek(stats, WeekOutcome.exempt);

      expect(exempt.total, lessThan(victory.total));
    });
  });
}