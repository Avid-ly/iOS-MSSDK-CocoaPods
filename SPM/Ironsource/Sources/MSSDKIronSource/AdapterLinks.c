// MSSDK discovers adapters by class name. Keep a linker reference even when
// the game does not reference their APIs. No +load hook or SDK initialization.
#define RETAIN_CLASS(name) \
    extern const char class_##name __asm__("_OBJC_CLASS_$_" #name); \
    __attribute__((used)) static const void *const keep_##name = &class_##name

RETAIN_CLASS(MSSDK);
RETAIN_CLASS(IronSource);
RETAIN_CLASS(ISAdMobAdapter);
RETAIN_CLASS(ISAppLovinAdapter);
RETAIN_CLASS(ISBidMachineAdapter);
RETAIN_CLASS(ISBigoAdapter);
RETAIN_CLASS(ISChartboostAdapter);
RETAIN_CLASS(ISFacebookAdapter);
RETAIN_CLASS(ISFyberAdapter);
RETAIN_CLASS(ISInMobiAdapter);
RETAIN_CLASS(ISMintegralAdapter);
RETAIN_CLASS(ISPangleAdapter);
RETAIN_CLASS(ISUnityAdsAdapter);
RETAIN_CLASS(ISVungleAdapter);
RETAIN_CLASS(ISYandexAdapter);
