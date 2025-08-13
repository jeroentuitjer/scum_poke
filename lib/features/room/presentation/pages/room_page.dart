import 'package:flutter/material.dart';
import 'package:scumpoke/app/theme/app_theme.dart';
import 'package:scumpoke/shared/services/firebase_service.dart';
import 'package:scumpoke/shared/models/room.dart';
import 'package:scumpoke/shared/models/user.dart';
import 'package:scumpoke/shared/models/vote.dart';
import 'package:scumpoke/shared/widgets/voting_card.dart';

class RoomPage extends StatefulWidget {
  final Room room;
  final User currentUser;

  const RoomPage({super.key, required this.room, required this.currentUser});

  @override
  State<RoomPage> createState() => _RoomPageState();
}

class _RoomPageState extends State<RoomPage> {
  final _firebaseService = FirebaseService();
  String? _selectedCard;
  List<Vote> _votes = [];
  bool _isVoting = false;

  @override
  void initState() {
    super.initState();
    _loadVotes();
  }

  Future<void> _loadVotes() async {
    try {
      final votes = await _firebaseService.getVotes(widget.room.id);
      setState(() {
        _votes = votes;
      });
    } catch (e) {
      print('Error loading votes: $e');
    }
  }

  Future<void> _submitVote(String cardValue) async {
    if (_isVoting) return;

    setState(() => _isVoting = true);

    try {
      await _firebaseService.submitVote(
        roomId: widget.room.id,
        userId: widget.currentUser.id,
        cardValue: cardValue,
        userName: widget.currentUser.name,
      );

      setState(() {
        _selectedCard = cardValue;
      });

      await _loadVotes();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Vote submitted: $cardValue'),
          backgroundColor: AppTheme.primaryColor,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error submitting vote: $e'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    } finally {
      setState(() => _isVoting = false);
    }
  }

  Future<void> _resetRoom() async {
    try {
      await _firebaseService.resetRoom(widget.room.id);
      setState(() {
        _selectedCard = null;
      });
      await _loadVotes();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Room reset! New voting round started.'),
          backgroundColor: AppTheme.warningColor,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error resetting room: $e'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  Future<void> _revealCards() async {
    try {
      await _firebaseService.revealRoom(widget.room.id);
      await _loadVotes();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cards revealed!'),
          backgroundColor: AppTheme.accentColor,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error revealing cards: $e'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPokeMaster = widget.currentUser.id == widget.room.pokeMasterId;
    final hasVoted = _votes.any((vote) => vote.userId == widget.currentUser.id);
    final allVoted = _votes.length >= widget.room.scumIds.length;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(widget.room.name),
        actions: [
          if (isPokeMaster) ...[
            IconButton(
              onPressed: _resetRoom,
              icon: const Icon(Icons.refresh),
              tooltip: 'Reset Room',
            ),
            IconButton(
              onPressed: allVoted ? _revealCards : null,
              icon: const Icon(Icons.visibility),
              tooltip: 'Reveal Cards',
            ),
          ],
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
                // Room Info Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Room: ${widget.room.name}',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: widget.room.isRevealed
                                    ? AppTheme.accentColor
                                    : AppTheme.warningColor,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                widget.room.isRevealed ? 'Revealed' : 'Voting',
                                style: const TextStyle(
                                  color: AppTheme.backgroundColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (widget.room.currentStory != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            'Story: ${widget.room.currentStory}',
                            style: Theme.of(context).textTheme.bodyLarge,
                            textAlign: TextAlign.center,
                          ),
                        ],
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildInfoChip(
                              'Poke Master',
                              widget.room.pokeMasterId == widget.currentUser.id,
                              AppTheme.primaryColor,
                            ),
                            _buildInfoChip(
                              'Scum',
                              '${widget.room.scumIds.length}',
                              AppTheme.secondaryColor,
                            ),
                            _buildInfoChip(
                              'Votes',
                              '${_votes.length}/${widget.room.scumIds.length}',
                              AppTheme.accentColor,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Voting Section
                if (!widget.room.isRevealed) ...[
                  Text(
                    'Select Your Vote',
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),

                  VotingCardGrid(
                    selectedValue: _selectedCard,
                    isRevealed: false,
                    onCardSelected: _submitVote,
                    isClickable: !hasVoted && !_isVoting,
                  ),

                  if (hasVoted) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.primaryColor),
                      ),
                      child: Text(
                        'You voted: $_selectedCard',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ] else ...[
                  // Results Section
                  Text(
                    'Voting Results',
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),

                  Expanded(
                    child: ListView.builder(
                      itemCount: _votes.length,
                      itemBuilder: (context, index) {
                        final vote = _votes[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppTheme.primaryColor,
                              child: Text(
                                vote.cardValue,
                                style: const TextStyle(
                                  color: AppTheme.backgroundColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(vote.userName ?? 'Unknown'),
                            subtitle: Text(
                              PlanningPokerCards.getDescription(vote.cardValue),
                            ),
                            trailing: Text(
                              vote.cardValue,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    color: AppTheme.primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Action Buttons
                if (isPokeMaster && !widget.room.isRevealed) ...[
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _resetRoom,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reset Room'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: allVoted ? _revealCards : null,
                          icon: const Icon(Icons.visibility),
                          label: const Text('Reveal Cards'),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(String label, dynamic value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: color),
          ),
          Text(
            value.toString(),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
