import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/widgets/primary_button.dart';
import '../../domain/entities/user_profile.dart';
import '../bloc/onboarding/onboarding_bloc.dart';
import '../bloc/onboarding/onboarding_event.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  _AssistType _selected = _AssistType.visual;

  String get _disabilityType {
    switch (_selected) {
      case _AssistType.visual:
        return 'Tunanetra';
      case _AssistType.mobility:
        return 'Disabilitas Fisik';
    }
  }

  void _submit() {
    final profile = UserProfile(
      disabilityType: _disabilityType,
      interactionMode: 'Suara',
      routineDestinations: const [],
    );
    context.read<OnboardingBloc>().add(OnboardingSubmitted(profile));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1115),
        elevation: 0,
        title: const Text(''),
        actions: [TextButton(onPressed: _submit, child: const Text('LEWATI'))],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Bagaimana Mobila\nperlu menyesuaikan\nuntukmu?',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Pilih kebutuhan utama agar antarmuka disesuaikan, atau minta bantuan.',
              style: TextStyle(color: Colors.white70, height: 1.5),
            ),
            const SizedBox(height: 20),
            _PersonalizationCard(
              icon: Icons.visibility,
              title: 'Bantuan Visual',
              description:
                  'Dioptimalkan untuk pembaca layar, kontras tinggi, dan tata letak sederhana.',
              isSelected: _selected == _AssistType.visual,
              onTap: () => setState(() => _selected = _AssistType.visual),
            ),
            const SizedBox(height: 16),
            _PersonalizationCard(
              icon: Icons.accessible,
              title: 'Bantuan Mobilitas',
              description:
                  'Dioptimalkan untuk rute aksesibel, kendaraan kursi roda, dan tempo lebih lambat.',
              isSelected: _selected == _AssistType.mobility,
              onTap: () => setState(() => _selected = _AssistType.mobility),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Mulai Panduan Suara',
              icon: Icons.mic,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

enum _AssistType { visual, mobility }

class _PersonalizationCard extends StatelessWidget {
  const _PersonalizationCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = isSelected ? const Color(0xFFF7C948) : Colors.white10;
    final backgroundColor = isSelected
        ? const Color(0xFF1D222B)
        : const Color(0xFF171A20);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor, width: 1.2),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFF0F1115),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: const Color(0xFF4CC9F0)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: const TextStyle(color: Colors.white70, height: 1.4),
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
