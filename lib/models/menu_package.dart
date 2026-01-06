class MenuPackage {
  final int id;
  final String name;
  final String shortDescription;
  final String longDescription;
  final double pricePerGuest;
  final String imagePath; // local asset image

  const MenuPackage({
    required this.id,
    required this.name,
    required this.shortDescription,
    required this.longDescription,
    required this.pricePerGuest,
    required this.imagePath,
  });
}


// This is the 'menuPackages'
final List<MenuPackage> menuPackages = [
  const MenuPackage(
    id: 1,
    name: 'Royal Dinner Set',
    shortDescription: 'Premium 5-course luxury dining.',
    longDescription: 'A premium 5-course dining experience...',
    pricePerGuest: 120.0,
    imagePath: 'assets/images/royal_dinner.jpg', //
  ),
  const MenuPackage(
    id: 2,
    name: 'Classic Western Set',
    shortDescription: 'Elegant western flavors.',
    longDescription: 'A sophisticated selection of western favorites...',
    pricePerGuest: 90.0,
    imagePath: 'assets/images/classic_western.jpg', //
  ),
];