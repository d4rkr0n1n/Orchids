import 'package:flutter_test/flutter_test.dart';
import 'package:orchids/core/constants.dart';
import 'package:orchids/data/models/catalog_modal.dart';
import 'package:orchids/data/models/product_modal.dart';
import 'package:orchids/data/models/trending_categories_item_modal.dart';

// The home, section and product screens render these hardcoded lists, so an
// empty name, price or image URL would show up as a broken tile.
bool _isUrl(String s) => Uri.tryParse(s)?.hasScheme == true;

void main() {
  group('constants item lists', () {
    final lists = <String, List>{
      'newArrivals': newArrivals,
      'menTrendingItems': menTrendingItems,
      'styleWith': styleWith,
      'othersAlsoBought': othersAlsoBought,
    };

    lists.forEach((name, items) {
      test('$name holds complete Items', () {
        expect(items, isNotEmpty);
        for (final item in items.cast<Item>()) {
          expect(item.name, isNotEmpty);
          expect(item.price, isNotEmpty);
          expect(_isUrl(item.imageUrl), isTrue, reason: item.name);
        }
      });
    });
  });

  test('sweatshirtCatalog: partner is set exactly when collaborated', () {
    expect(sweatshirtCatalog, isNotEmpty);
    for (final item in sweatshirtCatalog.cast<CatalogThumbnail>()) {
      expect(item.name, isNotEmpty);
      expect(item.price, isNotEmpty);
      expect(item.itemColors, isNotEmpty);
      expect(_isUrl(item.imageUrl), isTrue, reason: item.name);
      expect(item.collaborationPartner.isNotEmpty, item.isCollaborated,
          reason: item.name);
    }
  });

  test('trendingCategoriesItems have a section, category and image', () {
    expect(trendingCategoriesItems, isNotEmpty);
    for (final item
        in trendingCategoriesItems.cast<TrendingCategoriesItemModal>()) {
      expect(item.section, isNotEmpty);
      expect(item.category, isNotEmpty);
      expect(_isUrl(item.imageUrl), isTrue, reason: item.category);
    }
  });

  test('greenSweatshirt sample product is complete', () {
    expect(greenSweatshirt.name, isNotEmpty);
    expect(greenSweatshirt.price, greaterThan(0));
    expect(greenSweatshirt.imageUrl, isNotEmpty);
    expect(greenSweatshirt.imageUrl!.every(_isUrl), isTrue);
    expect(greenSweatshirt.otherColors, isNotEmpty);
  });
}
