//
//  DevMultilePlayCloudVideoVC.m
//  FunSDKDemo
//
//  Created by XM on 2019/1/8.
//  Copyright © 2019年 XM. All rights reserved.
//

#import "DevMultilePlayCloudVideoVC.h"
#import "PlayView.h"
#import "PlayFunctionView.h"
#import "DateSelectView.h"
#import "CloudVideoConfig.h"
#import "DevMultileCloudPlayManager.h"
#import "NSDate+TimeCategory.h"
#import "ProgressBackView.h"
#import "FishPlayControl.h"

@interface DevMultilePlayCloudVideoVC () <DateSelectViewDelegate,CloudVideoTimeDelegate,MediaplayerControlDelegate,basePlayFunctionViewDelegate,MediaPlayBackControlDelegate>
{
    PlayView *pVIew;                    //播放画面
    PlayFunctionView *toolView;         //工具栏
    ChannelObject *channel;             //选择播放的通道信息
    DeviceObject *device;               //设备
    DevMultileCloudPlayManager *mediaPlayer;  //播放媒体工具
    DateSelectView *dateView;           //时间选择器界面
    CloudVideoConfig *videoConfig;       //云视频文件管理器
    ProgressBackView *pBackView;        //时间轴所在的view
    
    int playViewHeight;
}

//导航栏右边的时间按钮
@property (nonatomic, strong) UIBarButtonItem *rightBarBtn;
//导航栏左边的返回按钮
@property (nonatomic, strong) UIBarButtonItem *leftBarBtn;
@end

@implementation DevMultilePlayCloudVideoVC


- (void)viewDidLoad {
    [super viewDidLoad];
    
    //创建导航栏
    [self setNaviStyle];
    
    //获取要播放的设备信息
    [self initDataSource];
    
    //创建预览界面
    [self createPlayView];
    
    //创建工具栏界面
    [self createToolView];
    
    //创建时间轴背景view
    [self createProgressBackView];
    
    //创建一个隐藏的时间选择器界面
    [self createDateView];
    
    //开始搜索云视频文件
    [self startSearchFile];
}

#pragma mark - 开始搜索和播放视频（查询到结果后开始播放）
- (void)startSearchFile {
    videoConfig = [[CloudVideoConfig alloc] init];
    videoConfig.timeDelegate = self;
    pBackView.date = dateView.date;
    [videoConfig searchCloudVideo:dateView.date];
}

- (void)startplay {
    [mediaPlayer startMultilePlayCloudVideo:dateView.date];
}

#pragma mark - 预览对象初始化
- (void)initDataSource {
    channel =  [[DeviceControl getInstance] getSelectChannel];
    device = [[DeviceControl getInstance] GetDeviceObjectBySN:channel.deviceMac];
    mediaPlayer = [[DevMultileCloudPlayManager alloc] init];
    mediaPlayer.devID = channel.deviceMac;//设备序列号
    mediaPlayer.stream = 1;//辅码流
    mediaPlayer.delegate = self;
    
    [self getMaxPlayViewNumber];
}
#pragma mark  - 读取多目设备的镜头信息
-(int)getMaxPlayViewNumber {
    int number = 0;
    for (id object in device.multiCameraModesArray) {
        if ([object isKindOfClass:[NSDictionary class]]) {
            NSMutableArray *array = [(NSDictionary*)object objectForKey:@"ChannelOrder"];
            if (array && [array isKindOfClass:[NSArray class]] && array.count > 0) {
                mediaPlayer.viewChannelArray = [array mutableCopy];
            }
        }
    }
}

