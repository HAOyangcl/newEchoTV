import '../../../domain/entities/douban_entity.dart';
import '../douban_dto.dart';

/// 豆瓣 Mapper（DTO ↔ Entity 转换）
class DoubanMapper {
  /// 将 DTO 转换为 Entity
  static DoubanEntity toEntity(DoubanDto dto) {
    return DoubanEntity(
      id: dto.id,
      title: dto.title,
      rate: dto.rate,
      cover: dto.cover,
      url: dto.url,
      year: dto.year,
      desc: dto.desc,
    );
  }
}
