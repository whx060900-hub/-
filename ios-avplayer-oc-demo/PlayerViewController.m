#import "PlayerViewController.h"
#import "HXPlayerView.h"

@interface PlayerViewController ()

@property (nonatomic, strong) HXPlayerView *playerView;

@end

@implementation PlayerViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.title = @"OC 播放器";

    [self setupPlayerView];
    [self loadDemoVideo];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];

    CGFloat width = CGRectGetWidth(self.view.bounds);
    CGFloat topInset = self.view.safeAreaInsets.top;
    self.playerView.frame = CGRectMake(0, topInset + 40.0, width, width * 9.0 / 16.0);
}

- (void)setupPlayerView {
    self.playerView = [[HXPlayerView alloc] initWithFrame:CGRectZero];

    __weak typeof(self) weakSelf = self;
    self.playerView.fullScreenTappedHandler = ^{
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"全屏按钮"
                                                                       message:@"这里预留横竖屏切换逻辑，你后续可以接旋转、模态全屏或自定义转场。"
                                                                preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"知道了" style:UIAlertActionStyleDefault handler:nil]];
        [weakSelf presentViewController:alert animated:YES completion:nil];
    };

    [self.view addSubview:self.playerView];
}

- (void)loadDemoVideo {
    NSURL *url = [NSURL URLWithString:@"https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_ts/master.m3u8"];
    [self.playerView playWithURL:url];
}

- (void)dealloc {
    [self.playerView stop];
}

@end
