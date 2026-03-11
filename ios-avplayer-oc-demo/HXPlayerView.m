#import "HXPlayerView.h"
#import <AVFoundation/AVFoundation.h>

@interface HXPlayerView ()

@property (nonatomic, strong) AVPlayer *player;
@property (nonatomic, strong) AVPlayerLayer *playerLayer;
@property (nonatomic, strong) AVPlayerItem *playerItem;
@property (nonatomic, strong) id timeObserver;

@property (nonatomic, strong) UIView *controlContainer;
@property (nonatomic, strong) UIButton *playButton;
@property (nonatomic, strong) UIButton *fullScreenButton;
@property (nonatomic, strong) UISlider *progressSlider;
@property (nonatomic, strong) UIProgressView *bufferProgressView;
@property (nonatomic, strong) UILabel *currentTimeLabel;
@property (nonatomic, strong) UILabel *totalTimeLabel;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UIActivityIndicatorView *loadingView;

@property (nonatomic, assign) BOOL isDragging;
@property (nonatomic, assign) BOOL isPlaying;

@end

@implementation HXPlayerView

+ (Class)layerClass {
    return [AVPlayerLayer class];
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupUI];
        [self setupAudioSession];
        self.backgroundColor = [UIColor blackColor];
    }
    return self;
}

- (void)dealloc {
    [self removeObservers];
}

- (AVPlayerLayer *)playerLayer {
    return (AVPlayerLayer *)self.layer;
}

