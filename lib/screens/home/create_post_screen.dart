import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../theme/app_colors.dart';
import '../../services/community_service.dart';

class CreatePostScreen extends StatefulWidget {
  final String communityId;
  final String communityName;

  const CreatePostScreen({
    super.key,
    required this.communityId,
    required this.communityName,
  });

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  String? _imageUrl;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _isSubmitting = true);
      try {
        final bytes = await image.readAsBytes();
        final url = await CommunityService().uploadImage(image.path, bytes);
        setState(() {
          _imageUrl = url;
          _isSubmitting = false;
        });
      } catch (e) {
        setState(() => _isSubmitting = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Upload failed: $e')),
          );
        }
      }
    }
  }

  Future<void> _submit() async {
    if (_titleController.text.trim().isEmpty) return;

    setState(() => _isSubmitting = true);
    try {
      await CommunityService().createPost(
        widget.communityId,
        _titleController.text.trim(),
        content: _contentController.text.trim(),
        imageUrl: _imageUrl,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      setState(() => _isSubmitting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error creating post: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.brandDarkGreen),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Post to c/${widget.communityName}',
          style: GoogleFonts.manrope(
            color: AppColors.brandDarkGreen,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandDarkGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Post', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                TextField(
                  controller: _titleController,
                  maxLines: null,
                  style: GoogleFonts.manrope(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandDarkGreen,
                  ),
                  decoration: InputDecoration(
                    hintText: 'An interesting title',
                    hintStyle: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.5)),
                    border: InputBorder.none,
                  ),
                ),
                const SizedBox(height: 16),
                if (_imageUrl != null)
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(_imageUrl!, height: 200, width: double.infinity, fit: BoxFit.cover),
                      ),
                      Positioned(
                        right: 8,
                        top: 8,
                        child: GestureDetector(
                          onTap: () => setState(() => _imageUrl = null),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                            child: const Icon(Icons.close, color: Colors.white, size: 20),
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 16),
                TextField(
                  controller: _contentController,
                  maxLines: null,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: AppColors.brandDarkGreen,
                    height: 1.5,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Add body text (optional)',
                    hintStyle: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.5)),
                    border: InputBorder.none,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.image_outlined, color: AppColors.brandDarkGreen),
                  onPressed: _pickImage,
                ),
                IconButton(
                  icon: const Icon(Icons.link, color: AppColors.brandDarkGreen),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Icons.format_list_bulleted, color: AppColors.brandDarkGreen),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
