//
//  IntelViewController.m
//  FunSDKDemo
//
//  Copyright © 2017年 Megatron. All rights reserved.
//

#import "IntelViewController.h"
#import "DisplayView.h"
#import <Masonry/Masonry.h>
#import <FunSDK/FunSDK.h>
#import "NSString+Utils.h"
#import "VRGLViewController.h"
#import "MultipleEyesManager.h"

#define SCALEWIDEH 8192.0
@interface IntelViewController () <UITableViewDelegate,SuperViewSelectPointDelegate,AlarmAreaTypeViewDelegate>
{
    DisplayView *_disPlayView;
    SuperView *superView;
    InterInterfaceControl *control;
}

@property (nonatomic, assign) int directionLimit;
@property (nonatomic,strong) UIBarButtonItem *addBtn;
@property (nonatomic,assign) int msgHandle;
@property (nonatomic,assign) int playHandle;

@property (nonatomic, strong) VRGLViewController *SoftVR;//软解Glkview视图;

@property (nonatomic, strong) UIView *backView;

@end

@implementation IntelViewController

- (instancetype)init{
    self = [super init];
    if (self) {
        self.stream = 0;
        self.pedRuleIndex = 0;
    }
    
    return self;
}

-(AlarmAreaTypeView *)alarmView{
    if (!_alarmView) {
        _alarmView = [[AlarmAreaTypeView alloc] initWithFrame:CGRectZero];
        _alarmView.directArray = [self.directArray mutableCopy];
        if (self.drawType == DrawType_PEA_Area) {
            _alarmView.areaShapeArray = [self.areaShapeArray mutableCopy];
        }
        _alarmView.alarmType = self.drawType;
        _alarmView.delegate = self;
    }
    return _alarmView;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
    DeviceObject *devInfo = [[DeviceControl getInstance] GetDeviceObjectBySN: self.devID];
    if (self.ifMultiSensor) {
        self.SoftVR.devID = self.devID;
        self.playHandle = FUN_MediaRealPlayEx(self.msgHandle, [self.devID UTF8String], self.channelNum == -1 ? 0 : self.channelNum, self.stream,false, (__bridge void*)self.SoftVR.view);
        /// 如果是3镜头一路码流的设备就不走自己画 让SDK绘制
        if ((devInfo.iSceneType == XMVR_TYPE_TWO_LENSES || self.ifMultiSensor) && devInfo.iSceneType != XMVR_TYPE_THREE_LENSES){
            FUN_SetIntAttr(self.playHandle, EOA_MEDIA_YUV_USER, self.msgHandle);//返回Yuv数据
            FUN_SetIntAttr(self.playHandle, EOA_SET_MEDIA_VIEW_VISUAL, 0);//自己画画面
        }
        [self checkIfNeedToCropTheScreen];
    }
}

/// 检测是否需要裁剪画面
- (void)checkIfNeedToCropTheScreen {
    DeviceObject *devInfo = [[DeviceControl getInstance] GetDeviceObjectBySN: self.devID];
    if (devInfo.iSceneType == XMVR_TYPE_THREE_LENSES) {
        JF_Multiple_Eyes_Fake_Display_Mode mode = JF_MEFD_THREE_LENSES_ONE;
        if (self.sensorIndex == 1) {
            mode = JF_MEFD_THREE_LENSES_TWO;
        }else if (self.sensorIndex == 2) {
            mode = JF_MEFD_THREE_LENSES_THREE;
        }
        FUN_MediaAddPlayView(self.playHandle, (__bridge void*)self.SoftVR.view, [MultipleEyesManager playViewJsonParamWithDisplayMode:mode].UTF8String);
    }
    
}

- (void)viewDidDisappear:(BOOL)animated{
    [super viewDidDisappear:animated];
    
    FUN_MediaStop(self.playHandle);
}