- (void)setupUI {
    self.controlContainer = [[UIView alloc] init];
    self.controlContainer.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.45];
    self.controlContainer.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:self.controlContainer];

    self.playButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.playButton setTitle:@"播放" forState:UIControlStateNormal];
    [self.playButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.playButton.translatesAutoresizingMaskIntoConstraints = NO;
    [self.playButton addTarget:self action:@selector(playButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.controlContainer addSubview:self.playButton];

    self.fullScreenButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.fullScreenButton setTitle:@"全屏" forState:UIControlStateNormal];
    [self.fullScreenButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.fullScreenButton.translatesAutoresizingMaskIntoConstraints = NO;
    [self.fullScreenButton addTarget:self action:@selector(fullScreenButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.controlContainer addSubview:self.fullScreenButton];

    self.currentTimeLabel = [[UILabel alloc] init];
    self.currentTimeLabel.text = @"00:00";
    self.currentTimeLabel.textColor = [UIColor whiteColor];
    self.currentTimeLabel.font = [UIFont monospacedDigitSystemFontOfSize:12 weight:UIFontWeightRegular];
    self.currentTimeLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.controlContainer addSubview:self.currentTimeLabel];

    self.totalTimeLabel = [[UILabel alloc] init];
    self.totalTimeLabel.text = @"00:00";
    self.totalTimeLabel.textColor = [UIColor whiteColor];
    self.totalTimeLabel.font = [UIFont monospacedDigitSystemFontOfSize:12 weight:UIFontWeightRegular];
    self.totalTimeLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.controlContainer addSubview:self.totalTimeLabel];

    self.bufferProgressView = [[UIProgressView alloc] initWithProgressViewStyle:UIProgressViewStyleDefault];
    self.bufferProgressView.progressTintColor = [[UIColor whiteColor] colorWithAlphaComponent:0.5];
    self.bufferProgressView.trackTintColor = [[UIColor darkGrayColor] colorWithAlphaComponent:0.4];
    self.bufferProgressView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.controlContainer addSubview:self.bufferProgressView];

    self.progressSlider = [[UISlider alloc] init];
    self.progressSlider.minimumValue = 0.0f;
    self.progressSlider.maximumValue = 1.0f;
    self.progressSlider.translatesAutoresizingMaskIntoConstraints = NO;
    [self.progressSlider addTarget:self action:@selector(sliderTouchDown:) forControlEvents:UIControlEventTouchDown];
    [self.progressSlider addTarget:self action:@selector(sliderValueChanged:) forControlEvents:UIControlEventValueChanged];
    [self.progressSlider addTarget:self action:@selector(sliderTouchUp:) forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside | UIControlEventTouchCancel];
    [self.controlContainer addSubview:self.progressSlider];

    self.statusLabel = [[UILabel alloc] init];
    self.statusLabel.text = @"准备中";
    self.statusLabel.textColor = [UIColor whiteColor];
    self.statusLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    self.statusLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:self.statusLabel];

    self.loadingView = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleLarge];
    self.loadingView.color = [UIColor whiteColor];
    self.loadingView.hidesWhenStopped = YES;
    self.loadingView.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:self.loadingView];

    [NSLayoutConstraint activateConstraints:@[
        [self.controlContainer.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
        [self.controlContainer.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
        [self.controlContainer.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
        [self.controlContainer.heightAnchor constraintEqualToConstant:56.0],

        [self.playButton.leadingAnchor constraintEqualToAnchor:self.controlContainer.leadingAnchor constant:12.0],
        [self.playButton.centerYAnchor constraintEqualToAnchor:self.controlContainer.centerYAnchor],
        [self.playButton.widthAnchor constraintEqualToConstant:44.0],

        [self.fullScreenButton.trailingAnchor constraintEqualToAnchor:self.controlContainer.trailingAnchor constant:-12.0],
        [self.fullScreenButton.centerYAnchor constraintEqualToAnchor:self.controlContainer.centerYAnchor],
        [self.fullScreenButton.widthAnchor constraintEqualToConstant:44.0],

        [self.currentTimeLabel.leadingAnchor constraintEqualToAnchor:self.playButton.trailingAnchor constant:8.0],
        [self.currentTimeLabel.centerYAnchor constraintEqualToAnchor:self.controlContainer.centerYAnchor],
        [self.currentTimeLabel.widthAnchor constraintEqualToConstant:44.0],

        [self.totalTimeLabel.trailingAnchor constraintEqualToAnchor:self.fullScreenButton.leadingAnchor constant:-8.0],
        [self.totalTimeLabel.centerYAnchor constraintEqualToAnchor:self.controlContainer.centerYAnchor],
        [self.totalTimeLabel.widthAnchor constraintEqualToConstant:44.0],

        [self.bufferProgressView.leadingAnchor constraintEqualToAnchor:self.currentTimeLabel.trailingAnchor constant:8.0],
        [self.bufferProgressView.trailingAnchor constraintEqualToAnchor:self.totalTimeLabel.leadingAnchor constant:-8.0],
        [self.bufferProgressView.centerYAnchor constraintEqualToAnchor:self.controlContainer.centerYAnchor],

        [self.progressSlider.leadingAnchor constraintEqualToAnchor:self.bufferProgressView.leadingAnchor],
        [self.progressSlider.trailingAnchor constraintEqualToAnchor:self.bufferProgressView.trailingAnchor],
        [self.progressSlider.centerYAnchor constraintEqualToAnchor:self.bufferProgressView.centerYAnchor],

        [self.statusLabel.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
        [self.statusLabel.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],

        [self.loadingView.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
        [self.loadingView.centerYAnchor constraintEqualToAnchor:self.centerYAnchor constant:-28.0]
    ]];
}

- (void)setupAudioSession {
    NSError *error = nil;
    [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryPlayback error:&error];
    [[AVAudioSession sharedInstance] setActive:YES error:&error];
}

- (void)playWithURL:(NSURL *)url {
    if (!url) {
        return;
    }

    [self stop];

    self.playerItem = [AVPlayerItem playerItemWithURL:url];
    self.player = [AVPlayer playerWithPlayerItem:self.playerItem];
    self.playerLayer.player = self.player;
    self.playerLayer.videoGravity = AVLayerVideoGravityResizeAspect;

    [self addObservers];

    self.statusLabel.text = @"加载中...";
    [self.loadingView startAnimating];
}

- (void)play {
    if (!self.player) {
        return;
    }
    [self.player play];
    self.isPlaying = YES;
    [self.playButton setTitle:@"暂停" forState:UIControlStateNormal];
    self.statusLabel.hidden = YES;
}

- (void)pause {
    if (!self.player) {
        return;
    }
    [self.player pause];
    self.isPlaying = NO;
    [self.playButton setTitle:@"播放" forState:UIControlStateNormal];
    self.statusLabel.hidden = NO;
    self.statusLabel.text = @"已暂停";
}

- (void)stop {
    if (self.player) {
        [self.player pause];
    }
    [self removeObservers];
    self.playerLayer.player = nil;
    self.player = nil;
    self.playerItem = nil;
    self.isPlaying = NO;
    self.progressSlider.value = 0.0f;
    self.bufferProgressView.progress = 0.0f;
    self.currentTimeLabel.text = @"00:00";
    self.totalTimeLabel.text = @"00:00";
    [self.playButton setTitle:@"播放" forState:UIControlStateNormal];
    [self.loadingView stopAnimating];
    self.statusLabel.hidden = NO;
    self.statusLabel.text = @"已停止";
}

- (void)addObservers {
    if (!self.playerItem) {
        return;
    }

    [self.playerItem addObserver:self forKeyPath:@"status" options:NSKeyValueObservingOptionNew context:nil];
    [self.playerItem addObserver:self forKeyPath:@"loadedTimeRanges" options:NSKeyValueObservingOptionNew context:nil];
    [self.playerItem addObserver:self forKeyPath:@"playbackBufferEmpty" options:NSKeyValueObservingOptionNew context:nil];
    [self.playerItem addObserver:self forKeyPath:@"playbackLikelyToKeepUp" options:NSKeyValueObservingOptionNew context:nil];

    __weak typeof(self) weakSelf = self;
    self.timeObserver = [self.player addPeriodicTimeObserverForInterval:CMTimeMake(1, 2)
                                                                  queue:dispatch_get_main_queue()
                                                             usingBlock:^(CMTime time) {
        [weakSelf syncPlaybackProgress];
    }];

    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(playbackDidFinish:)
                                                 name:AVPlayerItemDidPlayToEndTimeNotification
                                               object:self.playerItem];
}

- (void)removeObservers {
    @try {
        if (self.playerItem) {
            [self.playerItem removeObserver:self forKeyPath:@"status"];
            [self.playerItem removeObserver:self forKeyPath:@"loadedTimeRanges"];
            [self.playerItem removeObserver:self forKeyPath:@"playbackBufferEmpty"];
            [self.playerItem removeObserver:self forKeyPath:@"playbackLikelyToKeepUp"];
        }
    } @catch (__unused NSException *exception) {
    }

    if (self.timeObserver && self.player) {
        [self.player removeTimeObserver:self.timeObserver];
        self.timeObserver = nil;
    }

    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)observeValueForKeyPath:(NSString *)keyPath
                      ofObject:(id)object
                        change:(NSDictionary<NSKeyValueChangeKey,id> *)change
                       context:(void *)context {
    if (object != self.playerItem) {
        return;
    }

    if ([keyPath isEqualToString:@"status"]) {
        if (self.playerItem.status == AVPlayerItemStatusReadyToPlay) {
            [self.loadingView stopAnimating];
            NSTimeInterval duration = CMTimeGetSeconds(self.playerItem.duration);
            self.totalTimeLabel.text = [self timeStringWithSeconds:duration];
            self.statusLabel.text = @"已就绪";
            [self play];
        } else if (self.playerItem.status == AVPlayerItemStatusFailed) {
            [self.loadingView stopAnimating];
            self.statusLabel.hidden = NO;
            self.statusLabel.text = @"播放失败";
        }
    } else if ([keyPath isEqualToString:@"loadedTimeRanges"]) {
        [self updateBufferProgress];
    } else if ([keyPath isEqualToString:@"playbackBufferEmpty"]) {
        if (self.playerItem.playbackBufferEmpty) {
            self.statusLabel.hidden = NO;
            self.statusLabel.text = @"缓冲中...";
            [self.loadingView startAnimating];
        }
    } else if ([keyPath isEqualToString:@"playbackLikelyToKeepUp"]) {
        if (self.playerItem.playbackLikelyToKeepUp) {
            [self.loadingView stopAnimating];
            self.statusLabel.hidden = YES;
            if (self.isPlaying) {
                [self.player play];
            }
        }
    }
}

- (void)syncPlaybackProgress {
    if (self.isDragging || !self.playerItem) {
        return;
    }

    NSTimeInterval current = CMTimeGetSeconds(self.player.currentTime);
    NSTimeInterval duration = CMTimeGetSeconds(self.playerItem.duration);

    if (isfinite(duration) && duration > 0) {
        self.progressSlider.value = current / duration;
        self.currentTimeLabel.text = [self timeStringWithSeconds:current];
        self.totalTimeLabel.text = [self timeStringWithSeconds:duration];
    }
}

- (void)updateBufferProgress {
    NSArray<NSValue *> *timeRanges = self.playerItem.loadedTimeRanges;
    if (timeRanges.count == 0) {
        return;
    }

    CMTimeRange range = [timeRanges.firstObject CMTimeRangeValue];
    NSTimeInterval start = CMTimeGetSeconds(range.start);
    NSTimeInterval duration = CMTimeGetSeconds(range.duration);
    NSTimeInterval totalBuffer = start + duration;
    NSTimeInterval totalDuration = CMTimeGetSeconds(self.playerItem.duration);

    if (isfinite(totalDuration) && totalDuration > 0) {
        self.bufferProgressView.progress = totalBuffer / totalDuration;
    }
}

- (void)playbackDidFinish:(NSNotification *)notification {
    __unused NSNotification *unusedNotification = notification;
    __weak typeof(self) weakSelf = self;
    [self.player seekToTime:kCMTimeZero completionHandler:^(BOOL finished) {
        if (finished) {
            [weakSelf play];
        }
    }];
}

- (void)playButtonTapped:(UIButton *)sender {
    __unused UIButton *unusedSender = sender;
    if (self.isPlaying) {
        [self pause];
    } else {
        [self play];
    }
}

- (void)fullScreenButtonTapped:(UIButton *)sender {
    __unused UIButton *unusedSender = sender;
    if (self.fullScreenTappedHandler) {
        self.fullScreenTappedHandler();
    }
}

- (void)sliderTouchDown:(UISlider *)slider {
    __unused UISlider *unusedSlider = slider;
    self.isDragging = YES;
}

- (void)sliderValueChanged:(UISlider *)slider {
    NSTimeInterval total = CMTimeGetSeconds(self.playerItem.duration);
    if (isfinite(total) && total > 0) {
        NSTimeInterval current = slider.value * total;
        self.currentTimeLabel.text = [self timeStringWithSeconds:current];
    }
}

- (void)sliderTouchUp:(UISlider *)slider {
    NSTimeInterval total = CMTimeGetSeconds(self.playerItem.duration);
    if (isfinite(total) && total > 0) {
        NSTimeInterval target = slider.value * total;
        CMTime seekTime = CMTimeMakeWithSeconds(target, NSEC_PER_SEC);
        __weak typeof(self) weakSelf = self;
        [self.player seekToTime:seekTime completionHandler:^(__unused BOOL finished) {
            weakSelf.isDragging = NO;
        }];
    } else {
        self.isDragging = NO;
    }
}

- (NSString *)timeStringWithSeconds:(NSTimeInterval)seconds {
    if (!isfinite(seconds) || seconds < 0) {
        return @"00:00";
    }

    NSInteger totalSeconds = (NSInteger)round(seconds);
    NSInteger minutes = totalSeconds / 60;
    NSInteger remainSeconds = totalSeconds % 60;
    return [NSString stringWithFormat:@"%02ld:%02ld", (long)minutes, (long)remainSeconds];
}

@end
