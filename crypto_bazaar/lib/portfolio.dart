import 'package:hive/hive.dart';

class Portfolio extends HiveObject {
  Portfolio({
    required this.id,
    required this.name,
    required this.symbol,
    required this.amount,
    required this.buyPrice,
  });
  String id;
  String name;
  String symbol;
  double amount;
  double buyPrice;
}

class PortfolioAdapter extends TypeAdapter<Portfolio> {
  @override
  final int typeId = 2;

  @override
  Portfolio read(BinaryReader reader) {
    return Portfolio(
      id: reader.readString(),
      name: reader.readString(),
      symbol: reader.readString(),
      amount: reader.readDouble(),
      buyPrice: reader.readDouble(),
    );
  }

  @override
  void write(BinaryWriter writer, Portfolio obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.name)
      ..writeString(obj.symbol)
      ..writeDouble(obj.amount)
      ..writeDouble(obj.buyPrice);
  }
}
