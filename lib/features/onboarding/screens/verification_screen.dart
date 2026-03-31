import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class VerificationScreen extends StatelessWidget {
  const VerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Student Verification',
                style: AppTextStyles.h2,
              ),
              const SizedBox(height: 8),
              Text(
                'Select your university to verify your student status',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              
              const SizedBox(height: 32),
              
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'University Name',
                  prefixIcon: Icon(Icons.school_outlined),
                  hintText: 'Search for your university',
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Sample universities list
              Expanded(
                child: ListView(
                  children: [
                    _UniversityTile(
                      name: 'Harvard University',
                      location: 'Cambridge, MA',
                      onTap: () => context.go('/interests'),
                    ),
                    _UniversityTile(
                      name: 'Stanford University',
                      location: 'Stanford, CA',
                      onTap: () => context.go('/interests'),
                    ),
                    _UniversityTile(
                      name: 'MIT',
                      location: 'Cambridge, MA',
                      onTap: () => context.go('/interests'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UniversityTile extends StatelessWidget {
  final String name;
  final String location;
  final VoidCallback onTap;

  const _UniversityTile({
    required this.name,
    required this.location,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.school_rounded,
            color: AppColors.primary,
          ),
        ),
        title: Text(name, style: AppTextStyles.label),
        subtitle: Text(location, style: AppTextStyles.caption),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