-(void)setInterfaceControl:(InterInterfaceControl*)interControl
{
    control = interControl;
    if (self.drawType == DrawType_PEA_Line) {
        control.intelData.ModuleType = 0;
        control.intelData.TripWireEnable = YES;
        control.intelData.PerimeterEnable = NO;
    }else if (self.drawType == DrawType_PEA_Area)
    {
        control.intelData.ModuleType = 0;
        control.intelData.TripWireEnable = NO;
        control.intelData.PerimeterEnable = YES;
    }else if (self.drawType == DrawType_OSC_Move){
        control.intelData.ModuleType = 1;
        control.intelData.AbandumEnable = NO;
        control.intelData.StolenEnable = YES;
    }else if (self.drawType == DrawType_OSC_Stay){
        control.intelData.ModuleType = 1;
        control.intelData.AbandumEnable = YES;
        control.intelData.StolenEnable = NO;
    }
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.msgHandle = FUN_RegWnd((__bridge void*)self);
    
    self.directionLimit = -1;
    self.automaticallyAdjustsScrollViewInsets = NO;
    self.navigationController.navigationBar.translucent = NO;
    self.edgesForExtendedLayout = UIRectEdgeNone;
    
    //创建导航栏
    [self configNav];
    [self createPlayView];
    
    if (self.drawType == DrawType_PEA_Area) {
        self.alarmView.areaNumFirst = self.areaPointNum;
        [self.alarmView makeSelectedTag:(1198 + self.areaPointNum)];
    }else if (self.drawType == DrawType_PEA_Line){
        [self.alarmView makeSelectedTag:(1101 + self.alarmDirection)];
    }
    
    // 进入界面给报警方向和报警区域赋值
    if (self.alarmDirection != -1) {
        superView.control.firstPointType = (DefaultPoint_Type)(self.alarmDirection + 101);
        superView.lastType = (DefaultPoint_Type)(self.alarmDirection + 101);
    }else{
        superView.control.firstPointType = (DefaultPoint_Type)(self.areaPointNum + 198);
        superView.lastType = (DefaultPoint_Type)(self.areaPointNum + 198);
    }
}

-(void)createPlayView
{
    DeviceObject *devInfo = [[DeviceControl getInstance] GetDeviceObjectBySN: self.devID];
    if (self.ifMultiSensor) {
        self.backView = [[UIView alloc] initWithFrame:CGRectZero];
        self.backView.backgroundColor = [UIColor lightGrayColor];
        [self.view addSubview:self.backView];
        
        [self.backView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.view);
            make.left.equalTo(self.view);
            make.width.mas_equalTo(SCREEN_WIDTH);
            make.height.mas_equalTo(self.backView.mas_width).multipliedBy(9/16.0);
        }];
        
        [self.backView addSubview:self.SoftVR.view];
        
        [self.SoftVR.view mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.backView);
        }];
        
        [self addChildViewController:self.SoftVR];
        
        superView = [[SuperView alloc] initWithFrame:CGRectZero];
        superView.delegate = self;
        [superView setDrawType:self.drawType];
        [self setSuperViewInitData];
        [self.backView addSubview:superView];
        
        [superView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.view);
        }];
        
        superView.control.validFrame = CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_WIDTH * 9/16.0);
        
        [self.view addSubview:self.alarmView];
        
        [self.alarmView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.view);
            make.right.equalTo(self.view);
            make.bottom.equalTo(self.view);
            make.top.equalTo(self.SoftVR.view.mas_bottom);
        }];
    }
    else
    {
        if (_disPlayView == nil) {
            self.backView = [[UIView alloc] initWithFrame:CGRectZero];
            self.backView.backgroundColor = [UIColor lightGrayColor];
            [self.view addSubview:self.backView];
            
            [self.backView mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.view);
                make.left.equalTo(self.view);
                make.width.mas_equalTo(SCREEN_WIDTH);
                make.height.mas_equalTo(self.backView.mas_width).multipliedBy(9/16.0);
            }];
            
            _disPlayView = [[DisplayView alloc] initWithFrame:CGRectZero];
            [self.backView addSubview:_disPlayView];
            
            [_disPlayView mas_makeConstraints:^(MASConstraintMaker *make) {
                make.edges.equalTo(self.backView);
            }];
            
            superView = [[SuperView alloc] initWithFrame:CGRectZero];
            superView.delegate = self;
            [superView setDrawType:self.drawType];
            [self setSuperViewInitData];
            [self.backView addSubview:superView];
            
            [superView mas_makeConstraints:^(MASConstraintMaker *make) {
                make.edges.equalTo(self);
            }];
            
            superView.control.validFrame = CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_WIDTH * 9/16.0);
        }
        
        FUN_MediaRealPlay(self.msgHandle, [self.devID UTF8String], self.channelNum, self.stream, (__bridge void*)_disPlayView);
        
        [self.view addSubview:self.alarmView];
        
        [self.alarmView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self);
            make.right.equalTo(self);
            make.bottom.equalTo(self);
            make.top.equalTo(_disPlayView.mas_bottom);
        }];
    }
    
}

