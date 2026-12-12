import 'package:android_dev/screens/home_screen/state/create_post_controller.dart';
import 'package:android_dev/widgets/app_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Экран (вкладка) создания поста: ссылка на картинку (необязательно) + подпись.
/// Вся логика сохранения — в CreatePostController, экран только собирает ввод.
class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key, this.onCreated});

  /// Что сделать после успешного сохранения (например, перейти в ленту).
  final VoidCallback? onCreated;

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _imageCtrl = TextEditingController();
  final _captionCtrl = TextEditingController();

  @override
  void dispose() {
    _imageCtrl.dispose();
    _captionCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final ok = await ref
        .read(createPostControllerProvider.notifier)
        .submit(caption: _captionCtrl.text, imageUrl: _imageCtrl.text);
    if (!ok || !mounted) return;

    _imageCtrl.clear();
    _captionCtrl.clear();
    ref.read(createPostControllerProvider.notifier).reset();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Пост опубликован')),
    );
    widget.onCreated?.call();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(createPostControllerProvider);
    final scheme = Theme.of(context).colorScheme;
    final previewUrl = _imageCtrl.text.trim();

    return Scaffold(
      appBar: AppBar(title: const Text('Новый пост')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: previewUrl.isEmpty
                    ? Container(
                        color: scheme.surfaceContainerHighest,
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.image_outlined, size: 48, color: scheme.onSurfaceVariant),
                            const SizedBox(height: 8),
                            Text(
                              'Без ссылки будет случайное фото',
                              style: TextStyle(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      )
                    : AppNetworkImage(url: previewUrl, semanticLabel: 'Превью фото'),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _imageCtrl,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Ссылка на картинку (необязательно)',
                hintText: 'https://...',
                prefixIcon: Icon(Icons.link),
              ),
              onChanged: (_) => setState(() {}), // обновить превью
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _captionCtrl,
              minLines: 3,
              maxLines: 6,
              maxLength: 500,
              decoration: const InputDecoration(labelText: 'Подпись'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Добавьте подпись' : null,
            ),
            if (state.hasError) ...[
              Text('${state.error}', style: TextStyle(color: scheme.error)),
              const SizedBox(height: 12),
            ],
            FilledButton.icon(
              onPressed: state.isLoading ? null : _submit,
              icon: state.isLoading
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
              label: const Text('Опубликовать'),
            ),
          ],
        ),
      ),
    );
  }
}
