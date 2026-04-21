enum PaymentMethod {
  card,
  savedCard,
  googlepay,
  applepay,
  unknown;

  bool get isCardSelected => this == PaymentMethod.card;
  bool get isSavedCardSelected => this == PaymentMethod.savedCard;
  bool get isGooglePaySelected => this == PaymentMethod.googlepay;
  bool get isApplePaySelected => this == PaymentMethod.applepay;
  bool get isUnknown => this == PaymentMethod.unknown;
}
