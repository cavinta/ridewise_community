import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../widgets/primary_button.dart';

enum CommunityType { public, restricted, private }

class StartCommunityStep2Screen extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback? onNext;

  const StartCommunityStep2Screen({super.key, this.onBack, this.onNext});

  @override
  State<StartCommunityStep2Screen> createState() => _StartCommunityStep2ScreenState();
}

class _StartCommunityStep2ScreenState extends State<StartCommunityStep2Screen> {
  CommunityType _selectedType = CommunityType.private;
  bool _isMature = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBg,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: widget.onBack ?? () => Navigator.of(context).pop(),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE4ECE5)),
                      ),
                      child: Icon(Icons.chevron_left, color: AppColors.brandDarkGreen, size: 24),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Start a Community',
                        style: GoogleFonts.manrope(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandDarkGreen,
                        ),
                      ),
                      Text(
                        'STEP 2 OF 3',
                        style: AppTypography.stepTag.copyWith(
                          color: AppColors.textMuted,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Progress Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  Expanded(child: _buildProgressSegment(isActive: true)),
                  const SizedBox(width: 8),
                  Expanded(child: _buildProgressSegment(isActive: true)),
                  const SizedBox(width: 8),
                  Expanded(child: _buildProgressSegment(isActive: false)),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Access',
                      style: AppTypography.helperText.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Choose a community\ntype',
                      style: AppTypography.welcomeHeadline.copyWith(
                        height: 1.1,
                        fontSize: 34,
                        color: AppColors.brandDarkGreen,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Decide who can discover, view, and contribute to your community.',
                      style: AppTypography.bodyLarge.copyWith(
                        height: 1.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    _buildTypeOption(
                      type: CommunityType.public,
                      title: 'Public',
                      description: 'Anyone can find, view, and contribute',
                      icon: Icons.language,
                    ),
                    const SizedBox(height: 12),
                    _buildTypeOption(
                      type: CommunityType.restricted,
                      title: 'Restricted',
                      description: 'Anyone can view, but you choose who can contribute',
                      icon: Icons.visibility_outlined,
                    ),
                    const SizedBox(height: 12),
                    _buildTypeOption(
                      type: CommunityType.private,
                      title: 'Private',
                      description: 'Only approved members can view and contribute',
                      icon: Icons.lock_outline,
                    ),
                    const SizedBox(height: 24),
                    
                    // Mature Toggle Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xFFF0F4F1)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7F9F6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '18+',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.brandDarkGreen,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Mature community',
                                  style: AppTypography.inputLabel.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Members must be over 18 to view and contribute',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textMuted,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _isMature,
                            onChanged: (val) => setState(() => _isMature = val),
                            activeColor: Colors.white,
                            activeTrackColor: AppColors.brandDarkGreen,
                            inactiveThumbColor: Colors.white,
                            inactiveTrackColor: const Color(0xFFE4ECE5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Next Button Footer
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.cardBorder.withOpacity(0.5))),
              ),
              child: PrimaryButton(
                label: 'Next',
                isEnabled: true,
                onPressed: widget.onNext,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeOption({
    required CommunityType type,
    required String title,
    required String description,
    required IconData icon,
  }) {
    final bool isSelected = _selectedType == type;
    
    return GestureDetector(
      onTap: () => setState(() => _selectedType = type),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brandDarkGreen : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: isSelected ? null : Border.all(color: const Color(0xFFF0F4F1)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withOpacity(0.1) : const Color(0xFFF7F9F6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : AppColors.brandDarkGreen,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.inputLabel.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : AppColors.brandDarkGreen,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: AppTypography.bodySmall.copyWith(
                      color: isSelected ? Colors.white.withOpacity(0.7) : AppColors.textMuted,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.white : const Color(0xFFE4ECE5),
                  width: 2,
                ),
                color: isSelected ? Colors.transparent : Colors.transparent,
              ),
              padding: const EdgeInsets.all(3),
              child: isSelected 
                ? Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                  )
                : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressSegment({required bool isActive}) {
    return Container(
      height: 6,
      decoration: BoxDecoration(
        color: isActive ? AppColors.brandDarkGreen : const Color(0xFFE8EDE7),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}
