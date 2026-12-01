import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../bloc/marketplace/marketplace_bloc.dart';
import '../../bloc/marketplace/marketplace_event.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/app_components.dart';
import '../../widgets/medical_image.dart';
import '../../widgets/professional_feedback.dart';
import '../marketplace/product_details_sheet.dart';

class VendorProductsScreen extends StatefulWidget {
  final AppState appState;

  const VendorProductsScreen({super.key, required this.appState});

  @override
  State<VendorProductsScreen> createState() => _VendorProductsScreenState();
}

class _VendorProductsScreenState extends State<VendorProductsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.appState.syncWithBackend();
    });
  }

  void _openAddProductDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddProductSheet(appState: widget.appState),
    );
  }

  void _openProductPreview(MedicalProduct product) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ProductDetailsSheet(
        product: product,
        appState: widget.appState,
      ),
    );
  }

  Widget _buildProductThumbnail(String imageUrl) {
    return MedicalImage(
      url: imageUrl,
      fit: BoxFit.cover,
      fallbackIcon: Icons.medical_services_outlined,
      fallbackColor: AppTheme.deepTeal,
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = widget.appState.vendorProducts;

    return Scaffold(
      backgroundColor: AppTheme.lightBg,
      appBar: const AppCustomAppBar(
        title: 'Product Catalog',
        subtitle: 'Manage medical inventory & listings',
      ),
      body: products.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: AppTheme.deepTeal.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.inventory_2_outlined, size: 44, color: AppTheme.deepTeal),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'No Listed Products',
                      style: GoogleFonts.manrope(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.midnightNavy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Publish your hospital medical supplies and equipment to start receiving quote requests.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.manrope(fontSize: 12.5, color: AppTheme.mutedSlate, height: 1.4),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final p = products[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _openProductPreview(p),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Product Thumbnail
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                width: 76,
                                height: 76,
                                color: const Color(0xFFF1F5F9),
                                child: _buildProductThumbnail(p.imageUrl),
                              ),
                            ),
                            const SizedBox(width: 12),

                            // Details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppTheme.deepTeal.withValues(alpha: 0.08),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            p.subcategory != null && p.subcategory!.isNotEmpty
                                                ? '${p.categoryName} · ${p.subcategory}'
                                                : p.categoryName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.manrope(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppTheme.deepTeal,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFECFDF5),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          'In Stock (${p.stockQuantity})',
                                          style: GoogleFonts.manrope(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF059669),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    p.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.manrope(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.midnightNavy,
                                      height: 1.25,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          (p.isQuoteOnly || p.price <= 0)
                                              ? 'Price on Request'
                                              : '₹${formatInr(p.price)} / ${p.unit}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.manrope(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            color: AppTheme.deepTeal,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF1F5F9),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          'MOQ: ${p.minOrderQuantity}',
                                          style: GoogleFonts.manrope(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.darkSlate,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: Container(
        height: 48,
        decoration: BoxDecoration(
          gradient: AppTheme.loginButtonGradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppTheme.deepTeal.withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: _openAddProductDialog,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add_rounded, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Add Product',
                    style: GoogleFonts.manrope(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Add Product Bottom Sheet Modal with Full Image Picker & Proper Theme Colors
class _AddProductSheet extends StatefulWidget {
  final AppState appState;

  const _AddProductSheet({required this.appState});

  @override
  State<_AddProductSheet> createState() => _AddProductSheetState();
}

class _AddProductSheetState extends State<_AddProductSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _priceController = TextEditingController();
  final _moqController = TextEditingController();
  final _stockController = TextEditingController();
  final _descController = TextEditingController();
  final _customSubcategoryController = TextEditingController();

  String _selectedCategory = 'cat_imaging';
  String? _selectedSubcategory;
  bool _isCustomSubcategory = false;
  String _selectedUnit = 'Units';
  String? _selectedImageUrl;
  bool _isUploading = false;
  bool _isPublishing = false;
  final ImagePicker _picker = ImagePicker();

  final List<String> _unitOptions = [
    'Units',
    'Box of 100',
    'Box of 50',
    'Box of 20',
    'Complete System',
    'Pack of 10',
    'Set',
  ];

  static const List<Map<String, String>> _samplePresets = [
    {
      'name': 'Ultrasound',
      'url': 'https://images.unsplash.com/photo-1516549655169-df83a0774514?w=500&auto=format&fit=crop&q=60',
    },
    {
      'name': 'CT Scanner',
      'url': 'https://images.unsplash.com/photo-1579684385127-1ef15d508118?w=500&auto=format&fit=crop&q=60',
    },
    {
      'name': 'Nitrile Gloves',
      'url': 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=500&auto=format&fit=crop&q=60',
    },
    {
      'name': 'Syringes',
      'url': 'https://images.unsplash.com/photo-1584017911766-d451b3d0e843?w=500&auto=format&fit=crop&q=60',
    },
    {
      'name': 'ICU Monitor',
      'url': 'https://images.unsplash.com/photo-1519494026892-80bbd2d6fd0d?w=500&auto=format&fit=crop&q=60',
    },
    {
      'name': 'Masks',
      'url': 'https://images.unsplash.com/photo-1584744982491-665216d95f8b?w=500&auto=format&fit=crop&q=60',
    },
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _priceController.dispose();
    _moqController.dispose();
    _stockController.dispose();
    _descController.dispose();
    _customSubcategoryController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    setState(() => _isUploading = true);
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (file != null) {
        final bytes = await file.readAsBytes();
        final base64Str = base64Encode(bytes);
        final mime = file.mimeType ?? 'image/jpeg';
        final dataUri = 'data:$mime;base64,$base64Str';

        setState(() {
          _selectedImageUrl = dataUri;
          _isUploading = false;
        });

        if (mounted) {
          ProfessionalFeedback.showSuccess(
            context,
            title: source == ImageSource.camera ? 'Photo Captured' : 'Photo Selected',
            message: 'Product thumbnail preview updated.',
          );
        }
      } else {
        setState(() => _isUploading = false);
      }
    } catch (e) {
      setState(() => _isUploading = false);
      if (mounted) {
        ProfessionalFeedback.showError(
          context,
          title: 'Image Picker',
          message: 'Unable to select image: $e',
        );
      }
    }
  }

  void _publishProduct() {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isPublishing = true);

    final catName = widget.appState.categories.firstWhere((c) => c.id == _selectedCategory).name;
    final priceVal = double.tryParse(_priceController.text.trim()) ?? 0.0;
    final moqVal = int.tryParse(_moqController.text.trim()) ?? 1;
    final stockVal = int.tryParse(_stockController.text.trim()) ?? 0;

    final finalImageUrl = _selectedImageUrl != null && _selectedImageUrl!.isNotEmpty
        ? _selectedImageUrl!
        : 'https://images.unsplash.com/photo-1516549655169-df83a0774514?w=500&auto=format&fit=crop&q=60';

    final resolvedSub = _isCustomSubcategory
        ? _customSubcategoryController.text.trim()
        : (_selectedSubcategory ?? '').trim();

    final newProd = MedicalProduct(
      id: 'prod_${DateTime.now().millisecondsSinceEpoch}',
      sku: 'SKU-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
      name: _nameController.text.trim(),
      categoryId: _selectedCategory,
      categoryName: catName,
      subcategory: resolvedSub.isNotEmpty ? resolvedSub : null,
      brand: _brandController.text.trim(),
      description: _descController.text.trim().isNotEmpty
          ? _descController.text.trim()
          : 'High quality hospital medical equipment manufactured under ISO 13485 standards.',
      price: priceVal,
      unit: _selectedUnit,
      stockQuantity: stockVal,
      minOrderQuantity: moqVal,
      certifications: const ['ISO 13485', 'CDSCO Approved', 'CE 0123'],
      specifications: const {
        'Compliance': 'CDSCO Class B/C',
        'Standard': 'ISO 13485 Certified',
        'Lead Time': '3-7 Business Days',
      },
      imageUrl: finalImageUrl,
      vendor: widget.appState.currentUser?.companyName ?? widget.appState.currentUser?.name ?? 'Authorized Vendor',
      location: widget.appState.currentUser?.address ?? 'India',
    );

    widget.appState.addProduct(newProd);
    context.read<MarketplaceBloc>().add(AddProductToCatalogEvent(newProd));

    Navigator.pop(context);

    ProfessionalFeedback.showSuccess(
      context,
      title: 'Product Published',
      message: '${newProd.name} is now listed and available to hospital buyers.',
    );
  }

  Widget _buildImageField() {
    final hasImage = _selectedImageUrl != null && _selectedImageUrl!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Product Photograph *',
              style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.darkSlate),
            ),
            if (hasImage)
              GestureDetector(
                onTap: () => setState(() => _selectedImageUrl = null),
                child: Text(
                  'Remove Image',
                  style: GoogleFonts.manrope(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.statusDanger),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),

        if (hasImage) ...[
          Container(
            height: 140,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: _selectedImageUrl!.startsWith('data:')
                        ? Image.memory(
                            base64Decode(_selectedImageUrl!.split(',').last),
                            fit: BoxFit.cover,
                          )
                        : Image.network(_selectedImageUrl!, fit: BoxFit.cover),
                  ),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildActionPill(
                          icon: Icons.camera_alt_outlined,
                          label: 'Camera',
                          onTap: () => _pickImage(ImageSource.camera),
                        ),
                        const SizedBox(width: 6),
                        _buildActionPill(
                          icon: Icons.photo_library_outlined,
                          label: 'Gallery',
                          onTap: () => _pickImage(ImageSource.gallery),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ] else ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFCBD5E1), style: BorderStyle.solid),
            ),
            child: Column(
              children: [
                if (_isUploading) ...[
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(color: AppTheme.deepTeal, strokeWidth: 2),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Loading image...',
                    style: GoogleFonts.manrope(fontSize: 12, color: AppTheme.mutedSlate),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.deepTeal.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add_photo_alternate_rounded, size: 28, color: AppTheme.deepTeal),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Upload Device or Supply Photo',
                    style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.midnightNavy),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Capture via Camera or pick from Gallery',
                    style: GoogleFonts.manrope(fontSize: 11, color: AppTheme.mutedSlate),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _pickImage(ImageSource.camera),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppTheme.deepTeal,
                          elevation: 0,
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        ),
                        icon: const Icon(Icons.camera_alt_rounded, size: 15),
                        label: Text('Camera', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        onPressed: () => _pickImage(ImageSource.gallery),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppTheme.deepTeal,
                          elevation: 0,
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        ),
                        icon: const Icon(Icons.photo_library_rounded, size: 15),
                        label: Text('Gallery', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],

        const SizedBox(height: 10),
        Text(
          'Or pick a standard equipment sample photo:',
          style: GoogleFonts.manrope(fontSize: 11, color: AppTheme.mutedSlate),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: _samplePresets.map((preset) {
              final isPicked = _selectedImageUrl == preset['url'];
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(preset['name']!),
                  selected: isPicked,
                  labelStyle: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: isPicked ? FontWeight.w800 : FontWeight.w600,
                    color: isPicked ? Colors.white : AppTheme.darkSlate,
                  ),
                  selectedColor: AppTheme.deepTeal,
                  backgroundColor: const Color(0xFFF1F5F9),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  onSelected: (val) {
                    setState(() => _selectedImageUrl = val ? preset['url'] : null);
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildActionPill({required IconData icon, required String label, required VoidCallback onTap}) {
    return Material(
      color: Colors.black.withValues(alpha: 0.65),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: Colors.white),
              const SizedBox(width: 4),
              Text(
                label,
                style: GoogleFonts.manrope(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.90,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        top: 14,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Grab handle
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(color: const Color(0xFFCBD5E1), borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Publish New Product',
                        style: GoogleFonts.manrope(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.midnightNavy),
                      ),
                      Text(
                        'List equipment for hospital institutional procurement',
                        style: GoogleFonts.manrope(fontSize: 11.5, color: AppTheme.mutedSlate),
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Icon(Icons.close_rounded, size: 18, color: AppTheme.mutedSlate),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ── Image Picker Field ──
              _buildImageField(),
              const SizedBox(height: 16),

              // Product Name
              Text('Product Name *', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nameController,
                validator: (val) => val == null || val.trim().isEmpty ? 'Product name is required' : null,
                style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  hintText: 'e.g. Mindray Resona 7 Color Doppler Ultrasound',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.deepTeal, width: 1.5)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
              const SizedBox(height: 14),

              // Healthcare Category Selector
              Text('Healthcare Category *', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: widget.appState.categories.any((c) => c.id == _selectedCategory)
                        ? _selectedCategory
                        : (widget.appState.categories.isNotEmpty ? widget.appState.categories.first.id : null),
                    isExpanded: true,
                    items: widget.appState.categories.map((c) {
                      return DropdownMenuItem(value: c.id, child: Text(c.name, style: GoogleFonts.manrope(fontSize: 12.5, fontWeight: FontWeight.w600)));
                    }).toList(),
                    onChanged: (val) => setState(() {
                      _selectedCategory = val ?? _selectedCategory;
                      _selectedSubcategory = null;
                      _isCustomSubcategory = false;
                      _customSubcategoryController.clear();
                    }),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Dynamic Subcategory Selector
              Builder(builder: (context) {
                final activeCat = widget.appState.categories
                    .where((c) => c.id == _selectedCategory)
                    .firstOrNull;
                final subs = activeCat?.subcategories ?? const <String>[];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Subcategory', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _isCustomSubcategory
                              ? '__custom__'
                              : (subs.contains(_selectedSubcategory) ? _selectedSubcategory : ''),
                          isExpanded: true,
                          items: [
                            DropdownMenuItem(
                              value: '',
                              child: Text('Select subcategory (optional)', style: GoogleFonts.manrope(fontSize: 12.5, color: AppTheme.mutedSlate)),
                            ),
                            ...subs.map((s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(s, style: GoogleFonts.manrope(fontSize: 12.5, fontWeight: FontWeight.w600)),
                                )),
                            DropdownMenuItem(
                              value: '__custom__',
                              child: Text('+ Add new subcategory...', style: GoogleFonts.manrope(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.deepTeal)),
                            ),
                          ],
                          onChanged: (val) => setState(() {
                            if (val == '__custom__') {
                              _isCustomSubcategory = true;
                              _selectedSubcategory = null;
                            } else {
                              _isCustomSubcategory = false;
                              _selectedSubcategory = (val == null || val.isEmpty) ? null : val;
                            }
                          }),
                        ),
                      ),
                    ),
                    if (_isCustomSubcategory) ...[
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _customSubcategoryController,
                        validator: (val) => _isCustomSubcategory && (val == null || val.trim().isEmpty)
                            ? 'Enter subcategory name'
                            : null,
                        style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600),
                        decoration: InputDecoration(
                          hintText: 'Enter new subcategory name...',
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.deepTeal)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.deepTeal)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        ),
                      ),
                    ],
                  ],
                );
              }),
              const SizedBox(height: 14),

              // Brand + Unit Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Brand / OEM *', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _brandController,
                          validator: (val) => val == null || val.trim().isEmpty ? 'Brand required' : null,
                          style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.deepTeal, width: 1.5)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Unit of Measure *', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedUnit,
                              isExpanded: true,
                              items: _unitOptions.map((u) {
                                return DropdownMenuItem(value: u, child: Text(u, style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w600)));
                              }).toList(),
                              onChanged: (val) => setState(() => _selectedUnit = val ?? _selectedUnit),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Unit Price + MOQ Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Unit Price (₹) *', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _priceController,
                          keyboardType: TextInputType.number,
                          validator: (val) => val == null || val.trim().isEmpty ? 'Price required' : null,
                          style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w700),
                          decoration: InputDecoration(
                            hintText: '45000',
                            prefixText: '₹ ',
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.deepTeal, width: 1.5)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Min Order Qty (MOQ)', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _moqController,
                          keyboardType: TextInputType.number,
                          style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.deepTeal, width: 1.5)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Available Stock
              Text('Available Stock Quantity *', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _stockController,
                keyboardType: TextInputType.number,
                style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.deepTeal, width: 1.5)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
              const SizedBox(height: 14),

              // Description & Specifications
              Text('Technical Specifications & Inclusions', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _descController,
                maxLines: 2,
                style: GoogleFonts.manrope(fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'Enter technical specifications, operating voltage, sensor range, warranty terms...',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.deepTeal, width: 1.5)),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: 22),

              // Publish CTA Button
              Container(
                height: 48,
                decoration: BoxDecoration(
                  gradient: AppTheme.loginButtonGradient,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.deepTeal.withValues(alpha: 0.28),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: _isPublishing ? null : _publishProduct,
                    child: Center(
                      child: _isPublishing
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : Text(
                              'Publish Product to Catalog',
                              style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white),
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
