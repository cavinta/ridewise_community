import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../widgets/primary_button.dart';
import '../../services/chat_service.dart';
import '../../models/chat_models.dart';
import 'community_detail_screen.dart';

enum CommunityType { public, restricted, private }

class StartCommunityScreen extends StatefulWidget {
  final VoidCallback? onClose;

  const StartCommunityScreen({super.key, this.onClose});

  @override
  State<StartCommunityScreen> createState() => _StartCommunityScreenState();
}

class _StartCommunityScreenState extends State<StartCommunityScreen> {
  int _currentStep = 1;

  // Step 1 State
  final TextEditingController _topicController = TextEditingController();
  final List<String> _topics = ['Fixie'];
  final int _maxTopics = 5;

  // Step 2 State
  CommunityType _selectedType = CommunityType.public;
  bool _isMature = false;

  // Step 3 State
  final TextEditingController _nameController = TextEditingController(text: 'fixieriders');
  final TextEditingController _descriptionController = TextEditingController(
    text: 'A friendly crew for fixie riders: share builds, routes, and weekend rides.',
  );
  String? _nameError;

  void _addTopic() {
    final text = _topicController.text.trim();
    if (text.isNotEmpty && _topics.length < _maxTopics) {
      setState(() {
        _topics.add(text);
        _topicController.clear();
      });
    }
  }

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
                    onTap: () {
                      if (_currentStep > 1) {
                        setState(() => _currentStep--);
                      } else {
                        if (widget.onClose != null) {
                          widget.onClose!();
                        } else {
                          Navigator.of(context).pop();
                        }
                      }
                    },
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE4ECE5)),
                      ),
                      child: Icon(
                        _currentStep > 1 ? Icons.arrow_back_ios_new_rounded : Icons.close,
                        color: AppColors.brandDarkGreen,
                        size: 20,
                      ),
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
                        'STEP $_currentStep OF 3',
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
                  Expanded(child: _buildProgressSegment(isActive: _currentStep >= 1)),
                  const SizedBox(width: 8),
                  Expanded(child: _buildProgressSegment(isActive: _currentStep >= 2)),
                  const SizedBox(width: 8),
                  Expanded(child: _buildProgressSegment(isActive: _currentStep >= 3)),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _currentStep == 1
                      ? _buildStep1()
                      : _currentStep == 2
                          ? _buildStep2()
                          : _buildStep3(),
                ),
              ),
            ),
            
            // Next Button Footer
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.cardBorder.withValues(alpha: 0.5))),
              ),
              child: PrimaryButton(
                label: _currentStep == 3 ? 'Create' : 'Next',
                isEnabled: _currentStep == 1
                    ? _topics.isNotEmpty
                    : _currentStep == 3
                        ? _nameController.text.isNotEmpty && _descriptionController.text.isNotEmpty
                        : true,
                onPressed: () {
                  if (_currentStep < 3) {
                    setState(() => _currentStep++);
                  } else {
                    final communityName = _nameController.text.trim();
                    final communityId = 'c/$communityName';
                    
                    // Check for uniqueness
                    if (ChatService().conversationExists(communityId)) {
                      setState(() {
                        _nameError = 'This community name is already taken.';
                      });
                      return;
                    }

                    // Register the community in chat service
                    ChatService().startConversation(
                      communityId,
                      communityName,
                      'Community',
                      description: _descriptionController.text.trim(),
                      topics: List.from(_topics),
                    ).then((_) {
                      if (!mounted) return;
                      final community = ChatService().conversations.firstWhere(
                        (c) => c.userId == communityId,
                        orElse: () => Conversation(
                          userId: communityId,
                          userName: communityName,
                          userRole: 'Community',
                          messages: [],
                          description: _descriptionController.text.trim(),
                          topics: List.from(_topics),
                        ),
                      );

                      // Navigate to the new community detail screen
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => CommunityDetailScreen(
                            community: community,
                          ),
                        ),
                      );
                    });
                  }
                },
                showArrow: _currentStep != 3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return Column(
      key: const ValueKey(1),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Discovery',
          style: AppTypography.helperText.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'What is your\ncommunity about?',
          style: AppTypography.welcomeHeadline.copyWith(
            height: 1.1,
            fontSize: 34,
            color: AppColors.brandDarkGreen,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Create topics that help the right people discover your community.',
          style: AppTypography.bodyLarge.copyWith(
            height: 1.5,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 32),
        
        // Add a topic card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add a topic',
                style: AppTypography.inputLabel.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFE4ECE5), width: 1.5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 16),
                    Text(
                      '#',
                      style: GoogleFonts.manrope(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brandDarkGreen,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 1.5,
                      height: 30,
                      color: const Color(0xFFE4ECE5),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: _topicController,
                        textInputAction: TextInputAction.done,
                        style: AppTypography.inputText.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.brandDarkGreen,
                        ),
                        decoration: InputDecoration(
                          hintText: 'e.g. Urban gardening',
                          hintStyle: AppTypography.inputHint.copyWith(
                            fontSize: 16,
                            color: const Color(0xFFB5C0B8),
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onSubmitted: (_) => _addTopic(),
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Press enter to save',
                    style: AppTypography.helperText.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMuted,
                    ),
                  ),
                  Text(
                    '${_topics.length}/$_maxTopics topics',
                    style: AppTypography.helperText.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              if (_topics.isNotEmpty) ...[
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _topics.map((topic) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDF2ED),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE4ECE5), width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          topic,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandDarkGreen,
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => setState(() => _topics.remove(topic)),
                          child: Icon(Icons.close, size: 16, color: AppColors.brandDarkGreen),
                        ),
                      ],
                    ),
                  )).toList(),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        
        // Tip card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFF0F4F1)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lightbulb_outline_rounded, color: AppColors.brandDarkGreen, size: 24),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Make your community easy to find',
                      style: AppTypography.inputLabel.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Add at least one specific topic. You can create up to five.',
                      style: AppTypography.bodySmall.copyWith(
                        height: 1.4,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      key: const ValueKey(2),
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
          icon: Icons.public_rounded,
          title: 'Public',
          description: 'Anyone can find, view, and contribute',
        ),
        const SizedBox(height: 12),
        _buildTypeOption(
          type: CommunityType.restricted,
          icon: Icons.visibility_outlined,
          title: 'Restricted',
          description: 'Anyone can view, but you choose who can contribute',
        ),
        const SizedBox(height: 12),
        _buildTypeOption(
          type: CommunityType.private,
          icon: Icons.lock_outline_rounded,
          title: 'Private',
          description: 'Only approved members can view and contribute',
        ),
        const SizedBox(height: 24),
        _buildMatureToggle(),
      ],
    );
  }

  Widget _buildTypeOption({
    required CommunityType type,
    required IconData icon,
    required String title,
    required String description,
  }) {
    final isSelected = _selectedType == type;
    return GestureDetector(
      onTap: () => setState(() => _selectedType = type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brandDarkGreen : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: isSelected ? null : Border.all(color: const Color(0xFFF0F4F1)),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.brandDarkGreen.withValues(alpha: 0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  )
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withValues(alpha: 0.1) : const Color(0xFFF7F9F6),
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
                      color: isSelected ? Colors.white.withValues(alpha: 0.7) : AppColors.textMuted,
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

  Widget _buildMatureToggle() {
    return Container(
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
    );
  }

  Widget _buildStep3() {
    return Column(
      key: const ValueKey(3),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'The essentials',
          style: AppTypography.helperText.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Tell us about your\ncommunity',
          style: AppTypography.welcomeHeadline.copyWith(
            height: 1.1,
            fontSize: 34,
            color: AppColors.brandDarkGreen,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'A clear name and description help people know they belong here.',
          style: AppTypography.bodyLarge.copyWith(
            height: 1.5,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 32),

        // Community name
        Text(
          'Community name',
          style: AppTypography.inputLabel.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 64,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _nameError != null ? Colors.red.shade300 : const Color(0xFFE4ECE5),
              width: _nameError != null ? 1.5 : 1,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Text(
                'c/',
                style: GoogleFonts.manrope(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFFB5C0B8),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _nameController,
                  onChanged: (val) {
                    if (_nameError != null) {
                      setState(() => _nameError = null);
                    }
                    setState(() {});
                  },
                  maxLength: 21,
                  style: GoogleFonts.manrope(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandDarkGreen,
                  ),
                  decoration: const InputDecoration(
                    counterText: "",
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    hintText: 'communityname',
                    hintStyle: TextStyle(color: Color(0xFFE0E6E1)),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_nameError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 4),
            child: Text(
              _nameError!,
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.red.shade700,
              ),
            ),
          ),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '${_nameController.text.length}/21',
              style: AppTypography.helperText.copyWith(fontSize: 11),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Description
        Text(
          'Description',
          style: AppTypography.inputLabel.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE4ECE5)),
          ),
          padding: const EdgeInsets.all(20),
          child: TextField(
            controller: _descriptionController,
            onChanged: (val) => setState(() {}),
            maxLines: 5,
            maxLength: 500,
            style: GoogleFonts.inter(
              fontSize: 15,
              height: 1.6,
              color: AppColors.brandDarkGreen,
            ),
            decoration: InputDecoration(
              hintText: 'What is this community for?',
              hintStyle: GoogleFonts.inter(color: const Color(0xFFB5C0B8)),
              counterText: "",
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '${_descriptionController.text.length}/500',
              style: AppTypography.helperText.copyWith(fontSize: 11),
            ),
          ),
        ),

        const SizedBox(height: 32),

        // Summary Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F6F2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ready to create',
                style: AppTypography.helperText.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _selectedType.name.substring(0, 1).toUpperCase() + _selectedType.name.substring(1),
                    style: AppTypography.inputLabel.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  if (_topics.isNotEmpty)
                    Text(
                      '#${_topics.first}',
                      style: AppTypography.helperText.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandDarkGreen,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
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
