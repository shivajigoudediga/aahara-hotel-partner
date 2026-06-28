import 'dart:typed_data';

import 'package:aahar_hotel_partner/core/constants/app_colors.dart';
import 'package:aahar_hotel_partner/core/di/injection_container.dart';
import 'package:aahar_hotel_partner/data/repositories/menu_repository.dart';
import 'package:aahar_hotel_partner/presentation/bloc/menu/menu_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MenuBloc(
        menuRepository: sl<MenuRepository>(),
        prefs: sl<SharedPreferences>(),
      )..add(const MenuStarted()),
      child: const _MenuView(),
    );
  }
}

class _MenuView extends StatelessWidget {
  const _MenuView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MenuBloc, MenuState>(
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage ||
          previous.successMessage != current.successMessage,
      listener: (context, state) {
        final message = state.errorMessage ?? state.successMessage;
        if (message == null) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: state.errorMessage == null
                ? AppColors.success
                : AppColors.error,
          ),
        );
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.lightBackground,
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            title: const Text('Menu Management'),
            actions: [
              IconButton(
                tooltip: 'Refresh',
                icon: const Icon(Icons.refresh),
                onPressed: () =>
                    context.read<MenuBloc>().add(const MenuRefreshed()),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () async =>
                context.read<MenuBloc>().add(const MenuRefreshed()),
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.errorMessage != null && state.menuItems.isEmpty
                ? _buildMessage(state.errorMessage!)
                : state.menuItems.isEmpty
                ? _buildMessage(
                    'No menu items yet. Tap + to add your first item.',
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: state.menuItems.length,
                    itemBuilder: (context, index) {
                      return _MenuItemCard(item: state.menuItems[index]);
                    },
                  ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: state.isSaving
                ? null
                : () => _showAddMenuItemSheet(context, state),
            backgroundColor: AppColors.primary,
            child: state.isSaving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.add, color: Colors.white),
          ),
        );
      },
    );
  }

  Widget _buildMessage(String message) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.lightTextSecondary),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showAddMenuItemSheet(
    BuildContext context,
    MenuState state,
  ) async {
    final bloc = context.read<MenuBloc>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: _AddMenuItemSheet(categories: state.categories),
      ),
    );
  }
}

class _MenuItemCard extends StatelessWidget {
  final Map<String, dynamic> item;

