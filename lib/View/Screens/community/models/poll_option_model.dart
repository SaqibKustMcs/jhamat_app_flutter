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
    // Handle backend response structure where voteCount is used instead of votes
    int voteCount = json['voteCount'] ?? json['votes'] ?? 0;
    
    // Handle backend response structure where isVotedByCurrentUser is used
    bool hasVoted = json['isVotedByCurrentUser'] ?? json['hasUserVoted'] ?? false;
    
    // Parse percentage - ensure it's a valid number
    double percentage = 0.0;
    if (json['percentage'] != null) {
      if (json['percentage'] is int) {
        percentage = (json['percentage'] as int).toDouble();
      } else if (json['percentage'] is double) {
        percentage = json['percentage'];
      } else {
        percentage = double.tryParse(json['percentage'].toString()) ?? 0.0;
      }
    }
    
    // Handle votedBy - backend might store votes as array of user IDs
    List<String>? votedByList;
    if (json['votedBy'] != null && json['votedBy'] is List) {
      votedByList = List<String>.from(json['votedBy']);
    } else if (json['votes'] is List) {
      // Backend might store votes as array
      votedByList = List<String>.from(json['votes']);
    }

    print('🔍 Parsing poll option: ${json['text']} - votes: $voteCount, percentage: $percentage%, hasVoted: $hasVoted');

    return PollOptionModel(
      id: json['_id'] ?? json['id'],
      text: json['text'] ?? json['option'],
      votes: voteCount,
      percentage: percentage,
      votedBy: votedByList,
      hasUserVoted: hasVoted,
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