#pragma mark - 界面初始化
- (void)createPlayView {
    //多目设备最少有2个镜头
    if (!mediaPlayer.viewChannelArray || mediaPlayer.viewChannelArray.count < 2) {
        [MessageUI ShowError:@"Device channel abnormality, play failed"];
        return;
    }
    if (mediaPlayer.viewChannelArray.count == 2) {
        //双目设备，demo只演示上下2画面的布局
        float y = NavHeight;
        float viewHeight = ScreenWidth* 9/16;
        
        //画面1，上
        PlayView *view1 = [[PlayView alloc] initWithFrame:CGRectMake(0, y-0.5, ScreenWidth, viewHeight)];
        [self.view addSubview:view1];
        
        //画面2，下
        PlayView *view2 = [[PlayView alloc] initWithFrame:CGRectMake(0, y + viewHeight, ScreenWidth, viewHeight)];
        [self.view addSubview:view2];
        
        [mediaPlayer.playViewArray addObject:view1];
        [mediaPlayer.playViewArray addObject:view2];
        
        playViewHeight = viewHeight *2;
        
    }else{
        float y = NavHeight;
        float height = ScreenWidth* 9/16;
        
        //画面1，左上，空出0.1的间隔
        PlayView *view1 = [[PlayView alloc] initWithFrame:CGRectMake(0, y-0.5, ScreenWidth/2-0.5, height/2)];
        [self.view addSubview:view1];
        
        //画面2，右上
        PlayView *view2 = [[PlayView alloc] initWithFrame:CGRectMake(ScreenWidth/2, y-0.5, ScreenWidth/2.0, height/2)];
        [self.view addSubview:view2];
        
        //画面3，下
        PlayView *view3 = [[PlayView alloc] initWithFrame:CGRectMake(0, y + height/2, ScreenWidth, height)];
        [self.view addSubview:view3];
        
        [mediaPlayer.playViewArray addObject:view1];
        [mediaPlayer.playViewArray addObject:view2];
        [mediaPlayer.playViewArray addObject:view3];
        
        playViewHeight = height * 3 / 2;
    }
}
- (void)setNaviStyle {
    self.view.backgroundColor = [UIColor whiteColor];
    self.navigationItem.title = TS("Cloud_video");
    self.navigationItem.titleView = [[UILabel alloc] initWithTitle:self.navigationItem.title name:NSStringFromClass([self class])];
    self.rightBarBtn = [[UIBarButtonItem alloc] initWithImage:nil style:UIBarButtonItemStylePlain target:self action:@selector(pushToNextViewController)];
    
    self.navigationItem.rightBarButtonItem = self.rightBarBtn;
    self.rightBarBtn.width = 15;
    [self setBtnRightTitle:[NSDate date]];
    
    self.leftBarBtn = [[UIBarButtonItem alloc] initWithImage:[UIImage imageNamed:@"new_back.png"] style:UIBarButtonItemStylePlain target:self action:@selector(popViewController)];
    self.navigationItem.leftBarButtonItem = self.leftBarBtn;
}

//设置当前选择的时间
-(void)setBtnRightTitle:(NSDate*)selectDate
{
    NSDateFormatter *dateFormat = [[NSDateFormatter alloc] init];
    [dateFormat setDateFormat:@"MM-dd"];
    self.rightBarBtn.title = [dateFormat stringFromDate:selectDate];
}

#pragma mark - 创建工具栏
-(void)createToolView{
    if (!toolView) {
        toolView = [[PlayFunctionView alloc] initWithFrame:CGRectMake(0, 0, ScreenWidth, ToolViewHeight)];
        toolView.Devicedelegate = self;
    }
    toolView.hidden = NO;
    toolView.screenVertical = YES;
    [toolView showPlayFunctionView];
    toolView.frame = CGRectMake(0, NavHeight+ playViewHeight, ScreenWidth, ToolViewHeight);
    [self.view addSubview:toolView];
    [toolView setPlayMode:PLAYBACK_MODE];
}
#pragma mark - 创建时间轴背景view
-(void)createProgressBackView
{
    pBackView = [[ProgressBackView alloc] initWithFrame:CGRectMake(0, NavHeight + playViewHeight + ToolViewHeight, ScreenWidth, ScreenHeight - NavHeight - playViewHeight - NavHeight)];
    [self.view addSubview:pBackView];
    //滑动时间轴之后的回调
    __weak typeof(self) weakSelf = self;
    pBackView.TouchSeektoTime = ^ (NSInteger _add){
        [weakSelf touchAndSeekToTime:_add];
    };
}
#pragma mark - 创建一个隐藏的时间选择器界面
-(void)createDateView
{
    dateView = [[DateSelectView alloc] initWithFrame:CGRectMake(0, NavHeight , ScreenWidth, ScreenHeight - NavHeight)];
    dateView.delegate = self;
    [self.view addSubview:dateView];
}

