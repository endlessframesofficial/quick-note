import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'note.g.dart';

@HiveType(typeId: 0)
class NoteItem extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  bool isDone;

  NoteItem({
    required this.id,
    required this.title,
    this.isDone = false,
  });

  factory NoteItem.create({required String title, bool isDone = false}) {
    return NoteItem(
      id: const Uuid().v4(),
      title: title,
      isDone: isDone,
    );
  }
}

@HiveType(typeId: 1)
class Note extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String content;

  @HiveField(3)
  List<NoteItem> checklist;

  @HiveField(4)
  int color;

  @HiveField(5)
  bool isPinned;

  @HiveField(6)
  DateTime createdAt;

  @HiveField(7)
  DateTime updatedAt;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.checklist,
    required this.color,
    this.isPinned = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Note.create({
    required String title,
    required String content,
    List<NoteItem>? checklist,
    int color = 0xFFFFFFFF,
  }) {
    final now = DateTime.now();
    return Note(
      id: const Uuid().v4(),
      title: title,
      content: content,
      checklist: checklist ?? [],
      color: color,
      isPinned: false,
      createdAt: now,
      updatedAt: now,
    );
  }
}
