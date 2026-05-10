/// 视频 DTO（数据传输对象 - 映射 CMS API 响应）
class VideoDto {
  final String vodId;
  final String vodName;
  final String vodPic;
  final String vodPlayFrom;
  final String vodPlayUrl;
  final String? vodYear;
  final String? vodContent;
  final String? typeName;

  VideoDto({
    required this.vodId,
    required this.vodName,
    required this.vodPic,
    required this.vodPlayFrom,
    required this.vodPlayUrl,
    this.vodYear,
    this.vodContent,
    this.typeName,
  });

  factory VideoDto.fromJson(Map<String, dynamic> json) {
    return VideoDto(
      vodId: json['vod_id']?.toString() ?? '',
      vodName: json['vod_name']?.toString() ?? '',
      vodPic: json['vod_pic']?.toString() ?? '',
      vodPlayFrom: json['vod_play_from']?.toString() ?? '',
      vodPlayUrl: json['vod_play_url']?.toString() ?? '',
      vodYear: json['vod_year']?.toString(),
      vodContent: json['vod_content']?.toString(),
      typeName: json['type_name']?.toString(),
    );
  }
}
