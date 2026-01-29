import 'package:hive_flutter/hive_flutter.dart';
import '../models/note.dart';

class HiveService {
  static const String boxName = 'notesBox';

  static const String settingsBoxName = 'settingsBox';
  static const String themeKey = 'isDarkMode';

  Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
       Hive.registerAdapter(NoteItemAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
       Hive.registerAdapter(NoteAdapter());
    }
    await Hive.openBox<Note>(boxName);
    await Hive.openBox(settingsBoxName);
  }

  Box<Note> get box => Hive.box<Note>(boxName);
  Box get settingsBox => Hive.box(settingsBoxName);

  List<Note> getNotes() {
    return box.values.toList().cast<Note>();
  }

  bool getIsDarkMode() {
    return settingsBox.get(themeKey, defaultValue: false);
  }

  Future<void> setDarkMode(bool isDark) async {
    await settingsBox.put(themeKey, isDark);
  }

  Future<void> addNote(Note note) async {
    await box.put(note.id, note);
  }

  Future<void> updateNote(Note note) async {
    note.updatedAt = DateTime.now();
    await note.save();
  }

  Future<void> deleteNote(String id) async {
    await box.delete(id);
  }

  Future<void> deleteNoteObject(Note note) async {
    await note.delete();
  }
}
