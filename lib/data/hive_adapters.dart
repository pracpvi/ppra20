import 'package:hive/hive.dart';

import 'models.dart';

/// Manual Hive adapters so we can cache parsed rules in binary (fast),
/// without relying on build_runner.
class PPRARuleAdapter extends TypeAdapter<PPRARule> {
  @override
  final int typeId = 11;

  @override
  PPRARule read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      fields[key] = reader.read();
    }

    return PPRARule(
      id: (fields[0] ?? '') as String,
      ruleNumber: (fields[1] ?? '') as String,
      title: (fields[2] ?? '') as String,
      summary: (fields[3] ?? '') as String,
      fullText: (fields[4] ?? '') as String,
      tags: ((fields[5] ?? const <String>[]) as List).cast<String>(),
      officialSourceUrl: (fields[6] ?? '') as String,
      sourcePdf: (fields[7] ?? '') as String,
    );
  }

  @override
  void write(BinaryWriter writer, PPRARule obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.ruleNumber)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.summary)
      ..writeByte(4)
      ..write(obj.fullText)
      ..writeByte(5)
      ..write(obj.tags)
      ..writeByte(6)
      ..write(obj.officialSourceUrl)
      ..writeByte(7)
      ..write(obj.sourcePdf);
  }
}
