#import <UIKit/UIKit.h>
#import "SGSingController.h"

// Core ML falls back to CPU when Spotify is backgrounded. Stop the optional stem worker then,
// and resume it only if the user had explicitly enabled Sing before leaving the app.
static BOOL sg_resumeSingOnForeground;

%ctor {
    NSNotificationCenter *center = NSNotificationCenter.defaultCenter;
    [center addObserverForName:UIApplicationDidEnterBackgroundNotification
                        object:nil
                         queue:NSOperationQueue.mainQueue
                    usingBlock:^(NSNotification *note) {
        sg_resumeSingOnForeground = SGSingEnabled();
        if (sg_resumeSingOnForeground) SGSingSetEnabled(NO);
    }];
    [center addObserverForName:UIApplicationDidBecomeActiveNotification
                        object:nil
                         queue:NSOperationQueue.mainQueue
                    usingBlock:^(NSNotification *note) {
        BOOL resume = sg_resumeSingOnForeground;
        sg_resumeSingOnForeground = NO;
        if (resume && SGSingAvailable()) SGSingSetEnabled(YES);
    }];
}
