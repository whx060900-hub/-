#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface HXPlayerView : UIView

@property (nonatomic, copy, nullable) void (^fullScreenTappedHandler)(void);

- (void)playWithURL:(NSURL *)url;
- (void)play;
- (void)pause;
- (void)stop;

@end

NS_ASSUME_NONNULL_END
