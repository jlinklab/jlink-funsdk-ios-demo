//
//  JFSlideBabyMPlayMusicView.m
//   iCSee
//
//  Created by kevin on 2024/9/19.
//  Copyright © 2024 xiongmaitech. All rights reserved.
//

#import "JFSlideBabyMPlayMusicView.h"
#import "JFMusicTableViewCell.h"
#import "PlayMusicCtrlManager.h"
#import "MusicCtrlManager.h"
//#import "SDKParser.h"

@interface JFSlideBabyMPlayMusicView ()<CustomEventCellDelegate>
@property (nonatomic, strong) MusicCtrlManager *musicCtrlManager;
@property (nonatomic, strong) PlayMusicCtrlManager *playMusicCtrlManager;
@property (nonatomic, strong) NSMutableArray *musicList;//用来显示的音乐列表
@property (nonatomic, strong) NSMutableArray *musicListPlay;//勾选的音乐列表

@end
@implementation JFSlideBabyMPlayMusicView
- (instancetype)initWithFrame:(CGRect)frame{
    self = [super initWithFrame:frame];
    if (self) {
         
    }
    
    return self;
}
- (void)buildUI {
    self.backgroundColor = UIColor.whiteColor;
    // 创建底部菜单栏
    [self setupBottomMenu];
    // 创建音乐列表
    [self addSubview:self.musicTableView];
    [self.musicTableView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).mas_offset(0);
        make.right.equalTo(self).mas_offset(-0);
        make.bottom.equalTo(self.viewBottom.mas_top).mas_offset(-10);
        make.top.equalTo(self);
    }];
    [self addSubview:self.sliderBG];  // 滑块背景按钮
    [self.sliderBG mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    // 音量滑块背景
    [self.sliderBG addSubview:self.imgSlider];
    
    // 音量滑块（隐藏）
    [self.imgSlider addSubview:self.volumeSlider];
    [self.imgSlider mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_greaterThanOrEqualTo(10);
        make.width.offset(73);
        make.height.mas_lessThanOrEqualTo(150);
        make.right.mas_equalTo(0);
        make.bottom.equalTo(self).mas_offset(-50-SafeArea_Bottom);
    }];
    [self.volumeSlider mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerX.mas_equalTo(self.imgSlider.mas_centerX);//
        make.centerY.mas_equalTo(self.imgSlider.mas_centerY);         // 垂直居中
        make.width.mas_equalTo(150);                         // 高度 150pt（竖直显示时 UISlider 的高度）
        make.height.mas_equalTo(30);
    }];
    
}

