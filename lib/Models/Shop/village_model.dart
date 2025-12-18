/// Village Model - Represents a village from the API
class VillageModel {
  String? id;
  String? name;
  String? description;
  String? status;
  DateTime? createdAt;
  DateTime? updatedAt;

  VillageModel({
    this.id,
    this.name,
    this.description,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  /// Convert JSON to VillageModel
  factory VillageModel.fromJson(Map<String, dynamic> json) {
    return VillageModel(
      id: json['_id'] ?? json['id'],
      name: json['name'],
      description: json['description'],
      status: json['status'],
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  /// Convert VillageModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'status': status,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'VillageModel(id: $id, name: $name, status: $status)';
  }
}
















