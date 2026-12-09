class PlatformStats {
  const PlatformStats({
    required this.userCount,
    required this.coupleCount,
    required this.vendorUserCount,
    required this.adminCount,
    required this.vendorProfileCount,
    required this.verifiedVendorCount,
    required this.bookingCount,
    required this.pendingBookingCount,
    required this.paymentCount,
    required this.completedPaymentCount,
    required this.platformEarningsEtb,
  });

  final int userCount;
  final int coupleCount;
  final int vendorUserCount;
  final int adminCount;
  final int vendorProfileCount;
  final int verifiedVendorCount;
  final int bookingCount;
  final int pendingBookingCount;
  final int paymentCount;
  final int completedPaymentCount;
  final double platformEarningsEtb;
}
