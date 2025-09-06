//
//  DevMultilePlayViewController.m
//  FunSDKDemo
//
//  Created by zhang on 2025/5/24.
//  Copyright © 2025 zhang. All rights reserved.
//

#import "DevMultilePlayViewController.h"
#import "DevMultilePlayManager.h"
#import "MultiChnSplitWindowsManager.h"
#import "PlayView.h"

@interface DevMultilePlayViewController () <MediaplayerControlDelegate>
{
    MultiChnSplitWindowsManager *multiWindowsManager; //设备多目能力控制器
    
    ChannelObject *channel; //通道对象
    DeviceObject *device; //设备对象
    
    NSMutableArray *viewChannelArray; //从设备获取的，多目通道数组
    NSMutableArray *playViewArray; //播放画布数组
    NSMutableArray *playManagerArray; //播放控制器数组
    
    
}
@end

@implementation DevMultilePlayViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    //初始化对象
    [self initData];
    
    //读取多目设备的镜头信息
    [self getMaxPlayViewNumber];
    
    //配置播放子视图
    [self configSubView];
    
    //初始化播放器并开始播放
    [self startMultilePlay];
    
}

-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
    //停止播放
    for (DevMultilePlayManager *manager in playManagerArray) {
        [manager stop];
    }
}

#pragma mark  - 初始化函数
- (void)initData {
    channel = [[DeviceControl getInstance] getSelectChannel];
    device = [[DeviceControl getInstance] GetDeviceObjectBySN:channel.deviceMac];
    viewChannelArray = [[NSMutableArray alloc] initWithCapacity:0];
    playViewArray = [[NSMutableArray alloc] initWithCapacity:0];
    playManagerArray = [[NSMutableArray alloc] initWithCapacity:0];
}

#pragma mark  - 读取多目设备的镜头信息
-(int)getMaxPlayViewNumber {
    int number = 0;
    for (id object in device.multiCameraModesArray) {
        if ([object isKindOfClass:[NSDictionary class]]) {
            NSArray *array = [(NSDictionary*)object objectForKey:@"ChannelOrder"];
            if (array && [array isKindOfClass:[NSArray class]] && array.count > 0) {
                viewChannelArray = [array mutableCopy];
            }
        }
    }
}

#pragma mark  - 配置播放视图
- (void)configSubView {
    if (!viewChannelArray) {
        [MessageUI ShowError:@"Device channel abnormality, play failed"];
        return;
    }
    if (viewChannelArray.count == 2) {
        //双目设备，demo只演示上下2画面的布局
        float y = 120;
        float viewHeight = ScreenWidth* 9/16;
        
        //画面1，上
        PlayView *view1 = [[PlayView alloc] initWithFrame:CGRectMake(0, y, ScreenWidth, viewHeight)];
        [self.view addSubview:view1];
        
        //画面2，下
        PlayView *view2 = [[PlayView alloc] initWithFrame:CGRectMake(0, y + viewHeight, ScreenWidth, viewHeight)];
        [self.view addSubview:view2];
        
        [playViewArray addObject:view1];
        [playViewArray addObject:view2];
        
    }else{
        float y = 120;
        float height = ScreenWidth* 9/16;
        
        //画面1，左上
        PlayView *view1 = [[PlayView alloc] initWithFrame:CGRectMake(0, y, ScreenWidth/2, height/2)];
        [self.view addSubview:view1];
        
        //画面2，右上
        PlayView *view2 = [[PlayView alloc] initWithFrame:CGRectMake(ScreenWidth/2, y, ScreenWidth/2.0, height/2)];
        [self.view addSubview:view2];
        
        //画面3，下
        PlayView *view3 = [[PlayView alloc] initWithFrame:CGRectMake(0, y + height/2, ScreenWidth, height)];
        [self.view addSubview:view3];
        
        [playViewArray addObject:view1];
        [playViewArray addObject:view2];
        [playViewArray addObject:view3];
    }
    
}

#pragma mark  - 初始化播放器并开始播放
- (void)startMultilePlay {
    //初始化主播放控制器    Init DevMultilePlayManager
    for (int i =0; i< viewChannelArray.count; i++) {
        DevMultilePlayManager *multilePlayManager = [[DevMultilePlayManager alloc] init];
        multilePlayManager.renderWnd = [playViewArray objectAtIndex:i];
        multilePlayManager.channel = [[viewChannelArray objectAtIndex:i] intValue];
        multilePlayManager.devID = device.deviceMac;//设备序列号
        multilePlayManager.stream = 1;//这里默认打开了辅码流
        multilePlayManager.delegate = self;
        [(PlayView*)multilePlayManager.renderWnd playViewBufferIng];
        [multilePlayManager startPlay];
        [playManagerArray addObject:multilePlayManager];
    }
}


#pragma mark - 预览结果回调
-(void)mediaPlayer:(DevMultilePlayManager*)mediaPlayer startResult:(int)result DSSResult:(int)dssResult{
    [(PlayView*)mediaPlayer.renderWnd playViewBufferEnd];
    if (result >= 0) {
    }else{
        [MessageUI ShowErrorInt:result];
    }
}


@end
