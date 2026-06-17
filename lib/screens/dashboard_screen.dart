import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/watch_item.dart';
import '../services/session_manager.dart';
import '../widgets/item_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, int> _stats = {};
  List<WatchItem> _recent = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final uid    = SessionManager.instance.userId;
    final stats  = await DatabaseHelper.instance.getStatistics(uid);
    final recent = await DatabaseHelper.instance.getRecentItems(uid, 5);
    if (mounted) setState(() { _stats = stats; _recent = recent; _isLoading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final username = SessionManager.instance.currentUser?.username ?? '';
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(child: _buildHeader(username)),
                  SliverToBoxAdapter(child: _buildStatRow()),
                  SliverToBoxAdapter(child: _buildRecentHeader()),
                  if (_recent.isEmpty)
                    SliverToBoxAdapter(child: _buildEmpty())
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => ItemCard(
                          item: _recent[i],
                          onTap: () async {
                            await Navigator.pushNamed(context, '/detail', arguments: _recent[i]);
                            _load(); // Detaydan döndükten sonra istatistikleri güncelle
                          },
                        ),
                        childCount: _recent.length,
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 80)),
                ],
              ),
            ),
    );
  }

  Widget _buildHeader(String username) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3949AB), Color(0xFF5E35B1)],
        ),
      ),
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 20, 20, 24),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Merhaba, $username 👋',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 4),
                Text(
                  (_stats['total'] ?? 0) == 0 ? 'Henüz içerik eklenmedi' : '${_stats['total']} içerik listelendi',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.remove_red_eye_outlined, color: Colors.white, size: 26),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow() {
    final items = [
      {'label': 'İzleniyor',  'value': '${_stats['watching']  ?? 0}', 'icon': Icons.play_circle_outline,  'color': const Color(0xFF42A5F5)},
      {'label': 'Tamamlandı', 'value': '${_stats['completed'] ?? 0}', 'icon': Icons.check_circle_outline, 'color': const Color(0xFF66BB6A)},
      {'label': 'İzlenecek',  'value': '${_stats['planned']   ?? 0}', 'icon': Icons.bookmark_outline,     'color': const Color(0xFFFFA726)},
      {'label': 'Favori',     'value': '${_stats['favorites'] ?? 0}', 'icon': Icons.favorite_outline,     'color': const Color(0xFFEF5350)},
    ];

    return Container(
      color: const Color(0xFFF4F6FA),
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: items.map((item) {
            final color = item['color'] as Color;
            final icon  = item['icon']  as IconData;
            return Container(
              width: 110,
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                    child: Icon(icon, color: color, size: 20),
                  ),
                  const SizedBox(height: 10),
                  Text(item['value'] as String, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
                  const SizedBox(height: 2),
                  Text(item['label'] as String, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildRecentHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Son Eklenenler', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/watchlist'),
            child: const Text('Tümünü Gör', style: TextStyle(color: Colors.indigo, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.movie_filter_outlined, size: 52, color: Colors.grey[300]),
            const SizedBox(height: 12),
            Text('Henüz içerik eklenmedi', style: TextStyle(color: Colors.grey[400], fontSize: 14)),
            const SizedBox(height: 4),
            Text('Sağ alttaki + butonuna bas', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
