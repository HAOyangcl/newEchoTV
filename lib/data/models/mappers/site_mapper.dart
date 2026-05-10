import '../../../domain/entities/site_entity.dart';
import '../site_dto.dart';

/// 站点配置 Mapper（DTO ↔ Entity 转换）
class SiteMapper {
  /// 将 DTO 转换为 Entity
  static SiteEntity toEntity(SiteDto dto) {
    return SiteEntity(
      key: dto.key,
      name: dto.name,
      api: dto.api,
      detail: dto.detail,
      from: dto.from,
      disabled: dto.disabled,
      subscriptionId: dto.subscriptionId,
    );
  }

  /// 将 Entity 转换为 DTO
  static SiteDto toDto(SiteEntity entity) {
    return SiteDto(
      key: entity.key,
      name: entity.name,
      api: entity.api,
      detail: entity.detail,
      from: entity.from,
      disabled: entity.disabled,
      subscriptionId: entity.subscriptionId,
    );
  }
}
