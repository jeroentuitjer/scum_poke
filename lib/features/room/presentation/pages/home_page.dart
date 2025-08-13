import 'package:flutter/material.dart';
import 'package:scumpoke/app/theme/app_theme.dart';
import 'package:scumpoke/shared/services/firebase_service.dart';
import 'package:scumpoke/shared/models/user.dart';
import 'package:scumpoke/features/room/presentation/pages/room_page.dart';

class HomePage extends StatefulWidget {
  final User user;

  const HomePage({super.key, required this.user});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _roomNameController = TextEditingController();
  final _roomCodeController = TextEditingController();
  final _firebaseService = FirebaseService();

  @override
  void dispose() {
    _roomNameController.dispose();
    _roomCodeController.dispose();
    super.dispose();
  }

  void _showCreateRoomDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create New Room'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _roomNameController,
              decoration: const InputDecoration(
                labelText: 'Room Name',
                hintText: 'Enter room name',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _roomCodeController,
              decoration: const InputDecoration(
                labelText: 'Story Description (Optional)',
                hintText: 'What are we estimating?',
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_roomNameController.text.trim().isNotEmpty) {
                try {
                  final roomId = await _firebaseService.createRoom(
                    name: _roomNameController.text.trim(),
                    pokeMasterId: widget.user.id,
                    currentStory: _roomCodeController.text.trim().isEmpty
                        ? null
                        : _roomCodeController.text.trim(),
                  );

                  Navigator.pop(context);
                  _roomNameController.clear();
                  _roomCodeController.clear();

                  // Navigate to room page
                  final room = await _firebaseService.getRoom(roomId);
                  if (room != null && mounted) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            RoomPage(room: room, currentUser: widget.user),
                      ),
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error creating room: $e'),
                      backgroundColor: AppTheme.errorColor,
                    ),
                  );
                }
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showJoinRoomDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Join Room'),
        content: TextField(
          controller: _roomCodeController,
          decoration: const InputDecoration(
            labelText: 'Room Code',
            hintText: 'Enter room code',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_roomCodeController.text.trim().isNotEmpty) {
                try {
                  final room = await _firebaseService.getRoom(
                    _roomCodeController.text.trim(),
                  );

                  if (room != null) {
                    await _firebaseService.joinRoom(room.id, widget.user.id);

                    Navigator.pop(context);
                    _roomCodeController.clear();

                    // Navigate to room page
                    if (mounted) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) =>
                              RoomPage(room: room, currentUser: widget.user),
                        ),
                      );
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Room not found'),
                        backgroundColor: AppTheme.errorColor,
                      ),
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error joining room: $e'),
                      backgroundColor: AppTheme.errorColor,
                    ),
                  );
                }
              }
            },
            child: const Text('Join'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('SCUMPOKE'),
        actions: [
          IconButton(
            onPressed: () async {
              await _firebaseService.signOut();
              // TODO: Navigate back to login
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.backgroundColor, AppTheme.surfaceColor],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                // Welcome Section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        Icon(
                          widget.user.isPokeMaster
                              ? Icons.emoji_events
                              : Icons.people,
                          size: 64,
                          color: widget.user.isPokeMaster
                              ? AppTheme.primaryColor
                              : AppTheme.secondaryColor,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Welcome, ${widget.user.name}!',
                          style: Theme.of(context).textTheme.headlineMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.user.isPokeMaster
                              ? 'You are a Poke Master'
                              : 'You are Scum',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: widget.user.isPokeMaster
                                    ? AppTheme.primaryColor
                                    : AppTheme.secondaryColor,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Action Buttons
                if (widget.user.isPokeMaster) ...[
                  ElevatedButton.icon(
                    onPressed: _showCreateRoomDialog,
                    icon: const Icon(Icons.add),
                    label: const Text('Create New Room'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 20,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                OutlinedButton.icon(
                  onPressed: _showJoinRoomDialog,
                  icon: const Icon(Icons.group_add),
                  label: const Text('Join Existing Room'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 20,
                    ),
                  ),
                ),

                const Spacer(),

                // Fun Footer
                Text(
                  'Ready to estimate some stories?',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.textSecondaryColor,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '☕ ∞ ? 0 1 2 3 5 8 13 21',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.accentColor,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