-(void)setSuperViewInitData
{
    CGFloat curRate = 9/16.0;
    //设置大的警戒类型
    [superView setDrawType:self.drawType];
    if (self.humanDetection) {
        //人形检测
        if (self.drawType == DrawType_PEA_Line) {
            NSArray *pedRuleArray = [self.humanDetectionDic objectForKey:@"PedRule"];
            NSDictionary *PedRuleDic = [pedRuleArray objectAtIndex:self.pedRuleIndex];
            NSDictionary *RuleLineDic = [PedRuleDic objectForKey:@"RuleLine"];
            
            NSDictionary *PtsDic = [RuleLineDic objectForKey:@"Pts"];
            CGPoint pointStart = CGPointMake([[PtsDic objectForKey:@"StartX"] intValue]/SCALEWIDEH*SCREEN_WIDTH, [[PtsDic objectForKey:@"StartY"] intValue] * curRate/SCALEWIDEH*SCREEN_WIDTH);
            CGPoint pointStop = CGPointMake([[PtsDic objectForKey:@"StopX"] intValue]/SCALEWIDEH*SCREEN_WIDTH, [[PtsDic objectForKey:@"StopY"] intValue]*curRate/SCALEWIDEH*SCREEN_WIDTH);
            superView.control.pointArray = [@[[NSNumber valueWithCGPoint:pointStart],[NSNumber valueWithCGPoint:pointStop]] mutableCopy];
            superView.control.shedArray = [@[[@[[NSNumber valueWithCGPoint:pointStart],[NSNumber valueWithCGPoint:pointStop]] mutableCopy]] mutableCopy];
            
            int alarmDirect = [[RuleLineDic objectForKey:@"AlarmDirect"] intValue];
            if (alarmDirect == 0) {
                superView.control.dPoint.type = DefaultPoint_Type_LeftToRight;
                superView.control.firstPointType = DefaultPoint_Type_LeftToRight;
            }else if (alarmDirect == 1){
                superView.control.dPoint.type = DefaultPoint_Type_RightToLeft;
                superView.control.firstPointType = DefaultPoint_Type_RightToLeft;
            }else if (alarmDirect == 2){
                superView.control.dPoint.type = DefaultPoint_Type_Mutual;
                superView.control.firstPointType = DefaultPoint_Type_Mutual;
            }else{
                [superView.control getDirection];
            }
        }
        if (self.drawType == DrawType_PEA_Area) {
            NSMutableArray *pedRuleArray = [[self.humanDetectionDic objectForKey:@"PedRule"] mutableCopy];
            NSMutableDictionary *PedRuleDic = [[pedRuleArray objectAtIndex:self.pedRuleIndex] mutableCopy];
            NSArray *currentPoint = [[PedRuleDic objectForKey:@"RuleRegion"] objectForKey:@"Pts"];
            int pointNumb = [[[PedRuleDic objectForKey:@"RuleRegion"] objectForKey:@"PtsNum"] intValue];
            NSMutableArray *pointArray = [[NSMutableArray alloc] initWithCapacity:0];
            for (int i = 0; i<pointNumb; i++) {
                NSDictionary *pointDic = [currentPoint objectAtIndex:i];
                CGPoint point = CGPointMake([[pointDic objectForKey:@"X"] intValue]/SCALEWIDEH*SCREEN_WIDTH, [[pointDic objectForKey:@"Y"] intValue]*curRate/SCALEWIDEH*SCREEN_WIDTH);
                [pointArray addObject:[NSNumber valueWithCGPoint:point]];
            }
            int alarmDirect = [[[PedRuleDic objectForKey:@"RuleRegion"] objectForKey:@"AlarmDirect"] intValue];
            superView.areaDirection = alarmDirect;
            superView.control.pointArray = pointArray;
            superView.control.shedArray = [@[[pointArray mutableCopy]] mutableCopy];
        }
    }else{
        //智能分析
        if (self.drawType == DrawType_PEA_Line) {
            NSMutableArray *arrayPoints = [control.intelData.TripWireArray mutableCopy];
            for (int i = 0; i < arrayPoints.count; i++) {
                CGPoint point = [[arrayPoints objectAtIndex:i] CGPointValue];
                point = CGPointMake(point.x, point.y * curRate);
                [arrayPoints replaceObjectAtIndex:i withObject:[NSValue valueWithCGPoint:point]];
            }
            
            superView.control.pointArray = [arrayPoints mutableCopy];
            if (control.intelData.IsDoubleDir == YES) {
                superView.control.dPoint.type = DefaultPoint_Type_Mutual;
            }else{
                [superView.control getDirection];
            }
        }
        if (self.drawType == DrawType_PEA_Area) {
            NSMutableArray *arrayPoints = [control.intelData.PerimeterArray mutableCopy];
            for (int i = 0; i < arrayPoints.count; i++) {
                CGPoint point = [[arrayPoints objectAtIndex:i] CGPointValue];
                point = CGPointMake(point.x, point.y * curRate);
                [arrayPoints replaceObjectAtIndex:i withObject:[NSValue valueWithCGPoint:point]];
            }
            superView.control.pointArray = [arrayPoints mutableCopy];
        }
        if (self.drawType == DrawType_OSC_Stay) {
            NSMutableArray *arrayPoints = [control.intelData.AbandumArray  mutableCopy];
            for (int i = 0; i < arrayPoints.count; i++) {
                CGPoint point = [[arrayPoints objectAtIndex:i] CGPointValue];
                point = CGPointMake(point.x, point.y * curRate);
                [arrayPoints replaceObjectAtIndex:i withObject:[NSValue valueWithCGPoint:point]];
            }
            superView.control.pointArray = [arrayPoints mutableCopy];
        }
        if (self.drawType == DrawType_OSC_Move) {
            NSMutableArray *arrayPoints = [control.intelData.StolenArray mutableCopy];
            for (int i = 0; i < arrayPoints.count; i++) {
                CGPoint point = [[arrayPoints objectAtIndex:i] CGPointValue];
                point = CGPointMake(point.x, point.y * curRate);
                [arrayPoints replaceObjectAtIndex:i withObject:[NSValue valueWithCGPoint:point]];
            }
            superView.control.pointArray = [arrayPoints mutableCopy];
        }
    }
}
#pragma mark - OnFunSDKResult
- (void)baseOnFunSDKResult:(MsgContent *)msg{    switch ( msg->id ) {
#pragma mark 收到开始直播结果消息
        case EMSG_START_PLAY:
        {
        }
            break;
#pragma mark 收到开始缓存数据结果消息
        case EMSG_ON_PLAY_BUFFER_BEGIN:
        {
        }
            break;
#pragma mark 收到缓冲结束开始有画面结果消息
        case EMSG_ON_PLAY_BUFFER_END:
        {
            DeviceObject *devInfo = [[DeviceControl getInstance] GetDeviceObjectBySN: self.devID];
            if (self.ifMultiSensor) {
                /// 如果是3镜头一路码流的设备就不走自己画 让SDK绘制
                if ((devInfo.iSceneType == XMVR_TYPE_TWO_LENSES || self.ifMultiSensor) && devInfo.iSceneType != XMVR_TYPE_THREE_LENSES) {
                    FUN_SetIntAttr(self.playHandle, EOA_MEDIA_YUV_USER, self.msgHandle);//返回Yuv数据
                    FUN_SetIntAttr(self.playHandle, EOA_SET_MEDIA_VIEW_VISUAL, 0);//自己画画面
                    
                    [self.SoftVR setVRType:XMVR_TYPE_TWO_LENSES_IN_ONE];
                    if (self.ifMultiSensor) {
                        if (self.sensorIndex == 0) {
                            [self.SoftVR setTwoLensesDrawMode:TopOnly];
                        }else{
                            [self.SoftVR setTwoLensesDrawMode:BottomOnly];
                        }
                    }else{
                        [self.SoftVR setTwoLensesDrawMode:BottomOnly];
                    }
                }
                [self checkIfNeedToCropTheScreen];
            }
            
        }
            break;
        case EMSG_ON_PLAY_INFO:
        {
            
        }
            break;
        case EMSG_DEV_SET_CONFIG_JSON:{
            [SVProgressHUD dismiss];
            if (msg->param1 < 0) {
                [SVProgressHUD showErrorWithStatus:TS("Save_Failed")];
            }else{
                if( strcmp(msg->szStr, [[NSString stringWithFormat:@"Detect.HumanDetection"] UTF8String])==0 ){
                    [SVProgressHUD showSuccessWithStatus:TS("Save_Success")];
                    if (self.AreaPointNumSaveSuccessAction && self.drawType == DrawType_PEA_Area) {
                        int areaPointNum = superView.lastType - 198;
                        if (superView.lastType == DefaultPoint_Type_C) {
                            areaPointNum = areaPointNum + 1;
                        }
                        self.AreaPointNumSaveSuccessAction(areaPointNum);
                    }
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        FUN_MediaStop(self.playHandle);
                        [self.SoftVR.view removeFromSuperview];
                        self.SoftVR = nil;
                        
                        [self.navigationController popViewControllerAnimated:YES];
                    });
                }
            }
        }
            break;
        //MARK: YUV数据回调
        case EMSG_ON_YUV_DATA:
        {
//            self.SoftVR.mediaStatus = MediaViewStatusPlaying;
            [self.SoftVR PushData:msg->param2 height:msg->param3 YUVData:(unsigned char *)msg->pObject];
        }
            break;
        //MARK: -鱼眼相关处理
        //MARK: 用户自定义信息帧回调
        case EMSG_ON_FRAME_USR_DATA: {
            if (msg->param2 == 0x0e) {
                FUN_SetIntAttr(self.playHandle, EOA_MEDIA_YUV_USER, self.msgHandle);//返回Yuv数据
                FUN_SetIntAttr(self.playHandle, EOA_SET_MEDIA_VIEW_VISUAL, 0);//自己画画面

                [self.SoftVR configSoftEAGLContext];
                
                if (msg->param2 == 0x0e) {
                    [self.SoftVR setVRType:XMVR_TYPE_TWO_LENSES_IN_ONE];
                }
                
                DeviceObject *devInfo = [[DeviceControl getInstance] GetDeviceObjectBySN: self.devID];
                if (devInfo.imageWidth != 0 && devInfo.imageHeight != 0) {
                    [self.SoftVR setVRFecParams:devInfo.imageWidth * 0.5 yCenter:devInfo.imageHeight * 0.5 radius:devInfo.imageWidth * 0.5 Width:devInfo.imageWidth Height:devInfo.imageHeight * 0.5];
                }else {
                    int wh[2] = {0};
                    int vWidth = 0;int vHeight = 0;
                    double ratioDetail = 3/4.0;
                    FUN_GetAttr(msg->sender, EOA_VIDEO_WIDTH_HEIGHT, (char *)wh);
                    if (wh[0] > 0 && wh[1] > 0) {
                        ratioDetail = wh[1]*1.0/wh[0];
                        vWidth = wh[0];
                        vHeight = wh[1];
                    }
                    
                    if (vWidth > 0 && vHeight > 0) {
                        devInfo.imageWidth =  vWidth;
                        devInfo.imageHeight  = vHeight;
                        [self.SoftVR setVRFecParams:devInfo.imageWidth * 0.5 yCenter:devInfo.imageHeight * 0.5 radius:devInfo.imageWidth * 0.5 Width:devInfo.imageWidth Height:devInfo.imageHeight * 0.5];
                    }
                }
                
                if (self.ifMultiSensor) {
                    if (self.sensorIndex == 0) {
                        [self.SoftVR setTwoLensesDrawMode:TopOnly];
                    }else{
                        [self.SoftVR setTwoLensesDrawMode:BottomOnly];
                    }
                }else{
                    [self.SoftVR setTwoLensesDrawMode:BottomOnly];
                }
                
                [self.backView addSubview:self.SoftVR.view];
                
                [self.SoftVR.view mas_makeConstraints:^(MASConstraintMaker *make) {
                    make.edges.equalTo(self.backView);
                }];
                
                [self.backView addSubview:superView];
                
                [superView mas_makeConstraints:^(MASConstraintMaker *make) {
                    make.edges.equalTo(self.view);
                }];
                
                [self.view addSubview:self.alarmView];
                [self.alarmView mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.left.equalTo(self.view);
                    make.right.equalTo(self.view);
                    make.bottom.equalTo(self.view);
                    make.top.equalTo(self.SoftVR.view.mas_bottom);
                }];
            }else if (msg->param2 == 0x10) { // 一路码流3镜头信息帧
                DeviceObject *devInfo = [[DeviceControl getInstance] GetDeviceObjectBySN: self.devID];
                devInfo.iSceneType = XMVR_TYPE_THREE_LENSES;
                int wh[2] = {0};
                int vWidth = 0;int vHeight = 0;
                double ratioDetail = 3/4.0;
                FUN_GetAttr(msg->sender, EOA_VIDEO_WIDTH_HEIGHT, (char *)wh);
                if (wh[0] > 0 && wh[1] > 0) {
                    ratioDetail = wh[1]*1.0/wh[0];
                    vWidth = wh[0];
                    vHeight = wh[1];
                }
                
                if (vWidth > 0 && vHeight > 0) {
                    devInfo.imageWidth =  vWidth;
                    devInfo.imageHeight  = vHeight;
                }
                [self checkIfNeedToCropTheScreen];
            }
        }
            break;
        default:
            break;
    }
}

