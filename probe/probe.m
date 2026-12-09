// 区分度探针：constructor 日志 + 主队列 block + objc_msgSend + UIWindow。
// 旧工具链(zig+lld)在 block/主队列派发这条路径必崩；苹果工具链必须全过。
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

static void mark(NSString *s) { NSLog(@"[PENPROBE] %@", s); }

__attribute__((constructor)) static void pen_ctor(void)
{
    mark(@"ctor");
    // objc_msgSend 路径
    NSString *t = [NSString stringWithUTF8String:"objc-ok"];
    mark(t);
    // 主队列 block 派发（区分度关键路径）
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        mark(@"block-fired");
        // UIKit 交互路径
        UIWindow *w = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
        w.windowLevel = UIWindowLevelAlert + 1;
        w.backgroundColor = [UIColor colorWithRed:0 green:0 blue:0 alpha:0.01];
        w.hidden = NO;
        mark(@"window-ok");
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            w.hidden = YES;
            mark(@"done-alive");
        });
    });
}
