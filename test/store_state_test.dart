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

    test('parses product image list and variant images from Cloudflare Worker',
        () {
      final p = Product.fromJson({
        'id': 99,
        'name': 'طقم قدور',
        'price': 12900,
        'image': [
          'https://cdn.ibnalmukhtar.com/a.webp',
          'https://cdn.ibnalmukhtar.com/b.webp',
        ],
        'sizes': [
          {
            'label': 'أحمر - كبير',
            'price': 14500,
            'image': 'https://cdn.ibnalmukhtar.com/red.webp',
            'color': 'أحمر',
          },
          {
            'name': 'أزرق - وسط',
            'price': 12900,
            'image': 'blue.webp',
          },
        ],
      });
      expect(p.image, 'https://cdn.ibnalmukhtar.com/a.webp');
      expect(p.images.length, 2);
      expect(p.sizes.length, 2);
      expect(p.sizes.first.displayName, 'أحمر - كبير');
      expect(p.sizes[1].image, 'https://cdn.ibnalmukhtar.com/blue.webp');
      expect(p.galleryImages.length, 4);
    });
  });

  group('StoreState cart, variant image, and discounts', () {
    test('stores selected variant image in cart and computes totals', () {
      final state = StoreState();
      const product = Product(
        id: 1,
        name: 'خلاط كهربائي',
        price: 10000,
        originalPrice: 12500,
        description: 'خلاط منزلي',
        category: 'مطبخ',
        image: 'https://cdn.ibnalmukhtar.com/default.webp',
        sizes: [
          ProductSize(
            name: 'أحمر',
            label: 'اللون الأحمر',
            price: 10000,
            image: 'https://cdn.ibnalmukhtar.com/red_blender.webp',
          ),
          ProductSize(
            name: 'أزرق',
            label: 'اللون الأزرق',
            price: 10000,
            image: 'https://cdn.ibnalmukhtar.com/blue_blender.webp',
          ),
        ],
      );

      state.addToCart(product, size: product.sizes[0], qty: 1);
      state.addToCart(product, size: product.sizes[1], qty: 1);
      expect(state.cart.length, 2);
      expect(state.cartCount, 2);
      expect(state.cartSubtotal, 20000);
      expect(state.cart[0].image,
          'https://cdn.ibnalmukhtar.com/red_blender.webp');
      expect(state.cart[1].image,
          'https://cdn.ibnalmukhtar.com/blue_blender.webp');
      expect(state.productDiscountsSavings, 5000);
      expect(state.totalExpectedSavings, 5000);

      state.discountCodes = [
        const DiscountCode(code: 'SAVE10', discountPercent: 10),
      ];
      expect(state.applyDiscountCode('save10'), isTrue);
      expect(state.totalDiscount, 2000);
      expect(state.calculateGrandTotal(insideSanaaOverride: true), 18800);
      expect(state.calculateGrandTotal(insideSanaaOverride: false), 19500);
    });
  });
}
