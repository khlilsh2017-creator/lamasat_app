import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';
import '../models/store_models.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  final _bannerController = PageController(viewportFraction: 0.92);
  int _bannerIndex = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 320) {
      context.read<StoreState>().loadMoreProducts();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _bannerController.dispose();
    super.dispose();
  }

  void _showCurrencyPicker(BuildContext context, StoreState state) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: LamasatColors.gold.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const Text(
                'اختر عملة العرض',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ...StoreCurrency.values.map((c) {
                final selected = state.currency == c;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: selected
                        ? LamasatColors.gold.withOpacity(0.14)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected
                          ? LamasatColors.gold
                          : LamasatColors.gold.withOpacity(0.2),
                    ),
                  ),
                  child: ListTile(
                    title: Text(
                      c.fullName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    trailing: selected
                        ? const Icon(Icons.check_circle,
                            color: LamasatColors.gold)
                        : Text(c.shortLabel,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                    onTap: () {
                      state.setCurrency(c);
                      Navigator.pop(context);
                    },
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openWhatsAppSupport() async {
    final uri = Uri.parse(
      'https://wa.me/${AppConfig.whatsappPhone}?text=${Uri.encodeComponent("مرحباً متجر لمسات منزلية، أحتاج مساعدة في اختيار منتج")}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StoreState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayList =
        state.searchQuery.length >= 2 ? state.searchResults : state.products;

    final banners = [
      (
        title: 'أناقة منزلك تبدأ من لمسات',
        subtitle: 'أحدث الأجهزة الكهربائية والأدوات المنزلية بأفضل الأسعار في اليمن',
        badge: 'توصيل سريع لصنعاء والمحافظات',
        icon: Icons.auto_awesome_rounded,
        colors: [const Color(0xFF0D1B3E), const Color(0xFF1F3A7A)],
      ),
      (
        title: 'خصومات تلقائية عند زيادة سلتك',
        subtitle: 'كلما زادت مشترياتك حصلت على خصم فوري إضافي ونقاط ولاء',
        badge: 'عروض حصرية في التطبيق',
        icon: Icons.local_offer_rounded,
        colors: [const Color(0xFF1B2B4B), const Color(0xFF59431A)],
      ),
      (
        title: 'اطلب بضغطة زر عبر واتساب',
        subtitle: 'خدمة عملاء فورية وتأكيد سريع لطلبك مع خيارات دفع مرنة',
        badge: 'دفع عند الاستلام أو حوالة',
        icon: Icons.support_agent_rounded,
        colors: [const Color(0xFF064E3B), const Color(0xFF0D1B3E)],
      ),
    ];

    return Scaffold(
      body: RefreshIndicator(
        color: LamasatColors.gold,
        onRefresh: () => state.refreshProducts(),
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverToBoxAdapter(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      MediaQuery.of(context).padding.top + 12,
                      16,
                      40,
                    ),
                    decoration: const BoxDecoration(
                      gradient: LamasatFX.navyHeader,
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(28),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LamasatFX.goldAccent,
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  'app_icon.png',
                                  width: 40,
                                  height: 40,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppConfig.storeName,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    AppConfig.storeSubtitle,
                                    style: TextStyle(
                                      color: LamasatColors.goldLight,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => state.toggleDarkMode(),
                              tooltip: 'تبديل المظهر',
                              icon: Icon(
                                state.isDarkMode
                                    ? Icons.light_mode_rounded
                                    : Icons.dark_mode_rounded,
                                color: LamasatColors.goldLight,
                              ),
                            ),
                            InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () => _showCurrencyPicker(context, state),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 11, vertical: 6),
                                decoration: BoxDecoration(
                                  gradient: LamasatFX.goldAccent,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      state.currency.shortLabel,
                                      style: const TextStyle(
                                        color: LamasatColors.navyDark,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: 16,
                                      color: LamasatColors.navyDark,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: -24,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: LamasatFX.softShadow(isDark),
                      ),
                      child: TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        onChanged: (val) => state.search(val),
                        decoration: InputDecoration(
                          hintText: 'ابحث عن أدوات منزلية، أجهزة كهربائية...',
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: LamasatColors.gold,
                          ),
                          suffixIcon: state.searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () {
                                    _searchController.clear();
                                    state.clearSearch();
                                  },
                                )
                              : IconButton(
                                  tooltip: 'تواصل واتساب',
                                  icon: const Icon(
                                    Icons.support_agent_rounded,
                                    color: LamasatColors.success,
                                  ),
                                  onPressed: _openWhatsAppSupport,
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 36)),
            if (state.searchQuery.isEmpty)
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    SizedBox(
                      height: 148,
                      child: PageView.builder(
                        controller: _bannerController,
                        itemCount: banners.length,
                        onPageChanged: (i) => setState(() => _bannerIndex = i),
                        itemBuilder: (_, i) {
                          final b = banners[i];
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 5),
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topRight,
                                end: Alignment.bottomLeft,
                                colors: b.colors,
                              ),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: LamasatColors.gold.withOpacity(0.45),
                              ),
                              boxShadow: LamasatFX.softShadow(isDark),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 9, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: LamasatColors.gold
                                              .withOpacity(0.22),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          b.badge,
                                          style: const TextStyle(
                                            color: LamasatColors.goldLight,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        b.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16.5,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        b.subtitle,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                          height: 1.35,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color:
                                          LamasatColors.gold.withOpacity(0.5),
                                    ),
                                  ),
                                  child: Icon(
                                    b.icon,
                                    color: LamasatColors.goldLight,
                                    size: 28,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        banners.length,
                        (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: _bannerIndex == i ? 22 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: _bannerIndex == i
                                ? LamasatColors.gold
                                : LamasatColors.gold.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (state.searchQuery.isEmpty && state.categories.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: ChoiceChip(
                            label: const Text('الكل'),
                            selected: state.selectedCategory == 'all',
                            onSelected: (_) =>
                                state.refreshProducts(category: 'all'),
                          ),
                        ),
                        ...state.categories.map((cat) => Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: ChoiceChip(
                                label: Text(cat.name),
                                selected: state.selectedCategory == cat.name,
                                onSelected: (_) =>
                                    state.refreshProducts(category: cat.name),
                              ),
                            )),
                      ],
                    ),
                  ),
                ),
              ),
            if (state.searchQuery.isEmpty &&
                state.selectedCategory == 'all' &&
                state.featuredProducts.isNotEmpty)
              ...state.featuredProducts.entries.map(
                (entry) => SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
                        child: Row(
                          children: [
                            Container(
                              width: 4,
                              height: 20,
                              decoration: BoxDecoration(
                                gradient: LamasatFX.goldAccent,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                entry.key,
                                style: const TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const Icon(Icons.auto_awesome,
                                size: 16, color: LamasatColors.gold),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 252,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: entry.value.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 12),
                          itemBuilder: (_, i) => SizedBox(
                            width: 166,
                            child: ProductCard(product: entry.value[i]),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 20,
                      decoration: BoxDecoration(
                        gradient: LamasatFX.goldAccent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        state.searchQuery.length >= 2
                            ? 'نتائج البحث (${displayList.length})'
                            : (state.selectedCategory == 'all'
                                ? 'أحدث المنتجات'
                                : state.selectedCategory),
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (state.isLoadingInitial || state.isSearching)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.67,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (_, __) => const SkeletonProductCard(),
                    childCount: 6,
                  ),
                ),
              )
            else if (state.errorMessage != null && displayList.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.wifi_off_rounded,
                          size: 52, color: LamasatColors.gold),
                      const SizedBox(height: 10),
                      Text(state.errorMessage!),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: () => state.refreshProducts(),
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ),
              )
            else if (displayList.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text('لا توجد منتجات مطابقة حالياً'),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.67,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (_, index) => ProductCard(product: displayList[index]),
                    childCount: displayList.length,
                  ),
                ),
              ),
            if (state.isLoadingMore)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 90, top: 10),
                  child: Center(
                    child: CircularProgressIndicator(color: LamasatColors.gold),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