- (void)setupBottomMenu {
    [self addSubview:self.viewBottom];
    [self.viewBottom mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.mas_equalTo(0);
        make.height.mas_equalTo(60+SafeArea_Bottom);
    }];
    // 循环播放按钮
    [self.viewBottom addSubview:self.repeatButton];
    
    // 上一首按钮
    [self.viewBottom addSubview:self.previousButton];
    // 播放/暂停按钮
    [self.viewBottom addSubview:self.playPauseButton];
    // 下一首按钮
    [self.viewBottom addSubview:self.nextButton];
    // 音量按钮
    [self.viewBottom addSubview:self.volumeButton];
    
    
    [self.playPauseButton mas_remakeConstraints:^(MASConstraintMaker *make) {
         make.size.mas_equalTo(CGSizeMake(60, 60));
         make.centerX.equalTo(self.viewBottom);
         make.top.equalTo(self.viewBottom).mas_offset(0);
    }];
    [self.previousButton mas_remakeConstraints:^(MASConstraintMaker *make) {
         make.size.mas_equalTo(CGSizeMake(60, 60));
        make.right.mas_equalTo(self.playPauseButton.mas_left).mas_offset(-10);
         make.top.equalTo(self.viewBottom).mas_offset(0);
    }];
    [self.nextButton mas_remakeConstraints:^(MASConstraintMaker *make) {
         make.size.mas_equalTo(CGSizeMake(60, 60));
        make.left.mas_equalTo(self.playPauseButton.mas_right).mas_offset(10);
         make.top.equalTo(self.viewBottom).mas_offset(0);
    }];
    
    [self.repeatButton mas_remakeConstraints:^(MASConstraintMaker *make) {
         make.size.mas_equalTo(CGSizeMake(60, 60));
        make.left.mas_equalTo(10);
         make.top.equalTo(self.viewBottom).mas_offset(0);
    }];
    [self.volumeButton mas_remakeConstraints:^(MASConstraintMaker *make) {
         make.size.mas_equalTo(CGSizeMake(60, 60));
        make.right.mas_equalTo(-10);
         make.top.equalTo(self.viewBottom).mas_offset(0);
    }];
    
}
- (JFIntervalButton *)createButtonWithImage:(NSString *)imgName action:(SEL)action {
    JFIntervalButton *button = [JFIntervalButton buttonWithType:UIButtonTypeCustom];
    [button setImage:[UIImage imageNamed:imgName] forState:UIControlStateNormal];
    [button addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    return button;
}
#pragma mark - **************** request ****************

- (void)refreshData {
    [self buildUI];
    [self requestPlayInfo];
    [self hiddenSlider];
     
}

- (void)requestPlayInfo {
    WeakSelf(weakSelf);
    [SVProgressHUD show];
    [self.musicCtrlManager requestMusicCtrlWithDevice:self.devID completed:^(int result) {
        if (result >= 0) {
            [SVProgressHUD dismiss];
            [weakSelf updateSetPlayInfoEdit];
            [weakSelf configUpdate];
        }else{
            [SVProgressHUD showErrorWithStatus:[NSString stringWithFormat:@"获取 MusicCtrl error:%d",result]];
             
        }
         
    }];
    
    [self.musicCtrlLisenManager getDeviceMusicCtrlWithDevID:self.devID];
}

- (void)stopListenMusicPlay {
    [self.musicCtrlLisenManager StopUploadDeviceMusicCtrlState:self.devID];
}


- (void)updateSetPlayInfoEdit {
    self.playMusicCtrlManager.devID = self.devID;
    self.playMusicCtrlManager.dicCfg = [[NSMutableDictionary alloc] initWithDictionary:self.musicCtrlManager.dicCfg];
    
}
- (void)requestSetPlayInfoEdit {
    [self.playMusicCtrlManager setSelMusicNum:self.musicListPlay.count];
    [self.playMusicCtrlManager requestSavePlayMusicCtrlCompleted:^(int result) {
        if (result >= 0) {
//            [SVProgressHUD dismiss];
             
        }else{
            [SVProgressHUD showErrorWithStatus:[NSString stringWithFormat:@"保存 PlayMusicCtrl error:%d",result]];
        }
        
    }];
}
#pragma mark - **************** 数据处理 ****************

///配置变化更新数据源
- (void)configUpdate{
    //循环模式
    if ([self.musicCtrlManager loop] == 1) {
        self.repeatButton.selected = NO;
    } else if ([self.musicCtrlManager loop] == 0) {
        self.repeatButton.selected = YES;
    }
    // 播放状态
    if ([self.musicCtrlManager play] == 1) {
        self.playPauseButton.selected = YES;
    } else if ([self.musicCtrlManager play] == 0) {
        self.playPauseButton.selected = NO;
    }
    
    self.volumeSlider.value = [self.musicCtrlManager volume];
    if ([self.musicCtrlManager volume] == 0) {
        [self.volumeButton setImage:[UIImage imageNamed:@"player_icon_mute"] forState:UIControlStateNormal];
    } else {
        [self.volumeButton setImage:[UIImage imageNamed:@"player_icon_voice"] forState:UIControlStateNormal];
    }
    
    self.musicList = [NSMutableArray arrayWithArray:[self.musicCtrlManager MusicInfo]];
    [self updateMusiclistPlay];
    [self refreshBottomButtomStates];
    [self updateTableList];
    
}
- (void)updateMusiclistPlay {
    [self.musicListPlay removeAllObjects];
    for (NSDictionary *dic in self.musicList) {
        if ([[dic objectForKey:@"Select"] intValue] == 1) {
            [self.musicListPlay addObject:dic];
        }
    }
}

///更新列表
- (void)updateTableList{
    [self.musicTableView reloadData];
}


#pragma mark - **************** 底部 Bottom Menu Actions ****************

//循环模式
- (void)toggleRepeatMode:(UIButton *)sender {
    sender.selected = !sender.selected;
     
    int loop = sender.selected ? 0 : 1;
    [self.playMusicCtrlManager setLoop:loop];
    [self requestSetPlayInfoEdit];
//    [self.repeatButton setTitle:repeatTitle forState:UIControlStateNormal];
}
// 实现上一首功能
- (void)previousTrack {
    //找出当前播放的歌曲index
    int currentMusic = [self.musicCtrlManager music];
    int currentindex = 0;
    BOOL isFind = NO;
    // 遍历勾选歌曲中当前播放的index 在第几个，找出来赋值
    for (int i = 0; i < self.musicListPlay.count; i++) {
        NSDictionary *dic = self.musicListPlay[i];
        if ([[dic objectForKey:@"Index"] intValue] == currentMusic ) {
            currentindex = i;
            isFind = YES;
            break;
        }
    }
    if (!isFind) {// 如果没有找到，说明当前播放的歌曲已经被勾选出播放列表了
        // 从原始数据中找到这首
        int currentUnSelectIndex = 0;
        for (int i = 0; i < self.musicList.count; i++) {
            NSDictionary *dic = self.musicList[i];
            if ([[dic objectForKey:@"Index"] intValue] == currentMusic ) {
                currentUnSelectIndex = i;
                break;
            }
        }
        BOOL isCheck = NO;
        for (int i = currentUnSelectIndex; i >= 0; i--) {
            NSDictionary *dic = self.musicList[i];
            for (int j = 0; j < self.musicListPlay.count; j++) {
                NSDictionary *dicPlay = self.musicListPlay[j];
                if ([[dic objectForKey:@"Index"] intValue] == [[dicPlay objectForKey:@"Index"] intValue]) {
                    currentindex = j;
                    isCheck = YES;
                    break;
                }
            }
            if (isCheck) {
                break;
            }
            
        }
        if (!isCheck) {
            if (currentindex == 0) {
                currentindex = self.musicListPlay.count - 1;
                 
            }
        }
        
        
    } else {
        
        
        // 如果是第一首了，那就回到最后一首，不然就上一首
        if (currentindex == 0) {
            currentindex = self.musicListPlay.count - 1;
             
        } else {
            currentindex = currentindex - 1;
        }
    }
    [self scrollToSelectedCellIfNeeded:[NSIndexPath indexPathForRow:currentindex inSection:0] isDown:NO];

    //取出下一首的歌曲信息 并把歌曲的index 取出来 设置给设备，并刷新播放列表
    NSDictionary *dicNowPlayInfo = self.musicListPlay[currentindex];
    int nowPlayMusic = [[dicNowPlayInfo objectForKey:@"Index"] intValue];
    if (!self.playPauseButton.selected) {
        [self.musicCtrlManager setPlay:1];
        [self.playMusicCtrlManager setPlay:1];
        self.playPauseButton.selected = YES;
    }
    [self.musicCtrlManager setMusic:nowPlayMusic];
    [self.playMusicCtrlManager setMusic:nowPlayMusic];
    [self requestSetPlayInfoEdit];
    [self updateTableList];
}
// 实现播放或暂停的功能
- (void)togglePlayPause:(UIButton *)sender {
    if (self.musicListPlay.count == 0) {
        return;
    }
    sender.selected = !sender.selected;
     
    if (sender.selected) {
        [self.playMusicCtrlManager setPlay:1];
    } else {
        [self.playMusicCtrlManager setPlay:0];
    }
    [self requestSetPlayInfoEdit];
    
}
// 实现下一首功能
- (void)nextTrack {
    //找出当前播放的歌曲index
    int currentMusic = [self.musicCtrlManager music];
    int currentindex = 0;
    BOOL isFind = NO;
    // 遍历勾选歌曲中当前播放的index 在第几个，找出来赋值
    for (int i = 0; i < self.musicListPlay.count; i++) {
        NSDictionary *dic = self.musicListPlay[i];
        if ([[dic objectForKey:@"Index"] intValue] == currentMusic ) {
            currentindex = i;
            isFind = YES;
            break;
        }
    }
    
    if (!isFind) {// 如果没有找到，说明当前播放的歌曲已经被勾选出播放列表了
        // 从原始数据中找到这首
        int currentUnSelectIndex = 0;
        for (int i = 0; i < self.musicList.count; i++) {
            NSDictionary *dic = self.musicList[i];
            if ([[dic objectForKey:@"Index"] intValue] == currentMusic ) {
                currentUnSelectIndex = i;
                break;
            }
        }
        
        for (int i = currentUnSelectIndex; i < self.musicList.count; i++) {
            NSDictionary *dic = self.musicList[i];
            BOOL isCheck = NO;
            for (int j = 0; j < self.musicListPlay.count; j++) {
                NSDictionary *dicPlay = self.musicListPlay[j];
                if ([[dic objectForKey:@"Index"] intValue] == [[dicPlay objectForKey:@"Index"] intValue]) {
                    currentindex = j;
                    isCheck = YES;
                    break;
                }
            }
            if (isCheck) {
                break;
            }
            
        }
        
        
    } else {
        
        // 如果是最后一首了，那就回到第一首，不然就下一首
        if (currentindex == self.musicListPlay.count - 1) {
            currentindex = 0;
             
        } else {
            currentindex = currentindex + 1;
        }
    }
    [self scrollToSelectedCellIfNeeded:[NSIndexPath indexPathForRow:currentindex inSection:0] isDown:YES];
    //取出下一首的歌曲信息 并把歌曲的index 取出来 设置给设备，并刷新播放列表
    NSDictionary *dicNowPlayInfo = self.musicListPlay[currentindex];
    int nowPlayMusic = [[dicNowPlayInfo objectForKey:@"Index"] intValue];
    if (!self.playPauseButton.selected) {
        [self.musicCtrlManager setPlay:1];
        [self.playMusicCtrlManager setPlay:1];
        self.playPauseButton.selected = YES;
    }
    [self.musicCtrlManager setMusic:nowPlayMusic];
    [self.playMusicCtrlManager setMusic:nowPlayMusic];
    [self requestSetPlayInfoEdit];
    [self updateTableList];
    
}

- (void)scrollToSelectedCellIfNeeded:(NSIndexPath *)selectedIndexPath isDown:(BOOL)isDown {
    if (isDown) {
        [self.musicTableView scrollToRowAtIndexPath:selectedIndexPath
                                    atScrollPosition:UITableViewScrollPositionBottom
                                            animated:YES];
    } else {
        [self.musicTableView scrollToRowAtIndexPath:selectedIndexPath
                                    atScrollPosition:UITableViewScrollPositionTop
                                            animated:YES];
    }
    
 
}


//自动切到下一首
- (void)updateMusicPlay:(NSDictionary *)dicInfo {
    
    int nowPlayMusic = [[dicInfo objectForKey:@"index"] intValue];
    if (nowPlayMusic == -1) {
        if (self.musicListPlay.count == 0) {
            [self.playPauseButton setImage:[UIImage imageNamed:@"player_icon_playNO"] forState:UIControlStateNormal];
            self.playPauseButton.selected = NO;
            [self.musicCtrlManager setMusic:nowPlayMusic];
            [self updateTableList];
        }
    } else {
        [self.musicCtrlManager setMusic:nowPlayMusic];
        if (!self.playPauseButton.selected) {
            if ([self.musicCtrlManager play] == 1) {
                self.playPauseButton.selected = YES;
            }
        }
        [self updateTableList];
    }
    
}


// 更新选择的音乐列表
- (void)updateSelectMusic:(int)index isSelect:(BOOL)isSelect {
    int currentindex = 0;
    for (int i = 0; i < self.musicList.count; i++) {
        NSDictionary *dic = self.musicList[i];
        if ([[dic objectForKey:@"Index"] intValue] == index ) {
            currentindex = i;
            NSMutableDictionary *dicInfo = [[NSMutableDictionary alloc] initWithDictionary:dic];
            dicInfo[@"Select"] = @(isSelect);
            [self.musicList replaceObjectAtIndex:currentindex withObject:dicInfo];
            break;
        }
    }
    [self updateMusiclistPlay];
    [self refreshBottomButtomStates];
    [self.playMusicCtrlManager setMusicInfo:self.musicList];
    
}
- (void)refreshBottomButtomStates {
    if (self.musicListPlay.count == 1) {
        self.nextButton.enabled = NO;
        self.previousButton.enabled = NO;
        self.playPauseButton.enabled = YES;
         
        [self.playPauseButton setImage:[UIImage imageNamed:@"player_icon_suspend"] forState:UIControlStateSelected];
        [self.playPauseButton setImage:[UIImage imageNamed:@"player_icon_play"] forState:UIControlStateNormal];
        [self.previousButton setImage:[UIImage imageNamed:@"player_icon_previous_no"] forState:UIControlStateNormal];
        [self.nextButton setImage:[UIImage imageNamed:@"player_icon_next_no"] forState:UIControlStateNormal];

        
        
    } else if (self.musicListPlay.count == 0) {
        self.nextButton.enabled = NO;
        self.previousButton.enabled = NO;
        self.playPauseButton.enabled = NO;
        if (self.playPauseButton.selected) {
            [self.playPauseButton setImage:[UIImage imageNamed:@"player_icon_suspend_NO"] forState:UIControlStateSelected];
            [self.playPauseButton setImage:[UIImage imageNamed:@"player_icon_suspend_NO"] forState:UIControlStateNormal];
            
        } else {
            [self.playPauseButton setImage:[UIImage imageNamed:@"player_icon_playNO"] forState:UIControlStateSelected];
            [self.playPauseButton setImage:[UIImage imageNamed:@"player_icon_playNO"] forState:UIControlStateNormal];
        }
        [self.previousButton setImage:[UIImage imageNamed:@"player_icon_previous_no"] forState:UIControlStateNormal];
        [self.nextButton setImage:[UIImage imageNamed:@"player_icon_next_no"] forState:UIControlStateNormal];
        
        
        
    } else {
        self.nextButton.enabled = YES;
        self.previousButton.enabled = YES;
        self.playPauseButton.enabled = YES;
        [self.playPauseButton setImage:[UIImage imageNamed:@"player_icon_suspend"] forState:UIControlStateSelected];
        [self.playPauseButton setImage:[UIImage imageNamed:@"player_icon_play"] forState:UIControlStateNormal];
        [self.previousButton setImage:[UIImage imageNamed:@"player_icon_previous_pre"] forState:UIControlStateNormal];
        [self.nextButton setImage:[UIImage imageNamed:@"player_icon_next_pre"] forState:UIControlStateNormal];
    }
}
// 实现显示音量条
- (void)showVolumeSlider {
    self.sliderBG.hidden = NO;
    self.imgSlider.hidden = NO;
}
- (void)sliderValueDidEndChanging:(UISlider *)sender{
    int value = (int)sender.value;
    if (value == 0) {
        [_volumeButton setImage:[UIImage imageNamed:@"player_icon_mute"] forState:UIControlStateNormal];
    } else {
        [_volumeButton setImage:[UIImage imageNamed:@"player_icon_voice"] forState:UIControlStateNormal];
    }
    [self.playMusicCtrlManager setVolume:value];
    [self requestSetPlayInfoEdit];
     
}
- (void)hiddenSlider {
    self.sliderBG.hidden = YES;
    self.imgSlider.hidden = YES;
}
#pragma mark - Checkbox Toggle
- (void)customEventCell:(JFMusicTableViewCell *)cell didChangeState:(BOOL)isCheck{
    NSIndexPath *indexPath = [self.musicTableView indexPathForCell:cell];
    if (indexPath) {
        int index = indexPath.row;
        [self updateSelectMusic:index isSelect:isCheck];
        [self requestSetPlayInfoEdit];
        [self updateTableList];
        
    }
}



#pragma mark - UITableView DataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.musicList.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellIdentifier = @"kJFMusicTableViewCell";
    JFMusicTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    
    if (!cell) {
        cell = [[JFMusicTableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIdentifier];
    }
    cell.playingIndex = [self.musicCtrlManager music];
    NSDictionary *dicInfo = self.musicList[indexPath.row];
    cell.dicInfo = dicInfo;
    cell.delegate = self;
    return cell;
}
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 50;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *dicInfo = self.musicList[indexPath.row];
    int index = [[dicInfo objectForKey:@"Index"] intValue];
    if ([[dicInfo objectForKey:@"Select"] intValue] == 0) {//如果这个歌曲么有勾选的，那点击播放的时候，勾选一下
        [self updateSelectMusic:index isSelect:YES];
    }
    [self.musicCtrlManager setMusic:index];
    [self.musicCtrlManager setPlay:1];
    [self.playMusicCtrlManager setPlay:1];
    [self.playMusicCtrlManager setMusic:index];
    [self requestSetPlayInfoEdit];
    [self updateTableList];
     
    self.playPauseButton.selected = YES;
    [self refreshBottomButtomStates];
}

 

