class AiExpense {
  final String? storeName;
  final double totalAmount;
  final double discount;
  final String? paymentMethod;
  final DateTime? purchaseDate;
  final String currency;
  final List<AiExpenseItem>? items;

  AiExpense({
    this.storeName,
    this.totalAmount = 0.0,
    this.discount = 0.0,
    this.paymentMethod,
    this.purchaseDate,
    this.currency = 'PEN',
    this.items,
  });
}

class AiExpenseItem {
  final String? code;
  final String? name;
  final double? price;

  AiExpenseItem({this.code, this.name, this.price});
}
