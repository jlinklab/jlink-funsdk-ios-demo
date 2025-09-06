//
//  JFSlideBabyMPlayMusicView.h
//   iCSee
//
//  Created by kevin on 2024/9/19.
//  Copyright © 2024 xiongmaitech. All rights reserved.
//

#import <UIKit/UIKit.h>
//#import "SlideToCloseView.h"
#import "MusicCtrlLisenManager.h"
#import "JFIntervalButton.h"
NS_ASSUME_NONNULL_BEGIN

@interface JFSlideBabyMPlayMusicView : UIView<UITableViewDelegate, UITableViewDataSource>
@property (nonatomic, strong) UITableView *musicTableView;
@property (nonatomic, strong) UIView *viewBottom;
@property (nonatomic, strong) JFIntervalButton *repeatButton;//循环模式按钮
@property (nonatomic, strong) JFIntervalButton *previousButton;// 上一首
@property (nonatomic, strong) JFIntervalButton *playPauseButton;// 播放暂停
@property (nonatomic, strong) JFIntervalButton *nextButton;// 下一首
@property (nonatomic, strong) JFIntervalButton *volumeButton;// 音量
@property (nonatomic, strong) UIImageView *imgSlider;
@property (nonatomic, strong) UISlider *volumeSlider;
@property (nonatomic, strong) UIButton *sliderBG;
@property (nonatomic, copy) NSString *devID;
@property (nonatomic, strong) MusicCtrlLisenManager *musicCtrlLisenManager;
- (void)refreshData;
- (void)stopListenMusicPlay;
@end

NS_ASSUME_NONNULL_END
