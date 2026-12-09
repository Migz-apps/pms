typedef Json = Map<String, dynamic>;

/// The signed-in person's own account.
class Account {
  const new({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.preferredLanguage,
  });

  factory fromJson(Json json) => Account(
    id: json['id'] as String,
    fullName: json['full_name'] as String,
    phone: json['phone'] as String?,
    email: json['email'] as String?,
    preferredLanguage: json['preferred_language'] as String,
  );

  final String id;
  final String fullName;
  final String? phone;
  final String? email;
  final String preferredLanguage;

  bool get hasName => fullName.trim().isNotEmpty;

  Json toJson() => {
    'id': id,
    'full_name': fullName,
    'phone': phone,
    'email': email,
    'preferred_language': preferredLanguage,
  };
}

/// A code was sent: the challenge to answer and when to allow a resend.
class CodeChallenge {
  const new({
    required this.id,
    required this.destination,
    required this.resendAfter,
    this.sentAt,
  });

  factory fromJson(Json json, String destination) => CodeChallenge(
    id: json['challenge'] as String,
    destination: destination,
    resendAfter: Duration(seconds: json['resend_after'] as int),
    sentAt: DateTime.now(),
  );

  final String id;

  /// The phone number or email the code went to, as the person typed it.
  final String destination;
  final Duration resendAfter;

  /// When the code was sent, as measured on the phone.
  final DateTime? sentAt;

  /// How long until a new code may be asked for.
  Duration get resendWait {
    final sent = sentAt;
    if (sent == null) return resendAfter;
    final left = resendAfter - DateTime.now().difference(sent);
    return left.isNegative ? Duration.zero : left;
  }
}

/// A device signed in to the account.
class Device {
  const new({
    required this.id,
    required this.name,
    required this.lastActiveAt,
    required this.current,
  });

  factory fromJson(Json json) => Device(
    id: json['id'] as String,
    name: json['device_name'] as String,
    lastActiveAt: DateTime.tryParse(json['last_active_at'] as String? ?? ''),
    current: json['current'] as bool,
  );

  final String id;
  final String name;
  final DateTime? lastActiveAt;
  final bool current;
}
