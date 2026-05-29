import 'package:flutter/material.dart';
import 'package:file_selector/file_selector.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../../core/network/art_connect_api_client.dart';
import '../../../auth/domain/interest_item.dart';
import '../../../home/domain/models/city_item.dart';
import '../../../home/presentation/widgets/remote_image.dart';
import '../../domain/profile_data.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({required this.apiClient, this.onLogout, super.key});

  final ArtConnectApiClient apiClient;
  final VoidCallback? onLogout;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final ArtConnectApiClient _apiClient;
  late Future<ProfileData> _future;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _apiClient = widget.apiClient;
    _future = _apiClient.fetchProfile();
  }

  Future<void> _reload() async {
    final next = _apiClient.fetchProfile();
    setState(() {
      _future = next;
    });
    await next;
  }

  void _replaceProfile(ProfileData data) {
    setState(() {
      _future = Future.value(data);
    });
  }

  Future<void> _runProfileAction(
    Future<ProfileData> Function() action,
    String successMessage,
  ) async {
    setState(() {
      _busy = true;
    });
    try {
      final data = await action();
      if (!mounted) {
        return;
      }
      _replaceProfile(data);
      _showMessage(successMessage);
    } catch (error) {
      if (mounted) {
        _showMessage('$error');
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Future<void> _runVoidAction(
    Future<void> Function() action,
    String successMessage,
  ) async {
    setState(() {
      _busy = true;
    });
    try {
      await action();
      if (!mounted) {
        return;
      }
      _showMessage(successMessage);
    } catch (error) {
      if (mounted) {
        _showMessage('$error');
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _editProfile(ProfileData data) async {
    final result = await showDialog<_ProfileEditResult>(
      context: context,
      builder: (context) => _ProfileEditDialog(data: data),
    );
    if (result == null) {
      return;
    }

    await _runProfileAction(
      () => _apiClient.updateProfile(
        name: result.name,
        age: result.age,
        tagline: result.tagline,
        about: result.about,
      ),
      'Профиль обновлен.',
    );
  }

  Future<void> _editContacts(ProfileData data) async {
    final result = await showDialog<List<ProfileContactInput>>(
      context: context,
      builder: (context) => _ContactsEditDialog(contacts: data.contacts),
    );
    if (result == null) {
      return;
    }

    await _runProfileAction(
      () => _apiClient.updateProfileContacts(result),
      'Контакты сохранены.',
    );
  }

  Future<void> _editInterests(ProfileData data) async {
    late final List<InterestItem> interests;
    try {
      interests = await _apiClient.fetchInterests();
    } catch (error) {
      if (mounted) {
        _showMessage('$error');
      }
      return;
    }
    if (!mounted) {
      return;
    }
    final result = await showDialog<List<String>>(
      context: context,
      builder: (context) => _InterestsEditDialog(
        interests: interests,
        selectedNames: data.interests.toSet(),
      ),
    );
    if (result == null) {
      return;
    }

    setState(() {
      _busy = true;
    });
    try {
      await _apiClient.saveInterests(result);
      await _reload();
      if (mounted) {
        _showMessage('Интересы сохранены.');
      }
    } catch (error) {
      if (mounted) {
        _showMessage('$error');
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Future<void> _uploadAvatar() async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'Images',
          extensions: ['jpg', 'jpeg', 'png', 'webp'],
          mimeTypes: ['image/jpeg', 'image/png', 'image/webp'],
        ),
      ],
    );
    if (file == null) {
      return;
    }

    final bytes = await file.readAsBytes();
    final contentType = file.mimeType ?? _contentTypeFromName(file.name);
    await _runProfileAction(
      () => _apiClient.uploadProfileAvatar(
        fileName: file.name,
        bytes: bytes,
        contentType: contentType,
      ),
      'Фото профиля обновлено.',
    );
  }

  String _contentTypeFromName(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) {
      return 'image/png';
    }
    if (lower.endsWith('.webp')) {
      return 'image/webp';
    }
    return 'image/jpeg';
  }

  Future<List<MediaAsset>> _uploadFiles(
    List<XFile> files, {
    required String purpose,
  }) async {
    final assets = <MediaAsset>[];
    for (final file in files) {
      assets.add(
        await _apiClient.uploadMediaAsset(
          purpose: purpose,
          fileName: file.name,
          bytes: await file.readAsBytes(),
          contentType: file.mimeType ?? _contentTypeFromName(file.name),
        ),
      );
    }
    return assets;
  }

  Future<void> _changeEmail() async {
    final result = await showDialog<_ChangeEmailResult>(
      context: context,
      builder: (context) => const _ChangeEmailDialog(),
    );
    if (result == null) {
      return;
    }

    await _runVoidAction(
      () => _apiClient.changeAccountEmail(
        currentPassword: result.currentPassword,
        newEmail: result.newEmail,
      ),
      'Email обновлен.',
    );
  }

  Future<void> _changePassword() async {
    final result = await showDialog<_ChangePasswordResult>(
      context: context,
      builder: (context) => const _ChangePasswordDialog(),
    );
    if (result == null) {
      return;
    }

    await _runVoidAction(
      () => _apiClient.changeAccountPassword(
        currentPassword: result.currentPassword,
        newPassword: result.newPassword,
      ),
      'Пароль обновлен.',
    );
  }

  Future<void> _deleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => const _DeleteAccountDialog(),
    );
    if (confirmed != true) {
      return;
    }

    setState(() {
      _busy = true;
    });
    try {
      await _apiClient.deleteAccount();
      if (mounted) {
        widget.onLogout?.call();
      }
    } catch (error) {
      if (mounted) {
        _showMessage('$error');
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Future<void> _submitMasterApplication() async {
    final result = await showDialog<_MasterApplicationResult>(
      context: context,
      builder: (context) => const _MasterApplicationDialog(),
    );
    if (result == null) {
      return;
    }

    setState(() {
      _busy = true;
    });
    try {
      final assets = await _uploadFiles(
        result.files,
        purpose: 'profile_gallery',
      );
      await _apiClient.submitMasterApplication(
        description: result.description,
        portfolioUrl: result.portfolioUrl,
        portfolioAssetIds: assets.map((asset) => asset.id).toList(),
      );
      await _reload();
      if (mounted) {
        _showMessage('Заявка отправлена на рассмотрение.');
      }
    } catch (error) {
      if (mounted) {
        _showMessage('$error');
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Future<void> _openMasterApplicationStatus(ProfileData data) async {
    final status = data.masterApplicationStatus;
    if (status == null || status.isRejected) {
      return _submitMasterApplication();
    }

    await showDialog<void>(
      context: context,
      builder: (context) => _MasterApplicationStatusDialog(status: status),
    );
  }

  Future<void> _openMasterStudio() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _MasterStudioSheet(apiClient: _apiClient),
    );
    if (mounted) {
      await _reload();
    }
  }

  Future<void> _handleSetting(ProfileData data, ProfileMenuItem item) async {
    switch (item.id) {
      case 'edit_profile':
        return _editProfile(data);
      case 'avatar':
        return _uploadAvatar();
      case 'contacts':
        return _editContacts(data);
      case 'interests':
        return _editInterests(data);
      case 'change_email':
        return _changeEmail();
      case 'change_password':
        return _changePassword();
      case 'delete_account':
        return _deleteAccount();
      case 'become_master':
        return _submitMasterApplication();
      case 'master_application':
        return _openMasterApplicationStatus(data);
      case 'master_studio':
        return _openMasterStudio();
      default:
        return;
    }
  }

  bool _isSupportedSetting(ProfileMenuItem item) {
    return switch (item.id) {
      'edit_profile' ||
      'avatar' ||
      'contacts' ||
      'interests' ||
      'change_email' ||
      'change_password' ||
      'delete_account' ||
      'become_master' ||
      'master_application' ||
      'master_studio' => true,
      _ => false,
    };
  }

  Future<void> _openLink(BuildContext context, String url) async {
    final ok = await launchUrlString(url, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось открыть ссылку.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: FutureBuilder<ProfileData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _ProfileErrorState(
              details: '${snapshot.error}',
              onRetry: _reload,
            );
          }

          final data = snapshot.data!;
          final settings = data.settings
              .where(_isSupportedSetting)
              .toList(growable: false);
          final useTwoColumns = MediaQuery.sizeOf(context).width >= 760;
          final settingsCard = _SettingsCard(
            items: settings,
            onTap: (item) => _handleSetting(data, item),
          );
          final studioCard = _StudioCard(studio: data.studio);

          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                Row(
                  children: [
                    Text(
                      'Профиль',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    if (widget.onLogout != null)
                      TextButton(
                        onPressed: widget.onLogout,
                        child: const Text('Выйти'),
                      ),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: _reload,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _ProfileHeader(data: data),
                const SizedBox(height: 14),
                _SectionCard(
                  title: 'Интересы',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: data.interests.isEmpty
                            ? [
                                Text(
                                  'Интересы не выбраны',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ]
                            : data.interests
                                  .map((item) => _ProfileChip(label: item))
                                  .toList(growable: false),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : () => _editInterests(data),
                        icon: const Icon(Icons.tune_rounded, size: 18),
                        label: const Text('Изменить интересы'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _SectionCard(
                  title: 'Контакты для связи',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (data.contacts.isEmpty)
                        Text(
                          'Контакты не заполнены',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: data.contacts
                              .map(
                                (contact) => _ContactButton(
                                  contact: contact,
                                  onTap: contact.url.isEmpty
                                      ? null
                                      : () => _openLink(context, contact.url),
                                ),
                              )
                              .toList(growable: false),
                        ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : () => _editContacts(data),
                        icon: const Icon(Icons.edit_rounded, size: 18),
                        label: const Text('Изменить контакты'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (useTwoColumns)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 11, child: settingsCard),
                      const SizedBox(width: 12),
                      Expanded(flex: 9, child: studioCard),
                    ],
                  )
                else ...[
                  settingsCard,
                  const SizedBox(height: 14),
                  studioCard,
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.data});

  final ProfileData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasAvatar = data.avatarUrl.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasAvatar) ...[
            ClipOval(
              child: SizedBox(
                width: 72,
                height: 72,
                child: RemoteImage(imageUrl: data.avatarUrl),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.name.isEmpty ? 'Профиль' : data.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (data.age != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    _ageLabel(data.age!),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                if (data.tagline.isNotEmpty)
                  Text(
                    data.tagline,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                if (data.about.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    data.about,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _ProfileChip extends StatelessWidget {
  const _ProfileChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _ContactButton extends StatelessWidget {
  const _ContactButton({required this.contact, required this.onTap});

  final ProfileContact contact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final icon = switch (contact.icon) {
      'telegram' => Icons.send_rounded,
      'vk' => Icons.groups_rounded,
      _ => Icons.link_rounded,
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 6),
            Text(
              contact.label,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.items, required this.onTap});

  final List<ProfileMenuItem> items;
  final ValueChanged<ProfileMenuItem> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderRadius = BorderRadius.circular(22);

    return DecoratedBox(
      decoration: BoxDecoration(
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: borderRadius),
        child: items.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Настройки профиля недоступны',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            : Column(
                children: items
                    .map(
                      (item) => ListTile(
                        onTap: () => onTap(item),
                        title: Text(
                          item.title,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: item.subtitle.isEmpty
                            ? null
                            : Text(item.subtitle),
                        trailing: const Icon(Icons.chevron_right_rounded),
                      ),
                    )
                    .toList(growable: false),
              ),
      ),
    );
  }
}

class _StudioCard extends StatelessWidget {
  const _StudioCard({required this.studio});

  final ProfileStudio studio;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasTitle = studio.title.isNotEmpty;
    final hasSubtitle = studio.subtitle.isNotEmpty;
    final hasCta = studio.ctaLabel.isNotEmpty;
    final hasImages = studio.imageUrls.isNotEmpty;
    final previewImages = studio.imageUrls.take(2).toList(growable: false);
    final borderRadius = BorderRadius.circular(22);

    return DecoratedBox(
      decoration: BoxDecoration(
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: borderRadius),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasTitle)
                Text(
                  studio.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                )
              else
                Text(
                  'Мастерская не настроена',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              if (hasSubtitle) ...[
                const SizedBox(height: 4),
                Text(
                  studio.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              if (hasCta) ...[
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: null,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(34),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: Text(studio.ctaLabel),
                ),
              ],
              if (hasImages) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: 126,
                  child: Row(
                    children: [
                      for (final entry in previewImages.indexed) ...[
                        if (entry.$1 > 0) const SizedBox(width: 8),
                        Expanded(
                          child: _StudioImagePreview(
                            imageUrl: entry.$2,
                            extraCount: entry.$1 == previewImages.length - 1
                                ? studio.imageUrls.length - previewImages.length
                                : 0,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StudioImagePreview extends StatelessWidget {
  const _StudioImagePreview({required this.imageUrl, required this.extraCount});

  final String imageUrl;
  final int extraCount;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RemoteImage(imageUrl: imageUrl),
          if (extraCount > 0)
            DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.38),
              ),
              child: Center(
                child: Text(
                  '+$extraCount',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProfileEditResult {
  const _ProfileEditResult({
    required this.name,
    required this.age,
    required this.tagline,
    required this.about,
  });

  final String name;
  final int? age;
  final String tagline;
  final String about;
}

class _ProfileEditDialog extends StatefulWidget {
  const _ProfileEditDialog({required this.data});

  final ProfileData data;

  @override
  State<_ProfileEditDialog> createState() => _ProfileEditDialogState();
}

class _ProfileEditDialogState extends State<_ProfileEditDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _ageController;
  late final TextEditingController _taglineController;
  late final TextEditingController _aboutController;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.data.name);
    _ageController = TextEditingController(text: widget.data.age?.toString());
    _taglineController = TextEditingController(text: widget.data.tagline);
    _aboutController = TextEditingController(text: widget.data.about);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _taglineController.dispose();
    _aboutController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    final ageText = _ageController.text.trim();
    final age = ageText.isEmpty ? null : int.tryParse(ageText);
    if (name.isEmpty) {
      setState(() {
        _error = 'Укажите имя.';
      });
      return;
    }
    if (ageText.isNotEmpty && (age == null || age < 14 || age > 120)) {
      setState(() {
        _error = 'Возраст должен быть от 14 до 120 лет.';
      });
      return;
    }

    Navigator.of(context).pop(
      _ProfileEditResult(
        name: name,
        age: age,
        tagline: _taglineController.text.trim(),
        about: _aboutController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Настройки аккаунта'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Имя'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Возраст'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _taglineController,
              decoration: const InputDecoration(labelText: 'Короткий статус'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _aboutController,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'О себе'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Сохранить')),
      ],
    );
  }
}

class _ContactsEditDialog extends StatefulWidget {
  const _ContactsEditDialog({required this.contacts});

  final List<ProfileContact> contacts;

  @override
  State<_ContactsEditDialog> createState() => _ContactsEditDialogState();
}

class _ContactsEditDialogState extends State<_ContactsEditDialog> {
  static const _types = [
    ('telegram', 'Telegram'),
    ('vk', 'VK'),
    ('whatsapp', 'WhatsApp'),
    ('phone', 'Телефон'),
    ('website', 'Сайт'),
  ];

  late final Map<String, TextEditingController> _controllers;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final item in _types) item.$1: TextEditingController(),
    };
    for (final contact in widget.contacts) {
      _controllers[contact.type]?.text = contact.value;
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Контакты для связи'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final type in _types) ...[
                TextField(
                  controller: _controllers[type.$1],
                  decoration: InputDecoration(labelText: type.$2),
                ),
                const SizedBox(height: 12),
              ],
              if (_error != null)
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: () {
            final contacts = _controllers.entries
                .where((entry) => entry.value.text.trim().isNotEmpty)
                .map(
                  (entry) => ProfileContactInput(
                    type: entry.key,
                    value: entry.value.text.trim(),
                  ),
                )
                .toList(growable: false);
            if (contacts.isEmpty) {
              setState(() {
                _error = 'Укажите хотя бы один контакт.';
              });
              return;
            }
            Navigator.of(context).pop(contacts);
          },
          child: const Text('Сохранить'),
        ),
      ],
    );
  }
}

class _InterestsEditDialog extends StatefulWidget {
  const _InterestsEditDialog({
    required this.interests,
    required this.selectedNames,
  });

  final List<InterestItem> interests;
  final Set<String> selectedNames;

  @override
  State<_InterestsEditDialog> createState() => _InterestsEditDialogState();
}

class _InterestsEditDialogState extends State<_InterestsEditDialog> {
  late final Set<String> _selectedIds;

  @override
  void initState() {
    super.initState();
    _selectedIds = widget.interests
        .where((interest) => widget.selectedNames.contains(interest.name))
        .map((interest) => interest.id)
        .toSet();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Интересы'),
      content: SizedBox(
        width: 420,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: widget.interests
              .map((interest) {
                final selected = _selectedIds.contains(interest.id);
                return FilterChip(
                  label: Text(interest.name),
                  selected: selected,
                  onSelected: (value) {
                    setState(() {
                      if (value) {
                        _selectedIds.add(interest.id);
                      } else {
                        _selectedIds.remove(interest.id);
                      }
                    });
                  },
                );
              })
              .toList(growable: false),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: _selectedIds.isEmpty
              ? null
              : () => Navigator.of(context).pop(_selectedIds.toList()),
          child: const Text('Сохранить'),
        ),
      ],
    );
  }
}

class _ChangeEmailResult {
  const _ChangeEmailResult({
    required this.currentPassword,
    required this.newEmail,
  });

  final String currentPassword;
  final String newEmail;
}

class _ChangeEmailDialog extends StatefulWidget {
  const _ChangeEmailDialog();

  @override
  State<_ChangeEmailDialog> createState() => _ChangeEmailDialogState();
}

class _ChangeEmailDialogState extends State<_ChangeEmailDialog> {
  final _passwordController = TextEditingController();
  final _emailController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _passwordController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    final password = _passwordController.text;
    final email = _emailController.text.trim();
    if (password.isEmpty || email.isEmpty || !email.contains('@')) {
      setState(() {
        _error = 'Укажите текущий пароль и новый email.';
      });
      return;
    }
    Navigator.of(
      context,
    ).pop(_ChangeEmailResult(currentPassword: password, newEmail: email));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Сменить email'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Новый email'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Текущий пароль'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Сохранить')),
      ],
    );
  }
}

class _ChangePasswordResult {
  const _ChangePasswordResult({
    required this.currentPassword,
    required this.newPassword,
  });

  final String currentPassword;
  final String newPassword;
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _repeatController = TextEditingController();
  bool _obscureNewPassword = true;
  bool _obscureRepeatPassword = true;
  String? _error;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _repeatController.dispose();
    super.dispose();
  }

  void _submit() {
    final current = _currentController.text;
    final password = _newController.text;
    if (current.isEmpty || password.length < 8) {
      setState(() {
        _error = 'Новый пароль должен содержать не менее 8 символов.';
      });
      return;
    }
    if (password != _repeatController.text) {
      setState(() {
        _error = 'Пароли не совпадают.';
      });
      return;
    }
    Navigator.of(context).pop(
      _ChangePasswordResult(currentPassword: current, newPassword: password),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Сменить пароль'),
      content: SizedBox(
        width: 420,
        child: AutofillGroup(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _currentController,
                obscureText: true,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.next,
                enableSuggestions: true,
                autocorrect: false,
                decoration: const InputDecoration(labelText: 'Текущий пароль'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _newController,
                obscureText: _obscureNewPassword,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.next,
                enableSuggestions: true,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: 'Новый пароль',
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _obscureNewPassword = !_obscureNewPassword;
                      });
                    },
                    tooltip: _obscureNewPassword
                        ? 'Показать пароль'
                        : 'Скрыть пароль',
                    icon: Icon(
                      _obscureNewPassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _repeatController,
                obscureText: _obscureRepeatPassword,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.done,
                enableSuggestions: true,
                autocorrect: false,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'Повторите пароль',
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _obscureRepeatPassword = !_obscureRepeatPassword;
                      });
                    },
                    tooltip: _obscureRepeatPassword
                        ? 'Показать пароль'
                        : 'Скрыть пароль',
                    icon: Icon(
                      _obscureRepeatPassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Сохранить')),
      ],
    );
  }
}

class _DeleteAccountDialog extends StatelessWidget {
  const _DeleteAccountDialog();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Удалить аккаунт'),
      content: const Text(
        'Профиль будет удален, текущая сессия завершится. Это действие нельзя отменить.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
          child: const Text('Удалить'),
        ),
      ],
    );
  }
}

class _MasterApplicationResult {
  const _MasterApplicationResult({
    required this.description,
    required this.portfolioUrl,
    required this.files,
  });

  final String description;
  final String portfolioUrl;
  final List<XFile> files;
}

class _MasterApplicationDialog extends StatefulWidget {
  const _MasterApplicationDialog();

  @override
  State<_MasterApplicationDialog> createState() =>
      _MasterApplicationDialogState();
}

class _MasterApplicationDialogState extends State<_MasterApplicationDialog> {
  final _descriptionController = TextEditingController();
  final _portfolioUrlController = TextEditingController();
  List<XFile> _files = const [];
  String? _error;

  @override
  void dispose() {
    _descriptionController.dispose();
    _portfolioUrlController.dispose();
    super.dispose();
  }

  Future<void> _pickFiles() async {
    final files = await openFiles(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'Images',
          extensions: ['jpg', 'jpeg', 'png', 'webp'],
          mimeTypes: ['image/jpeg', 'image/png', 'image/webp'],
        ),
      ],
    );
    if (files.isNotEmpty) {
      setState(() {
        _files = files;
      });
    }
  }

  void _submit() {
    final description = _descriptionController.text.trim();
    if (description.isEmpty) {
      setState(() {
        _error = 'Опишите себя как мастера.';
      });
      return;
    }
    Navigator.of(context).pop(
      _MasterApplicationResult(
        description: description,
        portfolioUrl: _portfolioUrlController.text.trim(),
        files: _files,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Заявка мастера'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _descriptionController,
                minLines: 4,
                maxLines: 7,
                decoration: const InputDecoration(
                  labelText: 'Описание мастерской и опыта',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _portfolioUrlController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Ссылка на портфолио',
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickFiles,
                icon: const Icon(Icons.add_photo_alternate_rounded),
                label: Text(
                  _files.isEmpty
                      ? 'Добавить файлы портфолио'
                      : 'Файлов: ${_files.length}',
                ),
              ),
              if (_files.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  _files.map((file) => file.name).join(', '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Отправить')),
      ],
    );
  }
}

class _MasterApplicationStatusDialog extends StatelessWidget {
  const _MasterApplicationStatusDialog({required this.status});

  final MasterApplicationStatus status;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Заявка мастера'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(status.label),
          if (status.rejectionReason?.isNotEmpty == true) ...[
            const SizedBox(height: 10),
            Text(status.rejectionReason!),
          ],
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Закрыть'),
        ),
      ],
    );
  }
}

