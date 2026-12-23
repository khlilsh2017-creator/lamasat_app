import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// مدير كاش الصور على التخزين الداخلي للهاتف (يحتفظ بـ 250 صورة لمدة 7 أيام)
class LamasatImageCache {
  static CacheManager? _instance;

  static CacheManager? get instance {
    if (kIsWeb) return null;
    return _instance ??= CacheManager(
      Config(
        'lamasat_product_images_v1',
        stalePeriod: const Duration(days: 7),
        maxNrOfCacheObjects: 250,
      ),
    );
  }

  static ImageProvider providerFor(String url) {
    return CachedNetworkImageProvider(
      url,
      cacheManager: instance,
    );
  }
}

/// شعار المتجر كعلامة مائية شفافة (نابض أثناء التحميل، أو ثابت كبديل أنيق للصورة)
class LamasatLogoLoader extends StatefulWidget {
  final double size;
  final bool animate;
  final double opacity;

  const LamasatLogoLoader({
    super.key,
    this.size = 44,
    this.animate = true,
    this.opacity = 0.30,
  });

  @override
  State<LamasatLogoLoader> createState() => _LamasatLogoLoaderState();
}

class _LamasatLogoLoaderState extends State<LamasatLogoLoader>
    with SingleTickerProviderStateMixin {
  AnimationController? _ctrl;
  Animation<double>? _opacityAnim;
  Animation<double>? _scaleAnim;

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _ctrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1100),
      )..repeat(reverse: true);
      final curve = CurvedAnimation(parent: _ctrl!, curve: Curves.easeInOut);
      _opacityAnim = Tween<double>(begin: 0.22, end: 0.56).animate(curve);
      _scaleAnim = Tween<double>(begin: 0.93, end: 1.04).animate(curve);
    }
  }

  @override
  void dispose() {
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logo = Image.asset(
      'assets/logo.png',
      width: widget.size,
      height: widget.size,
      fit: BoxFit.contain,
    );

    if (!widget.animate || _ctrl == null) {
      return Opacity(opacity: widget.opacity, child: logo);
    }

    return AnimatedBuilder(
      animation: _ctrl!,
      builder: (_, child) => Opacity(
        opacity: _opacityAnim!.value,
        child: Transform.scale(
          scale: _scaleAnim!.value,
          child: child,
        ),
      ),
      child: logo,
    );
  }
}

/// ويدجت عرض الصور مع التخزين الداخلي التلقائي وشعار المتجر أثناء التحميل
class CachedProductImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;

  const CachedProductImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
  });

  double get _logoSize {
    final w = width;
    final h = height;
    if (w != null && w.isFinite && h != null && h.isFinite) {
      return (w < h ? w : h) * 0.55;
    }
    if (w != null && w.isFinite) return (w * 0.50).clamp(26.0, 56.0);
    return 44.0;
  }

  @override
  Widget build(BuildContext context) {
    final size = _logoSize.clamp(26.0, 64.0);
    return CachedNetworkImage(
      imageUrl: imageUrl,
      cacheManager: LamasatImageCache.instance,
      width: width,
      height: height,
      fit: fit,
      fadeInDuration: const Duration(milliseconds: 160),
      fadeOutDuration: const Duration(milliseconds: 100),
      placeholder: (_, __) =>
          placeholder ?? Center(child: LamasatLogoLoader(size: size)),
      errorWidget: (_, __, ___) =>
          errorWidget ??
          Center(
            child: LamasatLogoLoader(
              size: size,
              animate: false,
              opacity: 0.28,
            ),
          ),
    );
  }
}