#pragma mark - **************** lazy ****************


- (UITableView *)musicTableView {
     
    if (!_musicTableView) {
        _musicTableView = [[UITableView alloc] initWithFrame:self.bounds style:UITableViewStylePlain];
        _musicTableView.delegate = self;
        _musicTableView.dataSource = self;
        _musicTableView.separatorColor = UIColorFromHex(0xEEEEEE);
        [_musicTableView registerClass:[JFMusicTableViewCell class] forCellReuseIdentifier:@"kJFMusicTableViewCell"];

    }
    return _musicTableView;
}
- (UIView *)viewBottom {
    if (!_viewBottom) {
        _viewBottom = [[UIView alloc] init];
        _viewBottom.backgroundColor = UIColorFromHex(0xFCFCFB);
        _viewBottom.layer.shadowColor = UIColorFromRGBA(153, 153, 153, 0.15).CGColor;
        // 设置阴影透明度
        _viewBottom.layer.shadowOpacity = 1;
        // 设置阴影偏移
        _viewBottom.layer.shadowOffset = CGSizeMake(0, -2.5); // 向上偏移
        // 设置阴影半径
        _viewBottom.layer.shadowRadius = 3.0;
         
    }
    return _viewBottom;
}

- (JFIntervalButton *)repeatButton {
    if (!_repeatButton) {
        _repeatButton = [self createButtonWithImage:@"player_icon_loop" action:@selector(toggleRepeatMode:)];
        [_repeatButton setImage:[UIImage imageNamed:@"player_icon_single"] forState:UIControlStateSelected];
    }
    return _repeatButton;
}

