import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/note.dart';
import '../providers/notes_provider.dart';

class NoteEditorScreen extends StatefulWidget {
  final Note? note;

  const NoteEditorScreen({super.key, this.note});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late int _selectedColor;
  late bool _isPinned;
  List<NoteItem> _checklist = [];
  bool _showChecklist = false;
  final List<FocusNode> _checklistFocusNodes = [];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController = TextEditingController(text: widget.note?.content ?? '');
    _selectedColor = widget.note?.color ?? 0xFFFFFFFF; // Defaults to white (light) or matches theme background logic handled in build mostly
    _isPinned = widget.note?.isPinned ?? false;
    if (widget.note?.checklist != null) {
      _checklist = List.from(widget.note!.checklist);
      if (_checklist.isNotEmpty) _showChecklist = true;
    }
    for (int i = 0; i < _checklist.length; i++) {
        _checklistFocusNodes.add(FocusNode());
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    for (var node in _checklistFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _saveNote() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty && content.isEmpty && _checklist.isEmpty) return;

    final provider = Provider.of<NotesProvider>(context, listen: false);

    if (widget.note != null) {
      final note = widget.note!;
      note.title = title;
      note.content = content;
      note.color = _selectedColor;
      note.isPinned = _isPinned;
      note.checklist = _checklist;
      provider.updateNote(note);
    } else {
      provider.addNote(title, content, checklist: _checklist, color: _selectedColor);
    }
  }

  void _deleteNote() {
    if (widget.note != null) {
      Provider.of<NotesProvider>(context, listen: false).deleteNote(widget.note!);
    }
    Navigator.pop(context);
  }

  void _toggleChecklist() {
    setState(() {
      _showChecklist = !_showChecklist;
      if (_showChecklist) {
         // Determine if we should clear content or keep it. Keeping for now.
         // Ensure we have focus nodes for existing items if switching back
         _checklistFocusNodes.clear(); // Safety clear
         for (int i = 0; i < _checklist.length; i++) {
            _checklistFocusNodes.add(FocusNode());
         }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Correct logic for handling background color in editor
    Color bgColor = Color(_selectedColor);
    // If transparent or default white, adapt to theme
    if (_selectedColor == 0xFFFFFFFF && Theme.of(context).brightness == Brightness.dark) {
      bgColor = Theme.of(context).scaffoldBackgroundColor;
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        _saveNote();
        if (context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Hero(
        tag: widget.note != null ? 'note_${widget.note!.id}' : 'new_note',
        child: Scaffold(
          backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          actions: [
            IconButton(
              icon: Icon(_isPinned ? Icons.push_pin : Icons.push_pin_outlined),
              onPressed: () => setState(() => _isPinned = !_isPinned),
            ),
             IconButton(
               icon: const Icon(Icons.check_box_outlined),
               onPressed: _toggleChecklist,
             ),
             IconButton(
               icon: const Icon(Icons.palette_outlined),
               onPressed: _showColorPicker,
             ),
             IconButton(
               icon: const Icon(Icons.share_outlined),
               onPressed: () {
                 final text = "${_titleController.text}\n\n${_contentController.text}";
                 Share.share(text);
               },
             ),
             if (widget.note != null)
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: _deleteNote,
              ), 
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100), // Extra bottom padding for keyboard
          children: [
            TextField(
              controller: _titleController,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(
                  hintText: 'Title',
                  border: InputBorder.none,
                  filled: false,
                ),
              maxLines: null,
            ),
            if (!_showChecklist)
              TextField(
                controller: _contentController,
                style: const TextStyle(fontSize: 18),
                decoration: const InputDecoration(
                  hintText: 'Note',
                  border: InputBorder.none,
                  filled: false,
                ),
                maxLines: null,
              ),
             if (_showChecklist)
               Column(
                 children: [
                   ..._checklist.asMap().entries.map((entry) {
                     final index = entry.key;
                     final item = entry.value;
                     // Ensure focus node exists
                     if (index >= _checklistFocusNodes.length) {
                       _checklistFocusNodes.add(FocusNode());
                     }
                     return Row(
                       children: [
                         Checkbox(
                           value: item.isDone,
                           onChanged: (val) {
                             setState(() {
                               item.isDone = val ?? false;
                             });
                           },
                         ),
                         Expanded(
                           child: TextField(
                             controller: TextEditingController(text: item.title)
                              ..selection = TextSelection.collapsed(offset: item.title.length),
                             focusNode: _checklistFocusNodes[index],
                             textCapitalization: TextCapitalization.sentences,
                             textInputAction: TextInputAction.next,
                             onSubmitted: (_) {
                               setState(() {
                                 _checklist.insert(index + 1, NoteItem.create(title: ''));
                                 final newNode = FocusNode();
                                 _checklistFocusNodes.insert(index + 1, newNode);
                                 newNode.requestFocus();
                               });
                             },
                             onChanged: (val) {
                               item.title = val;
                             },
                             decoration: const InputDecoration(
                               border: InputBorder.none,
                               hintText: 'List item',
                               filled: false,
                              ),
                             style: item.isDone ? const TextStyle(decoration: TextDecoration.lineThrough, color: Colors.grey) : null,
                           ),
                         ),
                         IconButton(
                           icon: const Icon(Icons.close),
                           onPressed: () {
                             setState(() {
                               _checklist.removeAt(index);
                               _checklistFocusNodes[index].dispose();
                               _checklistFocusNodes.removeAt(index);
                             });
                           },
                         )
                       ],
                     );
                   }),
                   ListTile(
                     leading: const Icon(Icons.add),
                     title: const Text('Add list item'),
                     onTap: () {
                       setState(() {
                         _checklist.add(NoteItem.create(title: ''));
                         final newNode = FocusNode();
                         _checklistFocusNodes.add(newNode);
                         newNode.requestFocus();
                       });
                     },
                   ),
                 ],
               ),
          ],
        ),
         bottomNavigationBar: BottomAppBar(
           color: bgColor,
           elevation: 0,
           child: Center(
             child: Text('Edited ${_getLastEdited()}', style: Theme.of(context).textTheme.bodySmall),
           ),
         ),
      ),
      ),
    );
  }
  
  String _getLastEdited() {
    // Simple placeholder, real formatting needs intl
    return "just now";
  }

  void _showColorPicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          height: 100,
          padding: const EdgeInsets.all(16),
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _colorCircle(0xFFFFFFFF), // White
              _colorCircle(0xFFF28B82), // Red
              _colorCircle(0xFFFBBC04), // Orange
              _colorCircle(0xFFFFF475), // Yellow
              _colorCircle(0xFFCCFF90), // Green
              _colorCircle(0xFFA7FFEB), // Teal
              _colorCircle(0xFFCBF0F8), // Blue
              _colorCircle(0xFFAECBFA), // Dark Blue
              _colorCircle(0xFFD7AEFB), // Purple
              _colorCircle(0xFFFDCFE8), // Pink
            ],
          ),
        );
      },
    );
  }

  Widget _colorCircle(int colorCode) {
    return GestureDetector(
      onTap: () {
        setState(() => _selectedColor = colorCode);
        Navigator.pop(context);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Color(colorCode),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.withAlpha(0x40)),
        ),
      ),
    );
  }
}
