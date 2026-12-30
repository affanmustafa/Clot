// What `ui` and `std` don't have: the Open panel, a pop-up menu (both block until answered), and watching children.
#import <AppKit/AppKit.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#include <signal.h>
#include <sys/wait.h>

// `kind`: 0 apps (several), 1 a folder, 2 a script. Writes the chosen paths, one per line, and
// returns their length in bytes, or 0 when canceled.
uint64_t clot_open_panel(uint32_t kind, uint8_t *out, size_t cap) {
    @autoreleasepool {
        NSOpenPanel *panel = [NSOpenPanel openPanel];
        panel.canChooseFiles = kind != 1;
        panel.canChooseDirectories = kind == 1;
        panel.allowsMultipleSelection = kind == 0;
        panel.prompt = kind == 0 ? @"Add" : @"Choose";
        if (kind == 0) {
            panel.allowedContentTypes = @[ UTTypeApplicationBundle ];
            panel.directoryURL = [NSURL fileURLWithPath:@"/Applications" isDirectory:YES];
        } else {
            panel.directoryURL = NSFileManager.defaultManager.homeDirectoryForCurrentUser;
        }
        panel.message = kind == 0 ? @"Choose apps to add to this project."
            : kind == 1 ? @"Choose the folder this command runs in." : @"Choose a script to run.";
        if ([panel runModal] != NSModalResponseOK) return 0;
        size_t used = 0;
        for (NSURL *url in panel.URLs) {
            const char *path = url.fileSystemRepresentation;
            size_t n = strlen(path);
            if (strchr(path, '\n') || used + n + 1 > cap) continue;
            if (used) out[used++] = '\n';
            memcpy(out + used, path, n);
            used += n;
        }
        return used;
    }
}

@interface ClotMenuTarget : NSObject
@property(nonatomic) int32_t picked;
@end
@implementation ClotMenuTarget
- (void)pick:(NSMenuItem *)item { self.picked = (int32_t)item.tag; }
@end

// Shows `labels` (one per line) over the button at `x`, `y`, measured in points from the window's top
// left, with `checked` ticked and under the pointer. Returns the picked index, or -1.
int32_t clot_pop_up(const uint8_t *labels, size_t len, uint32_t checked, float x, float y, float width) {
    @autoreleasepool {
        NSView *view = (NSApp.keyWindow ?: NSApp.mainWindow).contentView;
        NSString *all = [[NSString alloc] initWithBytes:labels length:len encoding:NSUTF8StringEncoding];
        if (!view || !all) return -1;
        ClotMenuTarget *target = [ClotMenuTarget new];
        target.picked = -1;
        NSMenu *menu = [NSMenu new];
        menu.minimumWidth = width;
        for (NSString *label in [all componentsSeparatedByString:@"\n"]) {
            NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:label action:@selector(pick:) keyEquivalent:@""];
            item.target = target;
            item.tag = menu.numberOfItems;
            item.state = (uint32_t)item.tag == checked ? NSControlStateValueOn : NSControlStateValueOff;
            [menu addItem:item];
        }
        NSMenuItem *over = checked < (uint32_t)menu.numberOfItems ? [menu itemAtIndex:checked] : nil;
        NSPoint at = NSMakePoint(x, view.isFlipped ? y : NSHeight(view.bounds) - y);
        [menu popUpMenuPositioningItem:over atLocation:at inView:view];
        return target.picked;
    }
}

// Children started for a launch. Blood's std starts them and lets go of them; these watch them without waiting.

// The exit code of child `pid`, 128 plus the signal that ended it, or -1 while it runs.
int32_t clot_exit_of(uint32_t pid) {
    int status = 0;
    pid_t got = waitpid((pid_t)pid, &status, WNOHANG);
    if (got == 0) return -1;
    if (got < 0) return 127;
    return WIFEXITED(status) ? WEXITSTATUS(status) : 128 + WTERMSIG(status);
}

// Clears up after child `pid` whenever it ends, and first asks it and everything it started to quit when `stop` is 1.
void clot_let_go(uint32_t pid, uint32_t stop) {
    if (pid <= 1) return;
    if (stop) kill(-(pid_t)pid, SIGTERM);
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
        int status;
        while (waitpid((pid_t)pid, &status, 0) < 0 && errno == EINTR) {}
    });
}

// Gets Clot out of the way, like Hide in its app menu.
void clot_hide(void) { [NSApp hide:nil]; }
