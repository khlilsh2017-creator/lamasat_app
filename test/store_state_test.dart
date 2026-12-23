import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lamasat_app/models/store_models.dart';
import 'package:lamasat_app/state/store_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('StoreCurrency conversion & LTR number formatting', () {
    test('formats 4 and 5 digit numbers cleanly without reversal', () {
      expect(StoreCurrency.yer.formatNumberOnly(1500), '1,500');
      expect(StoreCurrency.yer.formatNumberOnly(12900), '12,900');
      expect(StoreCurrency.yer.formatNumberOnly(1250000), '1,250,000');
      expect(StoreCurrency.yerNew.convertFromBase(1400), 4200);
      expect(StoreCurrency.sar.convertFromBase(1400), 10);
      expect(StoreCurrency.usd.convertFromBase(535), 1.0);
    });

    test('parses product image list from Cloudflare Worker', () {
      final p = Product.fromJson({
        'id': 99,
        'name': 'طقم قدور',
        'price': 12900,
        'image': [
          'https://cdn.ibnalmukhtar.com/a.webp',
          'https://cdn.ibnalmukhtar.com/b.webp',
        ],
      });
      expect(p.image, 'https://cdn.ibnalmukhtar.com/a.webp');
      expect(p.images.length, 2);
    });
  });

  group('StoreState cart and discounts', () {
    test('calculates cart subtotal, code discount, and shipping', () {
      final state = StoreState();
      const product = Product(
        id: 1,
        name: 'خلاط كهربائي',
        price: 10000,
        description: 'خلاط منزلي',
        category: 'مطبخ',
        image: '',
      );

      state.addToCart(product, qty: 2);
      expect(state.cartCount, 2);
      expect(state.cartSubtotal, 20000);

      state.discountCodes = [
        const DiscountCode(code: 'SAVE10', discountPercent: 10),
      ];
      expect(state.applyDiscountCode('save10'), isTrue);
      expect(state.totalDiscount, 2000);
      expect(state.calculateGrandTotal(insideSanaaOverride: true), 19000);
      expect(state.calculateGrandTotal(insideSanaaOverride: false), 20500);
    });
  });
}
