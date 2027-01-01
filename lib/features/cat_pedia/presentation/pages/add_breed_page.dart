import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/cat_pedia_providers.dart';

class AddBreedPage extends ConsumerStatefulWidget {
  const AddBreedPage({super.key});

  @override
  ConsumerState<AddBreedPage> createState() => _AddBreedPageState();
}

class _AddBreedPageState extends ConsumerState<AddBreedPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _originCtrl = TextEditingController();
  final _temperamentCtrl = TextEditingController();
  final _lifespanCtrl = TextEditingController(text: '12-15 tahun');
  final _descCtrl = TextEditingController();
  final _imageCtrl = TextEditingController();

  String _careLevel = 'Mudah';
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _originCtrl.dispose();
    _temperamentCtrl.dispose();
    _lifespanCtrl.dispose();
    _descCtrl.dispose();
    _imageCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(catBreedsProvider.notifier).addBreed(
        name: _nameCtrl.text.trim(),
        origin: _originCtrl.text.trim(),
        temperament: _temperamentCtrl.text.trim(),
        careLevel: _careLevel,
        lifespan: _lifespanCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        imageUrl: _imageCtrl.text.trim(),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Ras')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Nama ras',
                hintText: 'Contoh: Munchkin',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _originCtrl,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Asal',
                hintText: 'Contoh: Amerika Serikat',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _careLevel,
              decoration: const InputDecoration(labelText: 'Perawatan'),
              items: const [
                DropdownMenuItem(value: 'Mudah', child: Text('Mudah')),
                DropdownMenuItem(value: 'Sedang', child: Text('Sedang')),
                DropdownMenuItem(value: 'Intensif', child: Text('Intensif')),
              ],
              onChanged: _saving
                  ? null
                  : (v) {
                      if (v != null) setState(() => _careLevel = v);
                    },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _lifespanCtrl,
              enabled: !_saving,
              decoration: const InputDecoration(labelText: 'Rata-rata usia'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _temperamentCtrl,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Karakter (pisahkan koma)',
                hintText: 'Ramah, Aktif, Jinak',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              enabled: !_saving,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Deskripsi',
                alignLabelWithHint: true,
              ),
              validator: (v) => (v == null || v.trim().length < 10)
                  ? 'Minimal 10 karakter'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _imageCtrl,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'URL foto (opsional)',
                hintText: 'https://...',
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
