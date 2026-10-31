class PairingCode {
  final String code;
  final DateTime expiresAt;
  final String familyId;

  PairingCode({
    required this.code,
    required this.expiresAt,
    required this.familyId,
  });

  factory PairingCode.fromJson(Map<String, dynamic> json) {
    return PairingCode(
      code: json['code'] ?? '',
      expiresAt: DateTime.parse(json['expiresAt']),
      familyId: json['familyId'] ?? '',
    );
  }

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  Duration get timeRemaining => expiresAt.difference(DateTime.now());
}

class PairingQr {
  final String qrData;
  final String pairingId;
  final DateTime expiresAt;
  final String familyId;

  PairingQr({
    required this.qrData,
    required this.pairingId,
    required this.expiresAt,
    required this.familyId,
  });

  factory PairingQr.fromJson(Map<String, dynamic> json) {
    return PairingQr(
      qrData: json['qrData'] ?? '',
      pairingId: json['pairingId'] ?? '',
      expiresAt: DateTime.parse(json['expiresAt']),
      familyId: json['familyId'] ?? '',
    );
  }

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

class PairingResult {
  final bool success;
  final FamilyInfo? family;

  PairingResult({required this.success, this.family});

  factory PairingResult.fromJson(Map<String, dynamic> json) {
    return PairingResult(
      success: json['success'] ?? false,
      family: json['family'] != null ? FamilyInfo.fromJson(json['family']) : null,
    );
  }
}

class FamilyInfo {
  final String id;
  final String name;
  final String? familyCode;

  FamilyInfo({required this.id, required this.name, this.familyCode});

  factory FamilyInfo.fromJson(Map<String, dynamic> json) {
    return FamilyInfo(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      familyCode: json['familyCode'],
    );
  }
}
