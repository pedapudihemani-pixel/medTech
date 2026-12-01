import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/dashboard_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_components.dart';
import '../../widgets/medical_image.dart';
import '../../widgets/professional_feedback.dart';

/// Professional Upcoming Medical Events & Conferences Screen
/// Full institutional directory of healthcare expos, trade summits & medical workshops.
class UpcomingEventsScreen extends StatefulWidget {
  final List<MedicalEvent> events;
  final String? initialSelectedEventId;

  const UpcomingEventsScreen({
    super.key,
    required this.events,
    this.initialSelectedEventId,
  });

  @override
  State<UpcomingEventsScreen> createState() => _UpcomingEventsScreenState();
}

class _UpcomingEventsScreenState extends State<UpcomingEventsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';
  final Set<String> _registeredEventIds = {};

  final List<String> _filters = ['All', 'Trade Expos', 'ICU & Surgery', 'AI & Imaging', 'Conclaves'];

  List<MedicalEvent> get _filteredEvents {
    final query = _searchController.text.trim().toLowerCase();
    return widget.events.where((evt) {
      final matchesQuery = query.isEmpty ||
          evt.title.toLowerCase().contains(query) ||
          evt.location.toLowerCase().contains(query) ||
          evt.theme.toLowerCase().contains(query);

      if (!matchesQuery) return false;

      if (_selectedFilter == 'All') return true;
      if (_selectedFilter == 'Trade Expos') {
        return evt.title.toLowerCase().contains('expo') || evt.theme.toLowerCase().contains('demo');
      }
      if (_selectedFilter == 'ICU & Surgery') {
        return evt.title.toLowerCase().contains('surgery') ||
            evt.title.toLowerCase().contains('icu') ||
            evt.title.toLowerCase().contains('critical');
      }
      if (_selectedFilter == 'AI & Imaging') {
        return evt.title.toLowerCase().contains('imaging') || evt.title.toLowerCase().contains('radiology');
      }
      if (_selectedFilter == 'Conclaves') {
        return evt.title.toLowerCase().contains('conclave') || evt.title.toLowerCase().contains('summit');
      }
      return true;
    }).toList();
  }

  void _showEventDetailsSheet(BuildContext context, MedicalEvent evt) {
    final isRegistered = _registeredEventIds.contains(evt.id);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.88,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Grab handle
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCBD5E1),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Image Cover with Badges
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      children: [
                        SizedBox(
                          height: 160,
                          width: double.infinity,
                          child: MedicalImage(url: evt.imageUrl, fit: BoxFit.cover),
                        ),
                        Positioned(
                          top: 10,
                          left: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.18),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Text(
                                  evt.dateDay,
                                  style: GoogleFonts.manrope(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    color: AppTheme.midnightNavy,
                                  ),
                                ),
                                Text(
                                  evt.dateMonth,
                                  style: GoogleFonts.manrope(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.deepTeal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 10,
                          right: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.70),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.people_alt_rounded, size: 12, color: Colors.white),
                                const SizedBox(width: 4),
                                Text(
                                  evt.attendees,
                                  style: GoogleFonts.manrope(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Title & Focus
                  Text(
                    evt.title,
                    style: GoogleFonts.manrope(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.midnightNavy,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    evt.theme,
                    style: GoogleFonts.manrope(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.deepTeal,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Venue & Time details strip
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.location_on_rounded, size: 16, color: AppTheme.deepTeal),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Venue & Location',
                                    style: GoogleFonts.manrope(fontSize: 10, color: AppTheme.mutedSlate, fontWeight: FontWeight.w500),
                                  ),
                                  Text(
                                    evt.location,
                                    style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.midnightNavy),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Divider(height: 1, color: Color(0xFFE2E8F0)),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.access_time_rounded, size: 16, color: AppTheme.amberGoldDark),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Exhibition Timings',
                                    style: GoogleFonts.manrope(fontSize: 10, color: AppTheme.mutedSlate, fontWeight: FontWeight.w500),
                                  ),
                                  Text(
                                    evt.timing,
                                    style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.midnightNavy),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Key Highlights
                  Text(
                    'Summit Highlights & Participating OEMs',
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.midnightNavy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildHighlightItem(Icons.verified_rounded, 'Certified Live Equipment Demonstrations (NABH / ISO 13485)'),
                  _buildHighlightItem(Icons.handshake_rounded, 'Direct B2B Hospital Purchase Orders & Price Negotiations'),
                  _buildHighlightItem(Icons.biotech_rounded, 'Robotic surgery, 4K Laparoscopy & AI PACS technology launches'),
                  _buildHighlightItem(Icons.badge_rounded, 'Free Institutional Delegate Entry badge included'),

                  const SizedBox(height: 22),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 46,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppTheme.midnightNavy, AppTheme.deepTeal],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.deepTeal.withValues(alpha: 0.30),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                setState(() {
                                  _registeredEventIds.add(evt.id);
                                });
                                setSheetState(() {});
                                Navigator.pop(ctx);
                                ProfessionalFeedback.showSuccess(
                                  context,
                                  title: 'Delegate Pass Confirmed!',
                                  message: 'Registration badge confirmed for ${evt.title}.',
                                );
                              },
                              child: Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      isRegistered ? Icons.check_circle_rounded : Icons.confirmation_number_outlined,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      isRegistered ? 'Delegate Pass Confirmed' : 'Register Free Delegate Pass',
                                      style: GoogleFonts.manrope(
                                        fontSize: 13,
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
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHighlightItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: AppTheme.deepTeal),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.manrope(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF475569),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final events = _filteredEvents;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop) return;
        Navigator.of(context).pop();
      },
      child: Scaffold(
        backgroundColor: AppTheme.lightBg,
      appBar: const AppCustomAppBar(
        title: 'Medical Events & Expos',
        subtitle: 'National MedTech Conferences, Expos & Workshops',
      ),
      body: Column(
        children: [
          // ── Search Field Container ──
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search events by name, city, or medical theme...',
                  hintStyle: GoogleFonts.manrope(fontSize: 12, color: AppTheme.mutedSlate),
                  prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppTheme.mutedSlate),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 16),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 11),
                ),
              ),
            ),
          ),

          // ── Filter Pills Strip ──
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: _filters.map((f) {
                  final isSelected = _selectedFilter == f;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedFilter = f),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          gradient: isSelected
                              ? const LinearGradient(
                                  colors: [AppTheme.midnightNavy, AppTheme.deepTeal],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                )
                              : null,
                          color: isSelected ? null : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected ? AppTheme.deepTeal : const Color(0xFFE2E8F0),
                            width: 1.2,
                          ),
                        ),
                        child: Text(
                          f,
                          style: GoogleFonts.manrope(
                            fontSize: 11.5,
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                            color: isSelected ? Colors.white : AppTheme.darkSlate,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // ── Events List ──
          Expanded(
            child: events.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.event_busy_rounded, size: 48, color: AppTheme.mutedSlate),
                        const SizedBox(height: 12),
                        Text(
                          'No Medical Events Found',
                          style: GoogleFonts.manrope(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.midnightNavy,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Try clearing your search query or filter tags.',
                          style: GoogleFonts.manrope(fontSize: 12, color: AppTheme.mutedSlate),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
                    physics: const BouncingScrollPhysics(),
                    itemCount: events.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final evt = events[index];
                      final isRegistered = _registeredEventIds.contains(evt.id);

                      return GestureDetector(
                        onTap: () => _showEventDetailsSheet(context, evt),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Top Image with Date & Attendee Badges
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                                child: Stack(
                                  children: [
                                    SizedBox(
                                      height: 125,
                                      width: double.infinity,
                                      child: MedicalImage(url: evt.imageUrl, fit: BoxFit.cover),
                                    ),
                                    Positioned(
                                      top: 10,
                                      left: 10,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(6),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withValues(alpha: 0.18),
                                              blurRadius: 4,
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              evt.dateDay,
                                              style: GoogleFonts.manrope(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w900,
                                                color: AppTheme.midnightNavy,
                                              ),
                                            ),
                                            Text(
                                              evt.dateMonth,
                                              style: GoogleFonts.manrope(
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w800,
                                                color: AppTheme.deepTeal,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 10,
                                      right: 10,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.65),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.people_alt_rounded, size: 11, color: Colors.white),
                                            const SizedBox(width: 4),
                                            Text(
                                              evt.attendees,
                                              style: GoogleFonts.manrope(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Content
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      evt.title,
                                      style: GoogleFonts.manrope(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.midnightNavy,
                                        height: 1.25,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      evt.theme,
                                      style: GoogleFonts.manrope(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.deepTeal,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 10),

                                    // Location & Timing
                                    Row(
                                      children: [
                                        const Icon(Icons.location_on_outlined, size: 13, color: AppTheme.mutedSlate),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            evt.location,
                                            style: GoogleFonts.manrope(
                                              fontSize: 11,
                                              color: AppTheme.mutedSlate,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(Icons.access_time_rounded, size: 13, color: AppTheme.mutedSlate),
                                        const SizedBox(width: 4),
                                        Text(
                                          evt.timing,
                                          style: GoogleFonts.manrope(
                                            fontSize: 11,
                                            color: AppTheme.mutedSlate,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 14),

                                    // Action Buttons
                                    Row(
                                      children: [
                                        Expanded(
                                          child: SizedBox(
                                            height: 36,
                                            child: ElevatedButton(
                                              onPressed: () {
                                                setState(() {
                                                  if (isRegistered) {
                                                    _registeredEventIds.remove(evt.id);
                                                  } else {
                                                    _registeredEventIds.add(evt.id);
                                                  }
                                                });
                                                ProfessionalFeedback.showSuccess(
                                                  context,
                                                  title: isRegistered ? 'Registration Cancelled' : 'Delegate Pass Booked!',
                                                  message: isRegistered
                                                      ? 'Registration cancelled for ${evt.title}'
                                                      : 'Free institutional delegate badge issued for ${evt.title}',
                                                );
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: isRegistered ? const Color(0xFFECFDF5) : AppTheme.deepTeal,
                                                foregroundColor: isRegistered ? const Color(0xFF059669) : Colors.white,
                                                elevation: 0,
                                                side: BorderSide(
                                                  color: isRegistered ? const Color(0xFFA7F3D0) : AppTheme.deepTeal,
                                                  width: 1.2,
                                                ),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                              ),
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    isRegistered ? Icons.check_circle_rounded : Icons.confirmation_number_outlined,
                                                    size: 14,
                                                  ),
                                                  const SizedBox(width: 5),
                                                  Text(
                                                    isRegistered ? 'Registered' : 'Free Pass',
                                                    style: GoogleFonts.manrope(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w800,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        SizedBox(
                                          height: 36,
                                          child: OutlinedButton(
                                            onPressed: () => _showEventDetailsSheet(context, evt),
                                            style: OutlinedButton.styleFrom(
                                              side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                            ),
                                            child: Text(
                                              'Details',
                                              style: GoogleFonts.manrope(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: AppTheme.darkSlate,
                                              ),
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
                      );
                    },
                  ),
          ),
        ],
      ),
    ),
  );
}
}
