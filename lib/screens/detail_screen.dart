import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/database_helper.dart';
import '../models/watch_item.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key});
  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late WatchItem _item;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _item = ModalRoute.of(context)!.settings.arguments as WatchItem;
      _initialized = true;
    }
  }

  Future<void> _toggleFavorite() async {
    await DatabaseHelper.instance.toggleFavorite(_item.id!, _item.isFavorite);
    setState(() => _item = _item.copyWith(isFavorite: _item.isFavorite == 1 ? 0 : 1));
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sil'),
        content: Text('"${_item.title}" silinsin mi?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('İptal')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), style: TextButton.styleFrom(foregroundColor: Colors.red), child: const Text('Sil')),
        ],
      ),
    );
    if (ok == true) {
      await DatabaseHelper.instance.deleteItem(_item.id!);
      if (mounted) Navigator.pop(context);
    }
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'İzleniyor':  return Colors.blue;
      case 'Tamamlandı': return Colors.green;
      case 'İzlenecek':  return Colors.orange;
      default:           return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(_item.title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white), overflow: TextOverflow.ellipsis),
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_item.isFavorite == 1 ? Icons.favorite : Icons.favorite_border,
                color: _item.isFavorite == 1 ? Colors.red[300] : Colors.white),
            onPressed: _toggleFavorite,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _card(Column(children: [
              _row(Icons.title,                'Ad',     _item.title),
              const Divider(),
              _row(Icons.category_outlined,    'Tür',    _item.type),
              const Divider(),
              _row(Icons.info_outline,         'Durum',  _item.status, color: _statusColor(_item.status)),
              const Divider(),
              _row(Icons.star_outline,         'Puan',   _item.rating == 0 ? 'Puanlanmadı' : '${_item.rating} / 10', color: _item.rating > 0 ? Colors.amber[700] : null),
              const Divider(),
              _row(Icons.calendar_today_outlined, 'Tarih', _item.createdAt.substring(0, 10)),
            ])),

            if (_item.status == 'İzleniyor') ...[
              const SizedBox(height: 16),
              _card(Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(children: [
                    Icon(Icons.play_circle_outline, color: Colors.blue, size: 20),
                    SizedBox(width: 8),
                    Text('İzleme Bilgisi', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                  ]),
                  const SizedBox(height: 12),
                  if (_item.episode > 0) _row(Icons.format_list_numbered, 'Bölüm', '${_item.episode}. bölümde'),
                  if (_item.watchLink.isNotEmpty) ...[
                    if (_item.episode > 0) const Divider(),
                    _row(Icons.link, 'Link', _item.watchLink, color: Colors.blue, onTap: () {
                      final messenger = ScaffoldMessenger.of(context);
                      Clipboard.setData(ClipboardData(text: _item.watchLink));
                      messenger.showSnackBar(const SnackBar(content: Text('Link kopyalandı!'), duration: Duration(seconds: 1)));
                    }),
                  ],
                  if (_item.episode == 0 && _item.watchLink.isEmpty)
                    Text('Bölüm ve link bilgisi eklenmemiş.', style: TextStyle(color: Colors.grey[500], fontSize: 13)),
                ],
              )),
            ],

            if (_item.notes.isNotEmpty) ...[
              const SizedBox(height: 16),
              _card(Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.notes, color: Colors.indigo, size: 20),
                    const SizedBox(width: 8),
                    Text('Notlar', style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500)),
                  ]),
                  const SizedBox(height: 10),
                  Text(_item.notes, style: const TextStyle(fontSize: 15)),
                ],
              )),
            ],

            const SizedBox(height: 24),
            Row(children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Düzenle'),
                  onPressed: () async {
                    final nav = Navigator.of(context);
                    final updated = await nav.pushNamed('/edit', arguments: _item);
                    if (updated == true) nav.pop();
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Sil'),
                  onPressed: _delete,
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.red), padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _card(Widget child) => Card(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: Padding(padding: const EdgeInsets.all(16), child: child),
  );

  Widget _row(IconData icon, String label, String value, {Color? color, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: GestureDetector(
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, color: Colors.indigo, size: 20),
            const SizedBox(width: 12),
            SizedBox(width: 56, child: Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 13))),
            Expanded(child: Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: color), overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
    );
  }
}
