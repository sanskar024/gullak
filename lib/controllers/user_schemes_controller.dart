import 'package:get/get.dart';

class EnrolledScheme {
  final String id;
  final String planName;
  final String planType; // "Golden Harvest", "Flexi Weight", etc.
  final double monthlyAmount;
  final DateTime startDate;
  final int totalInstallments;
  final int installmentsPaid;
  final double accumulatedWeight; // For Flexi Weight

  EnrolledScheme({
    required this.id,
    required this.planName,
    required this.planType,
    required this.monthlyAmount,
    required this.startDate,
    required this.totalInstallments,
    this.installmentsPaid = 1, // Default 1st installment paid on enroll
    this.accumulatedWeight = 0.0,
  });

  double get totalSaved => monthlyAmount * installmentsPaid;
  DateTime get nextDueDate => DateTime(
      startDate.year, startDate.month + installmentsPaid, startDate.day);
}

class UserSchemesController extends GetxController {
  // Observable list of enrolled schemes
  var activeSchemes = <EnrolledScheme>[].obs;

  void enrollScheme(EnrolledScheme scheme) {
    activeSchemes.add(scheme);
  }
}
