class CheckoutValidationService {
  const CheckoutValidationService();

  bool validAmount(
    double amount,
  ) {
    return amount > 0;
  }

  bool validDiscount(
    double value,
  ) {
    return value >= 0;
  }

  bool validCustomer(
    String name,
  ) {
    return name.trim().isNotEmpty;
  }

  bool validPhone(
    String phone,
  ) {
    return phone.trim().isNotEmpty;
  }

  bool validDueDate(
    DateTime? dueDate,
  ) {
    return dueDate != null;
  }
}