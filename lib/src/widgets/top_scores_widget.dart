import 'package:flutter/material.dart';
import '../services/game_record_helper.dart';

/// Widget para mostrar el Top 5 de scores
class TopScoresWidget extends StatefulWidget {
  const TopScoresWidget({super.key});

  @override
  State<TopScoresWidget> createState() => _TopScoresWidgetState();
}

class _TopScoresWidgetState extends State<TopScoresWidget> {
  final GameRecordHelper _helper = GameRecordHelper();
  List<Map<String, dynamic>> _topScores = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTopScores();
    // Recargar cada 5 segundos cuando está visible
    _startAutoRefresh();
  }

  void _startAutoRefresh() {
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        _loadTopScores();
        _startAutoRefresh();
      }
    });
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
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xff184e77), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'TOP 5 SCORES',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff184e77),
                ),
          ),
          const SizedBox(height: 12),
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_topScores.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'No hay scores aún',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            )
          else
            ...(_topScores.asMap().entries.map((entry) {
              final index = entry.key;
              final record = entry.value;
              final position = index + 1;
              final playerName = record['player_name'] as String? ?? 'Sin nombre';
              final score = record['score'] as int? ?? 0;

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: position <= 3
                      ? const Color(0xffa9d6e5).withOpacity(0.3)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    // Posición
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: position == 1
                            ? Colors.amber
                            : position == 2
                                ? Colors.grey[400]
                                : position == 3
                                    ? Colors.brown[300]
                                    : const Color(0xff184e77),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '$position',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Nombre
                    Expanded(
                      child: Text(
                        playerName.toUpperCase(),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    // Score
                    Text(
                      '$score',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: const Color(0xff184e77),
                          ),
                    ),
                  ],
                ),
              );
            }).toList()),
          const SizedBox(height: 8),
          // Botón para refrescar
          Center(
            child: TextButton.icon(
              onPressed: _loadTopScores,
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Actualizar'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xff184e77),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

