class CarBrandEntry {
  const CarBrandEntry({
    required this.brand,
    required this.models,
  });

  final String brand;
  final List<String> models;

  String formatFullModel(String model) {
    final trimmed = model.trim();
    if (trimmed.toLowerCase().startsWith('${brand.toLowerCase()} ')) {
      return trimmed;
    }
    return '$brand $trimmed';
  }
}

class EgyptianCarCatalog {
  EgyptianCarCatalog._();

  static const List<CarBrandEntry> brands = [
    CarBrandEntry(
      brand: 'Toyota',
      models: ['Corolla', 'Yaris', 'Fortuner', 'Rush', 'Camry', 'Belta'],
    ),
    CarBrandEntry(
      brand: 'Hyundai',
      models: ['Elantra', 'Accent', 'Tucson', 'Verna', 'Bayon', 'Matrix'],
    ),
    CarBrandEntry(
      brand: 'Kia',
      models: ['Cerato', 'Sportage', 'Rio', 'Picanto', 'Carens', 'Exceed'],
    ),
    CarBrandEntry(
      brand: 'Nissan',
      models: ['Sunny', 'Sentra', 'Qashqai', 'Juke', 'X-Trail'],
    ),
    CarBrandEntry(
      brand: 'Chevrolet',
      models: ['Optra', 'Aveo', 'Lanos', 'Cruze', 'Captiva', 'Malibu'],
    ),
    CarBrandEntry(
      brand: 'MG',
      models: ['MG 5', 'MG 6', 'MG ZS', 'MG RX5', 'MG HS'],
    ),
    CarBrandEntry(
      brand: 'Chery',
      models: ['Arrizo 5', 'Tiggo 3', 'Tiggo 4 Pro', 'Tiggo 7', 'Tiggo 8'],
    ),
    CarBrandEntry(
      brand: 'BYD',
      models: ['F3', 'L3'],
    ),
    CarBrandEntry(
      brand: 'Renault',
      models: ['Logan', 'Megane', 'Duster', 'Sandero', 'Kadjar'],
    ),
    CarBrandEntry(
      brand: 'Peugeot',
      models: ['301', '3008', '508', '2008', '5008'],
    ),
    CarBrandEntry(
      brand: 'Skoda',
      models: ['Octavia', 'Kodiaq', 'Superb', 'Kamiq'],
    ),
    CarBrandEntry(
      brand: 'Volkswagen',
      models: ['Passat', 'Golf', 'Tiguan', 'Jetta', 'T-Roc'],
    ),
    CarBrandEntry(
      brand: 'Mercedes-Benz',
      models: ['C180', 'C200', 'E200', 'A200', 'GLA 200', 'GLC 200'],
    ),
    CarBrandEntry(
      brand: 'BMW',
      models: ['318i', '320i', '520i', 'X1', 'X3', 'X5'],
    ),
    CarBrandEntry(
      brand: 'Fiat',
      models: ['Tipo', '500X', 'Punto'],
    ),
    CarBrandEntry(
      brand: 'Suzuki',
      models: ['Swift', 'Dzire', 'Ertiga', 'Ciaz', 'Baleno', 'Fronx'],
    ),
    CarBrandEntry(
      brand: 'Mitsubishi',
      models: ['Lancer', 'Eclipse Cross', 'Xpander', 'Attrage'],
    ),
    CarBrandEntry(
      brand: 'Geely',
      models: ['Coolray', 'Emgrand', 'Okavango'],
    ),
    CarBrandEntry(
      brand: 'Jetour',
      models: ['X70', 'X90', 'Dashing'],
    ),
    CarBrandEntry(
      brand: 'Honda',
      models: ['Civic', 'Accord', 'CR-V', 'City'],
    ),
    CarBrandEntry(
      brand: 'Opel',
      models: ['Astra', 'Insignia', 'Crossland', 'Grandland'],
    ),
    CarBrandEntry(
      brand: 'Seat',
      models: ['Ibiza', 'Leon', 'Ateca'],
    ),
    CarBrandEntry(
      brand: 'Ford',
      models: ['Focus', 'Kuga', 'EcoSport'],
    ),
    CarBrandEntry(
      brand: 'Jeep',
      models: ['Renegade', 'Grand Cherokee', 'Wrangler'],
    ),
    CarBrandEntry(
      brand: 'Audi',
      models: ['A3', 'A4', 'Q3', 'Q5'],
    ),
  ];

  static final List<String> allFullModels = List<String>.unmodifiable(
    brands.expand(
      (entry) => entry.models.map(entry.formatFullModel),
    ),
  );

  static String? validateCustomModel(String? rawValue) {
    final trimmed = (rawValue ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Enter a model name';
    }
    if (trimmed.length < 2 || trimmed.length > 24) {
      return 'Model name must be 2 to 24 characters';
    }
    if (!RegExp(r'^[A-Za-z0-9]+( [A-Za-z0-9]+)*$').hasMatch(trimmed)) {
      return 'Use letters, digits, and single spaces only';
    }
    if (RegExp(r'[A-Za-z]').allMatches(trimmed).length < 2) {
      return 'Model name must contain at least 2 letters';
    }
    final compact = trimmed.replaceAll(' ', '');
    if (RegExp(r'(.)\1{2,}', caseSensitive: false).hasMatch(compact)) {
      return 'Enter a valid vehicle model name';
    }
    return null;
  }
}
