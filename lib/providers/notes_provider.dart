import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/hive_service.dart';

class NotesProvider extends ChangeNotifier {
  final HiveService _hiveService = HiveService();
  List<Note> _notes = [];
  bool _isGridMode = true;
  String _searchQuery = '';
  ThemeMode _themeMode = ThemeMode.light;

  List<Note> get notes => _notes;
  bool get isGridMode => _isGridMode;
  ThemeMode get themeMode => _themeMode;

  List<Note> get filteredNotes {
    if (_searchQuery.isEmpty) {
      return _sortNotes(_notes);
    }
    final query = _searchQuery.toLowerCase();
    final filtered = _notes.where((note) {
      return note.title.toLowerCase().contains(query) ||
             note.content.toLowerCase().contains(query) ||
             note.checklist.any((item) => item.title.toLowerCase().contains(query));
    }).toList();
    return _sortNotes(filtered);
  }

  List<Note> _sortNotes(List<Note> notesList) {
    notesList.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return notesList;
  }

  Future<void> init() async {
    await _hiveService.init();
    _loadTheme();
    _loadNotes();
  }

  void _loadTheme() {
    final isDark = _hiveService.getIsDarkMode();
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void _loadNotes() {
    _notes = _hiveService.getNotes();
    notifyListeners();
  }

  Future<void> addNote(String title, String content, {List<NoteItem>? checklist, int color = 0xFFFFFFFF}) async {
    final note = Note.create(
      title: title, 
      content: content, 
      checklist: checklist, 
      color: color,
    );
    await _hiveService.addNote(note);
    _loadNotes();
  }

  Future<void> updateNote(Note note) async {
    note.updatedAt = DateTime.now();
    await _hiveService.updateNote(note);
    _loadNotes();
  }

  Future<void> deleteNote(Note note) async {
    await _hiveService.deleteNoteObject(note);
    _loadNotes();
  }

  Future<void> togglePin(Note note) async {
    note.isPinned = !note.isPinned;
    await updateNote(note);
  }

  void toggleViewMode() {
    _isGridMode = !_isGridMode;
    notifyListeners();
  }

  void search(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void toggleTheme() {
    if (_themeMode == ThemeMode.light) {
      _themeMode = ThemeMode.dark;
      _hiveService.setDarkMode(true);
    } else {
      _themeMode = ThemeMode.light;
      _hiveService.setDarkMode(false);
    }
    notifyListeners();
  }
}
