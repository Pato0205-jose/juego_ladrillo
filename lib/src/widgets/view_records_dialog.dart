import 'package:flutter/material.dart';
import '../services/game_record_helper.dart';

/// Diálogo para ver todos los records
class ViewRecordsDialog extends StatefulWidget {
  const ViewRecordsDialog({super.key});

  @override
  State<ViewRecordsDialog> createState() => _ViewRecordsDialogState();
}

class _ViewRecordsDialogState extends State<ViewRecordsDialog> {
  final GameRecordHelper _helper = GameRecordHelper();
  List<Map<String, dynamic>> _topScores = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTopScores();
  }

  Future<void> _loadTopScores() async {
    setState(() => _isLoading = true);
    try {
      final scores = await _helper.getTop5Records();
      setState(() {
        _topScores = scores;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
          maxWidth: MediaQuery.of(context).size.width * 0.9,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'TOP 5 RECORDS',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: const Color(0xff184e77),
                          ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            const SizedBox(height: 16),
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_topScores.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.emoji_events_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No hay records aún',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '¡Sé el primero en entrar al TOP 5!',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[500],
                            ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: _topScores.length,
                  itemBuilder: (context, index) {
                    final record = _topScores[index];
                    final position = index + 1;
                    final playerName = record['player_name'] as String? ?? 'Sin nombre';
                    final score = record['score'] as int? ?? 0;
                    final createdAt = record['created_at'] as String?;

                    Color positionColor;
                    IconData positionIcon;
                    if (position == 1) {
                      positionColor = Colors.amber;
                      positionIcon = Icons.looks_one;
                    } else if (position == 2) {
                      positionColor = Colors.grey[400]!;
                      positionIcon = Icons.looks_two;
                    } else if (position == 3) {
                      positionColor = Colors.brown[300]!;
                      positionIcon = Icons.looks_3;
                    } else {
                      positionColor = const Color(0xff184e77);
                      positionIcon = Icons.circle;
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: position <= 3
                            ? positionColor.withOpacity(0.1)
                            : Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: position <= 3 ? positionColor : Colors.grey[300]!,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          // Posición con ícono
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: positionColor,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              positionIcon,
                              color: Colors.white,
                              size: position <= 3 ? 28 : 20,
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Información
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  playerName.toUpperCase(),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (createdAt != null)
                                  Text(
                                    _formatDate(createdAt),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: Colors.grey[600],
                                          fontSize: 10,
                                        ),
                                  ),
                              ],
                            ),
                          ),
                          // Score
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xff184e77),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '$score',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 12),
            // Botón para refrescar
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: _loadTopScores,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Actualizar'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xff184e77),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                ),
              ],
            ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays == 0) {
        if (difference.inHours == 0) {
          return 'Hace ${difference.inMinutes} min';
        }
        return 'Hace ${difference.inHours} h';
      } else if (difference.inDays == 1) {
        return 'Ayer';
      } else if (difference.inDays < 7) {
        return 'Hace ${difference.inDays} días';
      } else {
        return '${date.day}/${date.month}/${date.year}';
      }
    } catch (e) {
      return '';
    }
  }
}


