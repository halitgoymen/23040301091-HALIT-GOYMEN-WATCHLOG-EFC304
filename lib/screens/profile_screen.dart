import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/user_model.dart';
import '../services/session_manager.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, int> _stats = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final stats = await DatabaseHelper.instance.getStatistics(SessionManager.instance.userId);
    if (mounted) setState(() { _stats = stats; _isLoading = false; });
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Çıkış Yap'),
        content: const Text('Hesabından çıkmak istiyor musun?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('İptal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Çıkış'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await DatabaseHelper.instance.clearSession();
      SessionManager.instance.clearUser();
      if (mounted) Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = SessionManager.instance.currentUser;
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Profil', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.indigo,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.logout, color: Colors.white), onPressed: _logout),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    _buildHeader(user),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('İstatistiklerim',
                              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.indigo)),
                          const SizedBox(height: 12),
                          GridView.count(
                            crossAxisCount: 3,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            children: [
                              _statCard('Toplam',     '${_stats['total']     ?? 0}', Icons.library_books_outlined, Colors.indigo,     null),
                              _statCard('Film',       '${_stats['film']      ?? 0}', Icons.movie_outlined,          Colors.blue,       'Film'),
                              _statCard('Dizi',       '${_stats['dizi']      ?? 0}', Icons.tv_outlined,             Colors.purple,     'Dizi'),
                              _statCard('Anime',      '${_stats['anime']     ?? 0}', Icons.animation_outlined,      Colors.deepPurple, 'Anime'),
                              _statCard('İzleniyor',  '${_stats['watching']  ?? 0}', Icons.play_circle_outline,     Colors.blue,       'İzleniyor'),
                              _statCard('Tamamlandı', '${_stats['completed'] ?? 0}', Icons.check_circle_outline,    Colors.green,      'Tamamlandı'),
                              _statCard('Favori',     '${_stats['favorites'] ?? 0}', Icons.favorite_outline,        Colors.red,        'Favoriler'),
                              _statCard('Ort. Puan',
                                (_stats['avgRating'] ?? 0) == 0 ? '-' : '${_stats['avgRating']}',
                                Icons.star_outline, Colors.amber[700]!, null),
                            ],
                          ),
                          if ((_stats['total'] ?? 0) > 0) ...[
                            const SizedBox(height: 24),
                            const Text('Tür Dağılımı',
                                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.indigo)),
                            const SizedBox(height: 12),
                            Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(children: [
                                  _bar('Film',  _stats['film']  ?? 0, _stats['total'] ?? 1, Colors.blue),
                                  const SizedBox(height: 10),
                                  _bar('Dizi',  _stats['dizi']  ?? 0, _stats['total'] ?? 1, Colors.purple),
                                  const SizedBox(height: 10),
                                  _bar('Anime', _stats['anime'] ?? 0, _stats['total'] ?? 1, Colors.deepPurple),
                                ]),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeader(UserModel? user) {
    return Container(
      color: Colors.indigo,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Column(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: Colors.white,
            child: Text(
              user?.username.substring(0, 1).toUpperCase() ?? '?',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.indigo),
            ),
          ),
          const SizedBox(height: 10),
          Text(user?.username ?? '',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 2),
          Text(user?.email ?? '',
              style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.7))),
          const SizedBox(height: 2),
          Text('Üye: ${user?.createdAt.substring(0, 10) ?? ''}',
              style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.55))),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color, String? filter) {
    final card = Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 2),
            Text(title,
                style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );

    if (filter == null) return card;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.pushNamed(context, '/watchlist', arguments: filter),
      child: card,
    );
  }

  Widget _bar(String label, int count, int total, Color color) {
    return Row(
      children: [
        SizedBox(width: 44, child: Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 13))),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total > 0 ? count / total : 0,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 10,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text('$count', style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 13)),
      ],
    );
  }
}
