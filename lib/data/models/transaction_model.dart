import 'package:hive_flutter/hive_flutter.dart';

class TransactionModel extends HiveObject {
  String id;
  String type; // 'income' | 'expense'
  double amount;
  String name;
  String category;
  String? note;
  DateTime date;
  DateTime createdAt;
  String? mood; // emoji string: '😊' | '😐' | '😔' | '😤' | '🤩' | null

  TransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.name,
    required this.category,
    this.note,
    required this.date,
    required this.createdAt,
    this.mood,
  });
}

class TransactionAdapter extends TypeAdapter<TransactionModel> {
  @override
  final int typeId = 0;

  @override
  TransactionModel read(BinaryReader reader) {
    return TransactionModel(
      id: reader.readString(),
      type: reader.readString(),
      amount: reader.readDouble(),
      name: reader.readString(),
      category: reader.readString(),
      note: reader.readBool() ? reader.readString() : null,
      date: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      mood: reader.readBool() ? reader.readString() : null,
    );
  }

  @override
  void write(BinaryWriter writer, TransactionModel obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.type);
    writer.writeDouble(obj.amount);
    writer.writeString(obj.name);
    writer.writeString(obj.category);
    writer.writeBool(obj.note != null);
    if (obj.note != null) writer.writeString(obj.note!);
    writer.writeInt(obj.date.millisecondsSinceEpoch);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    writer.writeBool(obj.mood != null);
    if (obj.mood != null) writer.writeString(obj.mood!);
  }
}