class _MasterStudioSheet extends StatefulWidget {
  const _MasterStudioSheet({required this.apiClient});

  final ArtConnectApiClient apiClient;

  @override
  State<_MasterStudioSheet> createState() => _MasterStudioSheetState();
}

class _MasterStudioSheetState extends State<_MasterStudioSheet> {
  late Future<List<MasterEvent>> _future;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _future = widget.apiClient.fetchMasterEvents();
  }

  Future<void> _reload() async {
    final next = widget.apiClient.fetchMasterEvents();
    setState(() {
      _future = next;
    });
    await next;
  }

  Future<void> _createEvent() async {
    late final List<CityItem> cities;
    late final List<InterestItem> interests;
    try {
      final data = await Future.wait<Object>([
        widget.apiClient.fetchCities(),
        widget.apiClient.fetchInterests(),
      ]);
      cities = data[0] as List<CityItem>;
      interests = data[1] as List<InterestItem>;
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$error')));
      }
      return;
    }
    if (!mounted) {
      return;
    }

    final result = await showDialog<_MasterEventDialogResult>(
      context: context,
      builder: (context) =>
          _MasterEventDialog(cities: cities, interests: interests),
    );
    if (result == null) {
      return;
    }

    setState(() {
      _busy = true;
    });
    try {
      final assets = <MediaAsset>[];
      for (final file in result.files) {
        assets.add(
          await widget.apiClient.uploadMediaAsset(
            purpose: 'event_image',
            fileName: file.name,
            bytes: await file.readAsBytes(),
            contentType: file.mimeType ?? _contentTypeFromName(file.name),
          ),
        );
      }
      await widget.apiClient.createMasterEvent(
        MasterEventDraft(
          title: result.title,
          description: result.description,
          startAt: result.startAt,
          address: result.address,
          cityId: result.cityId,
          categorySlug: result.categorySlug,
          tagIds: result.tagIds,
          imageAssetIds: assets.map((asset) => asset.id).toList(),
          ticketUrl: result.ticketUrl,
          priceType: result.priceType,
          priceAmount: result.priceAmount,
          isPushkinCard: result.isPushkinCard,
          isOnline: result.isOnline,
        ),
      );
      await _reload();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Мероприятие отправлено на модерацию.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$error')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  String _contentTypeFromName(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) {
      return 'image/png';
    }
    if (lower.endsWith('.webp')) {
      return 'image/webp';
    }
    return 'image/jpeg';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 14,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.78,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Мастерская',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: _busy ? null : _reload,
                  icon: const Icon(Icons.refresh_rounded),
                ),
                FilledButton.icon(
                  onPressed: _busy ? null : _createEvent,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Создать'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: FutureBuilder<List<MasterEvent>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return _ProfileErrorState(
                      details: '${snapshot.error}',
                      onRetry: _reload,
                    );
                  }
                  final events = snapshot.data ?? const [];
                  if (events.isEmpty) {
                    return const Center(
                      child: Text('Созданных мероприятий пока нет.'),
                    );
                  }
                  return ListView.separated(
                    itemBuilder: (context, index) {
                      return _MasterEventTile(event: events[index]);
                    },
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemCount: events.length,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MasterEventTile extends StatelessWidget {
  const _MasterEventTile({required this.event});

  final MasterEvent event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final imageUrl = event.imageUrls.isEmpty ? '' : event.imageUrls.first;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 72,
              height: 72,
              child: RemoteImage(imageUrl: imageUrl),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatMasterEventDate(event.startAt),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                _ProfileChip(label: event.statusLabel),
                if (event.rejectionReason?.isNotEmpty == true) ...[
                  const SizedBox(height: 6),
                  Text(event.rejectionReason!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MasterEventDialogResult {
  const _MasterEventDialogResult({
    required this.title,
    required this.description,
    required this.startAt,
    required this.address,
    required this.cityId,
    required this.categorySlug,
    required this.tagIds,
    required this.files,
    required this.ticketUrl,
    required this.priceType,
    required this.priceAmount,
    required this.isPushkinCard,
    required this.isOnline,
  });

  final String title;
  final String description;
  final DateTime startAt;
  final String address;
  final String cityId;
  final String categorySlug;
  final List<String> tagIds;
  final List<XFile> files;
  final String ticketUrl;
  final String priceType;
  final int? priceAmount;
  final bool isPushkinCard;
  final bool isOnline;
}

class _MasterEventDialog extends StatefulWidget {
  const _MasterEventDialog({required this.cities, required this.interests});

  final List<CityItem> cities;
  final List<InterestItem> interests;

  @override
  State<_MasterEventDialog> createState() => _MasterEventDialogState();
}

class _MasterEventDialogState extends State<_MasterEventDialog> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _ticketUrlController = TextEditingController();
  final _priceController = TextEditingController();
  late DateTime _date;
  late TimeOfDay _time;
  late String _cityId;
  String _categorySlug = 'workshop';
  String _priceType = 'free';
  bool _isPushkinCard = false;
  bool _isOnline = false;
  final Set<String> _tagIds = {};
  List<XFile> _files = const [];
  String? _error;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now().add(const Duration(days: 7));
    _date = DateTime(now.year, now.month, now.day);
    _time = TimeOfDay(hour: now.hour, minute: 0);
    _cityId = widget.cities.isEmpty ? '' : widget.cities.first.id;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _ticketUrlController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) {
      setState(() {
        _time = picked;
      });
    }
  }

  Future<void> _pickFiles() async {
    final files = await openFiles(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'Images',
          extensions: ['jpg', 'jpeg', 'png', 'webp'],
          mimeTypes: ['image/jpeg', 'image/png', 'image/webp'],
        ),
      ],
    );
    if (files.isNotEmpty) {
      setState(() {
        _files = files;
      });
    }
  }

  void _submit() {
    final title = _titleController.text.trim();
    final address = _addressController.text.trim();
    final priceAmount = _priceType == 'paid'
        ? int.tryParse(_priceController.text.trim())
        : null;

    if (title.isEmpty) {
      setState(() {
        _error = 'Укажите название мероприятия.';
      });
      return;
    }
    if (address.isEmpty) {
      setState(() {
        _error = 'Укажите место проведения.';
      });
      return;
    }
    if (_files.isEmpty) {
      setState(() {
        _error = 'Добавьте хотя бы одно фото.';
      });
      return;
    }
    if (_priceType == 'paid' && (priceAmount == null || priceAmount <= 0)) {
      setState(() {
        _error = 'Укажите стоимость билета.';
      });
      return;
    }

    Navigator.of(context).pop(
      _MasterEventDialogResult(
        title: title,
        description: _descriptionController.text.trim(),
        startAt: DateTime(
          _date.year,
          _date.month,
          _date.day,
          _time.hour,
          _time.minute,
        ),
        address: address,
        cityId: _cityId,
        categorySlug: _categorySlug,
        tagIds: _tagIds.toList(growable: false),
        files: _files,
        ticketUrl: _ticketUrlController.text.trim(),
        priceType: _priceType,
        priceAmount: priceAmount,
        isPushkinCard: _isPushkinCard,
        isOnline: _isOnline,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat('d MMMM yyyy', 'ru').format(_date);
    final timeLabel =
        '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';

    return AlertDialog(
      title: const Text('Новое мероприятие'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Название'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descriptionController,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(labelText: 'Описание'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_month_rounded),
                      label: Text(dateLabel),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickTime,
                      icon: const Icon(Icons.schedule_rounded),
                      label: Text(timeLabel),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'Место'),
              ),
              const SizedBox(height: 12),
              if (widget.cities.isNotEmpty)
                DropdownButtonFormField<String>(
                  initialValue: _cityId,
                  decoration: const InputDecoration(labelText: 'Город'),
                  items: widget.cities
                      .map(
                        (city) => DropdownMenuItem(
                          value: city.id,
                          child: Text(city.name),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _cityId = value;
                      });
                    }
                  },
                ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _categorySlug,
                decoration: const InputDecoration(labelText: 'Категория'),
                items: const [
                  DropdownMenuItem(
                    value: 'workshop',
                    child: Text('Мастер-класс'),
                  ),
                  DropdownMenuItem(value: 'festival', child: Text('Фестиваль')),
                  DropdownMenuItem(value: 'lecture', child: Text('Лекция')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _categorySlug = value;
                    });
                  }
                },
              ),
              if (widget.interests.isNotEmpty) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.interests
                        .map((interest) {
                          final selected = _tagIds.contains(interest.id);
                          return FilterChip(
                            label: Text(interest.name),
                            selected: selected,
                            onSelected: (value) {
                              setState(() {
                                if (value) {
                                  _tagIds.add(interest.id);
                                } else {
                                  _tagIds.remove(interest.id);
                                }
                              });
                            },
                          );
                        })
                        .toList(growable: false),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickFiles,
                icon: const Icon(Icons.add_photo_alternate_rounded),
                label: Text(
                  _files.isEmpty ? 'Добавить фото' : 'Фото: ${_files.length}',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _ticketUrlController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(labelText: 'Ссылка на билет'),
              ),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'free', label: Text('Бесплатно')),
                  ButtonSegment(value: 'paid', label: Text('Платно')),
                ],
                selected: {_priceType},
                onSelectionChanged: (value) {
                  setState(() {
                    _priceType = value.first;
                  });
                },
              ),
              if (_priceType == 'paid') ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Цена от, ₽'),
                ),
              ],
              const SizedBox(height: 8),
              SwitchListTile.adaptive(
                value: _isPushkinCard,
                onChanged: (value) {
                  setState(() {
                    _isPushkinCard = value;
                  });
                },
                title: const Text('Пушкинская карта'),
              ),
              SwitchListTile.adaptive(
                value: _isOnline,
                onChanged: (value) {
                  setState(() {
                    _isOnline = value;
                  });
                },
                title: const Text('Онлайн-событие'),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Создать')),
      ],
    );
  }
}

class _ProfileErrorState extends StatelessWidget {
  const _ProfileErrorState({required this.details, required this.onRetry});

  final String details;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Не удалось загрузить профиль',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Text(details, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Повторить')),
          ],
        ),
      ),
    );
  }
}

String _ageLabel(int age) {
  final mod10 = age % 10;
  final mod100 = age % 100;
  if (mod10 == 1 && mod100 != 11) {
    return '$age год';
  }
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return '$age года';
  }
  return '$age лет';
}

String _formatMasterEventDate(String value) {
  final parsed = DateTime.tryParse(value);
  if (parsed == null) {
    return value;
  }
  return DateFormat('d MMMM, HH:mm', 'ru').format(parsed.toLocal());
}
