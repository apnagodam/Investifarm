import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:investifarm/features/auth/presentation/providers/auth_provider.dart';
import '../core/theme/theme_settings_widget.dart';
import '../core/theme/app_colors.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final userDetails = user?.userDetails;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: const [ThemeToggleButton()],
        elevation: 0,
      ),
      body: authState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : userDetails == null
          ? Center(
              child: Text(
                'No user data available',
                style: TextStyle(fontSize: 16, color: context.textSecondary),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile Header
                  _buildProfileHeader(context, userDetails),

                  const SizedBox(height: 30),

                  // Personal Information Section
                  _buildSectionHeader(
                    context,
                    'Personal Information',
                    Icons.person,
                  ),
                  const SizedBox(height: 16),
                  _buildPersonalInfoSection(context, userDetails),

                  const SizedBox(height: 30),

                  // Contact Information Section
                  _buildSectionHeader(
                    context,
                    'Contact Information',
                    Icons.contact_phone,
                  ),
                  const SizedBox(height: 16),
                  _buildContactInfoSection(context, userDetails),

                  const SizedBox(height: 30),

                  // Business Information Section
                  _buildSectionHeader(
                    context,
                    'Business Information',
                    Icons.business,
                  ),
                  const SizedBox(height: 16),
                  _buildBusinessInfoSection(context, userDetails),

                  const SizedBox(height: 30),

                  // Wallet Information Section
                  _buildSectionHeader(
                    context,
                    'Wallet Information',
                    Icons.account_balance_wallet,
                  ),
                  const SizedBox(height: 16),
                  _buildWalletInfoSection(context, userDetails),

                  const SizedBox(height: 30),

                  // Account Actions
                  _buildAccountActions(context, ref),

                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, dynamic userDetails) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: context.isDarkMode
                ? Colors.black.withOpacity(0.3)
                : Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Profile Avatar
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(40),
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(37),
              child:
                  userDetails?.profileImage != null &&
                      userDetails.profileImage.toString().isNotEmpty
                  ? Image.network(
                      userDetails.profileImage.toString(),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildDefaultAvatar(userDetails),
                    )
                  : _buildDefaultAvatar(userDetails),
            ),
          ),

          const SizedBox(width: 16),

          // Profile Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${userDetails?.fname ?? ''} ${userDetails?.lname ?? ''}'
                      .trim(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                if (userDetails?.firmName != null &&
                    userDetails.firmName.toString().isNotEmpty)
                  Text(
                    userDetails.firmName.toString(),
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'ID: ${userDetails?.id ?? 'N/A'}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultAvatar(dynamic userDetails) {
    final name = '${userDetails?.fname ?? ''} ${userDetails?.lname ?? ''}'
        .trim();
    final initials = name.isNotEmpty
        ? name
              .split(' ')
              .map((e) => e.isNotEmpty ? e[0] : '')
              .take(2)
              .join()
              .toUpperCase()
        : 'U';

    return Container(
      color: Colors.white.withOpacity(0.3),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(icon, size: 24, color: context.textSecondary),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: context.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalInfoSection(BuildContext context, dynamic userDetails) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.borderColor),
        boxShadow: [
          BoxShadow(
            color: context.isDarkMode
                ? Colors.black.withOpacity(0.2)
                : Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildInfoRow(
            context,
            'Full Name',
            '${userDetails?.fname ?? ''} ${userDetails?.lname ?? ''}'.trim(),
          ),
          // _buildInfoRow(
          //   context,
          //   'Father\'s Name',
          //   userDetails?.fatherName?.toString() ?? 'Not provided',
          // ),
          _buildInfoRow(
            context,
            'Date of Birth',
            userDetails?.dob?.toString() ?? 'Not provided',
          ),
          // _buildInfoRow(
          //   context,
          //   'Category',
          //   userDetails?.category?.toString() ?? 'Not provided',
          // ),
          _buildInfoRow(
            context,
            'Aadhar Number',
            userDetails?.aadharNo?.toString() ?? 'Not provided',
          ),
          _buildInfoRow(
            context,
            'PAN Number',
            userDetails?.pancardNo?.toString() ?? 'Not provided',
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildContactInfoSection(BuildContext context, dynamic userDetails) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.borderColor),
        boxShadow: [
          BoxShadow(
            color: context.isDarkMode
                ? Colors.black.withOpacity(0.2)
                : Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildInfoRow(
            context,
            'Phone',
            userDetails?.phone?.toString() ?? 'Not provided',
          ),
          _buildInfoRow(
            context,
            'Alternative Number',
            userDetails?.altNumber?.toString() ?? 'Not provided',
          ),
          _buildInfoRow(
            context,
            'WhatsApp',
            userDetails?.whatsapp?.toString() ?? 'Not provided',
          ),
          _buildInfoRow(
            context,
            'Email',
            userDetails?.email?.toString() ?? 'Not provided',
          ),
          _buildInfoRow(
            context,
            'Address',
            userDetails?.address?.toString() ?? 'Not provided',
          ),
          _buildInfoRow(
            context,
            'City',
            userDetails?.city?.toString() ?? 'Not provided',
          ),
          _buildInfoRow(
            context,
            'State',
            userDetails?.state?.toString() ?? 'Not provided',
          ),
          _buildInfoRow(
            context,
            'Pincode',
            userDetails?.pincode?.toString() ?? 'Not provided',
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildBusinessInfoSection(BuildContext context, dynamic userDetails) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.borderColor),
        boxShadow: [
          BoxShadow(
            color: context.isDarkMode
                ? Colors.black.withOpacity(0.2)
                : Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildInfoRow(
            context,
            'Firm Name',
            userDetails?.firmName?.toString() ?? 'Not provided',
          ),
          _buildInfoRow(
            context,
            'GST Number',
            userDetails?.gstNumber?.toString() ?? 'Not provided',
          ),
          // _buildInfoRow(
          //   context,
          //   'Mandi License',
          //   userDetails?.mandiLicense?.toString() ?? 'Not provided',
          // ),
          _buildInfoRow(
            context,
            'Bank Name',
            userDetails?.bankName?.toString() ?? 'Not provided',
          ),
          _buildInfoRow(
            context,
            'Bank Branch',
            userDetails?.bankBranch?.toString() ?? 'Not provided',
          ),
          _buildInfoRow(
            context,
            'Account Number',
            userDetails?.bankAccNo?.toString() ?? 'Not provided',
          ),
          _buildInfoRow(
            context,
            'IFSC Code',
            userDetails?.bankIfscCode?.toString() ?? 'Not provided',
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildWalletInfoSection(BuildContext context, dynamic userDetails) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.borderColor),
        boxShadow: [
          BoxShadow(
            color: context.isDarkMode
                ? Colors.black.withOpacity(0.2)
                : Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildInfoRow(
            context,
            'Trade Power',
            '₹${userDetails?.tradePower ?? 0}',
          ),
          _buildInfoRow(
            context,
            'Warehouse Power',
            '₹${userDetails?.power ?? 0}',
          ),
          _buildInfoRow(
            context,
            'Hold Power',
            '₹${userDetails?.holdPower ?? 0}',
          ),
          _buildInfoRow(
            context,
            'BNPL Power Limit',
            '₹${userDetails?.bnplPowerLimit ?? 0}',
          ),
          _buildInfoRow(
            context,
            'BNPL Used Power',
            '₹${userDetails?.bnplUsedPower ?? 0}',
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value, {
    bool isLast = false,
    Color? valueColor,
  }) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 120,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: context.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                value.isEmpty ? 'Not provided' : value,
                style: TextStyle(
                  fontSize: 14,
                  color: valueColor ?? context.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        if (!isLast) ...[
          const SizedBox(height: 12),
          Divider(color: context.dividerColor, height: 1),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildAccountActions(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        // Edit Profile Button
        const SizedBox(height: 16),

        // Logout Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _showLogoutConfirmation(context, ref),
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showLogoutConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.logout, color: Colors.red),
              SizedBox(width: 8),
              Text('Logout Confirmation'),
            ],
          ),
          content: const Text(
            'Are you sure you want to logout from your account?',
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _performLogout(context, ref);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  void _performLogout(BuildContext context, WidgetRef ref) {
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    // Perform logout
    ref
        .read(authProvider.notifier)
        .logout()
        .then((_) {
          // Close loading dialog
          if (context.mounted) {
            Navigator.of(context).pop();

            // Show success message
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Logged out successfully'),
                backgroundColor: Colors.green,
              ),
            );

            // The MainScreen will automatically switch to home tab
            // when it detects the authentication state change
          }
        })
        .catchError((error) {
          // Close loading dialog
          if (context.mounted) {
            Navigator.of(context).pop();

            // Show error message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Logout failed: $error'),
                backgroundColor: Colors.red,
              ),
            );
          }
        });
  }
}
