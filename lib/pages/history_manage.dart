import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/history_provider.dart';
import '../models/site.dart';
import '../models/movie.dart';
import '../widgets/zen_ui.dart';
import '../widgets/edit_dialog.dart';
import '../widgets/cover_image.dart';
import 'video_detail.dart';

class HistoryManagePage extends ConsumerWidget {
  const HistoryManagePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isPC = screenWidth > 800;
    final horizontalPadding = isPC ? 48.0 : 24.0;
    final historyAsync = ref.watch(historyProvider);

    return ZenScaffold(
      body: CustomScrollView(
        slivers: [
          ZenSliverAppBar(
            title: '观看历史',
            subtitle: '管理您的播放记录',
            actions: [
              historyAsync.maybeWhen(
                data: (history) => history.isNotEmpty
                    ? IconButton(
                        icon: const Icon(LucideIcons.trash2, size: 20),
                        onPressed: () => _showClearConfirm(context, ref),
                      )
                    : const SizedBox.shrink(),
                orElse: () => const SizedBox.shrink(),
              ),
            ],
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(horizontalPadding, 16, horizontalPadding, 32),
            sliver: historyAsync.maybeWhen(
              data: (history) {
                if (history.isEmpty) {
                  return SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.history,
                            size: 64,
                            color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '暂无观看记录',
                            style: TextStyle(
                              fontSize: 16,
                              color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final record = history[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _HistoryRecordCard(record: record),
                      );
                    },
                    childCount: history.length,
                  ),
                );
              },
              loading: () => const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, __) => SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(LucideIcons.alertCircle, size: 48, color: Colors.redAccent),
                      const SizedBox(height: 16),
                      Text('加载失败', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
                    ],
                  ),
                ),
              ),
              orElse: () => const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showClearConfirm(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => EditDialog(
        title: const Text('清空历史记录'),
        content: const Text('确定要清空所有观看记录吗？此操作不可恢复。'),
        actions: [
          ZenButton(
            isSecondary: true,
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ZenButton(
            backgroundColor: Colors.redAccent,
            onPressed: () {
              ref.read(historyProvider.notifier).clearHistory();
              Navigator.pop(context);
            },
            child: const Text('清空'),
          ),
        ],
      ),
    );
  }
}

class _HistoryRecordCard extends ConsumerStatefulWidget {
  final PlayRecord record;
  const _HistoryRecordCard({required this.record});

  @override
  ConsumerState<_HistoryRecordCard> createState() => _HistoryRecordCardState();
}

class _HistoryRecordCardState extends ConsumerState<_HistoryRecordCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final record = widget.record;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final progress = record.totalTime > 0 ? record.playTime / record.totalTime : 0.0;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Stack(
          children: [
            GestureDetector(
              onTap: () {
                final subject = DoubanSubject(
                  id: record.doubanId ?? '',
                  title: record.searchTitle,
                  rate: '0.0',
                  cover: record.cover,
                  year: record.year,
                );
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => VideoDetailPage(subject: subject),
                ));
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // 左侧封面
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 80,
                        height: 120,
                        child: CoverImage(
                          imageUrl: record.cover.isEmpty ? '' : record.cover,
                          fit: BoxFit.cover,
                          placeholder: Container(
                            color: Colors.grey[300],
                            child: const Center(child: Icon(Icons.movie, size: 32, color: Colors.grey)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // 右侧信息
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            record.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '观看至第 ${record.index + 1} 集 · ${_formatDuration(record.playTime)} / ${_formatDuration(record.totalTime)}',
                            style: TextStyle(
                              fontSize: 13,
                              color: theme.colorScheme.secondary.withValues(alpha: 0.7),
                            ),
                          ),
                          const SizedBox(height: 12),
                          // 进度条
                          Container(
                            height: 4,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: progress.clamp(0.01, 1.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${(progress * 100).toInt()}% 已观看',
                            style: TextStyle(
                              fontSize: 11,
                              color: theme.colorScheme.primary.withValues(alpha: 0.7),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // 删除按钮
            if (_isHovered)
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () {
                    ref.read(historyProvider.notifier).removeRecord(record.searchTitle);
                  },
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        LucideIcons.x,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    if (seconds <= 0) return '--:--';
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;
    
    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
    return '$minutes:${secs.toString().padLeft(2, '0')}';
  }
}
