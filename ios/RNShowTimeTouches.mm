// Port of ShowTime 2.5.3 by Kane Cheshire (MIT License).
// https://github.com/KaneCheshire/ShowTime

#import "RNShowTimeTouches.h"

#import <objc/runtime.h>

ShowTimeConfig &showTimeConfig() {
  static ShowTimeConfig config;

  return config;
}

static NSMapTable<UITouch *, UILabel *> *touchViews() {
  static NSMapTable<UITouch *, UILabel *> *touchViews = [NSMapTable strongToStrongObjectsMapTable];

  return touchViews;
}

static bool shouldEnable() {
  switch (showTimeConfig().enabled) {
    case ShowTimeEnabled::Always:
      return true;

    case ShowTimeEnabled::Never:
      return false;

    case ShowTimeEnabled::DebugOnly:
#if DEBUG
      return true;
#else
      return false;
#endif
  }
}

static CGRect frameForTouch(UITouch *touch, UIView *view) {
  const auto &config = showTimeConfig();
  CGPoint location = [touch locationInView:view];

  return CGRectMake(location.x - config.size / 2, location.y - config.size / 2, config.size, config.size);
}

static UILabel *createTouchView(UITouch *touch, UIView *view) {
  const auto &config = showTimeConfig();
  UILabel *touchView = [[UILabel alloc] initWithFrame:frameForTouch(touch, view)];

  touchView.layer.cornerRadius = config.size / 2;
  touchView.layer.borderColor = config.strokeColor.CGColor;
  touchView.layer.borderWidth = config.strokeWidth;
  touchView.backgroundColor = config.fillColor ?: [config.strokeColor colorWithAlphaComponent:0.5];
  touchView.text = config.shouldShowMultipleTapCount && touch.tapCount > 1 ? @(touch.tapCount).stringValue : nil;
  touchView.textAlignment = NSTextAlignmentCenter;
  touchView.textColor = config.multipleTapCountTextColor;
  touchView.font = config.multipleTapCountTextFont;
  touchView.clipsToBounds = YES;
  touchView.userInteractionEnabled = NO;

  return touchView;
}

static void updateTouchView(UILabel *touchView, UITouch *touch, UIView *view) {
  touchView.frame = frameForTouch(touch, view);

  if (showTimeConfig().shouldShowForce) {
    CGFloat normalizedForce = touch.maximumPossibleForce > 0 ? touch.force / touch.maximumPossibleForce : 0;
    CGFloat scale = 1 + (0.5 * normalizedForce);

    [CATransaction begin];
    [CATransaction setDisableActions:YES];

    touchView.layer.transform = CATransform3DMakeScale(scale, scale, 0);

    [CATransaction setDisableActions:NO];
    [CATransaction commit];
  }
}

static void disappear(UILabel *touchView) {
  const auto &config = showTimeConfig();
  ShowTimeDisappearAnimation animation = config.disappearAnimation;

  [UIView animateWithDuration:0.2
      delay:config.disappearDelay
      options:UIViewAnimationOptionBeginFromCurrentState
      animations:^{
        switch (animation) {
          case ShowTimeDisappearAnimation::Standard:
            touchView.alpha = 0;
            touchView.transform = CGAffineTransformMakeScale(0.85, 0.85);
            break;

          case ShowTimeDisappearAnimation::ScaleDown:
            touchView.transform = CGAffineTransformMakeScale(0.01, 0.01);
            break;

          case ShowTimeDisappearAnimation::ScaleUp:
            touchView.alpha = 0;
            touchView.transform = CGAffineTransformMakeScale(1.5, 1.5);
            break;
        }
      }
      completion:^(BOOL finished) {
        [touchView removeFromSuperview];
      }];
}

static void removeTouchView(UITouch *touch) {
  UILabel *touchView = [touchViews() objectForKey:touch];

  if (touchView == nil) {
    return;
  }

  disappear(touchView);

  [touchViews() removeObjectForKey:touch];
}

@implementation UIWindow (RNShowTime)

// ShowTime starts showing touches as soon as the app launches,
// without needing any setup, so the swizzling happens on load.
// The module calls `showTimeConfig()` from this file,
// which keeps the linker from stripping this category.
+ (void)load {
  static dispatch_once_t onceToken;

  dispatch_once(&onceToken, ^{
    Method original = class_getInstanceMethod(self, @selector(sendEvent:));
    Method swizzled = class_getInstanceMethod(self, @selector(rnshowtime_sendEvent:));

    method_exchangeImplementations(original, swizzled);
  });
}

- (void)rnshowtime_sendEvent:(UIEvent *)event {
  [self rnshowtime_sendEvent:event];

  if (!shouldEnable()) {
    for (UITouch *touch in touchViews().keyEnumerator.allObjects) {
      removeTouchView(touch);
    }

    return;
  }

  for (UITouch *touch in event.allTouches) {
    if (showTimeConfig().shouldIgnoreApplePencilEvents && touch.type == UITouchTypePencil) {
      continue;
    }

    switch (touch.phase) {
      case UITouchPhaseBegan: {
        // Fixes a bug in iOS 13.4 which sends duplicated touch events with a pointer
        if ([touchViews() objectForKey:touch] != nil) {
          break;
        }

        UILabel *touchView = createTouchView(touch, self);

        [self addSubview:touchView];
        [touchViews() setObject:touchView forKey:touch];

        break;
      }

      case UITouchPhaseMoved:
      case UITouchPhaseStationary: {
        UILabel *touchView = [touchViews() objectForKey:touch];

        if (touchView != nil) {
          updateTouchView(touchView, touch, self);
        }

        break;
      }

      case UITouchPhaseEnded:
      case UITouchPhaseCancelled:
        removeTouchView(touch);
        break;

      default:
        break;
    }
  }
}

@end
