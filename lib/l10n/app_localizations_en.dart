// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get addItem => 'Add Item';

  @override
  String get editItem => 'Edit Item';

  @override
  String get itemName => 'Item Name';

  @override
  String get itemDescription => 'Item Description';

  @override
  String get price => 'Price';

  @override
  String get quantity => 'Quantity';

  @override
  String get imageUrl => 'Image URL';

  @override
  String get itemNameRequired => 'Item name is required';

  @override
  String get descriptionRequired => 'Description is required';

  @override
  String get priceRequired => 'Price is required';

  @override
  String get quantityRequired => 'Quantity is required';

  @override
  String get imageUrlRequired => 'Image URL is required';

  @override
  String get pricePositive => 'Price must be a positive number';

  @override
  String get quantityNonNegative => 'Quantity must be 0 or more';

  @override
  String get imageUrlInvalid => 'Image URL must be valid';

  @override
  String get confirmAdd => 'Confirm Add';

  @override
  String get confirmEdit => 'Confirm Edit';

  @override
  String get confirmAddMsg => 'Are you sure you want to add this item?';

  @override
  String get confirmEditMsg => 'Are you sure you want to save changes?';

  @override
  String get cancel => 'Cancel';

  @override
  String get add => 'Add';

  @override
  String get save => 'Save';

  @override
  String get success => 'Success';

  @override
  String get addedSuccess => 'Item added successfully!';

  @override
  String get editedSuccess => 'Item updated successfully!';

  @override
  String get addAnother => 'Add Another';

  @override
  String get back => 'Back';

  @override
  String error(Object error) {
    return 'Error: $error';
  }
}