//MARK: - SuperViewSelectPointDelegate
//选择点完成之后的代理
-(void)SuperViewSelectPointArray:(NSMutableArray*)array
{
    
}

- (void)superViewUserChangedPoint:(BOOL)enable{
    if (enable) {
        _alarmView.cancelBtn.userInteractionEnabled = YES;
        _alarmView.cancelBtn.selected = NO;
        
        _alarmView.btnRollBack.userInteractionEnabled = YES;
        _alarmView.btnRollBack.selected = NO;
    }else{
        _alarmView.cancelBtn.userInteractionEnabled = NO;
        _alarmView.cancelBtn.selected = YES;
        
        _alarmView.btnRollBack.userInteractionEnabled = NO;
        _alarmView.btnRollBack.selected = YES;
    }
    
}

//撤销回调同时修改选择的方向按钮选中状态
- (void)superRoolBackType:(int)type{
    // 进入界面给报警方向和报警区域赋值
    if (self.alarmDirection != -1) {
        
    }else{
        superView.lastType = (DefaultPoint_Type)type;
    }
    [self.alarmView rollBackWithType:type];
}

//MARK: 绘制方向回调
- (void)areaDirection:(int)areaDirection{
    if (self.drawType == DrawType_PEA_Area) {
        if (areaDirection == 0) {
            [self.alarmView hideAreaDirectionTip:NO];
        }else{
            [self.alarmView hideAreaDirectionTip:YES];
        }
    }
}

