import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/note.dart';

class NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final bool isGrid;

  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onLongPress,
    this.isGrid = true,
  });

  @override
  Widget build(BuildContext context) {
    // Determine text color based on background color brightness
    final Color backgroundColor = Color(note.color);
    final double luminance = backgroundColor.computeLuminance();
    final Color textColor = luminance > 0.5 ? Colors.black : Colors.white;

    Widget contentWidget = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min, // Important for List view
      children: [
        if (note.title.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Text(
              note.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ),
        if (note.content.isNotEmpty)
           Text(
             note.content,
             maxLines: isGrid ? 8 : 10, // More lines for list?
             overflow: TextOverflow.fade,
             style: TextStyle(
               fontSize: 14,
               color: textColor.withAlpha(0xCC), // ~80% opacity
               height: 1.4,
             ),
           ),
        if (note.checklist.isNotEmpty)
           Container(
             margin: const EdgeInsets.only(top: 8),
             child: Column(
               children: note.checklist.take(isGrid ? 4 : 8).map((item) {
                 return Row(
                   children: [
                     Icon(
                       item.isDone ? Icons.check_box : Icons.check_box_outline_blank,
                       size: 14,
                       color: textColor.withAlpha(0xB3),
                     ),
                     const SizedBox(width: 4),
                     Expanded(
                       child: Text(
                         item.title,
                         maxLines: 1,
                         overflow: TextOverflow.ellipsis,
                         style: TextStyle(
                           fontSize: 13,
                           color: textColor.withAlpha(0xB3),
                           decoration: item.isDone ? TextDecoration.lineThrough : null,
                         ),
                       ),
                     ),
                   ],
                 );
               }).toList(),
             ),
           ),

      ],
    );

    Widget dateWidget = Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        DateFormat('MMM d').format(note.updatedAt),
        style: TextStyle(
          fontSize: 10, 
          color: textColor.withOpacity(0.6),
          fontWeight: FontWeight.w500,
        ),
      ),
    );

    return Hero(
      tag: 'note_${note.id}',
      child: Card(
        color: backgroundColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.withAlpha(0x33), width: 1), 
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    contentWidget,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        dateWidget,
                      ],
                    ),
                  ],
                ),
              ),
              if (note.isPinned)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Icon(Icons.push_pin, size: 18, color: textColor.withAlpha(0xaa)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
