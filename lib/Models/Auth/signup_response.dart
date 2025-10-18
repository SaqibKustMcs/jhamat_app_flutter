class SignupResponse {
  final String? id;
  final String? email;
  final bool? isEmailVerified;
  final String? createdAt;
  final String? message;

  SignupResponse({
    this.id,
    this.email,
    this.isEmailVerified,
    this.createdAt,
    this.message,
  });

  factory SignupResponse.fromJson(Map<String, dynamic> json) {
    return SignupResponse(
      id: json['_id'] ?? json['id'],
      email: json['email'],
      isEmailVerified: json['isEmailVerified'] ?? false,
      createdAt: json['createdAt'],
      message: json['message'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'isEmailVerified': isEmailVerified,
      'createdAt': createdAt,
      'message': message,
    };
  }
}
