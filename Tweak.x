#import <UIKit/UIKit.h>
#import <CoreFoundation/CoreFoundation.h>
#import <substrate.h>

#define ALERT_MARKER @"/var/mobile/Library/Preferences/com.t0nchi7.olddockenabler.showalert"

#pragma mark - SBUseOldDock / SBDidShowReorderText

static Boolean (*orig_CFPreferencesGetAppBooleanValue)(
    CFStringRef key,
    CFStringRef applicationID,
    Boolean *keyExistsAndHasValidFormat
);

static Boolean replaced_CFPreferencesGetAppBooleanValue(
    CFStringRef key,
    CFStringRef applicationID,
    Boolean *keyExistsAndHasValidFormat
) {
    if (key && CFEqual(key,CFSTR("SBUseOldDock"))) {
        if (keyExistsAndHasValidFormat)
            *keyExistsAndHasValidFormat = true;

        return true;
    }

    if (key && CFEqual(key,CFSTR("SBDidShowReorderText"))) {
        if (keyExistsAndHasValidFormat)
            *keyExistsAndHasValidFormat = true;

        return true;
    }

    return orig_CFPreferencesGetAppBooleanValue(
        key,
        applicationID,
        keyExistsAndHasValidFormat
    );
}

static CFPropertyListRef (*orig_CFPreferencesCopyAppValue)(
    CFStringRef key,
    CFStringRef applicationID
);

static CFPropertyListRef replaced_CFPreferencesCopyAppValue(
    CFStringRef key,
    CFStringRef applicationID
) {
    if (key && CFEqual(key,CFSTR("SBUseOldDock"))) {
        return CFRetain(kCFBooleanTrue);
    }

    if (key && CFEqual(key,CFSTR("SBDidShowReorderText"))) {
        return CFRetain(kCFBooleanTrue);
    }

    return orig_CFPreferencesCopyAppValue(
        key,
        applicationID
    );
}

#pragma mark - Installation alert

@interface NoLabelsAlertHandler : NSObject
- (void)iconsDidShow:(NSNotification *)notification;
@end

@implementation NoLabelsAlertHandler

- (void)iconsDidShow:(NSNotification *)notification
{
    NSFileManager *fileManager = [NSFileManager defaultManager];

    if (![fileManager fileExistsAtPath:ALERT_MARKER])
        return;

    // Lo eliminamos antes de mostrar la alerta.
    // Así solo se muestra una vez.
    [fileManager removeItemAtPath:ALERT_MARKER error:nil];

    UIAlertView *alert = [[UIAlertView alloc]
        initWithTitle:@"OldDockEnabler"
        message:@"Old Dock enabled successfully. This enables an alternate Dock BG and icon reflections."
        delegate:nil
        cancelButtonTitle:@"OK"
        otherButtonTitles:nil];

    [alert show];
    [alert release];
}

@end

static NoLabelsAlertHandler *alertHandler = nil;

#pragma mark - Constructor

%ctor {
    MSHookFunction(
        (void *)CFPreferencesGetAppBooleanValue,
        (void *)replaced_CFPreferencesGetAppBooleanValue,
        (void **)&orig_CFPreferencesGetAppBooleanValue
    );

    MSHookFunction(
        (void *)CFPreferencesCopyAppValue,
        (void *)replaced_CFPreferencesCopyAppValue,
        (void **)&orig_CFPreferencesCopyAppValue
    );

    alertHandler = [[NoLabelsAlertHandler alloc] init];

    [[NSNotificationCenter defaultCenter]
        addObserver:alertHandler
        selector:@selector(iconsDidShow:)
        name:@"SBUIControllerIconsDidShowNotification"
        object:nil];
}