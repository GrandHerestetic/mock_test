import 'package:flutter_app/models/game_flags.dart';
import 'package:flutter_app/models/mission.dart';

/// First chapter. Completion follows flags, which can arrive out of order.
const kMissions = [
  Mission(id: 'settle', flag: GameFlags.spokeToInnkeeper),
  Mission(id: 'direction', flag: GameFlags.heardAboutSquare),
  Mission(id: 'workplace', flag: GameFlags.foundCafe),
  Mission(id: 'job', flag: GameFlags.gotJob),
  Mission(id: 'shift', flag: GameFlags.shiftAssigned),
];
