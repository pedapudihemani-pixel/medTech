import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/product.dart';
import '../../models/requirement.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/professional_feedback.dart';

class RequestQuoteSheet extends StatefulWidget {
  final MedicalProduct? initialProduct;
  final AppState appState;

  const RequestQuoteSheet({
    super.key,
    this.initialProduct,
    required this.appState,
  });

  @override
  State<RequestQuoteSheet> createState() => _RequestQuoteSheetState();
}

class _RequestQuoteSheetState extends State<RequestQuoteSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _productNameController;
  late TextEditingController _quantityController;
  late TextEditingController _locationController;
  late TextEditingController _specificationsController;
  DateTime _neededByDate = DateTime.now().add(const Duration(days: 14));
  String _unit = 'Units';
  bool _isSubmitting = false;

  String? _attachmentName;
  String? _attachmentPath;

  @override
  void initState() {
    super.initState();
    // All fields default empty as requested by user
    _productNameController = TextEditingController(text: widget.initialProduct?.name ?? '');
    _quantityController = TextEditingController();
    _locationController = TextEditingController();
    _specificationsController = TextEditingController();
  }

  @override
  void dispose() {
    _productNameController.dispose();
    _quantityController.dispose();
    _locationController.dispose();
    _specificationsController.dispose();
    super.dispose();
  }

  Future<void> _pickAttachment() async {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFCCFBF1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.attach_file_rounded, size: 20, color: Color(0xFF0F766E)),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Attach Specification / Document',
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.midnightNavy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.picture_as_pdf_rounded, color: Color(0xFF2563EB), size: 22),
                  ),
                  title: Text(
                    'Select PDF or Document (BoQ / Specs)',
                    style: GoogleFonts.manrope(fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  subtitle: Text(
                    'PDF, DOC, DOCX, XLSX (Optional)',
                    style: GoogleFonts.manrope(fontSize: 11, color: AppTheme.mutedSlate),
                  ),
                  onTap: () async {
                    Navigator.pop(ctx);
                    try {
                      final result = await FilePicker.platform.pickFiles(
                        type: FileType.custom,
                        allowedExtensions: ['pdf', 'doc', 'docx', 'xlsx', 'xls', 'png', 'jpg'],
                      );
                      if (result != null && result.files.isNotEmpty) {
                        setState(() {
                          _attachmentName = result.files.first.name;
                          _attachmentPath = result.files.first.path;
                        });
                      }
                    } catch (_) {}
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.image_outlined, color: Color(0xFF16A34A), size: 22),
                  ),
                  title: Text(
                    'Choose Photo / Image from Gallery',
                    style: GoogleFonts.manrope(fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  subtitle: Text(
                    'Equipment photo, nameplate or specification',
                    style: GoogleFonts.manrope(fontSize: 11, color: AppTheme.mutedSlate),
                  ),
                  onTap: () async {
                    Navigator.pop(ctx);
                    try {
                      final picker = ImagePicker();
                      final image = await picker.pickImage(source: ImageSource.gallery);
                      if (image != null) {
                        setState(() {
                          _attachmentName = image.name;
                          _attachmentPath = image.path;
                        });
                      }
                    } catch (_) {}
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.camera_alt_outlined, color: Color(0xFFD97706), size: 22),
                  ),
                  title: Text(
                    'Take Photo with Camera',
                    style: GoogleFonts.manrope(fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  subtitle: Text(
                    'Capture instant photo of requirements',
                    style: GoogleFonts.manrope(fontSize: 11, color: AppTheme.mutedSlate),
                  ),
                  onTap: () async {
                    Navigator.pop(ctx);
                    try {
                      final picker = ImagePicker();
                      final photo = await picker.pickImage(source: ImageSource.camera);
                      if (photo != null) {
                        setState(() {
                          _attachmentName = photo.name;
                          _attachmentPath = photo.path;
                        });
                      }
                    } catch (_) {}
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _submitRFQ() {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    String specs = _specificationsController.text.trim();
    if (_attachmentName != null) {
      final pathInfo = _attachmentPath != null ? ' (${_attachmentPath!.split('/').last})' : '';
      if (specs.isNotEmpty) {
        specs = '$specs\n\n[Attached Specification: $_attachmentName$pathInfo]';
      } else {
        specs = '[Attached Specification: $_attachmentName$pathInfo]';
      }
    } else if (specs.isEmpty) {
      specs = 'Standard ISO & CDSCO compliant institutional hospital specifications.';
    }

    final req = ProcurementRequirement(
      id: 'rfq_${DateTime.now().millisecondsSinceEpoch}',
      buyerId: widget.appState.currentUser?.id ?? 'buyer_1',
      buyerName: widget.appState.currentUser?.name ?? 'Procurement Officer',
      hospitalName: widget.appState.currentUser?.hospitalName ??
          widget.appState.currentUser?.organisation ??
          'Hospital Procurement Desk',
      location: _locationController.text.trim().isNotEmpty
          ? _locationController.text.trim()
          : (widget.appState.currentUser?.address ?? 'India'),
      productName: _productNameController.text.trim(),
      categoryId: widget.initialProduct?.categoryId ?? 'cat_devices',
      quantity: int.tryParse(_quantityController.text.trim()) ?? 1,
      unit: _unit,
      targetPrice: widget.initialProduct != null
          ? widget.initialProduct!.price * (int.tryParse(_quantityController.text.trim()) ?? 1)
          : null,
      neededByDate: _neededByDate,
      deliveryLocation: _locationController.text.trim(),
      specifications: specs,
      status: RequirementStatus.submitted,
      createdAt: DateTime.now(),
      quotations: [],
    );

    widget.appState.addRequirement(req);

    Navigator.pop(context);

    ProfessionalFeedback.showSuccess(
      context,
      title: 'RFQ Broadcast Successful',
      message: 'Requirement broadcast to verified medical suppliers. You will be notified as quotes arrive.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Sheet Handle Bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Title Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Request for Quotation (RFQ)',
                          style: GoogleFonts.manrope(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.midnightNavy,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Direct B2B procurement requisition for verified suppliers',
                          style: GoogleFonts.manrope(
                            fontSize: 11.5,
                            color: AppTheme.mutedSlate,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, size: 20, color: AppTheme.deepTeal),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const Divider(height: 24, color: Color(0xFFE2E8F0)),

              // Product Name Field
              Text(
                'Required Equipment / Product *',
                style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.midnightNavy),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _productNameController,
                validator: (val) => val == null || val.trim().isEmpty ? 'Please enter required product' : null,
                style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  hintText: 'e.g. 4K Laparoscopy Tower / Multipara Monitor',
                  hintStyle: GoogleFonts.manrope(fontSize: 12, color: AppTheme.lightSlate),
                  prefixIcon: const Icon(Icons.medical_services_outlined, size: 18, color: AppTheme.deepTeal),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.deepTeal, width: 1.5)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
              const SizedBox(height: 14),

              // Quantity + Unit Row
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Quantity *', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.midnightNavy)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _quantityController,
                          keyboardType: TextInputType.number,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'Required';
                            final n = int.tryParse(val.trim());
                            if (n == null || n <= 0) return 'Invalid';
                            return null;
                          },
                          style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600),
                          decoration: InputDecoration(
                            hintText: 'e.g. 1',
                            hintStyle: GoogleFonts.manrope(fontSize: 12, color: AppTheme.lightSlate),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.deepTeal, width: 1.5)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Unit Type', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.midnightNavy)),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _unit,
                              isExpanded: true,
                              items: const [
                                DropdownMenuItem(value: 'Units', child: Text('Units / Sets')),
                                DropdownMenuItem(value: 'Boxes', child: Text('Boxes / Cartons')),
                                DropdownMenuItem(value: 'Systems', child: Text('Complete System')),
                                DropdownMenuItem(value: 'Cases', child: Text('Cases (Bulk)')),
                              ],
                              onChanged: (val) => setState(() => _unit = val ?? 'Units'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Required Delivery Date Picker
              Text('Required By Date *', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.midnightNavy)),
              const SizedBox(height: 6),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _neededByDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) {
                    setState(() => _neededByDate = picked);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined, size: 18, color: AppTheme.deepTeal),
                      const SizedBox(width: 10),
                      Text(
                        '${_neededByDate.day}/${_neededByDate.month}/${_neededByDate.year}',
                        style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF0F172A)),
                      ),
                      const Spacer(),
                      Text('Select', style: GoogleFonts.manrope(fontSize: 12, color: AppTheme.deepTeal, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Delivery Dock / Facility Location
              Text('Delivery Location & Dock *', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.midnightNavy)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _locationController,
                validator: (val) => val == null || val.trim().isEmpty ? 'Please enter delivery location' : null,
                style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  hintText: 'e.g. Central Receiving Bay, Ground Floor',
                  hintStyle: GoogleFonts.manrope(fontSize: 12, color: AppTheme.lightSlate),
                  prefixIcon: const Icon(Icons.location_on_outlined, size: 18, color: AppTheme.deepTeal),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.deepTeal, width: 1.5)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
              const SizedBox(height: 14),

              // Technical Specifications & Additional Requirements
              Text('Technical Specifications / Certifications Needed', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.midnightNavy)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _specificationsController,
                maxLines: 3,
                style: GoogleFonts.manrope(fontSize: 12.5),
                decoration: InputDecoration(
                  hintText: 'Specify certifications (ISO 13485, CE, CDSCO), required warranty period, or AMC inclusions...',
                  hintStyle: GoogleFonts.manrope(fontSize: 12, color: AppTheme.lightSlate),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.deepTeal, width: 1.5)),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: 14),

              // Upload Tender / Specification Document Attachment Button (Images / PDF - Optional)
              InkWell(
                onTap: _pickAttachment,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  decoration: BoxDecoration(
                    color: _attachmentName != null ? const Color(0xFFF0FDFA) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _attachmentName != null ? const Color(0xFF99F6E4) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _attachmentName != null ? Icons.check_circle_rounded : Icons.attach_file_rounded,
                        size: 18,
                        color: _attachmentName != null ? const Color(0xFF0F766E) : AppTheme.deepTeal,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _attachmentName != null
                              ? 'Attached: $_attachmentName'
                              : 'Attach Specs PDF / Images / BoQ (Optional)',
                          style: GoogleFonts.manrope(
                            fontSize: 11.5,
                            fontWeight: _attachmentName != null ? FontWeight.w700 : FontWeight.w500,
                            color: _attachmentName != null ? const Color(0xFF0F766E) : AppTheme.mutedSlate,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (_attachmentName != null)
                        InkWell(
                          onTap: () => setState(() {
                            _attachmentName = null;
                            _attachmentPath = null;
                          }),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4),
                            child: Icon(Icons.close_rounded, size: 16, color: Color(0xFFEF4444)),
                          ),
                        )
                      else
                        Text(
                          'Browse',
                          style: GoogleFonts.manrope(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.deepTeal),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // Submit Button
              Container(
                height: 52,
                decoration: BoxDecoration(
                  gradient: _isSubmitting ? null : AppTheme.loginButtonGradient,
                  color: _isSubmitting ? const Color(0xFFCBD5E1) : null,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: _isSubmitting
                      ? null
                      : [
                          BoxShadow(
                            color: AppTheme.deepTeal.withValues(alpha: 0.32),
                            blurRadius: 16,
                            offset: const Offset(0, 5),
                          ),
                        ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: _isSubmitting ? null : _submitRFQ,
                    child: Center(
                      child: _isSubmitting
                          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2))
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Submit Procurement Requirement',
                                  style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white),
                                ),
                                const SizedBox(width: 8),
                                const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                              ],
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
