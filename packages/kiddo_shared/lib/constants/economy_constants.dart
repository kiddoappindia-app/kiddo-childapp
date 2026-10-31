class EconomyConstants {
  EconomyConstants._();

  // Wallet statuses
  static const String walletStatusActive = 'active';
  static const String walletStatusFrozen = 'frozen';
  static const String walletStatusSuspended = 'suspended';

  // Transaction statuses
  static const String transactionCompleted = 'completed';
  static const String transactionPending = 'pending';
  static const String transactionFailed = 'failed';
  static const String transactionReversed = 'reversed';

  // Conversion statuses
  static const String conversionPending = 'pending';
  static const String conversionApproved = 'approved';
  static const String conversionRejected = 'rejected';
  static const String conversionCancelled = 'cancelled';

  // Default values
  static const double defaultConversionRate = 1000.0;
  static const int defaultLevel = 1;
  static const int defaultExperience = 0;
  static const int defaultPageLimit = 50;

  // Transaction sources
  static const String sourceSystem = 'system';
  static const String sourceParent = 'parent';
  static const String sourceTeacher = 'teacher';
  static const String sourceAdmin = 'admin';
  static const String sourceChild = 'child';

  // Currency labels
  static const String currencyRP = 'RP';
  static const String currencyRC = 'RC';
}
