import 'package:flutter/material.dart';
import '../models/watch_item.dart';

class ItemCard extends StatelessWidget {
  final WatchItem item;
  final VoidCallback onTap;

  const ItemCard({super.key, required this.item, required this.onTap});

  IconData _typeIcon() {
    switch (item.type) {
      case 'Film':  return Icons.movie_outlined;
      case 'Dizi':  return Icons.tv_outlined;
      case 'Anime': return Icons.animation_outlined;
      default:      return Icons.play_circle_outline;
    }
  }

  Color _typeColor() {
    switch (item.type) {
      case 'Film':  return Colors.indigo;
      case 'Dizi':  return Colors.purple;
      case 'Anime': return Colors.deepPurple;
      default:      return Colors.grey;
    }
  }

  Color _statusColor() {
    switch (item.status) {
      case 'İzleniyor':  return Colors.blue;
      case 'Tamamlandı': return Colors.green;
      case 'İzlenecek':  return Colors.orange;
      default:           return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _typeColor();
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_typeIcon(), color: color, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _badge(item.type, color),
                        const SizedBox(width: 6),
                        _badge(item.status, _statusColor()),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (item.rating > 0)
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 15),
                        const SizedBox(width: 2),
                        Text('${item.rating}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  if (item.isFavorite == 1)
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Icon(Icons.favorite, color: Colors.red, size: 15),
                    ),
                ],
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500),
      ),
    );
  }
}
