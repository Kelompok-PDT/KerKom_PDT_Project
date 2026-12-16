import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/api/admin_products_repository.dart';
import '../../core/api/api_error.dart';
import '../../core/api/product.dart';
import '../../core/api/product_input.dart';
import '../../core/api/products_repository.dart' show productsProvider;
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/size_strip.dart';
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
          loading: () => const LinearProgressIndicator(),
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
      ref.invalidate(productsProvider);
      if (!mounted) return;
      context.go('/admin/produk', extra: '${_name.text.trim()} disimpan.');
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
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdminField(
                label: 'Nama produk',
                child: TextFormField(
                  controller: _name,
                  textInputAction: TextInputAction.next,
                  validator: (v) => _required(v, 'Nama'),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AdminField(
                label: 'Slug',
                child: TextFormField(
                  controller: _slug,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => _slugTouched = true,
                  decoration: const InputDecoration(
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
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.lg,
                children: [
                  _half(
                    context,
                    AdminField(
                      label: 'Koleksi',
                      child: TextFormField(
                        controller: _collection,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          helperText: 'Mis. Drop 01',
                        ),
                        validator: (v) => _required(v, 'Koleksi'),
                      ),
                    ),
                  ),
                  _half(
                    context,
                    AdminField(
                      label: 'Harga',
                      child: TextFormField(
                        controller: _price,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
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
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              AdminField(
                label: 'Deskripsi (opsional)',
                child: TextFormField(
                  controller: _description,
                  minLines: 3,
                  maxLines: 6,
                  maxLength: 5000,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Ukuran', style: theme.textTheme.labelMedium),
              const SizedBox(height: AppSpacing.sm),
              SizeStrip(
                sizes: _allSizes,
                selected: _sizes,
                onTap: (size) => setState(() {
                  if (!_sizes.remove(size)) _sizes.add(size);
                  _sizesError = null;
                }),
              ),
              if (_sizesError != null) _FieldError(_sizesError!),
              const SizedBox(height: AppSpacing.xl),
              Text('Gambar', style: theme.textTheme.labelMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Gambar pertama jadi foto utama. JPG, PNG, atau WebP, maks. 2 MB.',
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
              AdminField(
                label: 'Link Shopee (opsional)',
                child: TextFormField(
                  controller: _shopee,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.next,
                  validator: _optionalUrl,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AdminField(
                label: 'Link Tokopedia (opsional)',
                child: TextFormField(
                  controller: _tokopedia,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.next,
                  validator: _optionalUrl,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AdminField(
                label: 'Urutan tampil',
                child: TextFormField(
                  controller: _sortOrder,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    helperText: 'Angka kecil tampil lebih dulu di toko',
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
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
                InlineNotice(message: _formError!, danger: true),
              ],
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  FilledButton(
                    onPressed: (_saving || _uploading) ? null : _save,
                    child: Text(_saving ? 'MENYIMPAN…' : 'SIMPAN PRODUK'),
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
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.error,
        ),
      ),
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: scheme.outline),
          ),
          child: ProductThumb(path: path, size: 112),
        ),
        if (isCover)
          Positioned(
            left: 0,
            bottom: 0,
            child: Container(
              color: scheme.primary,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(
                'UTAMA',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onPrimary,
                ),
              ),
            ),
          ),
        Positioned(
          right: 0,
          top: 0,
          child: Material(
            color: scheme.surface,
            child: InkWell(
              onTap: onRemove,
              // 18 px glyph + 15 px padding on both sides = 48 px target.
              child: const Tooltip(
                message: 'Hapus gambar',
                child: Padding(
                  padding: EdgeInsets.all(15),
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ink = enabled ? scheme.onSurface : context.palette.inkFaint;
    return InkWell(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 114,
        height: 114,
        decoration: BoxDecoration(
          border: Border.all(
            color: enabled ? scheme.outline : scheme.outlineVariant,
          ),
        ),
        child: Center(
          child: uploading
              ? const SizedBox(width: 56, child: LinearProgressIndicator())
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_photo_alternate_outlined, color: ink),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'TAMBAH',
                      style: theme.textTheme.labelMedium?.copyWith(color: ink),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
