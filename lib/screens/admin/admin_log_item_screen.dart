import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../models/category_model.dart';
import '../../models/item_record_model.dart';
import '../../models/location_model.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/admin_bottom_nav.dart';
import '../../widgets/cmu_logo.dart';
import '../../widgets/item_photo_view.dart';

class AdminLogItemScreen extends StatefulWidget {
  final void Function(int)? onNavigateTab;

  const AdminLogItemScreen({super.key, this.onNavigateTab});

  @override
  State<AdminLogItemScreen> createState() => _AdminLogItemScreenState();
}

class _AdminLogItemScreenState extends State<AdminLogItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _itemNameController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _reportType = 'Found'; // Found | Lost
  String? _selectedCategoryId;
  String? _selectedLocationId;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String? _photoFileName;
  bool _isUploadingPhoto = false;
  bool _isSubmitting = false;

  List<CategoryModel> _categories = [];
  List<LocationModel> _locations = [];

  @override
  void initState() {
    super.initState();
    _loadFormData();
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadFormData() async {
    final service = SupabaseService();
    final cats = await service.getCategories();
    final locs = await service.getLocations();
    if (mounted) {
      setState(() {
        _categories = cats;
        _locations = locs;
        if (cats.isNotEmpty) _selectedCategoryId = cats.first.categoryId;
        if (locs.isNotEmpty) _selectedLocationId = locs.first.locationId;
      });
    }
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;
      setState(() => _isUploadingPhoto = true);
      final bytes = await picked.readAsBytes();
      final uploadedUrl = await SupabaseService().uploadImageBytes(bytes, picked.name);
      if (!mounted) return;
      setState(() {
        _photoFileName = uploadedUrl;
        _isUploadingPhoto = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo attached successfully.')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isUploadingPhoto = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not attach photo: $error')),
      );
    }
  }

  Future<void> _pickDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 90)),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null && mounted) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: _selectedTime,
      );
      if (pickedTime != null && mounted) {
        setState(() {
          _selectedDate = pickedDate;
          _selectedTime = pickedTime;
        });
      }
    }
  }

  Future<void> _submitLog() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null || _selectedLocationId == null) return;

    setState(() => _isSubmitting = true);
    final finalDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    try {
      final createdItem = await SupabaseService().submitItemReport(
        itemName: _itemNameController.text.trim(),
        categoryId: _selectedCategoryId!,
        reportType: _reportType,
        description: _descriptionController.text.trim(),
        incidentLocationId: _selectedLocationId!,
        incidentDateTime: finalDateTime,
        holdingLocationId: _selectedLocationId,
        imageUrl: _photoFileName,
        isWalkIn: true,
      );

      if (!mounted) return;
      _itemNameController.clear();
      _descriptionController.clear();
      setState(() => _photoFileName = null);

      final result = await Navigator.push<int>(
        context,
        MaterialPageRoute(
          builder: (_) => AdminItemLoggedScreen(item: createdItem),
        ),
      );

      if (result != null && result >= 0 && mounted && widget.onNavigateTab != null) {
        widget.onNavigateTab!(result);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM d, yyyy').format(_selectedDate);
    final timeStr = _selectedTime.format(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const CmuFindItLogo(height: 26, markOnly: true),
            const SizedBox(width: 10),
            Text(_reportType == 'Found' ? 'Log Found Item' : 'Log Lost Item'),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Lost | Found toggle
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Row(
                  children: [
                    for (final type in ['Lost', 'Found'])
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _reportType = type),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            decoration: BoxDecoration(
                              color: _reportType == type
                                  ? AppColors.primaryGreen
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              type,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: _reportType == type
                                    ? Colors.white
                                    : AppColors.darkGreen,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: _isUploadingPhoto ? null : _pickPhoto,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.primaryGreen.withValues(alpha: 0.6),
                      width: 1.3,
                    ),
                  ),
                  child: Column(
                    children: [
                      if (_isUploadingPhoto) ...[
                        const SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(height: 8),
                        const Text('Attaching photo...'),
                      ] else if (_photoFileName != null) ...[
                        ItemPhotoView(
                          imageUrl: _photoFileName,
                          width: 140,
                          height: 96,
                          borderRadius: 10,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Photo attached — tap to replace',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.primaryGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ] else ...[
                        const Icon(
                          Icons.add_circle_outline,
                          size: 32,
                          color: AppColors.primaryGreen,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          '+ Add item photo',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Item Name',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 5),
                        TextFormField(
                          controller: _itemNameController,
                          decoration: const InputDecoration(
                            hintText: 'e.g. Student ID Card',
                            hintStyle: TextStyle(fontSize: 12),
                          ),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty) ? 'Required' : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Category',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 5),
                        DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: _selectedCategoryId,
                          decoration: const InputDecoration(hintText: 'Select category'),
                          items: _categories
                              .map((c) => DropdownMenuItem(
                                    value: c.categoryId,
                                    child: Text(
                                      c.categoryName,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12.5),
                                    ),
                                  ))
                              .toList(),
                          onChanged: (val) => setState(() => _selectedCategoryId = val),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Holding Location',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 5),
                        DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: _selectedLocationId,
                          decoration: const InputDecoration(hintText: 'Select location'),
                          items: _locations
                              .map((l) => DropdownMenuItem(
                                    value: l.locationId,
                                    child: Text(
                                      l.nodeName,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12.5),
                                    ),
                                  ))
                              .toList(),
                          onChanged: (val) => setState(() => _selectedLocationId = val),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Date & Time',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 5),
                        InkWell(
                          onTap: _pickDateTime,
                          borderRadius: BorderRadius.circular(12),
                          child: InputDecorator(
                            decoration: const InputDecoration(),
                            child: Text(
                              '$dateStr • $timeStr',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Description & Distinguishing Features',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Color, brand, marks, stickers...',
                ),
                validator: (v) => (v == null || v.trim().length < 5)
                    ? 'Please provide a brief description'
                    : null,
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submitLog,
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: AppColors.darkGreen,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(_reportType == 'Found' ? 'Log Found Item' : 'Log Lost Item'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AdminItemLoggedScreen extends StatelessWidget {
  final ItemRecordModel item;

  const AdminItemLoggedScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Row(
          children: [
            CmuFindItLogo(height: 26, markOnly: true),
            SizedBox(width: 10),
            Text('Item Logged'),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: ItemPhotoView(
                  imageUrl: item.imageUrl,
                  width: 150,
                  height: 98,
                  borderRadius: 14,
                  placeholderIconSize: 40,
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: item.itemId));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Copied ${item.itemId}')),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.primaryGreen, width: 1.3),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.itemId,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.copy_outlined, size: 17, color: AppColors.primaryGreen),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Item Name',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                      Text(
                        item.itemName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: AppColors.darkGreen,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Holding Location',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                      Text(
                        item.holdingLocationName ?? item.incidentLocationName ?? 'Security Office',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                          color: AppColors.darkGreen,
                        ),
                      ),
                      const Divider(height: 20),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primaryGreen,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Posted live on User Home feed',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, 3), // Inventory
                child: const Text('View in Inventory'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => Navigator.pop(context, -1), // Log another item
                child: const Text('Log Another Item'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.pop(context, 0), // Done -> Dashboard
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AdminBottomNavBar(
        currentIndex: 2,
        onTap: (idx) => Navigator.pop(context, idx),
      ),
    );
  }
}