- (JFIntervalButton *)previousButton {
    if (!_previousButton) {
        _previousButton = [self createButtonWithImage:@"player_icon_previous_pre" action:@selector(previousTrack)];
    }
    return _previousButton;
}
- (JFIntervalButton *)playPauseButton {
    if (!_playPauseButton) {
        _playPauseButton = [self createButtonWithImage:@"player_icon_play" action:@selector(togglePlayPause:)];
        [_playPauseButton setImage:[UIImage imageNamed:@"player_icon_suspend"] forState:UIControlStateSelected];
    }
    return _playPauseButton;
}
- (JFIntervalButton *)nextButton {
    if (!_nextButton) {
        _nextButton = [self createButtonWithImage:@"player_icon_next_pre" action:@selector(nextTrack)];
    }
    return _nextButton;
}
- (JFIntervalButton *)volumeButton {
    if (!_volumeButton) {
        _volumeButton = [self createButtonWithImage:@"player_icon_voice" action:@selector(showVolumeSlider)];
        
    }
    return _volumeButton;
}
- (UIImageView *)imgSlider {
    if (!_imgSlider) {
        _imgSlider = [[UIImageView alloc] init];
        _imgSlider.image = [UIImage imageNamed:@"voice_img_bg"];
        _imgSlider.hidden = YES;
        _imgSlider.userInteractionEnabled = YES;
    }
    return _imgSlider;
}

