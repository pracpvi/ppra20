import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

class BookmarksStore extends ChangeNotifier {
  final _box = Hive.box('settings');

  List<String> get ids => (_box.get('bookmarks', defaultValue: <String>[]) as List).cast<String>();

  bool isSaved(String id) => ids.contains(id);

  Future<void> toggle(String id) async {
    final current = ids.toList();
    if (current.contains(id)) {
      current.remove(id);
    } else {
      current.insert(0, id);
    }
    await _box.put('bookmarks', current);
    notifyListeners();
  }
}
