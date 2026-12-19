/// Keys for inventory and story flags stored in [GameController].
abstract final class GameFlags {
  static const String spokeToInnkeeper = 'spoke_to_innkeeper';
  static const String heardAboutSquare = 'heard_about_square';
  static const String hasKey = 'has_key';
  static const String gotJob = 'got_job';
  static const String foundCafe = 'found_cafe';
  static const String shiftAssigned = 'shift_assigned';

  static const lessonSteps = [
    spokeToInnkeeper,
    heardAboutSquare,
    foundCafe,
    gotJob,
    shiftAssigned,
  ];
}