-(void)btnSaveClicked{
    if (superView.control.pointArray.count <= 1) {
        [SVProgressHUD showErrorWithStatus:TS("Data_exception")];
        return;
    }
    
    CGFloat recoverRate = 16/9.0;
    
    NSMutableArray *arrayPoints = [superView.control.pointArray mutableCopy];
    for (int i = 0; i < arrayPoints.count; i++) {
        CGPoint point = [[arrayPoints objectAtIndex:i] CGPointValue];
        point = CGPointMake(point.x, point.y * recoverRate);
        [arrayPoints replaceObjectAtIndex:i withObject:[NSValue valueWithCGPoint:point]];
    }
    
    if (self.humanDetection) {
        if (superView.control.drawType == DrawType_PEA_Line) {
            CGPoint startPoint = [[arrayPoints firstObject] CGPointValue];
            CGPoint stopPoint = [[arrayPoints lastObject] CGPointValue];
            NSDictionary *dic = @{@"StartX":[NSNumber numberWithInt:(startPoint.x/SCREEN_WIDTH*SCALEWIDEH)],
                                  @"StartY":[NSNumber numberWithInt:(startPoint.y/SCREEN_WIDTH*SCALEWIDEH)],
                                  @"StopX":[NSNumber numberWithInt:(stopPoint.x/SCREEN_WIDTH*SCALEWIDEH)],
                                  @"StopY":[NSNumber numberWithInt:(stopPoint.y/SCREEN_WIDTH*SCALEWIDEH)]
                                  };
            
            NSMutableArray *pedRuleArray = [[self.humanDetectionDic objectForKey:@"PedRule"] mutableCopy];
            NSMutableDictionary *pedRuleDic = [[pedRuleArray objectAtIndex:self.pedRuleIndex] mutableCopy];
            NSMutableDictionary *RuleLineDic = [[pedRuleDic objectForKey:@"RuleLine"] mutableCopy];
            [RuleLineDic setObject:dic forKey:@"Pts"];
            [pedRuleDic setObject:RuleLineDic forKey:@"RuleLine"];
            [pedRuleDic setObject:[NSNumber numberWithInt:0] forKey:@"RuleType"];
            [pedRuleArray replaceObjectAtIndex:self.pedRuleIndex withObject:pedRuleDic];
            [self.humanDetectionDic setObject:pedRuleArray forKey:@"PedRule"];
        }
        if ([superView.control checkGraphValidated]) {
            [SVProgressHUD show];
            [SVProgressHUD showErrorWithStatus:TS("Data_exception")];
            return;
        }
        if (superView.control.drawType == DrawType_PEA_Area) {
            NSMutableArray *pointArray = [[NSMutableArray alloc] initWithCapacity:0];
            for (int i = 0; i < arrayPoints.count; i++) {
                CGPoint point = [[arrayPoints objectAtIndex:i] CGPointValue];
                NSDictionary *dic = @{@"X":[NSNumber numberWithInt:(point.x/SCREEN_WIDTH*SCALEWIDEH)],@"Y":[NSNumber numberWithInt:(point.y/SCREEN_WIDTH*SCALEWIDEH)]};
                [pointArray addObject:dic];
            }
            
            NSMutableArray *pedRuleArray = [[self.humanDetectionDic objectForKey:@"PedRule"] mutableCopy];
            NSMutableDictionary *dic = [[pedRuleArray objectAtIndex:self.pedRuleIndex] mutableCopy];
            NSMutableDictionary *pedRuleDic = [[dic objectForKey:@"RuleRegion"] mutableCopy];
            [pedRuleDic setObject:[NSNumber numberWithInt:arrayPoints.count] forKey:@"PtsNum"];
            //如果是多镜头的 保存区域时默认开启开关
            if (self.ifMultiSensor) {
                [dic setObject:[NSNumber numberWithBool:YES] forKey:@"Enable"];
            }
            [pedRuleDic setObject:[NSNumber numberWithInt:self.directionLimit != -1 ? self.directionLimit : superView.areaDirection] forKey:@"AlarmDirect"];
            [pedRuleDic setObject:pointArray forKey:@"Pts"];
            [dic setObject:pedRuleDic forKey:@"RuleRegion"];
            [dic setObject:[NSNumber numberWithInt:1] forKey:@"RuleType"];
            [pedRuleArray replaceObjectAtIndex:self.pedRuleIndex withObject:dic];
            [self.humanDetectionDic setObject:pedRuleArray forKey:@"PedRule"];
        }
        
        NSError *error;
        NSData *data = [NSJSONSerialization dataWithJSONObject:self.humanDetectionDic options:NSJSONWritingPrettyPrinted error:&error];
        NSString *strValues = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
        
        FUN_DevSetConfig_Json(self.msgHandle, [self.devID UTF8String],"Detect.HumanDetection",[strValues UTF8String] ,[strValues length]+1,self.channelNum);
        [SVProgressHUD showWithStatus:TS("Saving")];
    }else{
        if (superView.control.drawType == DrawType_PEA_Line) {
            [superView.control checkLineDirection];
            control.intelData.TripWireArray = [arrayPoints mutableCopy];
            [superView setNeedsDisplay];
        }
        if ([superView.control checkGraphValidated]) {
            [SVProgressHUD showErrorWithStatus:TS("Data_exception")];
            return;
        }
        if (superView.control.drawType == DrawType_PEA_Area) {
            control.intelData.PerimeterArray = [arrayPoints mutableCopy];
        }
        if (superView.control.drawType == DrawType_OSC_Move) {
            control.intelData.StolenArray = [arrayPoints mutableCopy];
        }
        if (superView.control.drawType == DrawType_OSC_Stay) {
            control.intelData.AbandumArray = [arrayPoints mutableCopy];
        }
        [control setAnalyzePointArrayWithType:superView.control.drawType];
        [control saveAnalyzeConfig];
    }
}
// 返回 按钮
-(void)btnBackClicked
{
    if ([SVProgressHUD isVisible]) {
        return;
    }
    
    FUN_MediaStop(self.playHandle);
    [self.SoftVR.view removeFromSuperview];
    self.SoftVR = nil;
    
    [self.navigationController popViewControllerAnimated:YES];
}

