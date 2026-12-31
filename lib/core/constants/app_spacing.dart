/// Centralized spacing, padding, and border radius constants.
/// All sizes are in logical pixels and work with context.w(), context.h(), context.sp().
abstract class AppSpacing {
  // Base spacing unit (4px)
  static const double base = 4;

  // Spacing scale
  static const double xs = base; // 4
  static const double sm = base * 2; // 8
  static const double md = base * 3; // 12
  static const double lg = base * 4; // 16
  static const double xl = base * 6; // 24
  static const double xxl = base * 8; // 32
  static const double xxxl = base * 12; // 48

  // Common padding values
  static const double paddingXs = xs; // 4
  static const double paddingSm = sm; // 8
  static const double paddingMd = md; // 12
  static const double paddingLg = lg; // 16
  static const double paddingXl = xl; // 24
  static const double paddingXxl = xxl; // 32

  // Screen edge padding
  static const double screenPadding = lg; // 16
  static const double screenPaddingLg = xl; // 24

  // Component specific padding
  static const double cardPadding = lg; // 16
  static const double cardPaddingSm = md; // 12
  static const double buttonPaddingV = lg; // 16 vertical
  static const double buttonPaddingH = xl; // 24 horizontal
  static const double inputPaddingV = lg; // 16 vertical
  static const double inputPaddingH = lg; // 16 horizontal
  static const double listItemPaddingV = md; // 12 vertical
  static const double listItemPaddingH = lg; // 16 horizontal

  // Border radius
  static const double radiusXs = 4;
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 14;
  static const double radiusXl = 16;
  static const double radius2xl = 20;
  static const double radius3xl = 24;
  static const double radius4xl = 28;
  static const double radiusPill = 100; // fully rounded

  // Common border radius for components
  static const double cardRadius = radius2xl; // 20
  static const double buttonRadius = radiusLg; // 14
  static const double inputRadius = radiusXl; // 16
  static const double chipRadius = radiusPill; // 100
  static const double avatarRadius = radiusPill; // 100
  static const double bottomSheetRadius = radius3xl; // 24
  static const double dialogRadius = radius3xl; // 24
  static const double modalRadius = radius3xl; // 24

  // Icon sizes
  static const double iconXs = 12;
  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 22;
  static const double iconXl = 24;
  static const double icon2xl = 28;
  static const double icon3xl = 32;
  static const double icon4xl = 36;

  // Avatar sizes
  static const double avatarSm = 32;
  static const double avatarMd = 44;
  static const double avatarLg = 48;
  static const double avatarXl = 64;
  static const double avatar2xl = 76;

  // Button heights
  static const double buttonHeightSm = 40;
  static const double buttonHeightMd = 48;
  static const double buttonHeightLg = 56;
  static const double buttonHeightXl = 64;

  // Font sizes (for reference, use AppTypography for actual text styles)
  static const double fontSizeXxs = 10;
  static const double fontSizeXs = 11;
  static const double fontSizeSm = 12;
  static const double fontSizeBase = 13;
  static const double fontSizeMd = 14;
  static const double fontSizeLg = 15;
  static const double fontSizeXl = 16;
  static const double fontSize2xl = 18;
  static const double fontSize3xl = 20;
  static const double fontSize4xl = 28;
  static const double fontSize5xl = 32;

  // Component dimensions
  static const double navBarHeight = 70;
  static const double appBarHeight = 64;
  static const double bottomSheetHandleHeight = 4;
  static const double bottomSheetHandleWidth = 38;

  // Shadows
  static const double shadowBlurSm = 8;
  static const double shadowBlurMd = 16;
  static const double shadowBlurLg = 26;
  static const double shadowOffsetY = 10;

  // Common gap/spacing between items
  static const double gapXs = xs; // 4
  static const double gapSm = sm; // 8
  static const double gapMd = md; // 12
  static const double gapLg = lg; // 16
  static const double gapXl = xl; // 24
  static const double gapXxl = xxl; // 32
}
