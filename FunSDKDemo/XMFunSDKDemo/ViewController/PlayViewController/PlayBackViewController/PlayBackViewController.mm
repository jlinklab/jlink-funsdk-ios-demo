//
//  PlayBackViewController.m
//  FunSDKDemo
//
//  Created by XM on 2018/10/19.
//  Copyright © 2018年 XM. All rights reserved.
//

#import "PlayBackViewController.h"
#import "PlayView.h"
#import "PlayFunctionView.h"
#import "PlayMenuView.h"
#import "DateSelectView.h"
#import "VideoFileConfig.h"
#import "MediaPlaybackControl.h"
#import "NSDate+TimeCategory.h"
#import "ProgressBackView.h"
#import "FishPlayControl.h"
#import <Masonry/Masonry.h>
#import "XMFileListCell.h"

@interface PlayBackViewController ()<DateSelectViewDelegate,VideoFileConfigDelegate,MediaplayerControlDelegate,basePlayFunctionViewDelegate,MediaPlayBackControlDelegate,UICollectionViewDelegate,UICollectionViewDataSource, VRGLViewControllerDelegate>
{
    PlayView *pVIew;                    //播放画面
    PlayFunctionView *toolView;         //工具栏
    PlayMenuView *playMenuView;         //下方功能栏
    ChannelObject *channel;             //选择播放的通道信息
    MediaPlaybackControl *mediaPlayer;  //播放媒体工具
    DateSelectView *dateView;           //时间选择器界面
    VideoFileConfig *videoConfig;       //录像文件管理器
    ProgressBackView *pBackView;        //时间轴所在的view
    FishPlayControl *feyeControl;       //鱼眼控制器
}

//导航栏右边的时间按钮
@property (nonatomic, strong) UIBarButtonItem *rightBarBtn;
//导航栏左边的返回按钮
@property (nonatomic, strong) UIBarButtonItem *leftBarBtn;

@property (nonatomic) UICollectionView *fileListView;//录像列表

@property (nonatomic) UISegmentedControl *segmentedControl;//筛选录像类型

@property (nonatomic,assign) Video_Type selectVideoType;//选中的录像类型
@property(nonatomic, strong) UIButton *epBUtton;
@property (nonatomic, strong)VRGLViewController *vrglVC;
//是否需要配置软解环境
@property (nonatomic,assign) BOOL needConfigSoftEAGLContext;
//@property (nonatomic) NSMutableArray <XMResourceItem *>* fileList;//录像列表


@end

@implementation PlayBackViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    //创建导航栏
    [self setNaviStyle];
    
    //创建预览界面
    [self createPlayView];
    
    //创建时间轴背景view
    [self createProgressBackView];
    
    
    //创建工具栏界面
    [self createToolView];
    
    //创建一个隐藏的时间选择器界面
    [self createDateView];
    
    //创建录像缩略图集
    [self createRecordCollection];
    
    //创建视频类型筛选按钮
    [self createSegmentedControl];
    //获取要播放的设备信息
    [self initDataSource];
    
    //开始搜索录像文件
    [self startSearchFile];
    
  

    
}

//MARK: - 设备旋转处理
-(void)willRotateToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation duration:(NSTimeInterval)duration {
    [self layoutWithDeviceOrientation:toInterfaceOrientation];
}

-(void)layoutWithDeviceOrientation:(UIInterfaceOrientation)toInterfaceOrientation{
    if (toInterfaceOrientation == UIInterfaceOrientationLandscapeLeft || \
        toInterfaceOrientation == UIInterfaceOrientationLandscapeRight) {
        [pVIew mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
    }else{
        [pVIew mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self);
            make.right.equalTo(self);
            make.top.equalTo(self).mas_offset(NavAndStatusHight);
            make.height.mas_equalTo(realPlayViewHeight);
        }];
    }
}

