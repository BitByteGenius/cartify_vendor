import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';

class SupportInfoSection {
  const SupportInfoSection({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;
}

class SupportInfoScreen extends StatelessWidget {
  const SupportInfoScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.sections,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<SupportInfoSection> sections;

  factory SupportInfoScreen.privacyPolicy() {
    return const SupportInfoScreen(
      title: 'Privacy Policy',
      subtitle: 'How OjiKart protects vendor business and customer data',
      icon: Iconsax.shield_tick,
      sections: [
        SupportInfoSection(
          title: 'City-Scoped Data Isolation',
          body:
              'Each vendor account is strictly scoped to the single city assigned by the Super Admin. Product catalogues, stock movements, customer delivery orders, and financial ledgers are isolated by city and vendor identity on the backend.',
        ),
        SupportInfoSection(
          title: 'Account & Business Information',
          body:
              'Your registered business name, mobile number, address, and logo are used to display store details to customers in your assigned city and process marketplace settlements.',
        ),
        SupportInfoSection(
          title: 'Authentication & Security',
          body:
              'Session tokens are stored in encrypted device storage and transmitted over authenticated API channels. Never share your vendor credentials or reset tokens.',
        ),
      ],
    );
  }

  factory SupportInfoScreen.termsAndConditions() {
    return const SupportInfoScreen(
      title: 'Terms & Conditions',
      subtitle: 'Single-Vendor-Per-City Marketplace Agreement',
      icon: Iconsax.document_text,
      sections: [
        SupportInfoSection(
          title: 'Exclusive City Operations',
          body:
              'Vendors operate exclusively within their Super Admin assigned city. City assignments, commission rates, and feature permissions are controlled solely by the marketplace administrator.',
        ),
        SupportInfoSection(
          title: 'Inventory & Order Fulfillment',
          body:
              'Vendors must maintain accurate product availability, pricing, and stock levels, and process customer orders through validated order workflow statuses.',
        ),
        SupportInfoSection(
          title: 'Financial Records & Settlements',
          body:
              'Gross sales, marketplace commissions, refunds, and payouts are computed and recorded authoritatively by the backend ledger.',
        ),
      ],
    );
  }

  factory SupportInfoScreen.helpAndSupport() {
    return const SupportInfoScreen(
      title: 'Help & Support',
      subtitle: 'Vendor Partner Assistance & Operations Desk',
      icon: Iconsax.message_question,
      sections: [
        SupportInfoSection(
          title: 'City & Permission Requests',
          body:
              'Assigned city changes, account activation, commission rate inquiries, and featured-product permissions are managed by the Super Admin team.',
        ),
        SupportInfoSection(
          title: 'Partner Support Channels',
          body:
              'Email: vendor-support@cartify.com\nOperations Hours: Monday to Saturday, 9:00 AM - 7:00 PM IST',
        ),
        SupportInfoSection(
          title: 'Troubleshooting',
          body:
              'If stock levels or order updates appear stale, pull down on any list screen to sync directly with the server.',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        children: [
          AppCard(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 24),
                ),
                const SizedBox(width: AppSizes.itemGap),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTextStyles.title),
                      const SizedBox(height: 4),
                      Text(subtitle, style: AppTextStyles.caption),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.md),
          ...sections.map(
            (section) => Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.sm),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(section.title, style: AppTextStyles.subtitle),
                    const SizedBox(height: 6),
                    Text(section.body, style: AppTextStyles.body),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
