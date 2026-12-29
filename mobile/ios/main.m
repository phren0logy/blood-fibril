// The smallest app around Blood's stock controller. Testing only: it browses an
// invented catalogue copied from the app bundle into this app's own container.
#import "BloodViewController.h"

@interface FibrilTrial : UIResponder <UIApplicationDelegate>
@property(nonatomic) UIWindow *window;
@end

@implementation FibrilTrial
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)options {
    NSFileManager *files = NSFileManager.defaultManager;
    NSError *error = nil;
    NSURL *support = [files URLForDirectory:NSApplicationSupportDirectory inDomain:NSUserDomainMask appropriateForURL:nil create:YES error:&error];
    NSURL *lab = [support URLByAppendingPathComponent:@"FibrilLab"];
    NSURL *sample = [NSBundle.mainBundle URLForResource:@"FibrilLab" withExtension:nil];
    if (!support || (![files fileExistsAtPath:lab.path] && (!sample || ![files copyItemAtURL:sample toURL:lab error:&error]))) {
        NSLog(@"Cannot prepare the trial catalogue: %@", error);
        return NO;
    }
    setenv("FIBRIL_ISOLATED", "1", 1);
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.window.rootViewController = [[BloodViewController alloc] initWithSnapshotURL:[support URLByAppendingPathComponent:@"layouts"]];
    [self.window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char **argv) {
    @autoreleasepool { return UIApplicationMain(argc, argv, nil, NSStringFromClass(FibrilTrial.class)); }
}
