import 'package:flutter/material.dart';
import 'package:rc_comic_app/core/theme/app_colors.dart';
import 'package:rc_comic_app/data/dummy_data.dart';
import 'package:rc_comic_app/models/comment_model.dart';
import 'package:rc_comic_app/screens/login_screen.dart';
import 'package:rc_comic_app/widgets/image_placeholder.dart';

/// User profile, reading preferences, and session controls screen.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const List<String> _readingModes = [
    'Vertical Webtoon',
    'Paged Horizontal',
    'Auto-Scroll',
  ];

  bool _notificationsEnabled = true;
  String _readingMode = 'Vertical Webtoon';
  bool _cacheCleared = false;

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(color: AppColors.textPrimary),
          ),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _openReadingModePicker() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: AppColors.border),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Reading Mode',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                ..._readingModes.map((mode) {
                  final isSelected = mode == _readingMode;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.14)
                          : AppColors.background,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        dense: true,
                        onTap: () {
                          setState(() => _readingMode = mode);
                          Navigator.of(sheetContext).pop();
                        },
                        title: Text(
                          mode,
                          style: TextStyle(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        trailing: isSelected
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.primary,
                                size: 20,
                              )
                            : null,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleClearCache() {
    if (_cacheCleared) {
      _showFeedback('Image cache is already empty');
      return;
    }
    setState(() => _cacheCleared = true);
    _showFeedback('Cleared 24.6 MB of cached comic panels');
  }

  void _openApiEndpointDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.border),
          ),
          title: const Text(
            'API Endpoint Info',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _InfoRow(label: 'Environment', value: 'Prototype (DummyData)'),
              SizedBox(height: 10),
              _InfoRow(
                label: 'Base URL',
                value: 'https://api.rc-comics.example/v1',
              ),
              SizedBox(height: 10),
              _InfoRow(label: 'App Version', value: '1.0.0+1'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _openLoginScreen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    );
  }

  void _handleLogOut() {
    DummyData.logoutUser();
    _showFeedback('Signed out');
  }

  String _comicTitleFor(String comicId) {
    return DummyData.getComicById(comicId)?.title ?? 'Unknown Series';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Profile',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 16),
              ValueListenableBuilder<bool>(
                valueListenable: DummyData.isLoggedIn,
                builder: (context, isLoggedIn, _) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border, width: 1),
                        ),
                        child: Column(
                          children: [
                            if (isLoggedIn)
                              ValueListenableBuilder<String>(
                                valueListenable:
                                    DummyData.currentUsernameNotifier,
                                builder: (context, username, _) {
                                  return ValueListenableBuilder<String>(
                                    valueListenable:
                                        DummyData.currentUserEmailNotifier,
                                    builder: (context, email, _) {
                                      return Row(
                                        children: [
                                          const ImagePlaceholder(
                                            imagePath: null,
                                            width: 72,
                                            height: 72,
                                            borderRadius: 36,
                                            backgroundColor: Color(0xFF1C1B1B),
                                            borderColor: AppColors.primary,
                                            placeholderIcon:
                                                Icons.person_rounded,
                                            iconSize: 34,
                                            iconColor: AppColors.textPrimary,
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  username,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color:
                                                        AppColors.textPrimary,
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.w800,
                                                    letterSpacing: -0.3,
                                                  ),
                                                ),
                                                const SizedBox(height: 3),
                                                Text(
                                                  email,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color:
                                                        AppColors.textSecondary,
                                                    fontSize: 13.5,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                },
                              )
                            else
                              Column(
                                children: [
                                  const Row(
                                    children: [
                                      ImagePlaceholder(
                                        imagePath: null,
                                        width: 72,
                                        height: 72,
                                        borderRadius: 36,
                                        backgroundColor: Color(0xFF1C1B1B),
                                        borderColor: AppColors.border,
                                        placeholderIcon:
                                            Icons.person_outline_rounded,
                                        iconSize: 34,
                                        iconColor: AppColors.textSecondary,
                                      ),
                                      SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Guest Reader',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: AppColors.textPrimary,
                                                fontSize: 20,
                                                fontWeight: FontWeight.w800,
                                                letterSpacing: -0.3,
                                              ),
                                            ),
                                            SizedBox(height: 3),
                                            Text(
                                              'Sign in to sync your bookmarks and reading history',
                                              style: TextStyle(
                                                color: AppColors.textSecondary,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 44,
                                    child: ElevatedButton.icon(
                                      onPressed: _openLoginScreen,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primary,
                                        foregroundColor: AppColors.background,
                                        elevation: 0,
                                        shape: const StadiumBorder(),
                                        textStyle: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.login_rounded,
                                        size: 18,
                                      ),
                                      label: const Text('Sign In / Register'),
                                    ),
                                  ),
                                ],
                              ),
                            const SizedBox(height: 18),
                            const Divider(color: AppColors.border, height: 1),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                ValueListenableBuilder<List<String>>(
                                  valueListenable: DummyData.readComicIds,
                                  builder: (context, readComicIds, _) {
                                    return _StatCell(
                                      value: '${readComicIds.length}',
                                      label: 'Read',
                                    );
                                  },
                                ),
                                Container(
                                  width: 1,
                                  height: 32,
                                  color: AppColors.border,
                                ),
                                ValueListenableBuilder<Set<String>>(
                                  valueListenable: DummyData.bookmarkedIds,
                                  builder: (context, bookmarkedIds, _) {
                                    return _StatCell(
                                      value: '${bookmarkedIds.length}',
                                      label: 'Bookmarks',
                                    );
                                  },
                                ),
                                Container(
                                  width: 1,
                                  height: 32,
                                  color: AppColors.border,
                                ),
                                ValueListenableBuilder<List<CommentModel>>(
                                  valueListenable: DummyData.userComments,
                                  builder: (context, userComments, _) {
                                    return _StatCell(
                                      value: '${userComments.length}',
                                      label: 'Comments',
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (isLoggedIn)
                        ValueListenableBuilder<List<String>>(
                          valueListenable: DummyData.readComicIds,
                          builder: (context, readComicIds, _) {
                            if (readComicIds.isEmpty) {
                              return const SizedBox.shrink();
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 22),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Reading History',
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                    Text(
                                      '${readComicIds.length} series',
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                ...readComicIds.take(3).map((comicId) {
                                  final lastEpId =
                                      DummyData.lastReadEpisodeByComic[comicId];
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: AppColors.surface,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: AppColors.border,
                                          width: 1,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.history_rounded,
                                            size: 18,
                                            color: AppColors.primary,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              _comicTitleFor(comicId),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: AppColors.textPrimary,
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          if (lastEpId != null)
                                            Text(
                                              lastEpId,
                                              style: const TextStyle(
                                                color: AppColors.textSecondary,
                                                fontSize: 12,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            );
                          },
                        ),
                    ],
                  );
                },
              ),
              ValueListenableBuilder<List<CommentModel>>(
                valueListenable: DummyData.userComments,
                builder: (context, userComments, _) {
                  if (userComments.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'My Recent Comments',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                          Text(
                            '${userComments.length} posted',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...userComments
                          .take(3)
                          .map(
                            (comment) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.border,
                                    width: 1,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _comicTitleFor(comment.comicId),
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      comment.content,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 13.5,
                                        height: 1.35,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 22),
              const Text(
                'Preferences & Account',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 10),
              _SettingsTile(
                icon: Icons.notifications_none_rounded,
                title: 'Notifications',
                subtitle: _notificationsEnabled
                    ? 'New episode alerts enabled'
                    : 'Alerts muted',
                trailing: Switch(
                  value: _notificationsEnabled,
                  onChanged: (value) {
                    setState(() => _notificationsEnabled = value);
                  },
                  activeThumbColor: AppColors.background,
                  activeTrackColor: AppColors.primary,
                  inactiveThumbColor: AppColors.textSecondary,
                  inactiveTrackColor: AppColors.placeholderFill,
                ),
                onTap: () {
                  setState(
                    () => _notificationsEnabled = !_notificationsEnabled,
                  );
                },
              ),
              const SizedBox(height: 10),
              _SettingsTile(
                icon: Icons.auto_stories_outlined,
                title: 'Reading Mode',
                subtitle: _readingMode,
                onTap: _openReadingModePicker,
              ),
              const SizedBox(height: 10),
              _SettingsTile(
                icon: Icons.cleaning_services_outlined,
                title: 'Clear Cache',
                subtitle: _cacheCleared
                    ? '0 MB cached'
                    : '24.6 MB panel cache stored',
                onTap: _handleClearCache,
              ),
              const SizedBox(height: 10),
              _SettingsTile(
                icon: Icons.dns_outlined,
                title: 'API Endpoint Info',
                subtitle: 'Prototype • DummyData',
                onTap: _openApiEndpointDialog,
              ),
              ValueListenableBuilder<bool>(
                valueListenable: DummyData.isLoggedIn,
                builder: (context, isLoggedIn, _) {
                  if (!isLoggedIn) {
                    return const SizedBox.shrink();
                  }
                  return Column(
                    children: [
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: _handleLogOut,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                            shape: const StadiumBorder(),
                            textStyle: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          icon: const Icon(Icons.logout_rounded, size: 19),
                          label: const Text('Log Out'),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              trailing ??
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                    size: 22,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