-(void)configNav
{
    self.navigationItem.title = self.navTitle;
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"UserLoginView-back-nor"] style:UIBarButtonItemStylePlain target:self action:@selector(btnBackClicked)];
    self.navigationController.navigationBar.tintColor = [UIColor blackColor];
    
//    self.navigationItem.rightBarButtonItems = @[self.addBtn];
//    self.navigationItem.rightBarButtonItem.tintColor = [UIColor blackColor];
}

#pragma mark - 还原
-(void)cancelSelectScene{
    [self.alarmView unSelectedButton];
    [superView removeAllStep];
}

//MARK:回退到上一步
- (void)rollBackAction{
    [superView rollBackLastStep];
}

#pragma mark - 完成选择应用场景
-(void)compliteSelectScene{
    [self btnSaveClicked];
}

#pragma mark - 选择警戒方向
-(void)selectAlarmOrientation{
    UIAlertActionStyle style0= UIAlertActionStyleDefault;
    UIAlertActionStyle style1= UIAlertActionStyleDefault;
    UIAlertActionStyle style2= UIAlertActionStyleDefault;
    if (self.humanDetection) {
        NSArray *arrayPedRule = [self.humanDetectionDic objectForKey:@"PedRule"];
        NSDictionary *RuleRegioDic = [[self.humanDetectionDic objectForKey:@"PedRule"] objectAtIndex:self.pedRuleIndex];
        int alarmDirect = [[[RuleRegioDic objectForKey:@"RuleRegion"] objectForKey:@"AlarmDirect"] intValue];
        switch (alarmDirect) {
            case 0:
                style1 = UIAlertActionStyleDestructive;
                break;
            case 1:
                style2 = UIAlertActionStyleDestructive;
                break;
            case 2:
                style0 = UIAlertActionStyleDestructive;
                break;
            default:
                break;
        }
    }else{
        if (control.intelData.DirectionLimit == 0) {
            style0 = UIAlertActionStyleDestructive;
        }
        if (control.intelData.DirectionLimit == 1) {
            style1 = UIAlertActionStyleDestructive;
        }
        if (control.intelData.DirectionLimit == 2) {
            style2 = UIAlertActionStyleDestructive;
        }
        
    }
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:TS("alert_line_trigger_direction") message:nil preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *douAction = [UIAlertAction actionWithTitle:TS("Two-way_alert") style:style0 handler:^(UIAlertAction *action){
        if (self.humanDetection) {
            self.directionLimit = 2;
        }else{
            control.intelData.DirectionLimit = 0;
        }
    }];
    UIAlertAction *inAction = [UIAlertAction actionWithTitle:TS("Into_alert") style:style1 handler:^(UIAlertAction *action){
        if (self.humanDetection) {
            self.directionLimit = 0;
        }else{
            control.intelData.DirectionLimit = 1;
        }
    }];
    UIAlertAction *outAction = [UIAlertAction actionWithTitle:TS("Leave_alert") style:style2 handler:^(UIAlertAction *action){
        if (self.humanDetection) {
            self.directionLimit = 1;
        }else{
            control.intelData.DirectionLimit = 2;
        }
    }];
    [alertController addAction:douAction];
    [alertController addAction:inAction];
    [alertController addAction:outAction];
    [self presentViewController:alertController animated:YES completion:nil];
}

