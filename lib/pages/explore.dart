import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../widgets/zen_ui.dart';
import '../widgets/douban_selector.dart';
import '../models/movie.dart';
import '../presentation/providers/douban_providers.dart';
import 'video_detail.dart';

class ExplorePage extends ConsumerStatefulWidget {
  final String title;
  final String type;

  const ExplorePage({super.key, required this.title, required this.type});

  @override
  ConsumerState<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends ConsumerState<ExplorePage> {
  late String primarySelection;
  late String secondarySelection;
  Map<String, String> multiLevelFilters = {};

  bool isLoadingMore = false;
  bool hasMore = true;
  int currentPage = 0;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _initDefaults();
    _scrollController.addListener(_onScroll);
  }

  void _initDefaults() {
    // 根据类型设置默认选择
    if (widget.type == 'movie') {
      primarySelection = '热门';
      secondarySelection = '全部';
    } else if (widget.type == 'tv') {
      primarySelection = '最近热门';
      secondarySelection = 'tv';
    } else if (widget.type == 'show') {
      primarySelection = '最近热门';
      secondarySelection = 'show';
    } else if (widget.type == 'anime') {
      // 动漫默认为"全部"，启用多级筛选
      primarySelection = '全部';
      secondarySelection = '';
    } else {
      primarySelection = '热门';
      secondarySelection = '全部';
    }
  }

  @override
  void didUpdateWidget(ExplorePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 当 type 变化时，重新初始化
    if (oldWidget.type != widget.type) {
      _initDefaults();
      // 重置分页状态
      setState(() {
        currentPage = 0;
        hasMore = true;
        isLoadingMore = false;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 500) {
      if (!isLoadingMore && hasMore) {
        _loadMoreData();
      }
    }
  }

  Future<void> _loadMoreData() async {
    if (isLoadingMore || !hasMore) return;

    setState(() {
      isLoadingMore = true;
    });

    // 注意：加载更多功能需要额外的 API 支持
    // 当前简化处理，标记为没有更多数据
    if (mounted) {
      setState(() {
        isLoadingMore = false;
        hasMore = false;
      });
    }
  }

  void _handleMovieTap(BuildContext context, DoubanSubject movie) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => VideoDetailPage(subject: movie),
    ));
  }

  /// 构建当前的 ExploreListKey
  ExploreListKey _buildCurrentKey() {
    return ExploreListKey(
      type: widget.type,
      primarySelection: primarySelection,
      secondarySelection: secondarySelection,
      multiLevelFilters: multiLevelFilters,
    );
  }

  @override
  Widget build(BuildContext context) {
    const gridSpacing = 16.0;
    const posterAspectRatio = 0.53;

    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth > 800 ? 48.0 : 24.0;
    final availableWidth = screenWidth - 2 * horizontalPadding;
    final isPC = screenWidth > 800;

    // 根据屏幕宽度决定列数
    final crossAxisCount = availableWidth > 600
        ? 4  // 平板/大屏手机
        : availableWidth > 400
            ? 3  // 普通手机横屏/大屏手机
            : 2; // 小屏手机

    // 使用 Riverpod Provider 获取数据（带缓存和状态保持）
    final currentKey = _buildCurrentKey();
    final moviesAsync = ref.watch(exploreListProvider(currentKey));

    return ZenScaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          ZenSliverAppBar(
            title: widget.title,
            subtitle: '来自豆瓣的精选内容',
            actions: [
              if (!isPC) ...[
                IconButton(
                  onPressed: () => context.push('/search'),
                  icon: const Icon(LucideIcons.search, size: 20),
                ),
                IconButton(
                  onPressed: () => context.push('/settings'),
                  icon: const Icon(LucideIcons.settings, size: 20),
                ),
              ],
            ],
          ),

          // 筛选器
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(horizontalPadding, 4, horizontalPadding, 16),
              child: DoubanSelector(
                type: widget.type,
                primarySelection: primarySelection,
                secondarySelection: secondarySelection,
                onPrimaryChange: (value) {
                  setState(() {
                    primarySelection = value;
                    multiLevelFilters = {};
                    // 重置二级选择
                    if (widget.type == 'movie') {
                      secondarySelection = '全部';
                    } else if (widget.type == 'tv') {
                      secondarySelection = 'tv';
                    } else if (widget.type == 'show') {
                      secondarySelection = 'show';
                    } else if (widget.type == 'anime') {
                      secondarySelection = '';
                    }
                  });
                },
                onSecondaryChange: (value) {
                  setState(() {
                    secondarySelection = value;
                  });
                },
                onMultiLevelChange: (values) {
                  setState(() {
                    multiLevelFilters = values;
                  });
                },
              ),
            ),
          ),

          // 数据展示区域
          moviesAsync.when(
            data: (movies) {
              if (movies.isEmpty) {
                return SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(48.0),
                      child: Text('暂无内容', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 16),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: gridSpacing,
                    mainAxisSpacing: 24,
                    childAspectRatio: posterAspectRatio,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => MovieCard(
                      movie: movies[index],
                      onTap: () => _handleMovieTap(context, movies[index]),
                    ),
                    childCount: movies.length,
                  ),
                ),
              );
            },
            loading: () {
              // 骨架屏幕
              return SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 16),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: gridSpacing,
                    mainAxisSpacing: 24,
                    childAspectRatio: posterAspectRatio,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildSkeletonCard(Theme.of(context)),
                    childCount: 12, // 显示 12 个骨架卡片
                  ),
                ),
              );
            },
            error: (error, stackTrace) {
              return SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(48.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 48, color: Theme.of(context).colorScheme.error),
                        const SizedBox(height: 16),
                        Text('加载失败: $error', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            ref.invalidate(exploreListProvider(currentKey));
                          },
                          child: const Text('重试'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          if (isLoadingMore)
            const SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: CircularProgressIndicator(),
                ),
              ),
            ),

          if (!hasMore && moviesAsync.value != null && moviesAsync.value!.isNotEmpty)
            SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text('已加载全部内容', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }

  /// 构建骨架卡片
  Widget _buildSkeletonCard(ThemeData theme) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: -2.0, end: 2.0),
      duration: const Duration(milliseconds: 1500),
      builder: (context, value, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
                theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              ],
              stops: [
                (value - 1).clamp(0.0, 1.0),
                value.clamp(0.0, 1.0),
                (value + 1).clamp(0.0, 1.0),
              ],
            ).createShader(bounds);
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 骨架图片
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                    ),
                  ),
                ),
                // 骨架文本
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 12,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 10,
                        width: 60,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
      onEnd: () {
        // 动画结束后重新开始
        if (mounted) {
          setState(() {});
        }
      },
    );
  }
}
