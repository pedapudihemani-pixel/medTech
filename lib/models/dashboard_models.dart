import 'package:flutter/material.dart';

class MedicalEvent {
  final String id;
  final String title;
  final String theme;
  final String dateDay;
  final String dateMonth;
  final String location;
  final String timing;
  final String attendees;
  final String imageUrl;

  const MedicalEvent({
    required this.id,
    required this.title,
    required this.theme,
    required this.dateDay,
    required this.dateMonth,
    required this.location,
    required this.timing,
    required this.attendees,
    required this.imageUrl,
  });

  factory MedicalEvent.fromJson(Map<String, dynamic> json) {
    return MedicalEvent(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      theme: json['theme']?.toString() ?? '',
      dateDay: json['dateDay']?.toString() ?? '18-20',
      dateMonth: json['dateMonth']?.toString() ?? 'MAR',
      location: json['location']?.toString() ?? '',
      timing: json['timing']?.toString() ?? '09:30 AM - 06:00 PM IST',
      attendees: json['attendees']?.toString() ?? '15,000+ Healthcare Leaders',
      imageUrl: json['imageUrl']?.toString() ?? 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800',
    );
  }
}

class VerifiedSupplier {
  final String id;
  final String name;
  final String location;
  final String productCount;
  final double rating;
  final String avatarText;
  final Color avatarColor;
  final String coverUrl;
  final String certifications;

  const VerifiedSupplier({
    required this.id,
    required this.name,
    required this.location,
    required this.productCount,
    required this.rating,
    required this.avatarText,
    required this.avatarColor,
    required this.coverUrl,
    required this.certifications,
  });

  factory VerifiedSupplier.fromJson(Map<String, dynamic> json) {
    return VerifiedSupplier(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      location: json['location']?.toString() ?? 'India',
      productCount: json['productCount']?.toString() ?? '12 Products',
      rating: (json['rating'] as num?)?.toDouble() ?? 4.9,
      avatarText: json['avatarText']?.toString() ??
          (json['name'] != null && json['name'].toString().isNotEmpty
              ? json['name'].toString().substring(0, 1).toUpperCase()
              : 'M'),
      avatarColor: const Color(0xFF0F766E),
      coverUrl: json['coverUrl']?.toString() ?? 'https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?w=800',
      certifications: json['certifications'] is List
          ? (json['certifications'] as List).join(' | ')
          : (json['certifications']?.toString() ?? 'ISO 13485 | CDSCO | CE'),
    );
  }
}

class RecentEnquiry {
  final String id;
  final String title;
  final String hospitalName;
  final String quantity;
  final String location;
  final String postedTime;
  final String status;
  final bool isUrgent;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;

  const RecentEnquiry({
    required this.id,
    required this.title,
    required this.hospitalName,
    required this.quantity,
    required this.location,
    required this.postedTime,
    required this.status,
    this.isUrgent = false,
    this.icon = Icons.local_hospital_outlined,
    this.iconColor = const Color(0xFF0F766E),
    this.iconBg = const Color(0xFFEFF4FA),
  });

  factory RecentEnquiry.fromJson(Map<String, dynamic> json) {
    final title = json['title']?.toString() ?? '';
    final categoryId = json['categoryId']?.toString() ?? '';
    final tLower = '$title $categoryId'.toLowerCase();

    IconData icon;
    Color iconColor;
    Color iconBg;

    if (tLower.contains('ultrasound') ||
        tLower.contains('doppler') ||
        tLower.contains('sonograph')) {
      icon = Icons.waves_rounded;
      iconColor = const Color(0xFF0D9488); // Teal
      iconBg = const Color(0xFFCCFBF1);
    } else if (tLower.contains('monitor') ||
        tLower.contains('multipara') ||
        tLower.contains('ecg') ||
        tLower.contains('cardiac') ||
        tLower.contains('heart')) {
      icon = Icons.monitor_heart_rounded;
      iconColor = const Color(0xFF0284C7); // Sky Blue
      iconBg = const Color(0xFFE0F2FE);
    } else if (tLower.contains('ct') ||
        tLower.contains('scanner') ||
        tLower.contains('imaging') ||
        tLower.contains('radiology') ||
        tLower.contains('x-ray') ||
        tLower.contains('mri') ||
        tLower.contains('c-arm')) {
      icon = Icons.view_in_ar_rounded;
      iconColor = const Color(0xFF6366F1); // Indigo
      iconBg = const Color(0xFFEEF2FF);
    } else if (tLower.contains('laparoscop') ||
        tLower.contains('surgic') ||
        tLower.contains('operation') ||
        tLower.contains('scalpel') ||
        tLower.contains('instrument')) {
      icon = Icons.healing_rounded;
      iconColor = const Color(0xFFD97706); // Amber
      iconBg = const Color(0xFFFEF3C7);
    } else if (tLower.contains('icu') ||
        tLower.contains('ventilator') ||
        tLower.contains('cpap') ||
        tLower.contains('respirat') ||
        tLower.contains('oxygen')) {
      icon = Icons.air_rounded;
      iconColor = const Color(0xFF2563EB); // Royal Blue
      iconBg = const Color(0xFFEFF6FF);
    } else if (tLower.contains('autoclave') ||
        tLower.contains('steril') ||
        tLower.contains('cssd')) {
      icon = Icons.sanitizer_rounded;
      iconColor = const Color(0xFF059669); // Emerald
      iconBg = const Color(0xFFD1FAE5);
    } else if (tLower.contains('bed') ||
        tLower.contains('furniture') ||
        tLower.contains('wheelchair') ||
        tLower.contains('stretcher')) {
      icon = Icons.hotel_rounded;
      iconColor = const Color(0xFF7C3AED); // Purple
      iconBg = const Color(0xFFF3E8FF);
    } else if (tLower.contains('syringe') ||
        tLower.contains('glove') ||
        tLower.contains('ppe') ||
        tLower.contains('consumable') ||
        tLower.contains('mask') ||
        tLower.contains('catheter')) {
      icon = Icons.vaccines_rounded;
      iconColor = const Color(0xFFE11D48); // Rose
      iconBg = const Color(0xFFFFE4E6);
    } else {
      // Rotate by title length / hash so distinct medical items get distinct icons
      const variants = [
        (Icons.medical_services_rounded, Color(0xFF0F766E), Color(0xFFCCFBF1)),
        (Icons.biotech_rounded, Color(0xFF4F46E5), Color(0xFFEEF2FF)),
        (Icons.health_and_safety_rounded, Color(0xFF059669), Color(0xFFD1FAE5)),
        (Icons.precision_manufacturing_rounded, Color(0xFFD97706), Color(0xFFFEF3C7)),
        (Icons.local_hospital_rounded, Color(0xFF0284C7), Color(0xFFE0F2FE)),
      ];
      final pick = variants[title.length % variants.length];
      icon = pick.$1;
      iconColor = pick.$2;
      iconBg = pick.$3;
    }

    return RecentEnquiry(
      id: json['id']?.toString() ?? '',
      title: title,
      hospitalName: json['hospitalName']?.toString() ?? '',
      quantity: json['quantity']?.toString() ?? '1 Unit',
      location: json['location']?.toString() ?? 'India',
      postedTime: json['postedTime']?.toString() ?? 'Recently',
      status: json['status']?.toString() ?? 'Open for quotation',
      isUrgent: json['isUrgent'] == true,
      icon: icon,
      iconColor: iconColor,
      iconBg: iconBg,
    );
  }
}
