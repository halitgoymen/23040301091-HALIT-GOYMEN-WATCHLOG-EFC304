import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/watch_item.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_dropdown.dart';

class EditScreen extends StatefulWidget {
  const EditScreen({super.key});

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  final _titleController   = TextEditingController();
  final _notesController   = TextEditingController();
  final _linkController    = TextEditingController();
  final _episodeController = TextEditingController();

  String _type   = 'Film';
  String _status = 'İzlenecek';
  int _rating    = 0;
  bool _isSaving = false;
  bool _initialized = false;

  late WatchItem _original;

  final _types    = ['Film', 'Dizi', 'Anime'];
  final _statuses = ['İzlenecek', 'İzleniyor', 'Tamamlandı'];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _original = ModalRoute.of(context)!.settings.arguments as WatchItem;
      _titleController.text   = _original.title;
      _notesController.text   = _original.notes;
      _linkController.text    = _original.watchLink;
      _episodeController.text = _original.episode > 0 ? '${_original.episode}' : '';
      _type   = _original.type;
      _status = _original.status;
      _rating = _original.rating;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _linkController.dispose();
    _episodeController.dispose();
    super.dispose();
  }

  Future<void> _update() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('İçerik adı boş bırakılamaz!')));
      return;
    }
    setState(() => _isSaving = true);

    final updated = _original.copyWith(
      title: _titleController.text.trim(),
      type: _type,
      status: _status,
      rating: _rating,
      notes: _notesController.text.trim(),
      episode: int.tryParse(_episodeController.text) ?? 0,
      watchLink: _linkController.text.trim(),
    );

    await DatabaseHelper.instance.updateItem(updated);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Güncellendi!'), backgroundColor: Colors.green));
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Düzenle', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            CustomTextField(label: 'İçerik Adı *', hint: 'Örn: Breaking Bad', controller: _titleController),
            CustomDropdown(label: 'Tür', value: _type, items: _types, onChanged: (v) => setState(() => _type = v!)),
            CustomDropdown(label: 'Durum', value: _status, items: _statuses, onChanged: (v) => setState(() => _status = v!)),
            _buildRating(),
            const SizedBox(height: 8),
            if (_status == 'İzleniyor') ...[
              CustomTextField(
                label: 'Kaçıncı Bölüm',
                hint: 'Örn: 5',
                controller: _episodeController,
                keyboardType: TextInputType.number,
              ),
              CustomTextField(
                label: 'İzleme Linki',
                hint: 'https://...',
                controller: _linkController,
                keyboardType: TextInputType.url,
              ),
            ],
            CustomTextField(label: 'Notlar', hint: 'İsteğe bağlı...', controller: _notesController, maxLines: 3),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isSaving ? null : _update,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isSaving
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Güncelle', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRating() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Puan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.indigo)),
        const SizedBox(height: 6),
        Row(
          children: [
            const Text('0', style: TextStyle(color: Colors.grey)),
            Expanded(
              child: Slider(
                value: _rating.toDouble(), min: 0, max: 10, divisions: 10,
                activeColor: Colors.indigo,
                label: _rating == 0 ? 'Puanlanmadı' : '$_rating / 10',
                onChanged: (v) => setState(() => _rating = v.round()),
              ),
            ),
            const Text('10', style: TextStyle(color: Colors.grey)),
            const SizedBox(width: 8),
            SizedBox(
              width: 36,
              child: Text(_rating == 0 ? '-' : '$_rating', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.indigo), textAlign: TextAlign.center),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
