import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';

class ProductImageManager extends StatelessWidget {
  const ProductImageManager({
    super.key,
    required this.images,
    required this.primaryImage,
    required this.isUploading,
    required this.onPickGalleryImages,
    required this.onAddImageUrl,
    required this.onSetPrimary,
    required this.onRemoveImage,
  });

  final List<String> images;
  final String primaryImage;
  final bool isUploading;
  final VoidCallback onPickGalleryImages;
  final ValueChanged<String> onAddImageUrl;
  final ValueChanged<String> onSetPrimary;
  final ValueChanged<String> onRemoveImage;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Product Images', style: AppTextStyles.subtitle),
            ),
            TextButton.icon(
              onPressed: isUploading ? null : () => _showUrlDialog(context),
              icon: const Icon(Iconsax.link, size: 16),
              label: const Text('Add URL'),
            ),
            const SizedBox(width: 4),
            FilledButton.tonalIcon(
              onPressed: isUploading ? null : onPickGalleryImages,
              icon: isUploading
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Iconsax.gallery_add, size: 16),
              label: Text(isUploading ? 'Uploading...' : 'Upload'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Images are compressed before upload. Tap an image to set it as primary.',
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: 12),
        if (images.isEmpty)
          InkWell(
            onTap: isUploading ? null : onPickGalleryImages,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28),
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: const Column(
                children: [
                  Icon(Iconsax.image, size: 32, color: AppColors.secondaryText),
                  SizedBox(height: 8),
                  Text('Tap to upload product photos', style: AppTextStyles.caption),
                ],
              ),
            ),
          )
        else
          SizedBox(
            height: 108,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, index) {
                final url = images[index];
                final isPrimary = url == primaryImage;
                return GestureDetector(
                  onTap: () => onSetPrimary(url),
                  child: Stack(
                    children: [
                      Container(
                        width: 104,
                        height: 104,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isPrimary
                                ? AppColors.primary
                                : AppColors.border,
                            width: isPrimary ? 2.2 : 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: CachedNetworkImage(
                            imageUrl: url,
                            fit: BoxFit.cover,
                            placeholder: (_, _) => const Center(
                              child: Icon(
                                Iconsax.image,
                                color: AppColors.secondaryText,
                              ),
                            ),
                            errorWidget: (_, _, _) => const Center(
                              child: Icon(
                                Iconsax.image,
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (isPrimary)
                        Positioned(
                          left: 6,
                          bottom: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Primary',
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 10,
                                color: AppColors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: InkWell(
                          onTap: () => onRemoveImage(url),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppColors.darkNavy,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              size: 13,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Future<void> _showUrlDialog(BuildContext context) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => const _AddImageUrlDialog(),
    );

    if (result != null && result.isNotEmpty) {
      onAddImageUrl(result);
    }
  }
}

class _AddImageUrlDialog extends StatefulWidget {
  const _AddImageUrlDialog();

  @override
  State<_AddImageUrlDialog> createState() => _AddImageUrlDialogState();
}

class _AddImageUrlDialogState extends State<_AddImageUrlDialog> {
  final TextEditingController _urlController = TextEditingController();

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Product Image URL'),
      content: TextField(
        controller: _urlController,
        decoration: const InputDecoration(
          hintText: 'https://example.com/product.jpg',
        ),
        keyboardType: TextInputType.url,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_urlController.text.trim()),
          child: const Text('Add'),
        ),
      ],
    );
  }
}
