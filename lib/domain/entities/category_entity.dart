/// 分类映射实体
class CategoryEntity {
  final String name;
  final String icon;
  final List<String> keywords;
  final bool enabled;

  const CategoryEntity({
    required this.name,
    required this.icon,
    required this.keywords,
    required this.enabled,
  });
}

/// 跳过配置实体（片头片尾）
class SkipConfigEntity {
  final double intro;
  final double outro;

  const SkipConfigEntity({
    this.intro = 0,
    this.outro = 0,
  });

  SkipConfigEntity copyWith({double? intro, double? outro}) {
    return SkipConfigEntity(
      intro: intro ?? this.intro,
      outro: outro ?? this.outro,
    );
  }
}
