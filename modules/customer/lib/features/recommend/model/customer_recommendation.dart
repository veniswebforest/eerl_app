/// A business the customer recommends: it becomes a lead for the IEC
/// Executive, "Recommended by" this pickup point.
class CustomerRecommendation {
  const CustomerRecommendation({
    required this.businessName,
    required this.contactName,
    required this.phone,
    required this.areaId,
    this.address,
    this.categoryId,
    this.note,
  });

  final String businessName;
  final String contactName;

  /// Ten digits, without the country code.
  final String phone;
  final String areaId;
  final String? address;
  final String? categoryId;
  final String? note;
}
