import 'package:hive/hive.dart';
part 'favorite.g.dart';

@HiveType(typeId: 1)
class Favorite extends HiveObject {
  Favorite({
    required this.name,
    required this.symbol,
    required this.changePercent24hr,
    this.added = false,
    required this.infoIndex,
  });
  @HiveField(0)
  String name;
  @HiveField(1)
  String symbol;
  @HiveField(2)
  double changePercent24hr;
  @HiveField(3)
  bool added;
  @HiveField(4)
  int infoIndex;
}
