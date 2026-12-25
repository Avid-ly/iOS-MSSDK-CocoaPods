// MSSDK discovers adapters by class name. Keep a linker reference even when
// the game does not reference their APIs. No +load hook or SDK initialization.
#define RETAIN_CLASS(name) \
    extern const char class_##name __asm__("_OBJC_CLASS_$_" #name); \
    __attribute__((used)) static const void *const keep_##name = &class_##name

RETAIN_CLASS(MSSDK);
RETAIN_CLASS(GADMobileAds);
RETAIN_CLASS(GADMediationAdapterAppLovin);
RETAIN_CLASS(GADMediationAdapterBidMachine);
RETAIN_CLASS(GADMediationAdapterChartboost);
RETAIN_CLASS(GADMediationAdapterFacebook);
RETAIN_CLASS(GADMediationAdapterFyber);
RETAIN_CLASS(GADMediationAdapterInMobi);
RETAIN_CLASS(GADMediationAdapterIronSource);
RETAIN_CLASS(GADMediationAdapterMintegral);
RETAIN_CLASS(GADMediationAdapterMoloco);
RETAIN_CLASS(GADMediationAdapterPangle);
RETAIN_CLASS(GADMediationAdapterUnity);
RETAIN_CLASS(GADMediationAdapterVungle);
