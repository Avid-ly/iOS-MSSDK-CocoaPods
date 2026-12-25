// MSSDK discovers adapters by class name. Keep a linker reference even when
// the game does not reference their APIs. No +load hook or SDK initialization.
#define RETAIN_CLASS(name) \
    extern const char class_##name __asm__("_OBJC_CLASS_$_" #name); \
    __attribute__((used)) static const void *const keep_##name = &class_##name

RETAIN_CLASS(MSSDK);
RETAIN_CLASS(ALAd);
RETAIN_CLASS(ALBidMachineMediationAdapter);
RETAIN_CLASS(ALBigoAdsMediationAdapter);
RETAIN_CLASS(ALByteDanceMediationAdapter);
RETAIN_CLASS(ALChartboostMediationAdapter);
RETAIN_CLASS(ALFacebookMediationAdapter);
RETAIN_CLASS(ALGoogleMediationAdapter);
RETAIN_CLASS(ALGoogleAdManagerMediationAdapter);
RETAIN_CLASS(ALInMobiMediationAdapter);
RETAIN_CLASS(ALInneractiveMediationAdapter);
RETAIN_CLASS(ALIronSourceMediationAdapter);
RETAIN_CLASS(ALMintegralMediationAdapter);
RETAIN_CLASS(ALMolocoMediationAdapter);
RETAIN_CLASS(ALUnityAdsMediationAdapter);
RETAIN_CLASS(ALVungleMediationAdapter);
