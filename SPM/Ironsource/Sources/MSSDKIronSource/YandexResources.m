#import <Foundation/Foundation.h>

// YandexMobileAds 8.1.0 looks up this class by its Objective-C name.
// Return the pod's original bundle inside our SwiftPM resource bundle.
@interface MACSwiftBundleProvider : NSObject
- (NSBundle *)provideBundle;
@end

@implementation MACSwiftBundleProvider
- (NSBundle *)provideBundle {
    NSURL *url = [SWIFTPM_MODULE_BUNDLE URLForResource:@"MobileAdsBundle" withExtension:@"bundle"];
    return url ? [NSBundle bundleWithURL:url] : SWIFTPM_MODULE_BUNDLE;
}
@end
