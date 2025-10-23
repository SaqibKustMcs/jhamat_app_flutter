class PollOptionModel {
  final String? id;
  final String? text;
  final int votes;
  final double percentage;
  final List<String>? votedBy;
  final bool hasUserVoted;

  PollOptionModel({
    this.id,
    this.text,
    this.votes = 0,
    this.percentage = 0.0,
    this.votedBy,
    this.hasUserVoted = false,
  });

  factory PollOptionModel.fromJson(Map<String, dynamic> json) {
    return PollOptionModel(
      id: json['_id'] ?? json['id'],
      text: json['text'] ?? json['option'],
      votes: json['votes'] ?? 0,
      percentage: (json['percentage'] ?? 0.0).toDouble(),
      votedBy: json['votedBy'] != null 
          ? List<String>.from(json['votedBy']) 
          : null,
      hasUserVoted: json['hasUserVoted'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'votes': votes,
      'percentage': percentage,
      'votedBy': votedBy,
      'hasUserVoted': hasUserVoted,
    };
  }

  PollOptionModel copyWith({
    String? id,
    String? text,
    int? votes,
    double? percentage,
    List<String>? votedBy,
    bool? hasUserVoted,
  }) {
    return PollOptionModel(
      id: id ?? this.id,
      text: text ?? this.text,
      votes: votes ?? this.votes,
      percentage: percentage ?? this.percentage,
      votedBy: votedBy ?? this.votedBy,
      hasUserVoted: hasUserVoted ?? this.hasUserVoted,
    );
  }

  @override
  String toString() {
    return 'PollOptionModel(id: $id, text: $text, votes: $votes, percentage: $percentage%)';
  }
}