#pragma mark - 开始播放视频
- (void)startSearchFile {
    pBackView.date = dateView.date;
    //按时间搜索，用来刷新时间轴
    [videoConfig getDeviceVideoByTime:dateView.date];
    //按文件搜索，用来展示文件列表，以及按文件下载缩略图
    [videoConfig getDeviceVideoByFile:dateView.date];

}
#pragma mark - 预览对象初始化
- (void)initDataSource {
    channel = [[DeviceControl getInstance] getSelectChannel];
    mediaPlayer = [[MediaPlaybackControl alloc] init];
    mediaPlayer.devID = channel.deviceMac;//设备序列号
    mediaPlayer.channel = channel.channelNumber;//当前通道号
    mediaPlayer.stream = 1;//辅码流
    mediaPlayer.renderWnd = pVIew;
    mediaPlayer.delegate = self;
    mediaPlayer.playbackDelegate = self;
    
    videoConfig = [[VideoFileConfig alloc] init];
    videoConfig.delegate = self;
    
    DeviceObject *dev = [[DeviceControl getInstance] GetDeviceObjectBySN: channel.deviceMac];
    if (dev.sysFunction.supportEpitomeRecord) {
        self.epBUtton.hidden = NO;
    }
    self.needConfigSoftEAGLContext = YES;
}

-(FishPlayControl*)feyeControl{
    if (feyeControl == nil) {
        feyeControl = [[FishPlayControl alloc] init];
    }
    return feyeControl;
}
#pragma mark - 界面初始化
- (void)createPlayView {
    pVIew = [[PlayView alloc] initWithFrame:CGRectMake(0, NavAndStatusHight, ScreenWidth, realPlayViewHeight)];
    [self.view addSubview:pVIew];
    [self.view addSubview:self.epBUtton];
    [pVIew mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self);
        make.right.equalTo(self);
        make.top.equalTo(self).mas_offset(NavAndStatusHight);
        make.height.mas_equalTo(realPlayViewHeight);
    }];
    
    [self.epBUtton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self);
        make.right.equalTo(self).offset(-50);
        make.height.equalTo(@40);
        make.width.equalTo(@80);
    }];
    
    [pVIew refreshView:0];
}
- (void)setNaviStyle {
    self.view.backgroundColor = [UIColor whiteColor];
    self.navigationItem.title = TS("Remote_View");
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
    toolView.playMode = REALPLAY_MODE;
    toolView.screenVertical = YES;
    [toolView showPlayFunctionView];
    [self.view addSubview:toolView];
    
    [toolView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(pVIew.mas_bottom);
        make.left.equalTo(self.view);
        make.right.equalTo(self.view);
        make.height.mas_equalTo(ToolViewHeight);
    }];
    
    [toolView setPlayMode:PLAYBACK_MODE];
}
#pragma mark - 创建一个隐藏的时间选择器界面
-(void)createDateView
{
    dateView = [[DateSelectView alloc] initWithFrame:CGRectMake(0, NavHeight , ScreenWidth, ScreenHeight - NavHeight)];
    dateView.delegate = self;
    [self.view addSubview:dateView];
}

#pragma mark - 创建录像列表collectionview
-(void)createRecordCollection{
    if (!_fileListView) {
        
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        
        layout.itemSize = CGSizeMake(120, 70);
        layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        
        [_fileListView setBackgroundColor:[UIColor clearColor]];
        _fileListView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        _fileListView.allowsMultipleSelection = NO;
        [_fileListView registerClass:[XMFileListCell class] forCellWithReuseIdentifier:@"cell"];
        
        _fileListView.delegate = self;
        _fileListView.dataSource = self;
        _fileListView.alwaysBounceHorizontal = NO;
        [self.view addSubview:_fileListView];
        
        [_fileListView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(toolView.mas_bottom);
            make.left.equalTo(self.view);
            make.right.equalTo(self.view);
            make.height.mas_equalTo(70);
        }];
    }

}
-(void)createSegmentedControl{
    [self.view addSubview:self.segmentedControl];
    [self.segmentedControl mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.view);
        make.bottom.equalTo(self.view);
        make.height.mas_equalTo(40);
        make.width.mas_equalTo(150);
    }];
}

- (UISegmentedControl *)segmentedControl{
    if (_segmentedControl==nil) {
        _segmentedControl=[[UISegmentedControl alloc]initWithItems:@[@"全部",@"普通",@"告警"]];
        _segmentedControl.tintColor=[UIColor redColor];
        _segmentedControl.selectedSegmentIndex=0;
        [_segmentedControl addTarget:self action:@selector(changeIndex) forControlEvents:UIControlEventValueChanged];
    }
    return _segmentedControl;
}

