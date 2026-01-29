import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:provider/provider.dart';
import '../providers/notes_provider.dart';
import '../models/note.dart';
import '../widgets/note_card.dart';
import 'note_editor_screen.dart';
import 'about_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showFab = true;

  @override
  void initState() {
    super.initState();
    // FAB is now fixed, no scroll listener needed for hiding it.
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<NotesProvider>(
      builder: (context, provider, child) {
        final notes = provider.filteredNotes;
        
        return Scaffold(
          body: CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverAppBar(
                floating: true,
                pinned: true,
                snap: true, // Snap effect for snappier feel
                title: _SearchField(),
                // Remove default styling to blend better
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                surfaceTintColor: Colors.transparent, 
                actions: [
                  IconButton(
                    onPressed: provider.toggleTheme,
                    icon: Icon(
                      provider.themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode_outlined
                    ),
                    tooltip: 'Toggle Theme',
                  ),
                  IconButton(
                    icon: Icon(provider.isGridMode ? Icons.view_agenda_outlined : Icons.grid_view),
                    onPressed: provider.toggleViewMode,
                    tooltip: 'Toggle View',
                  ),
                  IconButton(
                    onPressed: () {
                     Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AboutScreen()),
                      );
                    }, 
                    icon: const Icon(Icons.info_outline),
                    tooltip: 'About',
                  ),
                   const SizedBox(width: 8),
                ],
              ),
              if (notes.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.note_alt_outlined, size: 100, color: Theme.of(context).disabledColor),
                        const SizedBox(height: 16),
                         Text(
                          'Notes you add appear here',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context).disabledColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  sliver: provider.isGridMode
                      ? SliverMasonryGrid.count(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childCount: notes.length,
                          itemBuilder: (context, index) {
                            return NoteCard(
                              note: notes[index],
                              onTap: () => _openEditor(context, notes[index]),
                              onLongPress: () {}, 
                            );
                          },
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: NoteCard(
                                  note: notes[index],
                                  isGrid: false, 
                                  onTap: () => _openEditor(context, notes[index]),
                                  onLongPress: () {},
                                ),
                              );
                            },
                            childCount: notes.length,
                          ),
                        ),
                ),
            ],
          ),
          floatingActionButton: Hero(
            tag: 'new_note',
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF8AB4F8), // Light Blue
                    Color(0xFFF28B82), // Light Red
                    Color(0xFFFDD663), // Light Yellow
                    Color(0xFF81C995), // Light Green
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    spreadRadius: 1,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: () => _openEditor(context, null),
                  customBorder: const CircleBorder(),
                  child: const Center(
                    child: Icon(Icons.add, size: 32, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),

          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        );
      },
    );
  }

  void _openEditor(BuildContext context, Note? note) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => NoteEditorScreen(note: note)),
    );
  }
}

class _SearchField extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withAlpha(0x80), // ~50% opacity
        borderRadius: BorderRadius.circular(24),
      ),
      child: TextField(
        onChanged: (value) => Provider.of<NotesProvider>(context, listen: false).search(value),
        decoration: InputDecoration(
          hintText: 'Search your notes',
          border: InputBorder.none,
          prefixIcon: const Icon(Icons.search),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }
}
