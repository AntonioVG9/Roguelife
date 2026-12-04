abstract final class GameRules {
  /// Porcentajes de traspaso en milésimas: 150 equivale al 15 %.
  static const int victoryTransferPermille = 150;
  static const int defeatTransferPermille = 150;
  static const int exemptTransferPermille = 75;

  /// XP necesario para pasar del nivel 1 al 2.
  static const int firstLevelXp = 50;

  /// Cuánto más cuesta cada nivel que el anterior, en porcentaje (125 = ×1,25).
  static const int levelGrowthPercent = 125;
}