  const _MenuItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final imageUrl = _firstImageUrl(item['imageUrls']);
    final isVeg = item['isVeg'] == true;
    final isAvailable = item['isAvailable'] == true;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: AppColors.lightSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: imageUrl == null
                  ? _imagePlaceholder()
                  : Image.network(
                      imageUrl,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _imagePlaceholder(),
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _vegMark(isVeg),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _textOrFallback(item['name'], 'Menu item'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _textOrFallback(item['description'], 'No description'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.lightTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _moneyText(item['price']),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      Switch(
                        value: isAvailable,
                        onChanged: (value) => context.read<MenuBloc>().add(
                          MenuItemAvailabilityChanged(
                            item: item,
                            isAvailable: value,
                          ),
                        ),
                        activeThumbColor: AppColors.success,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddMenuItemSheet extends StatefulWidget {
  final List<Map<String, dynamic>> categories;

  const _AddMenuItemSheet({required this.categories});

  @override
  State<_AddMenuItemSheet> createState() => _AddMenuItemSheetState();
}

class _AddMenuItemSheetState extends State<_AddMenuItemSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _prepTimeController = TextEditingController();
  final _variantsController = TextEditingController();
  final _addOnsController = TextEditingController();
  final _stockController = TextEditingController();
  final _categoryNameController = TextEditingController();
  final _imagePicker = ImagePicker();

  String? _categoryId;
  String? _selectedImageName;
  Uint8List? _selectedImageBytes;
  bool _isUploadingImage = false;
  bool _isVeg = true;
  bool _isAvailable = true;

  @override
  void initState() {
    super.initState();
    if (widget.categories.isNotEmpty) {
      _categoryId = widget.categories.first['id']?.toString();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _prepTimeController.dispose();
    _variantsController.dispose();
    _addOnsController.dispose();
    _stockController.dispose();
    _categoryNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return BlocListener<MenuBloc, MenuState>(
      listenWhen: (previous, current) =>
          previous.isSaving &&
          !current.isSaving &&
          current.successMessage != null,
      listener: (context, state) => Navigator.pop(context),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 20),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Add Menu Item',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Item name',
                    prefixIcon: Icon(Icons.restaurant_menu),
                    border: OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter item name'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    prefixIcon: Icon(Icons.notes),
                    border: OutlineInputBorder(),
                  ),
                  minLines: 2,
                  maxLines: 3,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter description'
                      : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _priceController,
                        decoration: const InputDecoration(
                          labelText: 'Price',
                          prefixIcon: Icon(Icons.currency_rupee),
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          final price = double.tryParse(value?.trim() ?? '');
                          if (price == null || price <= 0) {
                            return 'Enter valid price';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _prepTimeController,
                        decoration: const InputDecoration(
                          labelText: 'Prep mins',
                          prefixIcon: Icon(Icons.timer_outlined),
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (widget.categories.isEmpty)
                  TextFormField(
                    controller: _categoryNameController,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      prefixIcon: Icon(Icons.category_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter category'
                        : null,
                  )
                else
                  DropdownButtonFormField<String>(
                    initialValue: _categoryId,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      prefixIcon: Icon(Icons.category_outlined),
                      border: OutlineInputBorder(),
                    ),
                    items: widget.categories
                        .map(
                          (category) => DropdownMenuItem<String>(
                            value: category['id']?.toString(),
                            child: Text(
                              category['name']?.toString() ?? 'Category',
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _categoryId = value),
                  ),
                const SizedBox(height: 12),
                _ImageUploadField(
                  imageBytes: _selectedImageBytes,
                  imageName: _selectedImageName,
                  isUploading: _isUploadingImage,
                  onPickImage: _pickImage,
                  onRemoveImage: () => setState(() {
                    _selectedImageBytes = null;
                    _selectedImageName = null;
                  }),
                ),
                const SizedBox(height: 12),
                if (widget.categories.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Create a category for this item. Use Recommended only when you want it shown in recommendations.',
                      style: TextStyle(
                        color: AppColors.lightTextSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                TextFormField(
                  controller: _variantsController,
                  decoration: const InputDecoration(
                    labelText: 'Variants',
                    prefixIcon: Icon(Icons.tune),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _addOnsController,
                  decoration: const InputDecoration(
                    labelText: 'Add-ons',
                    prefixIcon: Icon(Icons.add_circle_outline),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _stockController,
                  decoration: const InputDecoration(
                    labelText: 'Stock quantity',
                    prefixIcon: Icon(Icons.inventory_2_outlined),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return null;
                    final stock = int.tryParse(value.trim());
                    if (stock == null || stock < 0) return 'Enter valid stock';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  value: _isVeg,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Vegetarian item'),
                  secondary: Icon(
                    _isVeg ? Icons.eco_outlined : Icons.restaurant,
                  ),
                  activeThumbColor: AppColors.success,
                  onChanged: (value) => setState(() => _isVeg = value),
                ),
                SwitchListTile(
                  value: _isAvailable,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Available to customers'),
                  secondary: const Icon(Icons.storefront_outlined),
                  activeThumbColor: AppColors.success,
                  onChanged: (value) => setState(() => _isAvailable = value),
                ),
                const SizedBox(height: 12),
                BlocBuilder<MenuBloc, MenuState>(
                  builder: (context, state) {
                    return SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: state.isSaving || _isUploadingImage
                            ? null
                            : () => _submit(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                        icon: state.isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.add),
                        label: Text(state.isSaving ? 'Adding...' : 'Add Item'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    final image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (image == null) return;

    final bytes = await image.readAsBytes();
    if (!mounted) return;
    setState(() {
      _selectedImageBytes = bytes;
      _selectedImageName = image.name;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    var imageUrls = const <String>[];
    if (_selectedImageBytes != null && _selectedImageName != null) {
      setState(() => _isUploadingImage = true);
      try {
        final imageUrl = await context
            .read<MenuBloc>()
            .menuRepository
            .uploadMenuItemImage(
              bytes: _selectedImageBytes!,
              fileName: _selectedImageName!,
            );
        imageUrls = imageUrl.isEmpty ? const <String>[] : <String>[imageUrl];
      } catch (_) {
        if (!mounted) return;
        setState(() => _isUploadingImage = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to upload image. Try another image.'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
      if (!mounted) return;
      setState(() => _isUploadingImage = false);
    }

    context.read<MenuBloc>().add(
      MenuItemCreated(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        isVeg: _isVeg,
        isAvailable: _isAvailable,
        preparationTime: int.tryParse(_prepTimeController.text.trim()),
        categoryId: _categoryId,
        categoryName: widget.categories.isEmpty
            ? _categoryNameController.text.trim()
            : null,
        imageUrls: imageUrls,
        variants: _commaSeparatedValues(_variantsController.text),
        addOns: _commaSeparatedValues(_addOnsController.text),
        stockQuantity: int.tryParse(_stockController.text.trim()),
      ),
    );
  }
}

class _ImageUploadField extends StatelessWidget {
  final Uint8List? imageBytes;
  final String? imageName;
  final bool isUploading;
  final VoidCallback onPickImage;
  final VoidCallback onRemoveImage;

  const _ImageUploadField({
    required this.imageBytes,
    required this.imageName,
    required this.isUploading,
    required this.onPickImage,
    required this.onRemoveImage,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(4),
      onTap: isUploading ? null : onPickImage,
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Item image',
          prefixIcon: Icon(Icons.image_outlined),
          border: OutlineInputBorder(),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: imageBytes == null
                  ? Container(
                      width: 56,
                      height: 56,
                      color: AppColors.primary.withValues(alpha: 0.08),
                      child: const Icon(
                        Icons.add_photo_alternate_outlined,
                        color: AppColors.primary,
                      ),
                    )
                  : Image.memory(
                      imageBytes!,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                isUploading
                    ? 'Uploading image...'
                    : imageName == null
                    ? 'Upload image'
                    : imageName!,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16),
              ),
            ),
            if (imageBytes != null && !isUploading)
              IconButton(
                tooltip: 'Remove image',
                onPressed: onRemoveImage,
                icon: const Icon(Icons.close),
              ),
          ],
        ),
      ),
    );
  }
}

Widget _imagePlaceholder() {
  return Container(
    width: 80,
    height: 80,
    color: AppColors.primary.withValues(alpha: 0.1),
    child: const Icon(Icons.restaurant, size: 32, color: AppColors.primary),
  );
}

Widget _vegMark(bool isVeg) {
  final color = isVeg ? Colors.green : Colors.red;
  return Container(
    width: 16,
    height: 16,
    decoration: BoxDecoration(border: Border.all(color: color, width: 2)),
    child: Center(
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    ),
  );
}

String? _firstImageUrl(dynamic imageUrls) {
  if (imageUrls is List && imageUrls.isNotEmpty) {
    final value = imageUrls.first?.toString().trim();
    return value == null || value.isEmpty ? null : value;
  }
  return null;
}

String _moneyText(dynamic value) =>
    'Rs.${NumberFormat.decimalPattern().format(_toDouble(value).round())}';

double _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

String _textOrFallback(dynamic value, String fallback) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty ? fallback : text;
}

List<String> _commaSeparatedValues(String value) {
  return value
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList();
}