-(void)changeIndex{
    NSInteger index=self.segmentedControl.selectedSegmentIndex;
    _selectVideoType = (Video_Type)index;
    RecordInfo *recordInfo = [videoConfig getVideoFileArray:_selectVideoType].firstObject;
    [self touchAndSeekToTime:[self getOffsetFromTime:[self getBeginTimeString:recordInfo.timeBegin]]];

//    [pBackView refreshProgressWithSearchResult:[videoConfig getVideoTimeArray]];

//    if (_selectVideoType) {
//        NSMutableArray * timeinfoArr = [NSMutableArray new];
//        for (RecordInfo *recordInfo in [videoConfig getVideoFileArray:_selectVideoType]) {
//            TimeInfo *info = [[TimeInfo alloc] init];
//            info.type = _selectVideoType;
//            info.start_Time =[self getOffsetFromTime:[self getBeginTimeString:recordInfo.timeBegin]];
//            info.end_Time = [self getOffsetFromTime:[self getBeginTimeString:recordInfo.timeEnd]];
//            [timeinfoArr addObject:info];
//        }
        //此方法可以将某种告警单独绘制出来
//        [pBackView refreshProgressWithSearchResult:timeinfoArr];
//    }else{
//    }
    
    

    
    [_fileListView reloadData];
    
}


