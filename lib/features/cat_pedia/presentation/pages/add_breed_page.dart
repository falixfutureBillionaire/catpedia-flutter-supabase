import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/cat_pedia_providers.dart';

class AddBreedPage extends ConsumerStatefulWidget {
  const AddBreedPage({super.key});

  @override
  ConsumerState<AddBreedPage> createState() => _AddBreedPageState();
}

class _AddBreedPageState extends ConsumerState<AddBreedPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _originController = TextEditingController();
  final _temperamentController = TextEditingController();
  final _lifespanController = TextEditingController(text: '12–16 tahun');
  final _descriptionController = TextEditingController();
  final _imageUrlController = TextEditingController(
    text:
        'https://images.unsplash.com/photo-1519052537078-e6302a4968d4?auto=format&fit=crop&w=800&q=80',
  );

  String _careLevel = 'Mudah';
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _originController.dispose();
    _temperamentController.dispose();
    _lifespanController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      await ref.read(catBreedsProvider.notifier).addBreed(
            name: _nameController.text.trim(),
            origin: _originController.text.trim(),
            temperament: _temperamentController.text.trim(),
            careLevel: _careLevel,
            lifespan: _lifespanController.text.trim(),
            description: _descriptionController.text.trim(),
            imageUrl: _imageUrlController.text.trim(),
          );
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Ras Kucing')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text(
              'Data yang disimpan akan langsung dikirim ke tabel cat_breeds di Supabase.',
              style: TextStyle(fontSize: 13.5, color: AppTheme.muted),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _nameController,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Nama Ras Kucing',
                hintText: 'Contoh: Munchkin',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _originController,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Negara Asal',
                hintText: 'Contoh: Amerika Serikat',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _careLevel,
              decoration: const InputDecoration(
                labelText: 'Tingkat Perawatan',
              ),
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
            const SizedBox(height: 14),
            TextFormField(
              controller: _lifespanController,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Rata-rata Usia',
                hintText: 'Contoh: 12–15 tahun',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _temperamentController,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Sifat / Karakter (pisahkan koma)',
                hintText: 'Contoh: Ramah, Aktif, Cerdas',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descriptionController,
              enabled: !_saving,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Deskripsi & Tips Perawatan',
                alignLabelWithHint: true,
              ),
              validator: (v) => (v == null || v.trim().length < 10)
                  ? 'Minimal 10 karakter'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _imageUrlController,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'URL Foto Kucing (opsional)',
                hintText: 'https://...',
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.cloud_upload_rounded),
              label: Text(_saving ? 'Menyimpan...' : 'Simpan ke Supabase'),
            ),
          ],
        ),
      ),
    );
  }
}
