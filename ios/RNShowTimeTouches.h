#import <UIKit/UIKit.h>

enum class ShowTimeEnabled {
  Always,
  Never,
  DebugOnly,
};

enum class ShowTimeDisappearAnimation {
  Standard,
  ScaleDown,
  ScaleUp,
};

struct ShowTimeConfig {
  ShowTimeEnabled enabled = ShowTimeEnabled::Always;
  UIColor *_Nullable fillColor = nil;
  UIColor *_Nonnull strokeColor = [UIColor colorWithRed:0.21 green:0.61 blue:0.92 alpha:1];
  CGFloat strokeWidth = 3;
  CGFloat size = 44;
  ShowTimeDisappearAnimation disappearAnimation = ShowTimeDisappearAnimation::Standard;
  NSTimeInterval disappearDelay = 0.2;
  bool shouldShowMultipleTapCount = false;
  UIColor *_Nonnull multipleTapCountTextColor = UIColor.blackColor;
  UIFont *_Nonnull multipleTapCountTextFont = [UIFont systemFontOfSize:17 weight:UIFontWeightBold];
  bool shouldShowForce = true;
  bool shouldIgnoreApplePencilEvents = true;
};

ShowTimeConfig &showTimeConfig();