#pragma mark - buttonEvent
#pragma mark 工具栏点击 - 暂停、音频、速度、抓图、录像
- (void)basePlayFunctionViewBtnClickWithBtn:(int)tag {
    if ((CONTROL_TYPE)tag == CONTROL_REALPLAY_CloseChannle) {
        //点击暂停按钮，暂停预览
        if (mediaPlayer.status == MediaPlayerStatusPlaying) {
            [mediaPlayer pause];
        }else if (mediaPlayer.status == MediaPlayerStatusPause) {
            [mediaPlayer resumue];
        }
    }if ((CONTROL_TYPE)tag == CONTROL_REALPLAY_VOICE) {
        //点击音频按钮，打开音频
        if (mediaPlayer.voice == MediaVoiceTypeNone) {
            //音频没有回调，所以直接在这里刷新界面
            [self openSound];
        }else if (mediaPlayer.voice == MediaVoiceTypeVoice){
            [self closeSound];
        }
    }if ((CONTROL_TYPE)tag == CONTROL_TYPE_SPEED) {
        //点击速度切换按钮，1倍速度和2倍速度之间切换
        if(mediaPlayer.speed == MediaSpeedStateNormal){
            [mediaPlayer setPlaySpeed:1];
        }else{
            [mediaPlayer setPlaySpeed:0];
        }
        
    }if ((CONTROL_TYPE)tag == CONTROL_REALPLAY_SNAP) {
        //开始抓图,多目抓图需要针对每个码流通道单独抓图
        
        [mediaPlayer multileSnapImage];
    }if ((CONTROL_TYPE)tag == CONTROL_REALPLAY_VIDEO) {
        //开始和停止录像，多码流录像，需要针对每个码流通道单独录像
        if (mediaPlayer.record == MediaRecordTypeNone) {
            [mediaPlayer multileStartRecord];
        }else if (mediaPlayer.record == MediaRecordTypeRecording){
            [mediaPlayer multileStopRecord];
        }
    }
}

#pragma mark 停止播放音频
- (void)closeSound {
    if (mediaPlayer.voice == MediaVoiceTypeVoice){
        [mediaPlayer closeSound];
        mediaPlayer.voice = MediaVoiceTypeNone;
        [toolView refreshFunctionView:CONTROL_REALPLAY_VOICE result:NO];
    }
}
#pragma mark 开始播放音频
- (void)openSound {
    if (mediaPlayer.voice == MediaVoiceTypeNone){
        [mediaPlayer openSound:100];
        mediaPlayer.voice = MediaVoiceTypeVoice;
        [toolView refreshFunctionView:CONTROL_REALPLAY_VOICE result:YES];
    }
}

