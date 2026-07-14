import 'package:hive_flutter/hive_flutter.dart';

class RequestModel extends HiveObject {
  String id;
  String name;
  double totalAmount;
  double paidAmount;
  String status; // 'unpaid' | 'paid'
  DateTime createdAt;

  RequestModel({
    required this.id,
    required this.name,
    required this.totalAmount,
    required this.paidAmount,
    required this.status,
    required this.createdAt,
  });
}

class RequestAdapter extends TypeAdapter<RequestModel> {
  @override
  final int typeId = 1;

  @override
  RequestModel read(BinaryReader reader) {
    return RequestModel(
      id: reader.readString(),
      name: reader.readString(),
      totalAmount: reader.readDouble(),
      paidAmount: reader.readDouble(),
      status: reader.readString(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, RequestModel obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeDouble(obj.totalAmount);
    writer.writeDouble(obj.paidAmount);
    writer.writeString(obj.status);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
  }
}
