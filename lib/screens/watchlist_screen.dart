import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/watch_item.dart';
import '../services/session_manager.dart';
import '../widgets/item_card.dart';

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  List<WatchItem> _items = [];
  String _filter = 'Tümü';
  bool _isLoading = true;
  bool _filterSet = false; // route argümanı bir kere okunur

  final _filters = ['Tümü', 'Film', 'Dizi', 'Anime', 'Favoriler'];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_filterSet) {
      final arg = ModalRoute.of(context)?.settings.arguments as String?;
      if (arg != null) _filter = arg;
      _filterSet = true;
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final uid = SessionManager.instance.userId;
    List<WatchItem> items;

    if (_filter == 'Favoriler') {
      items = await DatabaseHelper.instance.getFavorites(uid);
    } else if (_filter == 'Tümü') {
      items = await DatabaseHelper.instance.getAllItems(uid);
    } else if (_filter == 'İzleniyor' || _filter == 'Tamamlandı' || _filter == 'İzlenecek') {
      items = await DatabaseHelper.instance.getItemsByStatus(uid, _filter);
    } else {
      items = await DatabaseHelper.instance.getItemsByType(uid, _filter);
    }

    if (mounted) setState(() { _items = items; _isLoading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('İzleme Listem', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.indigo,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Container(
            color: Colors.indigo,
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
              children: _filters.map((f) {
                final sel = _filter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(f,
                        style: TextStyle(
                          fontSize: 12,
                          color: sel ? Colors.indigo : Colors.white,
                          fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                        )),
                    selected: sel,
                    onSelected: (_) { setState(() => _filter = f); _load(); },
                    backgroundColor: Colors.indigo[400],
                    selectedColor: Colors.white,
                    checkmarkColor: Colors.indigo,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? _emptyState()
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _items.length,
                    itemBuilder: (context, i) => ItemCard(
                      item: _items[i],
                      onTap: () async {
                        await Navigator.pushNamed(context, '/detail', arguments: _items[i]);
                        _load(); // Detaydan döndükten sonra listeyi yenile
                      },
                    ),
                  ),
                ),
    );
  }

  Widget _emptyState() {
    final isFav = _filter == 'Favoriler';
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(isFav ? Icons.favorite_border : Icons.search_off, size: 60, color: Colors.grey[400]),
          const SizedBox(height: 12),
          Text(
            isFav ? 'Favori içerik yok' : (_filter == 'Tümü' ? 'Henüz içerik eklenmedi' : '$_filter bulunamadı'),
            style: TextStyle(color: Colors.grey[500], fontSize: 15),
          ),
          if (isFav) ...[
            const SizedBox(height: 6),
            Text('Detay ekranında ♥ butonuna bas', style: TextStyle(color: Colors.grey[400], fontSize: 13)),
          ],
        ],
      ),
    );
  }
}
