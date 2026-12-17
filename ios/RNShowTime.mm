#import "RNShowTime.h"
#import "RNShowTimeTouches.h"

#import <React/RCTConvert.h>

@implementation RNShowTime

RCT_EXPORT_MODULE(ShowTime)

- (void)configure:(JS::NativeShowTime::NativeShowTimeOptions &)config {
  const auto configCopy = config;

  dispatch_async(dispatch_get_main_queue(), ^{
    auto &showTime = showTimeConfig();

    if (configCopy.enabled() != nil) {
      NSString *enabled = configCopy.enabled();

      if ([enabled isEqualToString:@"always"]) {
        showTime.enabled = ShowTimeEnabled::Always;
      } else if ([enabled isEqualToString:@"never"]) {
        showTime.enabled = ShowTimeEnabled::Never;
      } else if ([enabled isEqualToString:@"debugOnly"]) {
        showTime.enabled = ShowTimeEnabled::DebugOnly;
      }
    }

    if (configCopy.fillColorAuto().has_value() && configCopy.fillColorAuto().value()) {
      showTime.fillColor = nil;
    } else if (configCopy.fillColor().has_value()) {
      UIColor *color = [RCTConvert UIColor:@(configCopy.fillColor().value())];

      if (color != nil) {
        showTime.fillColor = color;
      }
    }

    if (configCopy.strokeColor().has_value()) {
      UIColor *color = [RCTConvert UIColor:@(configCopy.strokeColor().value())];

      if (color != nil) {
        showTime.strokeColor = color;
      }
    }

    if (configCopy.strokeWidth().has_value()) {
      showTime.strokeWidth = configCopy.strokeWidth().value();
    }

    if (configCopy.size().has_value()) {
      showTime.size = configCopy.size().value();
    }

    if (configCopy.disappearAnimation() != nil) {
      NSString *animation = configCopy.disappearAnimation();

      if ([animation isEqualToString:@"standard"]) {
        showTime.disappearAnimation = ShowTimeDisappearAnimation::Standard;
      } else if ([animation isEqualToString:@"scaleDown"]) {
        showTime.disappearAnimation = ShowTimeDisappearAnimation::ScaleDown;
      } else if ([animation isEqualToString:@"scaleUp"]) {
        showTime.disappearAnimation = ShowTimeDisappearAnimation::ScaleUp;
      }
    }

    if (configCopy.disappearDelay().has_value()) {
      showTime.disappearDelay = configCopy.disappearDelay().value();
    }

    if (configCopy.shouldShowMultipleTapCount().has_value()) {
      showTime.shouldShowMultipleTapCount = configCopy.shouldShowMultipleTapCount().value();
    }

    if (configCopy.multipleTapCountTextColor().has_value()) {
      UIColor *color = [RCTConvert UIColor:@(configCopy.multipleTapCountTextColor().value())];

      if (color != nil) {
        showTime.multipleTapCountTextColor = color;
      }
    }

    if (configCopy.shouldShowForce().has_value()) {
      showTime.shouldShowForce = configCopy.shouldShowForce().value();
    }

    if (configCopy.shouldIgnoreApplePencilEvents().has_value()) {
      showTime.shouldIgnoreApplePencilEvents = configCopy.shouldIgnoreApplePencilEvents().value();
    }
  });
}

- (std::shared_ptr<facebook::react::TurboModule>)getTurboModule:
  (const facebook::react::ObjCTurboModule::InitParams &)params
{
  return std::make_shared<facebook::react::NativeShowTimeSpecJSI>(params);
}

@end