#pragma mark - 创建时间轴背景view
-(void)createProgressBackView
{
    pBackView = [[ProgressBackView alloc] initWithFrame:CGRectMake(0, NavHeight + realPlayViewHeight + 60+50, ScreenWidth, ScreenHeight - NavHeight - realPlayViewHeight - NavHeight-50)];
    [self.view addSubview:pBackView];
    //滑动时间轴之后的回调
    __weak typeof(self) weakSelf = self;
    pBackView.TouchSeektoTime = ^ (NSInteger _add){
        [weakSelf touchAndSeekToTime:_add];
    };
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
        //开始抓图
        [mediaPlayer snapImage];
    }if ((CONTROL_TYPE)tag == CONTROL_REALPLAY_VIDEO) {
        //开始和停止录像
        if (mediaPlayer.record == MediaRecordTypeNone) {
            [mediaPlayer startRecord];
        }else if (mediaPlayer.record == MediaRecordTypeRecording){
            [mediaPlayer stopRecord];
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
    [mediaPlayer seekToTime:addTime];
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
    [mediaPlayer refresh];
    [mediaPlayer stop];
    [self startSearchFile];

}
#pragma mark - 返回设备列表界面
- (void)popViewController {
    [mediaPlayer stopRecord];
    [self closeSound];
    [mediaPlayer stop];
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - funsdk回调
#pragma mark  录像按文件查询查询回调
- (void)getVideoResult:(NSInteger)result{
    channel = [[DeviceControl getInstance] getSelectChannel];
    DeviceObject *dev = [[DeviceControl getInstance] GetDeviceObjectBySN: channel.deviceMac];
    if (result >= 0) {
        [pBackView refreshProgressWithSearchResult:[videoConfig getVideoTimeArray]];
        
        [pVIew playViewBufferIng];
        //如果是缩影配置 缩影录像的按时间回放不能传范围时间，要传录像的具体时间
        if(dev.enableEpitomeRecord){
            
        }
        else {
            [mediaPlayer startPlayBack:dateView.date andEndTime: dateView.date];
        }
    }
    else{
        [SVProgressHUD showErrorWithStatus:TS("Video_Not_Found")];
    }
}

- (void)reloadCollection{
    [_fileListView reloadData];
}

- (void)getVideoResultForER:(NSInteger)result{
    channel = [[DeviceControl getInstance] getSelectChannel];
    DeviceObject *dev = [[DeviceControl getInstance] GetDeviceObjectBySN: channel.deviceMac];
    //如果是缩影配置 缩影录像的按时间回放不能传范围时间，要传录像的具体时间
    if (result >= 0 && dev.enableEpitomeRecord) {
        //获取首段缩影录像
        RecordInfo *recordInfo = [videoConfig getVideoFileArray:_selectVideoType].firstObject;
        if (!recordInfo) {
            return;
        }
        NSString *timeString = [NSString stringWithFormat:@"%04d-%02d-%02d %02d:%02d:%02d",recordInfo.timeEnd.year, recordInfo.timeEnd.month, recordInfo.timeEnd.day, recordInfo.timeEnd.hour, recordInfo.timeEnd.minute, recordInfo.timeEnd.second];
        NSString *timeStringBegin = [NSString stringWithFormat:@"%04d-%02d-%02d %02d:%02d:%02d",recordInfo.timeBegin.year, recordInfo.timeBegin.month, recordInfo.timeBegin.day, recordInfo.timeBegin.hour, recordInfo.timeBegin.minute, recordInfo.timeBegin.second];
        [mediaPlayer startPlayBack: [NSDate dateWithDateTimeString: timeStringBegin] andEndTime: [NSDate dateWithDateTimeString: timeString]];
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

#pragma mark 收到视频宽高比信息
-(void)mediaPlayer:(MediaplayerControl*)mediaPlayer width:(int)width htight:(int)height {
    NSLog(@"width = %d; height = %d",width, height);
    DeviceObject *dev = [[DeviceControl getInstance] GetDeviceObjectBySN: mediaPlayer.devID];
    dev.imageWidth = width;
    dev.imageHeight = height;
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
-(void)mediaPlayer:(MediaplayerControl*)mediaPlayer buffering:(BOOL)isBuffering ratioDetail:(double)ratioDetail{
    if (isBuffering == YES) {//开始缓冲
        [pVIew playViewBufferIng];
    }else{//缓冲完成
        [pVIew playViewBufferEnd];
        DeviceObject *dev = [[DeviceControl getInstance] GetDeviceObjectBySN: mediaPlayer.devID];
        if(dev.imageWidth != 0 && dev.imageHeight != 0 && dev.iSceneType == XMVR_TYPE_TWO_LENSES){
            [self mediaPlayer: mediaPlayer Hardandsoft: dev.iCodecType Hardmodel: dev.iSceneType];
        }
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

#pragma mark 用户自定义信息帧回调，通过这个判断是什么模式在预览
-(void)mediaPlayer:(MediaplayerControl*)mediaPlayer Hardandsoft:(int)Hardandsoft Hardmodel:(int)Hardmodel {
    //一路码流双目
    if(Hardmodel == XMVR_TYPE_TWO_LENSES){
        DeviceObject *dev = [[DeviceControl getInstance] GetDeviceObjectBySN: mediaPlayer.devID];
        //存储 设备的软硬解码以及场景
        dev.iCodecType = Hardandsoft;
        dev.iSceneType = Hardmodel;
        //播放界面布局
        pVIew.frame = CGRectMake(0,0, SCREEN_WIDTH,  SCREEN_WIDTH * 1.125);
        self.vrglVC.view.frame = CGRectMake(0,0, SCREEN_WIDTH,  SCREEN_WIDTH * 1.125);
        [pVIew addSubview: self.vrglVC.view];
        // 在mediavc 中也存储软硬解码方式以及场景
        self.vrglVC.iCodecType = Hardandsoft;
        self.vrglVC.iSceneType = Hardmodel;
        self.vrglVC.hwRatio = 1.125;
        [pVIew mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.width.mas_equalTo(self.view.mas_width);
            make.height.mas_equalTo(self.view.mas_width).multipliedBy(1.125);
            make.top.mas_equalTo(NavHeight);
            make.left.mas_equalTo(self);
        }];
        //codec配置
        [self mediaId:mediaPlayer.devID codecType:Hardandsoft scene:Hardmodel];
        //预览界面工具栏等重新布局
        [toolView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_offset(NavAndStatusHight + ScreenWidth * 1.125);
            make.centerX.mas_equalTo(self);
            make.height.mas_equalTo(ToolViewHeight);
            make.width.mas_equalTo(ScreenWidth);
        }];
        float height = (ScreenHeight - NavHeight - ScreenWidth - ToolViewHeight);
        [pBackView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_offset(NavAndStatusHight + ScreenWidth * 1.125 + ToolViewHeight + 50);
            make.centerX.mas_equalTo(self);
            make.height.mas_equalTo(height);
            make.width.mas_equalTo(ScreenWidth);
        }];
        [pBackView.control mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.view);
            make.bottom.equalTo(self.view);
            make.height.mas_equalTo(30);
            make.width.mas_equalTo(100);
        }];
    }
   else if (Hardandsoft == 3 || Hardandsoft == 4 || Hardandsoft == 5) {
        //创建鱼眼预览界面
        [self createFeye:Hardandsoft Hardmodel:Hardmodel];
    }
}

#pragma mark 鱼眼codec配置
-(void)mediaId:(NSString *)devID codecType:(int)codec scene:(int)scene{
    DeviceObject *devInfo = [[DeviceControl getInstance] GetDeviceObjectBySN: devID];
    //由于aov端录像，不会走到EMSG_ON_FRAME_USR_DATA的回调中, 需要自己画
    [mediaPlayer drawYUVSelf];
        if(codec == 4 && scene == XMVR_TYPE_TWO_LENSES) {
        //如果收到信息帧，那么则需要配置EAGLContext
            if(self.needConfigSoftEAGLContext){
                //防止频繁初始化
                self.needConfigSoftEAGLContext = NO;
                //初始化
                [self.vrglVC configSoftEAGLContext];
            }
            //如果是SDK处理双目画中画
            [self.vrglVC setVRType:XMVR_TYPE_TWO_LENSES_IN_ONE];
        }
        
        if (devInfo.imageWidth != 0 && devInfo.imageHeight != 0) {
            int height = scene == XMVR_TYPE_TWO_LENSES?devInfo.imageHeight * 0.5 : devInfo.imageHeight;
            int offsetX = scene == XMVR_TYPE_TWO_LENSES?devInfo.imageWidth * 0.5 : devInfo.centerOffsetX;
            int offsetY = scene == XMVR_TYPE_TWO_LENSES?devInfo.imageHeight * 0.5 : devInfo.centerOffsetY;
            int iImgradius = scene == XMVR_TYPE_TWO_LENSES?devInfo.imageWidth * 0.5 : devInfo.imgradius;
            NSLog(@"%d %d", devInfo.imageWidth, devInfo.imageHeight);
            //设置镜头偏移参数
            [self.vrglVC setVRFecParams:offsetX yCenter:offsetY radius:iImgradius Width:devInfo.imageWidth Height:height];
        }
        
        if(scene == XMVR_TYPE_TWO_LENSES){
            //获取当前双目模式
            XMTwoLensesScreen model = [self.vrglVC getVRSoftTwoLensesScreen];
            if(model == XMTWOLENSESSCREEN_END){
                //设置双目镜头显示方式
                [self.vrglVC setTwoLensesDrawMode:FitScreen];
            }
        }
      
}
#pragma mark YUV数据回调
-(void)mediaPlayer:(MediaplayerControl*)mediaPlayer width:(int)width height:(int)height pYUV:(unsigned char *)pYUV {
    DeviceObject *dev = [[DeviceControl getInstance] GetDeviceObjectBySN: mediaPlayer.devID];
    if(dev.iSceneType == XMVR_TYPE_TWO_LENSES){
        [self.vrglVC PushData:width height:height YUVData:pYUV];
    }
    else [self.feyeControl PushData:width height:height YUVData:pYUV];
}
#pragma mark - 设备时间（鱼眼）
-(void)mediaPlayer:(MediaplayerControl*)mediaPlayer DevTime:(NSString *)time {
    [self.feyeControl setTimeLabelText:time];
}
#pragma mark 鱼眼软解坐标参数
-(void)centerOffSetX:(MediaplayerControl*)mediaPlayer  offSetx:(short)OffSetx offY:(short)OffSetY  radius:(short)radius width:(short)width height:(short)height {
    [self.feyeControl centerOffSetX:OffSetx offY:OffSetY radius:radius width:width height:height];
}
#pragma mark 鱼眼画面智能分析报警自动旋转画面
-(void)mediaPlayer:(MediaplayerControl*)mediaPlayer AnalyzelLength:(int)length site:(int)type Analyzel:(char*)area {
    
}
#pragma mark 初始化鱼眼播放界面
-(void)createFeye:(int)Hardandsoft Hardmodel:(int)Hardmodel{
    [self.feyeControl createFeye:Hardandsoft frameSize:pVIew.frame];
    GLKViewController *glkVC= [self.feyeControl getFeyeViewController];
    [self addChildViewController:glkVC];
    [pVIew addSubview:glkVC.view];
    
    [self.feyeControl refreshSoftModel:(int)Hardandsoft model:Hardmodel];
}

#pragma mark collection datasource
-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return [videoConfig getVideoFileArray:_selectVideoType].count;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    XMFileListCell *xMFileListCell = [collectionView dequeueReusableCellWithReuseIdentifier:@"cell" forIndexPath:indexPath];
    RecordInfo *recordInfo = [videoConfig getVideoFileArray:_selectVideoType][indexPath.item];
    if (recordInfo.imageData) {
        xMFileListCell.thumbnailImageView.image = [UIImage imageWithData:recordInfo.imageData];
    }else{
        [videoConfig downloadVideoImage:recordInfo andIndex:indexPath.item];
    }
    return xMFileListCell;
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    RecordInfo *recordInfo = [videoConfig getVideoFileArray:_selectVideoType][indexPath.item];

    
    XM_SYSTEM_TIME timeBegin = recordInfo.timeBegin;
 
    int totalSeconds = [self getOffsetFromTime:[self getBeginTimeString:timeBegin]];
    [pBackView refreshWithAddTime:totalSeconds];
    [self touchAndSeekToTime:totalSeconds];

}

- (NSString*)getBeginTimeString:(XM_SYSTEM_TIME)pTime{
    return [NSString stringWithFormat:@"%04d-%02d-%02d %02d:%02d:%02d",pTime.year,pTime.month,pTime.day,pTime.hour,pTime.minute,pTime.second];
}

//根据时间算出偏移量
-(NSInteger )getOffsetFromTime:(NSString *)time{
    NSDate *date = [self dateWithTimeString:time];
    NSCalendar *calendar = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian];
    NSInteger unitFlags =  NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay | NSCalendarUnitWeekday |
    NSCalendarUnitHour | NSCalendarUnitMinute | NSCalendarUnitSecond;
    NSDateComponents *comps = [calendar components:unitFlags fromDate:date];
    NSInteger totalSeconds = comps.hour*3600 + comps.minute*60 + comps.second;
    return totalSeconds;
}

