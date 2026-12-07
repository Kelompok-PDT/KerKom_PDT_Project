import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/api/admin_products_repository.dart';
import '../../core/api/api_error.dart';
import '../../core/api/product.dart';
import '../../core/api/product_input.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/format.dart';
import 'admin_widgets.dart';

const _allSizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];
const _maxImages = 8;

/// Create (`productId == null`) or edit one product.
class ProductFormPage extends ConsumerWidget {
  const ProductFormPage({super.key, this.productId, this.isEdit = false});

  final int? productId;

  /// True for `/admin/produk/:id`, even when `:id` is not a number.
  final bool isEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!isEdit) return const _ProductForm();

    final id = productId;
    if (id == null) {
      return const AdminScrollBody(
        title: 'Produk tidak ditemukan',
        children: [
          EmptyPanel(
            title: 'Alamat produk tidak valid',
            body: 'Kembali ke daftar produk dan pilih produk dari sana.',
          ),
        ],
      );
    }

    return ref
        .watch(adminProductProvider(id))
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => AdminScrollBody(
            title: 'Edit produk',
            children: [
              ErrorPanel(
                message: messageOf(error),
                onRetry: () => ref.invalidate(adminProductProvider(id)),
              ),
            ],
          ),
          // Keyed by id so switching products rebuilds the form state.
          data: (product) => _ProductForm(key: ValueKey(id), initial: product),
        );
  }
}

class _ProductForm extends ConsumerStatefulWidget {
  const _ProductForm({super.key, this.initial});

  final Product? initial;

  @override
  ConsumerState<_ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends ConsumerState<_ProductForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _slug;
  late final TextEditingController _collection;
  late final TextEditingController _price;
  late final TextEditingController _description;
  late final TextEditingController _shopee;
  late final TextEditingController _tokopedia;
  late final TextEditingController _sortOrder;

  late final Set<String> _sizes;
  late final List<String> _images;
  late bool _isActive;

  // Typing in the slug field stops it from following the name.
  late bool _slugTouched;

  bool _saving = false;
  bool _uploading = false;
  String? _sizesError;
  String? _imagesError;
  String? _formError;

  bool get _isNew => widget.initial == null;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    _name = TextEditingController(text: p?.name ?? '');
    _slug = TextEditingController(text: p?.slug ?? '');
    _collection = TextEditingController(text: p?.collection ?? '');
    _price = TextEditingController(text: p == null ? '' : '${p.price}');
    _description = TextEditingController(text: p?.description ?? '');
    _shopee = TextEditingController(text: p?.shopeeUrl ?? '');
    _tokopedia = TextEditingController(text: p?.tokopediaUrl ?? '');
    _sortOrder = TextEditingController(text: '${p?.sortOrder ?? 0}');
    _sizes = {...?p?.sizes};
    _images = [...?p?.images];
    _isActive = p?.isActive ?? true;
    _slugTouched = !_isNew;