#pragma mark  - 拖动时间轴切换播放时间，并且刷新播放状态
-(void)touchAndSeekToTime:(NSInteger)addTime
{
    pBackView.ifSliding = NO;
    [pVIew playViewBufferIng];
    //1、停止播放
    [mediaPlayer stop];
        //2、重新开始播放 addTime单位是秒
    int hour = (int)addTime/60/60;
    int minute = (int)(addTime/60)%60;
    int second = (int)addTime%60;
    int year = [NSDate getYearFormDate:dateView.date];
     int month = [NSDate getMonthFormDate:dateView.date];
     int day = [NSDate getDayFormDate:dateView.date];
    NSString *dateString = [NSString stringWithFormat:@"%04d-%0d-%02d %02d:%02d:%02d",year,month,day,hour,minute,second];
    NSDate *date = [NSDate dateFromString:dateString format:TimeFormatter];
    [mediaPlayer startPlayCloudVideo:date];
}
#pragma mark - 跳转到设备下一级界面
- (void)pushToNextViewController {
    if (dateView && dateView.hidden == YES) {
        [dateView dateSelectVIewShow];
        [self.view bringSubviewToFront:dateView];
    }
}
#pragma mark - 选择日期之后的接口方法
-(void)dateSelectedAction:(BOOL)Result
{
    if (Result == NO) {
        return;
    }
    //重新选择日期之后，开始搜索和播放的流程
    if ([NSDate checkDate:pBackView.date WithDate:dateView.date]) {
        //判断是否为同一天
        return;
    }
    [self setBtnRightTitle:dateView.date];
    
    //停止当前回放
    [mediaPlayer stopRecord];
    [self closeSound];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [mediaPlayer stop];
        [mediaPlayer refresh];
        [self startSearchFile];
        
    });
}
#pragma mark - 返回设备列表界面
- (void)popViewController {
    [mediaPlayer stopRecord];
    [self closeSound];
    [mediaPlayer stop];
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - funsdk回调
#pragma mark  云视频查询回调
- (void)getCloudVideoTimeResult:(NSInteger)result {
    if (result >= 0) {
        [pBackView refreshProgressWithSearchResult:[videoConfig getVideoTimeArray]];
        
        [self startplay];
    }
    else{
        [SVProgressHUD showErrorWithStatus:TS("Video_Not_Found")];
    }
}

#pragma mark 通过搜索录像返回的时间来刷新时间轴
- (void)addTimeDelegate:(NSInteger)add{
    if (pBackView != nil) {
        [pBackView refreshWithAddTime:add];
    }
}

#pragma mark 录像回放时间帧回调，用来刷新label时间显示和时间轴
-(void)mediaPlayer:(MediaplayerControl *)mediaPlayer timeInfo:(int)timeinfo{
    if (pBackView != nil && pBackView.ifSliding == NO) {
        [pBackView refreshTimeAndProgress:timeinfo];
    }
}

#pragma mark - 开始预览结果回调
-(void)mediaPlayer:(MediaplayerControl*)mediaPlayer startResult:(int)result DSSResult:(int)dssResult {
    if (result < 0) {
        [MessageUI ShowErrorInt:result];
    }else {
        if (dssResult == XM_NET_TYPE_DSS) { //DSS 打开视频成功
            
        }else if (dssResult == XM_NET_TYPE_RPS){//RPS打开预览成功
            
        }
        [pVIew playViewBufferIng];
    }
}

#pragma mark - 视频缓冲中
-(void)mediaPlayer:(MediaplayerControl*)mediaPlayer buffering:(BOOL)isBuffering {
    if (isBuffering == YES) {//开始缓冲
        [pVIew playViewBufferIng];
    }else{//缓冲完成
        [pVIew playViewBufferEnd];
    }
}

#pragma mark - 录像开始结果
-(void)mediaPlayer:(MediaplayerControl*)mediaPlayer startRecordResult:(int)result path:(NSString*)path {
    if (result == EE_OK) { //开始录像成功
        mediaPlayer.record = MediaRecordTypeRecording;
        [toolView refreshFunctionView:CONTROL_REALPLAY_VIDEO result:YES];
    }else{
        [MessageUI ShowErrorInt:result];
        [toolView refreshFunctionView:CONTROL_REALPLAY_VIDEO result:NO];
    }
}
#pragma mark - 录像结束结果
-(void)mediaPlayer:(MediaplayerControl*)mediaPlayer stopRecordResult:(int)result path:(NSString*)path {
    if (result == EE_OK) { //结束录像成功
        [SVProgressHUD showSuccessWithStatus:TS("Success") duration:2.0];
    }else{
        [MessageUI ShowErrorInt:result];
    }
    [toolView refreshFunctionView:CONTROL_REALPLAY_VIDEO result:NO];
    mediaPlayer.record = MediaRecordTypeNone;
}

#pragma mark 抓图结果
-(void)mediaPlayer:(MediaplayerControl*)mediaPlayer snapImagePath:(NSString *)path result:(int)result {
    if (result == EE_OK) { //抓图成功
        [SVProgressHUD showSuccessWithStatus:TS("Success") duration:2.0];
    }else{
        [MessageUI ShowErrorInt:result];
    }
}

#pragma mark 设置速度结果
-(void)setPlaySpeedResult:(int)result{
    if (result >= 0) {
        if(result == 0){
            mediaPlayer.speed = MediaSpeedStateNormal;
            [toolView refreshFunctionView:CONTROL_TYPE_SPEED result:NO];
        }else{
            mediaPlayer.speed = MediaSpeedStateAdd;
            [toolView refreshFunctionView:CONTROL_TYPE_SPEED result:YES];
        }
    }else{
        [MessageUI ShowErrorInt:result];
    }
}



@end