#pragma mark - 选择应用场景
-(void)selectScenarios:(DefaultPoint_Type)type{
    [superView setDrawType:self.drawType];
    [superView setSelectSceneType:type];
    if (self.humanDetection) {
        if (type == DefaultPoint_Type_LeftToRight ||
            type == DefaultPoint_Type_RightToLeft ||
            type == DefaultPoint_Type_Mutual) {
            NSMutableArray *pedRuleArray = [[self.humanDetectionDic objectForKey:@"PedRule"] mutableCopy];
            NSMutableDictionary *pedRuleDic = [[pedRuleArray objectAtIndex:self.pedRuleIndex] mutableCopy];
            NSMutableDictionary *ruleLineDic = [[pedRuleDic objectForKey:@"RuleLine"] mutableCopy];
            if (type == DefaultPoint_Type_LeftToRight) {
                [ruleLineDic setObject:[NSNumber numberWithInt:0] forKey:@"AlarmDirect"];
            }else if(type == DefaultPoint_Type_RightToLeft) {
                [ruleLineDic setObject:[NSNumber numberWithInt:1] forKey:@"AlarmDirect"];
            }else{
                [ruleLineDic setObject:[NSNumber numberWithInt:2] forKey:@"AlarmDirect"];
            }
            [pedRuleDic setObject:ruleLineDic forKey:@"RuleLine"];
            [pedRuleArray replaceObjectAtIndex:self.pedRuleIndex withObject:pedRuleDic];
            [self.humanDetectionDic setObject:pedRuleArray forKey:@"PedRule"];
        }
        
    }else{
        if (type == DefaultPoint_Type_Mutual) {
            control.intelData.IsDoubleDir = YES;
        }else if (type == DefaultPoint_Type_RightToLeft || type == DefaultPoint_Type_LeftToRight){
            control.intelData.IsDoubleDir = NO;
        }
    }
}

//MARK: -LazyLoad
-(UIBarButtonItem *)addBtn {
    if (!_addBtn) {
        _addBtn = [[UIBarButtonItem alloc] initWithTitle:TS("ad_save") style:UIBarButtonItemStylePlain target:self action:@selector(btnSaveClicked)];
        
        _addBtn.tintColor = [UIColor whiteColor];
    }
    
    return _addBtn;
}

-(VRGLViewController *)SoftVR {
    if (!_SoftVR) {
        _SoftVR = [[VRGLViewController alloc] init];
    }
    return _SoftVR;
}

- (void)dealloc{
    FUN_UnRegWnd(self.msgHandle);
    self.msgHandle = -1;
    
    [self.SoftVR.view removeFromSuperview];
    self.SoftVR = nil;
}

@end