    _name.addListener(() {
      if (!_slugTouched) _slug.text = slugify(_name.text);
    });
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _slug,
      _collection,
      _price,
      _description,
      _shopee,
      _tokopedia,
      _sortOrder,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? value, String label) =>
      (value ?? '').trim().isEmpty ? '$label wajib diisi.' : null;

  String? _optionalUrl(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return null;
    return RegExp(r'^https?://', caseSensitive: false).hasMatch(text)
        ? null
        : 'Link harus diawali http:// atau https://';
  }

  String? _nullIfEmpty(String text) {
    final trimmed = text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  bool _validateExtras() {
    setState(() {
      _sizesError = _sizes.isEmpty ? 'Pilih minimal satu ukuran.' : null;
      _imagesError = _images.isEmpty ? 'Tambahkan minimal satu gambar.' : null;
    });
    return _sizesError == null && _imagesError == null;
  }

  Future<void> _addImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    setState(() {
      _uploading = true;
      _imagesError = null;
    });
    try {
      final path = await ref
          .read(adminProductsRepositoryProvider)
          .uploadImage(picked);
      if (mounted) setState(() => _images.add(path));
    } on ApiException catch (error) {
      if (mounted) setState(() => _imagesError = error.message);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    // Run both so every problem shows at once.
    final fieldsOk = _formKey.currentState?.validate() ?? false;
    final extrasOk = _validateExtras();
    if (!fieldsOk || !extrasOk) return;

    final input = ProductInput(
      name: _name.text.trim(),
      slug: _slug.text.trim(),
      description: _nullIfEmpty(_description.text),
      price: int.parse(_price.text.trim()),
      collection: _collection.text.trim(),
      // Keep the canonical order (S before M) whatever order they were tapped in.
      sizes: _allSizes.where(_sizes.contains).toList(growable: false),
      images: List.of(_images),
      shopeeUrl: _nullIfEmpty(_shopee.text),
      tokopediaUrl: _nullIfEmpty(_tokopedia.text),
      isActive: _isActive,
      sortOrder: int.tryParse(_sortOrder.text.trim()) ?? 0,
    );

    setState(() {
      _saving = true;
      _formError = null;
    });
    try {
      final repository = ref.read(adminProductsRepositoryProvider);
      final initial = widget.initial;
      if (initial == null) {
        await repository.create(input);
      } else {
        await repository.update(initial.id, input);
        ref.invalidate(adminProductProvider(initial.id));
      }
      ref.invalidate(adminProductsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Produk disimpan')));
      context.go('/admin/produk');
    } on ApiException catch (error) {
      if (mounted) setState(() => _formError = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AdminScrollBody(
      title: _isNew ? 'Produk baru' : 'Edit produk',
      maxWidth: 760,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _name,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Nama produk'),
                validator: (v) => _required(v, 'Nama'),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _slug,
                textInputAction: TextInputAction.next,
                onChanged: (_) => _slugTouched = true,
                decoration: const InputDecoration(
                  labelText: 'Slug',
                  helperText: 'Dipakai di alamat produk, mis. wish-me-luck-tee',
                ),
                validator: (v) {
                  final text = (v ?? '').trim();
                  if (text.isEmpty) return 'Slug wajib diisi.';
                  return RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$').hasMatch(text)
                      ? null
                      : 'Hanya huruf kecil, angka, dan tanda hubung.';
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.lg,
                children: [
                  _half(
                    context,
                    TextFormField(
                      controller: _collection,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Koleksi',
                        helperText: 'Mis. Drop 01',
                      ),
                      validator: (v) => _required(v, 'Koleksi'),
                    ),
                  ),
                  _half(
                    context,
                    TextFormField(
                      controller: _price,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Harga',
                        prefixText: 'Rp ',
                        helperText: 'Rupiah penuh, tanpa titik',
                      ),
                      validator: (v) {
                        final text = (v ?? '').trim();
                        if (text.isEmpty) return 'Harga wajib diisi.';
                        return int.tryParse(text) == null
                            ? 'Harga tidak valid.'
                            : null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _description,
                minLines: 3,
                maxLines: 6,
                maxLength: 5000,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi (opsional)',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Ukuran', style: theme.textTheme.labelLarge),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final size in _allSizes)
                    _SizeChip(
                      label: size,
                      selected: _sizes.contains(size),
                      onChanged: (on) => setState(() {
                        if (on) {
                          _sizes.add(size);
                        } else {
                          _sizes.remove(size);
                        }
                        _sizesError = null;
                      }),
                    ),
                ],
              ),
              if (_sizesError != null) _FieldError(_sizesError!),
              const SizedBox(height: AppSpacing.xl),
              Text('Gambar', style: theme.textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Gambar pertama jadi foto utama. JPG, PNG, atau WebP, maks. 5 MB.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: [
                  for (final (index, path) in _images.indexed)
                    _ImageTile(
                      path: path,
                      isCover: index == 0,
                      onRemove: () => setState(() => _images.removeAt(index)),
                    ),
                  _AddImageTile(
                    uploading: _uploading,
                    enabled: !_uploading && _images.length < _maxImages,
                    onTap: _addImage,
                  ),
                ],
              ),
              if (_imagesError != null) _FieldError(_imagesError!),
              const SizedBox(height: AppSpacing.xl),
              TextFormField(
                controller: _shopee,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Link Shopee (opsional)',
                ),
                validator: _optionalUrl,
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _tokopedia,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Link Tokopedia (opsional)',
                ),
                validator: _optionalUrl,
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _sortOrder,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Urutan tampil',
                  helperText: 'Angka kecil tampil lebih dulu di toko',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: AppColors.surface,
                activeTrackColor: AppColors.ink,
                title: const Text('Tampilkan di toko'),
                subtitle: Text(
                  _isActive
                      ? 'Pembeli bisa melihat produk ini.'
                      : 'Disembunyikan dari toko, tetap tersimpan di admin.',
                ),
                value: _isActive,
                onChanged: (value) => setState(() => _isActive = value),
              ),
              if (_formError != null) ...[
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.dangerInk),
                  ),
                  child: Text(
                    _formError!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.dangerInk,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  FilledButton(
                    onPressed: (_saving || _uploading) ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('SIMPAN PRODUK'),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  OutlinedButton(
                    onPressed: _saving
                        ? null
                        : () => context.go('/admin/produk'),
                    child: const Text('BATAL'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.section),
            ],
          ),
        ),
      ],
    );
  }

  /// Two columns when there is room, one when there is not.
  Widget _half(BuildContext context, Widget child) {
    final width = MediaQuery.sizeOf(context).width;
    return SizedBox(width: width >= 1100 ? 360 : double.infinity, child: child);
  }
}

class _FieldError extends StatelessWidget {
  const _FieldError(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Text(
        message,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: AppColors.dangerInk),
      ),
    );
  }
}

class _SizeChip extends StatelessWidget {
  const _SizeChip({
    required this.label,
    required this.selected,
    required this.onChanged,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: selected ? AppColors.surface : AppColors.ink,
      ),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.ink,
      backgroundColor: AppColors.surface,
      side: const BorderSide(color: AppColors.lineStrong),
      shape: const RoundedRectangleBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onSelected: onChanged,
    );
  }
}

class _ImageTile extends StatelessWidget {
  const _ImageTile({
    required this.path,
    required this.isCover,
    required this.onRemove,
  });

  final String path;
  final bool isCover;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.lineStrong),
          ),
          child: ProductThumb(path: path, size: 132),
        ),
        if (isCover)
          Positioned(
            left: 0,
            bottom: 0,
            child: Container(
              color: AppColors.ink,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(
                'UTAMA',
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: AppColors.surface),
              ),
            ),
          ),
        Positioned(
          right: 0,
          top: 0,
          child: Material(
            color: AppColors.surface,
            child: InkWell(
              onTap: onRemove,
              child: const Tooltip(
                message: 'Hapus gambar',
                child: Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.close, size: 18),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AddImageTile extends StatelessWidget {
  const _AddImageTile({
    required this.uploading,
    required this.enabled,
    required this.onTap,
  });

  final bool uploading;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 134,
        height: 134,
        decoration: BoxDecoration(
          border: Border.all(
            color: enabled ? AppColors.lineStrong : AppColors.line,
          ),
        ),
        child: Center(
          child: uploading
              ? const CircularProgressIndicator(strokeWidth: 2)
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      color: enabled ? AppColors.ink : AppColors.inkFaint,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'TAMBAH',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: enabled ? AppColors.ink : AppColors.inkFaint,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