- (UISlider *)volumeSlider {
    if (!_volumeSlider) {
        _volumeSlider = [[UISlider alloc] init];
        _volumeSlider.transform = CGAffineTransformMakeRotation(-M_PI_2); // 让 UISlider 垂直显示
        _volumeSlider.maximumValue = 100;
        _volumeSlider.minimumValue = 0;
        _volumeSlider.userInteractionEnabled = YES;
        _volumeSlider.tintColor = GlobalMainColor;
        [_volumeSlider addTarget:self action:@selector(sliderValueDidEndChanging:) forControlEvents:UIControlEventTouchUpInside];
        [_volumeSlider addTarget:self action:@selector(sliderValueDidEndChanging:) forControlEvents:UIControlEventTouchUpOutside];
         
//        _volumeSlider.hidden = YES;
    }
    return _volumeSlider;
}
    
- (UIButton *)sliderBG {
    if (!_sliderBG) {
        _sliderBG = [[UIButton alloc] init];
        [_sliderBG addTarget:self action:@selector(hiddenSlider) forControlEvents:UIControlEventTouchUpInside];
        _sliderBG.hidden = YES;
    }
    return _sliderBG;
}
    
- (NSMutableArray *)musicList {
    if (!_musicList) {
        _musicList = [[NSMutableArray alloc] init];
    }
    return _musicList;
}
- (NSMutableArray *)musicListPlay {
    if (!_musicListPlay) {
        _musicListPlay = [[NSMutableArray alloc] init];
    }
    return _musicListPlay;
}

-(MusicCtrlManager *)musicCtrlManager {
    if (!_musicCtrlManager) {
        _musicCtrlManager = [[MusicCtrlManager alloc] init];
        
    }
    return _musicCtrlManager;
}
-(PlayMusicCtrlManager *)playMusicCtrlManager {
    if (!_playMusicCtrlManager) {
        _playMusicCtrlManager = [[PlayMusicCtrlManager alloc] init];
        
    }
    return _playMusicCtrlManager;
}
-(MusicCtrlLisenManager *)musicCtrlLisenManager {
    if (!_musicCtrlLisenManager) {
        _musicCtrlLisenManager = [[MusicCtrlLisenManager alloc] init];
        __weak typeof(self) weakSelf = self;
        [_musicCtrlLisenManager lisenceGetDeviceMusicCtrlWithDevIDResult:^(NSDictionary *dic) {
            [weakSelf updateMusicPlay:dic];
        }];
    }
    return _musicCtrlLisenManager;
}

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/

@end