-(NSDate*)dateWithTimeString:(NSString*)timeStr{
    if (![timeStr isContainsString:@":"]) {
        NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
        [formatter setDateFormat:@"yyyy-MM-dd HHmmss"];
        
        //设置时区  全球标准时间CUT 必须设置 我们要设置中国的时区
        NSTimeZone *zone = [[NSTimeZone alloc] initWithName:@"CUT"];
        [formatter setTimeZone:zone];
        NSCalendar *calender = [NSCalendar calendarWithIdentifier:NSCalendarIdentifierGregorian];
        [formatter setLocale:[[NSLocale alloc] initWithLocaleIdentifier:calender.locale.localeIdentifier]];
        return [formatter dateFromString:timeStr];
    }else{
        NSDateFormatter* formater = [[NSDateFormatter alloc] init];
        [formater setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
        NSCalendar *calender = [NSCalendar calendarWithIdentifier:NSCalendarIdentifierGregorian];
        [formater setLocale:[[NSLocale alloc] initWithLocaleIdentifier:calender.locale.localeIdentifier]];
        return [formater dateFromString:timeStr];
    }
}

- (void)btnEPBUttonClick{
    DeviceObject *dev = [[DeviceControl getInstance] GetDeviceObjectBySN: channel.deviceMac];
    dev.enableEpitomeRecord = !dev.enableEpitomeRecord;
    [self.epBUtton setSelected: ![self.epBUtton isSelected]];
    //停止当前回放
    [mediaPlayer stopRecord];
    [self closeSound];
    [mediaPlayer refresh];
    [mediaPlayer stop];
    [self startSearchFile];
}

- (UIButton *)epBUtton{
    if (!_epBUtton) {
        _epBUtton = [UIButton buttonWithType:UIButtonTypeCustom];
        _epBUtton.frame = CGRectMake(0, 0, 80, 40);
        _epBUtton.backgroundColor = [UIColor orangeColor];
        [_epBUtton setTitle: TS("EpitomeRecord_Open") forState:UIControlStateNormal];
        [_epBUtton setTitle:TS("EpitomeRecord_Close") forState:UIControlStateSelected];
        [_epBUtton addTarget:self action:@selector(btnEPBUttonClick) forControlEvents:UIControlEventTouchUpInside];
        _epBUtton.hidden = YES;
    }
    return _epBUtton;
}

-(VRGLViewController *)vrglVC{
    if (!_vrglVC) {
        _vrglVC = [[VRGLViewController alloc] init];
        _vrglVC.vrglDelegate = self;
    }
    return _vrglVC;
}

@end
