import 'package:hive/hive.dart';

class UserModel extends HiveObject {
  String id;
  String name;
  String email;
  String passwordHash;
  DateTime createdAt;
  String? profilePhotoPath;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.createdAt,
    this.profilePhotoPath,
  });
}

class UserAdapter extends TypeAdapter<UserModel> {
  @override
  final int typeId = 2;

  @override
  UserModel read(BinaryReader reader) {
    return UserModel(
      id: reader.readString(),
      name: reader.readString(),
      email: reader.readString(),
      passwordHash: reader.readString(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      profilePhotoPath: reader.readBool() ? reader.readString() : null,
    );
  }

  @override
  void write(BinaryWriter writer, UserModel obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeString(obj.email);
    writer.writeString(obj.passwordHash);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    writer.writeBool(obj.profilePhotoPath != null);
    if (obj.profilePhotoPath != null) {
      writer.writeString(obj.profilePhotoPath!);
    }
  }
}
