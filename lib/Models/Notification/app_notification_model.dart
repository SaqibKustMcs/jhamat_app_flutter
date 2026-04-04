class AppNotificationModel {
  final String? id;
  final String title;
  final String body;
  final String type;
  final bool read;
  final String? imageUrl;
  final Map<String, dynamic>? meta;
  final DateTime? createdAt;

  AppNotificationModel({
    this.id,
    required this.title,
    required this.body,
    this.type = 'system',
    this.read = false,
    this.imageUrl,
    this.meta,
    this.createdAt,
  });

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    return AppNotificationModel(
      id: json['_id']?.toString() ?? json['id']?.toString(),
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      type: json['type']?.toString() ?? 'system',
      read: json['read'] == true,
      imageUrl: json['imageUrl']?.toString(),
      meta: json['meta'] is Map ? Map<String, dynamic>.from(json['meta'] as Map) : null,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }
}
