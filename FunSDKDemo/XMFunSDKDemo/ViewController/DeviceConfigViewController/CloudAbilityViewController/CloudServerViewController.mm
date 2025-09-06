//
//  CloudServerViewController.m
//  FunSDKDemo
//
//  Created by XM on 2019/1/3.
//  Copyright © 2019年 XM. All rights reserved.
//

#import "CloudServerViewController.h"
#import <JavaScriptCore/JavaScriptCore.h>
#import <FunSDK/FunSDK2.h>
#import "DeviceManager.h"
#import "SystemInfoConfig.h"
#import <Masonry/Masonry.h>
#import <WebKit/WebKit.h>
#import "EncrypManager.h"
#import "NSString+Path.h"
#import <AVFoundation/AVFoundation.h>
#import "AlarmMessageViewController.h"
#import "CloudServerMenuView.h"
#import "ScanViewController.h"

@protocol OCAndJSInteractionProtocol <JSExport>

-(void)closeWindow;
@end

@interface OCAndJSInteraction : NSObject <OCAndJSInteractionProtocol>

@property (nonatomic,weak) id <OCAndJSInteractionProtocol>delegate;

@end

@implementation OCAndJSInteraction


- (void)closeWindow{
    if (self.delegate) {
        [self.delegate closeWindow];
    }
}

@end









@interface CloudServerViewController () <WKScriptMessageHandler,WKNavigationDelegate,OCAndJSInteractionProtocol,SystemInfoConfigDelegate,UINavigationControllerDelegate, UIImagePickerControllerDelegate>


@property (nonatomic, strong) NSString *hardWare;       //硬件版本

@property (nonatomic, strong) NSString *softWare;       //软件版本

@property (nonatomic, strong) WKWebView *webView;

@property (nonatomic, strong) NSURLRequest *webURLRequest;

@property (nonatomic,strong) JSContext *context;

@property (nonatomic, strong) UIProgressView *progressView;

@property (nonatomic,strong) NSTimer *countTimer;
@property (nonatomic,assign) int curLoadNum; // 范围 1-10
@property (nonatomic,assign) BOOL ifFinished;   // 是否加载完毕

@property (nonatomic,strong) SystemInfoConfig *config;

@property (nonatomic,copy) NSString *reference;     //
@property (nonatomic,copy) NSString *payRefresh;    // 支付后需要刷新的界面地址

@property (nonatomic,copy) NSString *lastUrl;       // 最后一次重定向网址

@property (nonatomic,assign) BOOL needJumpPal;      // 是否需要主动解析跳转
@property (nonatomic, strong) NSURLRequest *palURLRequest;

/**
 @brief 从积分系统跳转到BOSS系统
 */
@property (nonatomic, copy) NSString *integralJumpToBOSSHostString;

//导航栏按钮
@property (nonatomic,strong) UIButton *btnBack;
//导航栏右侧功能按钮
@property (nonatomic,strong) UIView *navRightView;
//导航栏右侧按钮无关闭按钮
@property (nonatomic,strong) UIView *navRightNoCloseView;
//导航栏右侧只有关闭按钮
@property (nonatomic,strong) UIView *navRightCloseView;

//更多选择栏
@property (nonatomic,strong) CloudServerMenuView *menuView;
@property (nonatomic, strong)NSMutableArray *moreArrayTitle; //原生导航栏-更多菜单数据源

@end


#define appScheme @"appScheme,可在开放平台后台查看，或联系客服人员询问"

@implementation CloudServerViewController

- (void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [[UIApplication sharedApplication] setIdleTimerDisabled:YES];

    //云服务跳转相关 图片或者回放
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"openCloudStorageList"];
    //扫描二维码
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"openQRScan"];
    //将支持云服务的设备及信息传给网页 网页主界面设备列表显示用
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"getSupportCloudServerDevList"];
    //将对应设备缩略图传给网页 AI等服务的报警消息列表里的缩略图显示使用
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"getDevListThumbnail"];
    //从app获取app基础信息
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"getAppBaseMessage"];
    //app域名同步到H5
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"getIPConfig"];
    //判断相机权限是否开启 点击拍照时触发 网页自己实现图片数据获取 APP只提供权限返回
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"appCameraEnabled"];
    //从相册获取图片 APP实现相册图片的获取
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"appChosePhotoFromAlbum"];
    //从相册获取视频 APP实现相册视频的获取
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"appChoseVideoFromAlbum"];
    //点击进入查看具体报警消息 AI等服务的报警消息列表使用
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"viewingAlarmMessages"];
    //导航栏和底部工具栏状态更新
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"setTopBottomBar"];
    //获取app中某个设备是否登录过
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"checkDevLogin"];
    //打开云回放
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"openCloudPlayBack"];
    //拉起前判断是否可用
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"paymentAvailableWithStyle"];
    //PayPal支付
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"payPalCard"];
    //购买成功后回调
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"notifyOrderResult"];
    //获取设备信息 绑定等操作使用
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"getDeviceBySn"];
    //登录token异常
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"accessTokenError"];
    //打开检测区域
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"openDetectionArea"];
    //上报账号登录用户ID
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"getLoginUid"];
    //手机推送是否打开
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"getAlarmPushInfo"];
    //如果手机推送没有打开，点击之后打开设置界面
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"openPhoneSysSettings"];
    //云事件
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"openCloudMessage"];
    //打开报警推送设置
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"openAlarmSettings"];
    //使用卡券进入兑换云服务网页
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"openCloudWebView"];
    //外部网页跳转 新开页面
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"openThirdpartyWebView"];
    //外部网页跳转 新开页面 不自动返回
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"openThirdpartyWebViewNoback"];
    //打开app原生页面
    [self.webView.configuration.userContentController addScriptMessageHandler:self name:@"turnAppPageByH5"];
    
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [[UIApplication sharedApplication] setIdleTimerDisabled:NO];
    [self.navigationController.navigationBar setHidden:NO];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"closeWindow"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"openCloudStorageList"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"openQRScan"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"getSupportCloudServerDevList"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"getDevListThumbnail"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"getAppBaseMessage"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"getIPConfig"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"appCameraEnabled"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"appChosePhotoFromAlbum"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"appChoseVideoFromAlbum"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"viewingAlarmMessages"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"setTopBottomBar"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"checkDevLogin"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"openCloudPlayBack"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"paymentAvailableWithStyle"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"payPalCard"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"notifyOrderResult"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"getDeviceBySn"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"accessTokenError"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"openDetectionArea"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"getLoginUid"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"getAlarmPushInfo"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"openPhoneSysSettings"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"openCloudMessage"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"openAlarmSettings"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"openCloudWebView"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"openThirdpartyWebView"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"openThirdpartyWebViewNoback"];
    [self.webView.configuration.userContentController removeScriptMessageHandlerForName:@"turnAppPageByH5"];
    
    //导航栏恢复原来的颜色
    [self changeNavigationBarColor:GlobalMainColor navigationBar:self.navigationController.navigationBar];
}


- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.automaticallyAdjustsScrollViewInsets = NO;
    
    self.navigationItem.title = TS("Cloud_storage");
    self.navigationItem.titleView = [[UILabel alloc] initWithTitle:self.navigationItem.title name:NSStringFromClass([self class])];
    
    [self myConfigNav];
    

    [self.view addSubview:self.webView];
    [self.webView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self);
        make.leading.equalTo(self);
        make.trailing.equalTo(self);
        make.top.equalTo(self);
    }];
    
    self.progressView = [[UIProgressView alloc]initWithProgressViewStyle:UIProgressViewStyleDefault];
    self.progressView.frame = CGRectMake(0, 0, ScreenWidth, 10);
    self.progressView.progress = 0;
    self.progressView.progressTintColor = [UIColor blueColor];
    self.progressView.trackTintColor = [UIColor lightGrayColor];
    //设置进度条的高度，下面这句代码表示进度条的宽度变为原来的1倍，高度变为原来的1.5倍.
    self.progressView.transform = CGAffineTransformMakeScale(1.0f, 1.5f);
    [self.webView addSubview:self.progressView];
    
    // 先判断是否是主账号，然后根据结果继续操作 （demo没有处理回调，如果没有主账号系统或者联系人系统的话，这个方法就不用调用处理）
    [[DeviceManager getInstance] checkMasterAccount:nil];
    //判断当前硬件和软件信息，云服务需要用到这两个信息
    [self checkDeviceAbility];
}

- (void)appDidBecomeActive{
    if (self.payRefresh.length > 0) {
        [self.webView loadRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:[self URLDecodedString:self.payRefresh]]]];
        self.payRefresh = @"";
    }
    //检测app系统报警推送是否打开
    [self getPhonePushNotifyPermission];
}

//MARK: ConfigNav
- (void)myConfigNav{
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:self.btnBack];
    UIBarButtonItem *rightItem = [[UIBarButtonItem alloc] initWithCustomView:self.navRightView];
    self.navigationItem.rightBarButtonItem = rightItem;
}

//MARK: 原生返回 和HTML返回不是一个
-(void)leftBtnClicked{
    [self.navigationController popViewControllerAnimated:YES];
}

//MARK: HTML返回
- (void)leftBtnClickedHTML{
    __weak typeof(self) weakSelf = self;
    NSString *method = [NSString stringWithFormat:@"backResponse()"];
    dispatch_async(dispatch_get_main_queue(), ^{
        //OC调用JS方法
        [self.webView evaluateJavaScript:method completionHandler:^(id _Nullable response, NSError * _Nullable error) {
            if(error || !self.webView.canGoBack){
                dispatch_async(dispatch_get_main_queue(), ^{
                    [weakSelf leftBtnClicked];
                });
            }
            NSLog(@"cycloud %@",error);
        }];
    });
}

//更多按钮点击
- (void)btnMoreClicked{
    __weak typeof(self) weakSelf = self;
    if (self.moreArrayTitle.count > 0 ) {
        if (_menuView) {
            [_menuView forceDismiss];
        }
        self.menuView = [[CloudServerMenuView alloc] initWithTitleArray:self.moreArrayTitle alertResult:^(NSInteger index) {
            NSString *funKey = weakSelf.moreArrayTitle[index][@"funKey"];
            if ([funKey isEqualToString:@"myOrders"] || [funKey isEqualToString:@"myCoupons"] || [funKey isEqualToString:@"myDevices"]) {
                NSString *method = [NSString stringWithFormat:@"getRightFunResponse('%@')",funKey];
                [weakSelf webViewEvaluateJavaScript:method];
            }else if ([funKey isEqualToString:@"goHome"]){
                [weakSelf closeWindow];
            }
        }];
        [self.menuView showAlertView:self.view];
    } else {
        NSString *method = [NSString stringWithFormat:@"moreContentResponse()"];
        [self webViewEvaluateJavaScript:method];
    }
}

//MARK: WKScriptMessageHandler
- (void)userContentController:(WKUserContentController *)userContentController didReceiveScriptMessage:(WKScriptMessage *)message{
    dispatch_async(dispatch_get_main_queue(), ^{
        if ([message.name isEqualToString:@"closeWindow"]) { //关闭窗口
            [self closeWindow];
        }else if ([message.name isEqualToString:@"openCloudStorageList"]){ //云服务跳转相关 图片或者回放
            [self openCloudStorageList:message];
        }else if ([message.name isEqualToString:@"openQRScan"]){ //扫二维码
            [self onScanQRCode];
        }else if ([message.name isEqualToString:@"getSupportCloudServerDevList"]){//获取支持云服务的设备，然后传给网页
            [self getSupportCloudServerDevList];
        }else if([message.name isEqualToString:@"getDevListThumbnail"]){//获取对应设备缩略图传给网页
            [self getDevListThumbnail:message];
        }else if ([message.name isEqualToString:@"getAppBaseMessage"]){//获取app基础信息传给网页
            [self getAppBaseMessage];
        }else if ([message.name isEqualToString:@"getIPConfig"]) {//获取app域名同步传给网页
            [self getIPConfig];
        }else if ([message.name isEqualToString:@"appCameraEnabled"]){//获取相机权限是否开启
            [self getAppCameraEnabled];
        }else if ([message.name isEqualToString:@"appChosePhotoFromAlbum"]){//从相册获取图片
            [self getAppChosePhotoFromAlbum];
        }else if ([message.name isEqualToString:@"appChoseVideoFromAlbum"]){//从相册获取视频
            [self getAppChoseVideoFromAlbum];
        }else if ([message.name isEqualToString:@"viewingAlarmMessages"]){//点击进入查看具体报警消息
            [self openAlarmMessageVC:message];
        }else if ([message.name isEqualToString:@"setTopBottomBar"]){//控制显示隐藏tabbar 以及导航栏状态
            [self setTopBottomBar:message];
        }else if ([message.name isEqualToString:@"checkDevLogin"]){//判断设备是否登录过
            [self checkDevLogin:message];
        }else if ([message.name isEqualToString:@"openCloudPlayBack"]){//进入云回放
            [self openCloudPlayBack:message];
        }else if ([message.name isEqualToString:@"paymentAvailableWithStyle"]){//拉起支付前判断是否可以用
            [self paymentAvailableWithStyle:message];
        }else if ([message.name isEqualToString:@"payPalCard"]){//PayPal支付
            [self payPalCard:message];
        }else if ([message.name isEqualToString:@"notifyOrderResult"]){//购买成功后回调
            [self notifyOrderResult:message];
        }else if ([message.name isEqualToString:@"getDeviceBySn"]){//获取设备信息 绑定等操作使用
            [self getDeviceBySn:message];
        }else if ([message.name isEqualToString:@"accessTokenError"]){//登录token异常
            [self accessTokenError];
        }else if ([message.name isEqualToString:@"openDetectionArea"]){//打开检测区域（如果有该业务设计的话）
            [self openDetectionArea:message];
        }else if ([message.name isEqualToString:@"getLoginUid"]){//用户登录ID上报
            [self getLoginUid];
        }else if ([message.name isEqualToString:@"getAlarmPushInfo"]){//手机推送是否打开
            [self getPhonePushNotifyPermission];
        }else if ([message.name isEqualToString:@"openPhoneSysSettings"]){//如果手机推送没有打开，点击之后打开设置界面
            [self openPhoneSysSettings];
        }else if ([message.name isEqualToString:@"openCloudMessage"]){//云事件
                [self openCloudMessage:message];
        }else if ([message.name isEqualToString:@"openAlarmSettings"]){//打开报警推送设置
            [self openAlarmSettings:message];
        }else if ([message.name isEqualToString:@"openCloudWebView"]){//H5打开云服务
            [self openCloudWebView:message];
        } else if ([message.name isEqualToString:@"openThirdpartyWebView"]){//外部网页跳转 新开页面
            [self openThirdpartyWebView:message backResponse:YES];
        }else if ([message.name isEqualToString:@"openThirdpartyWebViewNoback"]){//外部网页跳转 新开页面  不触发自动返回
            [self openThirdpartyWebView:message backResponse:NO];
        }else if ([message.name isEqualToString:@"turnAppPageByH5"]){// 打开app原生页面
            [self turnAppPageByH5:message];
        }
        
    });
}

//MARK: 关闭窗口
- (void)closeWindow{
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.navigationController popViewControllerAnimated:YES];
        
    });
}

//MARK: 云服务跳转相关 图片或者回放
- (void)openCloudStorageList:(WKScriptMessage *)message{
    NSDictionary *dic = (NSDictionary *)message.body;
    NSString *body = [dic objectForKey:@"body"];
    if ([body isEqualToString:@"0"]) {
        [self gotoCloudPhotoVC];
    }else if ([body isEqualToString:@"1"]){
        [self gotoCloudVideoPlaybackVC];
    }
}

// 界面跳转
- (void)gotoCloudPhotoVC {
    CloudPhotoViewController *cloudPhotoVC = [[CloudPhotoViewController alloc] init];
    [self.navigationController pushViewController:cloudPhotoVC animated:YES];
}
- (void)gotoCloudVideoPlaybackVC {
    CloudVideoViewController *cloudVideoVC = [[CloudVideoViewController alloc] init];
    [self.navigationController pushViewController:cloudVideoVC animated:YES];
}


//MARK:  扫二维码
-(void)onScanQRCode{
    //跳转到扫码页面
    ScanViewController *VC = [[ScanViewController alloc] init];
    VC.block = ^(NSString *text){
        NSString *action = [NSString stringWithFormat:@"openQRScanResponse('%@')",text];
        [self.webView evaluateJavaScript:action completionHandler:^(id _Nullable, NSError * _Nullable error) {
            NSLog(@"");
        }];
    };
    [self.navigationController pushViewController:VC animated:YES];
}


//MARK: 获取支持云服务的设备，然后传给网页
- (void)getSupportCloudServerDevList{
    NSMutableDictionary *dicInfo = [NSMutableDictionary new];
    
    NSString *userID = [[LoginShowControl getInstance] getLoginUserId];
    if (userID) {
        [dicInfo setObject:userID forKey:@"userId"];
    }
    //app version
    NSDictionary *dicAPPInfo = [[NSBundle mainBundle] infoDictionary];
    NSString *appVersion = [dicAPPInfo objectForKey:@"CFBundleShortVersionString"];
    NSString *appName = [dicAPPInfo objectForKey:@"CFBundleDisplayName"];
    NSString *appBundleID = [dicAPPInfo objectForKey:@"CFBundleIdentifier"];
    [dicInfo setObject:appVersion forKey:@"appVersion"];
    [dicInfo setObject:appName forKey:@"appName"];
    [dicInfo setObject:appBundleID forKey:@"packageName"];
    [dicInfo setObject:@"iOS" forKey:@"sysOSType"];
    
    //获取支持云服务的设备
    NSMutableArray *devList = [NSMutableArray new];
    NSMutableArray *deviceArray = [[DeviceControl getInstance] currentDeviceArray];
    for (DeviceObject *dev in deviceArray) {
        BOOL serviceSupport = YES;
        // 判断条件：xmc.service.support或者xmc.css.vid.support为true （需自行实现）
        //............
        if(serviceSupport){
            NSDictionary *devDic = @{@"devId":dev.deviceMac,
                                     @"devType":[NSNumber numberWithInt:dev.nType]
            };
            [devList addObject:devDic];
        }
    }
    [dicInfo setObject:devList forKey:@"devList"];
    //    {
    //    "userId": "",//账号登录返回的用户ID,
    //    "devList": [
    //     {
    //     "devId": "",//设备序列号
    //     "devName": "",//设备名称
    //     "devType": "",//设备类型（从systeminfo获取）参考： 03.设备类型
    //    "devState":0,//设备状态，枚举： 0 -> 离线，1 -> 在线，2 -> 休眠，3 -> 深度休眠,
    //    "maxChnNum":0, //云服务支持最大通道数
    //    "oemId": ""
    //    "chnList": [
    //     {
    //     "chnId": 0,//通道号
    //     "chnState": 0//通道状态,枚举：0-> 未获取到数据或者无效数据..使用普通的通道状态数据,1-> 无用,2-> 未配置,3-> 未登录,4-> 未连接,5-> 已连接,6-> 登录失败,7-> 前端设备不在线,8-> IP受限,9-> 休眠
    //     }
    //     ]
    //    }
    //     ],
    //     "appVersion": "",//APP版本号
    //     "appName": "",//APP名称
    //     "packageName": "",//APP包名
    //    "sysOSType":"Android"//系统类型 iOS、Android、Windows、HarmonyOS
    //    }
    
    NSString *paraStr = [NSString convertToJSONData:dicInfo];
    paraStr = [NSString noSpaceEnter:paraStr];
    //将特殊字符转回空格
    paraStr = [paraStr stringByReplacingOccurrencesOfString:@"($jfs$)" withString:@" "];
    paraStr = [NSString xmURLEncodedString:paraStr];
    NSString *method = [NSString stringWithFormat:@"getSupportCloudServerDevListResponse('%@')",paraStr];
    [self webViewEvaluateJavaScript:method];
}

//MARK: 获取对应设备缩略图传给网页
- (void)getDevListThumbnail:(WKScriptMessage *)message{
    NSMutableArray *devList = [[message.body objectForKey:@"body"] mutableCopy];
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_HIGH, 0), ^{
        NSMutableDictionary *dicResponse = [NSMutableDictionary dictionaryWithCapacity:devList.count];
        for (int i = 0;i < devList.count;i++){
            NSString *key = [devList objectAtIndex:i];
            BOOL needAppendChannel = NO;
            if (![key containsString:@"_"]) {
                DeviceObject *dev = [[DeviceControl getInstance] GetDeviceObjectBySN:key];
                /*判断下是否是多通道设备,如果是多通道设备 needAppendChannel = YES */
                //判断方法自行实现
                //if (dev && dev.isMultiChannel) {
                //    needAppendChannel = YES;
                //}
            }
            NSString *path = [NSString devThumbnailFile:needAppendChannel ? [key stringByAppendingString:@"_0"] : key ];
            UIImage *img = [UIImage imageWithContentsOfFile:path];
            NSString *base64DataString = @"";
            if (img) {
                base64DataString  = [@"data:image/jpeg;base64," stringByAppendingString:[UIImage base64EncodedStringFromImage:img imageType:JFImage_JPEG maxWidth:100]];
            }
            [dicResponse setObject:base64DataString forKey:key];
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            // 将字典转化成JSON字符串
            NSData *data = [NSJSONSerialization dataWithJSONObject:dicResponse options:NSJSONWritingPrettyPrinted error:nil];
            NSString *paraStr = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
            // 将JSON字符串转成无换行无空格字符串
            paraStr = [NSString noSpaceEnter:paraStr];
            NSString *method = [NSString stringWithFormat:@"getDevListThumbnailResponse('%@')",paraStr];
            NSLog(@"%@",method);
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [self webViewEvaluateJavaScript:method];
            });
        });
    });
}

//MARK: 获取app基础信息传给网页
- (void)getAppBaseMessage{
    NSDictionary *dicInfo = @{@"appKey":OCSTR(APPKEY),@"uuid":OCSTR(APPUUID),@"secret":OCSTR(APPSECRET),@"moveCard":[NSNumber numberWithInt:MOVECARD]};
    NSString *jsonString = [NSString convertToJSONData:dicInfo];
    // 将JSON字符串转成无换行无空格字符串
    jsonString = [NSString noSpaceEnter:jsonString];
    NSString *method = [NSString stringWithFormat:@"getAppBaseMessageResponse('%@')",jsonString];
    [self webViewEvaluateJavaScript:method];
}

//MARK: 获取app域名同步传给网页
- (void)getIPConfig{
    // 根据用户的登录国家地区，从服务器获取下发的域名
    NSMutableDictionary *jsonDic =  [[NSMutableDictionary alloc] init];
    //获取服务器发下的当前登录国家的域名（接口FUN_SysGetPhoneSupportAreaCodeAndUrl下发的）（自行实现）
    //jsonDic = [self.cloudRequestUrlManager getAllUrl]];
    //示例：Printing description of jsonDic:
    //    {
    //        amsUrl = "https://cn-rs.xxx.net";
    //        bossJFUrl = "https://boss22-api-cn.xxx.net";
    //        bossUrl = "https://boss22-api-cn.xxx.net";
    //        buryUrl = "https://dsc-node-cn.xxx.com";
    //        capsUrl = "https://caps-cn.xxx.com";
    //        chatbot = "https://chatbot.xxx.com";
    //        countryNo = CN;
    //        diskUrl = "https://jfdrive-cn.xxx.net";
    //        dns = "223.6.6.6";
    //        jvssUrl = "https://cn-jvss.xxx.net";
    //        openApiUrl = "https://api-cn.xxx.com";
    //        popoverUrl = "https://promotion.xxx.net";
    //    }
    // 将字典转化成JSON字符串
    NSData *data = [NSJSONSerialization dataWithJSONObject:jsonDic options:NSJSONWritingPrettyPrinted error:nil];
    NSString *paraStr = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    // 将JSON字符串转成无换行无空格字符串
    paraStr = [NSString noSpaceEnter:paraStr];
    NSString *method = [NSString stringWithFormat:@"getIPConfigResponse('%@')",paraStr];
    NSLog(@"%@",method);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self webViewEvaluateJavaScript:method];
    });
    Fun_Log(method.UTF8String);
}

//MARK: 获取相机权限是否开启
- (void)getAppCameraEnabled{
    AVAuthorizationStatus authStatus = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
    NSString *method = @"appCameraEnabledResponse(true)";
    if (authStatus != AVAuthorizationStatusAuthorized) {
        //AVAuthorizationStatusNotDetermined 这种情况可根据实际业务需求，选择是否加入弹窗申请授权。
        //......
        method = @"appCameraEnabledResponse(false)";
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self webViewEvaluateJavaScript:method];
    });
    
}

//MARK: 打开相册，获取图片
- (void)getAppChosePhotoFromAlbum{
    UIImagePickerController *imagePickerController = [[UIImagePickerController alloc] init];
    imagePickerController.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
    imagePickerController.delegate = self;
    [[VCManager getCurrentVC].navigationController presentViewController:imagePickerController animated:YES completion:nil];
}

//MARK: 打开相册，获取视频
- (void)getAppChoseVideoFromAlbum{
    UIImagePickerController *imagePickerController = [[UIImagePickerController alloc] init];
    imagePickerController.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
    imagePickerController.delegate = self;
    // 设置媒体类型为视频
    imagePickerController.mediaTypes = @[@"public.movie"];
    [[VCManager getCurrentVC].navigationController presentViewController:imagePickerController animated:YES completion:nil];
}

//UIImagePickerControllerDelegate
- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary<UIImagePickerControllerInfoKey,id> *)info{
    dispatch_async(dispatch_get_main_queue(), ^{
        NSString *mediaType = info[UIImagePickerControllerMediaType];
        // 判断是否选择的是视频
        if ([mediaType isEqualToString:@"public.movie"]) {
            NSURL *videoURL = info[UIImagePickerControllerMediaURL];
            // 在videoURL中获取选择的视频URL
            NSData *videoData = [NSData dataWithContentsOfURL:videoURL];
            NSString *method = [NSString stringWithFormat:@"appChoseVideoFromAlbumResponse('%@')",[videoData base64EncodedStringWithOptions:NSDataBase64Encoding64CharacterLineLength]];
            [self webViewEvaluateJavaScript:method];
        }else{
            UIImage *selectedImage = [info objectForKey:UIImagePickerControllerOriginalImage];
            NSString *base64DataString = [@"data:image/jpeg;base64," stringByAppendingString:[UIImage base64EncodedStringFromImage:selectedImage imageType:JFImage_JPEG]];
            if (!base64DataString) {
                base64DataString = @"";
            }
            NSString *method = [NSString stringWithFormat:@"appChosePhotoFromAlbumResponse('%@')",base64DataString];
            [self webViewEvaluateJavaScript:method];
        }
        
        [picker dismissViewControllerAnimated:YES completion:nil];
    });
}

//MARK: 打开设备的报警消息页面
- (void)openAlarmMessageVC:(WKScriptMessage *)message{
    NSDictionary *dicBody = message.body;
    if (dicBody && [dicBody isKindOfClass:[NSDictionary class]]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSString *jsonData = [dicBody objectForKey:@"body"];
            NSDictionary *dic = [NSString dictionaryWithJsonString:jsonData];
            NSString *devID = [dic objectForKey:@"devId"];
            NSString *picID = [dic objectForKey:@"AlarmId"];
            NSString *picTime = [dic objectForKey:@"AlarmTime"];
            //跳转到设备的报警消息页面
            AlarmMessageViewController *vc = [AlarmMessageViewController new];
            vc.devID = devID;
            //可以根据网页传过来的picID、picTime在消息列表进行筛选定位 （自行设计、实现）
            //vc.picID = picID;
            //vc.picTime = picTime;
            [[VCManager getCurrentVC].navigationController pushViewController:vc animated:YES];
        });
    }
}

//MARK: 控制显示隐藏tabbar 以及导航栏状态
- (void)setTopBottomBar:(WKScriptMessage *)message{
    NSDictionary *dicBody = message.body;
    if (dicBody && [dicBody isKindOfClass:[NSDictionary class]]) {
        NSString *jsonData = [dicBody objectForKey:@"body"];
        NSMutableDictionary *dicVCState = [[NSString dictionaryWithJsonString:jsonData] mutableCopy];
        self.moreArrayTitle = [NSMutableArray new];
        //1、更多列表数据
        if ([dicVCState objectForKey:@"rightMoreFun"]) {
            NSMutableArray *data = [[dicVCState objectForKey:@"rightMoreFun"] mutableCopy];
            for (NSInteger i = data.count - 1;i >= 0;i--){
                NSMutableDictionary *dic = [[data objectAtIndex:i] mutableCopy];
                //根据funkey，匹配需要的图标
                NSString *key = [dic objectForKey:@"funKey"];
                NSString *iconName = @"";
                if ([key isEqualToString:@"myOrders"]) {
                    iconName = @"nav_btn_order";
                }else if ([key isEqualToString:@"myCoupons"]){
                    iconName = @"nav_btn_ticket";
                }else if ([key isEqualToString:@"myDevices"]){
                    iconName = @"nav_btn_device";
                }else if ([key isEqualToString:@"goHome"]){
                    iconName = @"nav_btn_home";
                }
                [dic setObject:iconName forKey:@"icon"];
                [data replaceObjectAtIndex:i withObject:dic];
            }
            self.moreArrayTitle = [data mutableCopy];
        }
        //2、导航栏返回按钮是否显示
        self.btnBack.hidden = ![[dicVCState objectForKey:@"isBackShow"] boolValue];//和android统一 根据服务器返回确定是否显示返回按钮
        
        //3、刷新导航栏右侧按钮
        if (![dicVCState objectForKey:@"rightMoreFun"] || self.moreArrayTitle.count == 0) {
            //右侧仅有一个“关闭”按钮样式（
            UIBarButtonItem *rightItem = [[UIBarButtonItem alloc] initWithCustomView:self.navRightCloseView];
            self.navigationItem.rightBarButtonItem = rightItem;
        }else{
            //右侧有“...”更多和一个“关闭”按钮样式
            UIBarButtonItem *rightItem = [[UIBarButtonItem alloc] initWithCustomView:self.navRightView];
            self.navigationItem.rightBarButtonItem = rightItem;
        }
        if ([dicVCState objectForKey:@"isCloseShow"]) {
            [self showCloseButton:[[dicVCState objectForKey:@"isCloseShow"] boolValue] onlyClose:NO];
            //如果没有更多列表 不显示更多按钮
            if (![dicVCState objectForKey:@"rightMoreFun"] ||self.moreArrayTitle.count == 0) {
                [self showCloseButton:[[dicVCState objectForKey:@"isCloseShow"] boolValue] onlyClose:YES];
            }
        }
        //4、刷新标题
        self.navigationItem.title = [dicVCState objectForKey:@"title"];
        //5、导航栏背景色
        NSString *navBackGroundColor = [dicVCState objectForKey:@"titleBackground"];
        if (navBackGroundColor && navBackGroundColor.length > 0) {
            //设置导航栏背景色
            ///控制导航栏的背景颜色和底部线的隐藏
            [self changeNavigationBarColor:[UIColor colorWithHexStr:navBackGroundColor] navigationBar:self.navigationController.navigationBar];
        }
    }
}

- (void)changeNavigationBarColor:(UIColor *)color navigationBar:(UINavigationBar *)navigationBar{
    ///控制导航栏的背景颜色和底部线的隐藏
    if (@available(iOS 13.0, *)) {
        UINavigationBarAppearance *appearance = [UINavigationBarAppearance new];
        [appearance configureWithOpaqueBackground];//重置导航栏背景颜色和阴影
        appearance.backgroundColor = color;
        appearance.shadowImage = [UIImage new];
        appearance.shadowColor = nil;
        navigationBar.standardAppearance = appearance;
        navigationBar.scrollEdgeAppearance = appearance;
    } else {
        // Fallback on earlier versions
        navigationBar.barTintColor = color;
        [navigationBar setShadowImage:[UIImage new]];
        [navigationBar setBackgroundImage:[UIImage new] forBarMetrics:UIBarMetricsDefault];
    }
}

// 控制关闭按钮是否显示
- (void)showCloseButton:(BOOL)show onlyClose:(BOOL)only{
    if (show) {
        if (only) {
            //仅有“关闭”按钮样式（自行实现）
            UIBarButtonItem *rightItem = [[UIBarButtonItem alloc] initWithCustomView:self.navRightCloseView];
            self.navigationItem.rightBarButtonItem = rightItem;
        }else{
            //“...”更多和“关闭”按钮样式（自行实现）
            UIBarButtonItem *rightItem = [[UIBarButtonItem alloc] initWithCustomView:self.navRightView];
            self.navigationItem.rightBarButtonItem = rightItem;
        }
    }else{
        //仅有“...”更多按钮样式（自行实现）
        UIBarButtonItem *rightItem = [[UIBarButtonItem alloc] initWithCustomView:self.navRightNoCloseView];
        self.navigationItem.rightBarButtonItem = rightItem;
    }
}

//MARK: 检测设备是否登录过
- (void)checkDevLogin:(WKScriptMessage *)message{
    NSDictionary *dicBody = message.body;
    if (dicBody && [dicBody isKindOfClass:[NSDictionary class]]) {
        NSString *devID = [dicBody objectForKey:@"body"];
        BOOL login = NO;
        //根据设备id判断设备再app中是否成功登录过（自行实现）
        //........
        if (login) {
            NSString *method = [NSString stringWithFormat:@"checkDevLoginResponse(true)"];
            [self webViewEvaluateJavaScript:method];
        }else{
            NSString *method = [NSString stringWithFormat:@"checkDevLoginResponse(false)"];
            [self webViewEvaluateJavaScript:method];
        }
    }
}

//MARK: 打开云回放页面
- (void)openCloudPlayBack:(WKScriptMessage *)message{
    NSDictionary *dicBody = message.body;
    if (dicBody && [dicBody isKindOfClass:[NSDictionary class]]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSDictionary *dic = [dicBody objectForKey:@"body"];
            NSNumber *channelNumber = [dic objectForKey:@"chnId"];
            int enableUserID = [[dic objectForKey:@"isEnableUserId"] intValue];
            
            NSString *devID = [dic objectForKey:@"devId"];
            int channel = [channelNumber intValue];
            //拿到网页传过来的设备id和通道号，跳转到云回放页面(自行实现)
            //....
        });
    }
}

//MARK: 拉起支付前判断是否可以用(微信和支付宝)
- (void)paymentAvailableWithStyle:(WKScriptMessage *)message{
    NSDictionary *dic = (NSDictionary *)message.body;
    dispatch_async(dispatch_get_main_queue(), ^{
        if ([dic isKindOfClass:[NSDictionary class]]) {
            if ([dic objectForKey:@"style"]) {
                JFPaymentStyle paymentStyle = (JFPaymentStyle)[[dic objectForKey:@"style"] intValue];
                BOOL available = YES;
                if (paymentStyle == PaymentStyle_WX) {
                    if (![[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:@"weixin://"]]) {
                        available = NO;
                    }
                }else if (paymentStyle == PaymentStyle_Ali){
                    if (![[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:[EncrypManager decodeDesWithString:@"g/YDHcdWV88SD3hNRdUv3g=="]]] && ![[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:[EncrypManager decodeDesWithString:@"yDr7Oo5wVabA97rtGojXfg=="]]]) {
                        available = NO;
                    }
                }
                NSString *method = available ? [NSString stringWithFormat:@"paymentAvailableWithStyleResponse(true)"] : [NSString stringWithFormat:@"paymentAvailableWithStyleResponse(false)"];
                [self webViewEvaluateJavaScript:method];
                return;
            }
        }
        //默认yes
        NSString *method = [NSString stringWithFormat:@"paymentAvailableWithStyleResponse(true)"];
        [self webViewEvaluateJavaScript:method];
    });
}



//MARK: PayPal支付
- (void)payPalCard:(WKScriptMessage *)message{
    NSDictionary *dicBody = message.body;
    if ([dicBody isKindOfClass:[NSDictionary class]]) {
        int status = [[dicBody objectForKey:@"body"] intValue];
        if (status == 1) {
            self.needJumpPal = YES;
        }else{
            self.needJumpPal = NO;
        }
    }
}

//PayPal支付成功之后，重定向跳转页面
- (void)jumpPalURL:(WKWebView *)webView{
    //获取网页HTML代码
    __weak typeof(self) weakSelf = self;
    [webView evaluateJavaScript:@"document.body.innerHTML" completionHandler:^(id result, NSError * _Nullable error) {
        //result就是获取到的内容
        NSString *content = result;
        if ([content isKindOfClass:[NSString class]]) {
            dispatch_async(dispatch_get_main_queue(), ^{
                NSArray *arrayURL = [weakSelf analyseString:content head:@"<a" trail:@">"];
                if (arrayURL.count > 0) {
                    NSString *url = [arrayURL objectAtIndex:0];
                    NSRange rangeAMP = [url rangeOfString:@"&amp"];
                    if (rangeAMP.length != NSNotFound) {
                        NSString *trail = [url substringFromIndex:rangeAMP.location];
                        trail = [trail stringByReplacingOccurrencesOfString:@"&amp;" withString:@"&"];
                        url = [NSString stringWithFormat:@"%@%@%@",[EncrypManager decodeDesWithString:@"Y3wWIbplqLuU93g6kExkN9JNFVBcvpKz"],url,trail];
                        // url中文处理
                        NSString *encodedString = (NSString *)
                        CFBridgingRelease(CFURLCreateStringByAddingPercentEscapes(kCFAllocatorDefault,
                                                                                  (CFStringRef)url,
                                                                                  (CFStringRef)@"!$&'()*+,-./:;=?@_~%#[]",
                                                                                  NULL,
                                                                                  kCFStringEncodingUTF8));
                        weakSelf.needJumpPal = NO;
                        weakSelf.palURLRequest = [NSURLRequest requestWithURL:[NSURL URLWithString:encodedString] cachePolicy:NSURLRequestReloadIgnoringCacheData timeoutInterval:10.0];
                        [weakSelf.webView loadRequest:weakSelf.palURLRequest];
                    }
                }
            });
        }
    }];
}


//MARK: 购买成功
- (void)notifyOrderResult:(WKScriptMessage *)message{
    NSDictionary *dic = (NSDictionary *)message.body;
    if ([dic isKindOfClass:[NSDictionary class]]) {
        NSDictionary *bodyDic = [dic objectForKey:@"body"];
        if ([bodyDic isKindOfClass:[NSNull class]]) {
            return;
        }
        NSString *devID = [bodyDic objectForKey:@"devId"];
        NSString *orderState = [bodyDic objectForKey:@"orderState"];
        if ([orderState isEqualToString:@"finish"]) {
            //购买成功之后的操作（自行设计、实现）
            //.............
            //云盘购买成功标志刷新（自行设计、实现）
            //.............
            //            if ([[bodyDic allKeys] containsObject:@"classifyId"] && [[bodyDic objectForKey:@"classifyId"] isEqualToString:@"xmc.cloud.disk"]) {
            //                [[NSUserDefaults standardUserDefaults] setObject:@1 forKey:@"kCAPSDISK"];
            //                //重新获取一下设备的云存储状态
            //                [[NSNotificationCenter defaultCenter] postNotificationName:@"RefreshCloudStateFromHTML" object:devID];
            //            }
        }
    }
}

//MARK: 获取设备信息 绑定等操作使用
- (void)getDeviceBySn:(WKScriptMessage *)message{
    NSDictionary *dicInfo = (NSDictionary *)message.body;
    NSString *devID = [dicInfo objectForKey:@"body"];
    char szUser[128] = {0};
    FUN_DevGetLocalUserName(devID.UTF8String, szUser);
    //取出本地密码
    char szPassword[80] = {0};
    FUN_DevGetLocalPwd(CSTR(devID), szPassword);
    
    NSString *aesName = OCSTR(szUser);
    NSString *aesPwd = OCSTR(szPassword);
    //账号密码统一加密
    char szDeviceUser[1024] = {0};
    Fun_EncAesEcb128(aesName.UTF8String, (int)strlen(aesName.UTF8String), "YWxleGEyMDIxMTAxOA==", szDeviceUser);
    char szDevicePass[1024] = {0};
    Fun_EncAesEcb128(aesPwd.UTF8String, (int)strlen(aesPwd.UTF8String), "YWxleGEyMDIxMTAxOA==", szDevicePass);
    
    aesName = OCSTR(szDeviceUser);
    aesPwd = OCSTR(szDevicePass);
    
    NSMutableDictionary *jsonDic = [@{@"u":aesName,@"p":aesPwd} mutableCopy];
    
    // 将字典转化成JSON字符串
    NSData *data = [NSJSONSerialization dataWithJSONObject:jsonDic options:NSJSONWritingPrettyPrinted error:nil];
    NSString *paraStr = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    // 将JSON字符串转成无换行无空格字符串
    paraStr = [NSString noSpaceEnter:paraStr];
    NSString *method = [NSString stringWithFormat:@"getDeviceBySnResponse('%@')",paraStr];
    NSLog(@"%@",method);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        // OC 调用JS方法 method 的js代码可往下看
        [self.webView evaluateJavaScript:method completionHandler:^(id _Nullable response, NSError * _Nullable error) {
            
            NSLog(@"%@ %@",response,error);
        }];
    });
}


//MARK: 打开检测区域页面
- (void)openDetectionArea:(WKScriptMessage *)message{
    NSDictionary *dicBody = (NSDictionary *)message.body;
    NSString *jsonData = [dicBody objectForKey:@"body"];
    NSDictionary *dic = [NSString dictionaryWithJsonString:jsonData];
    NSString *devID = [dic objectForKey:@"devId"];
    int channel = [[dic objectForKey:@"channel"] intValue];
    NSMutableArray *points;
    NSString *pointStr = [dic objectForKey:@"point"];
    if ([pointStr isKindOfClass:[NSString class]]) {
        points = [[NSString arrayWithJsonString:pointStr] mutableCopy];
    }
    if (!points || ![points isKindOfClass:[NSArray class]]) {
        points = [NSMutableArray array];
    }
    // 跳转到检测区域页面（自行设计、实现）
    //    AIAlarmAreaVC *vc = [[AIAlarmAreaVC alloc] init];
    //    vc.humanDetection = YES;
    //    vc.drawType = DrawType_PEA_Area;
    //    vc.navTitle = TS("alert_area");
    //    vc.devID = self.devID;
    //    vc.channelNum = channel;
    //    vc.arrayH5AreaPoints = [[self convertToDeviceFromPoints:points] mutableCopy];
    //    vc.hidesBottomBarWhenPushed = YES;
    
    /*** 区域检测点需要回传给H5： setDetectionAreaPointResponse（）****/
    //    vc.UploadPointsToWeb = ^(NSMutableArray * _Nonnull points) {
    //        NSData *data = [NSJSONSerialization dataWithJSONObject:@{@"point":[weakSelf convertToH5FromPoints:points]} options:NSJSONWritingPrettyPrinted error:nil];
    //        NSString *paraStr = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    //        paraStr = [NSString noSpaceEnter:paraStr];
    //        NSString *method = [NSString stringWithFormat:@"setDetectionAreaPointResponse('%@')",paraStr];
    //        [weakSelf webViewEvaluateJavaScript:method];
    //    };
    
    //[[VCManager getCurrentVC].navigationController pushViewController:vc animated:YES];
    
}

//MARK: accessTtoken异常
- (void)accessTokenError{
    //可进行弹窗、toast提示等（自行设计、实现）
    //.......
}

//MARK: 获取登录的用户id
- (void)getLoginUid{
    NSString *userID = [[LoginShowControl getInstance] getLoginUserId];
    if (userID) {
        NSMutableDictionary *jsonDic = [@{@"uid":userID} mutableCopy];
        // 将字典转化成JSON字符串
        NSData *data = [NSJSONSerialization dataWithJSONObject:jsonDic options:NSJSONWritingPrettyPrinted error:nil];
        NSString *paraStr = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
        // 将JSON字符串转成无换行无空格字符串
        paraStr = [NSString noSpaceEnter:paraStr];
        NSString *method = [NSString stringWithFormat:@"getLoginUidResponse('%@')",paraStr];
        NSLog(@"%@",method);
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self webViewEvaluateJavaScript:method];
        });
    }
}

//MARK: 获取手机推送是否打开
- (void)getPhonePushNotifyPermission{
    BOOL isEnable = NO;
    if ([[UIDevice currentDevice].systemVersion floatValue] >= 8.0f) { // iOS版本 >=8.0 处理逻辑
        UIUserNotificationSettings *setting = [[UIApplication sharedApplication] currentUserNotificationSettings];
        isEnable = (UIUserNotificationTypeNone == setting.types) ? NO : YES;
    } else { // iOS版本 <8.0 处理逻辑
        UIRemoteNotificationType type = [[UIApplication sharedApplication] enabledRemoteNotificationTypes];
        isEnable = (UIRemoteNotificationTypeNone == type) ? NO : YES;
    }
    int notificationEnableValue = isEnable?1:0;
    NSDictionary *dic = @{@"phonePushNotifyPermission":[NSNumber numberWithInt:notificationEnableValue]};
    // 将字典转化成JSON字符串
    NSData *data = [NSJSONSerialization dataWithJSONObject:dic options:NSJSONWritingPrettyPrinted error:nil];
    NSString *paraStr = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    // 将JSON字符串转成无换行无空格字符串
    paraStr = [NSString noSpaceEnter:paraStr];
    dispatch_async(dispatch_get_main_queue(), ^{
        //OC调用JS方法
        //response如果传json字符串需要加单引号
        NSString *method = [NSString stringWithFormat:@"getAlarmPushInfoResponse('%@')",paraStr];
        [self webViewEvaluateJavaScript:method];
    });
}


//MARK: 如果手机推送没有打开，点击之后打开设置界面
- (void)openPhoneSysSettings{
    NSURL *url = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
    if (@available(iOS 15.4, *)) {
        url = [NSURL URLWithString:UIApplicationOpenNotificationSettingsURLString];
    }
    if([[UIApplication sharedApplication] canOpenURL:url]) {
        [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];;
    }
}

//MARK: 打开云事件
- (void)openCloudMessage:(WKScriptMessage *)message{
    NSDictionary *dicBody = message.body;
    if (dicBody && [dicBody isKindOfClass:[NSDictionary class]]) {
        NSString *jsonData = [dicBody objectForKey:@"body"];
        NSDictionary *dataSource = [[NSString dictionaryWithJsonString:jsonData] mutableCopy];
        if ([dataSource objectForKey:@"devId"]) {
            NSString *sId = [dataSource objectForKey:@"devId"];
            //跳转到报警设置页面（自行设计、实现）
            //......
        }
    }
}
    
//MARK: 打开报警推送设置页面
- (void)openAlarmSettings:(WKScriptMessage *)message{
    NSDictionary *dicBody = message.body;
    if (dicBody && [dicBody isKindOfClass:[NSDictionary class]]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSDictionary *dic = [dicBody objectForKey:@"body"];
            NSString *devID = [dic objectForKey:@"devId"];
            //跳转到报警设置页面（自行设计、实现）
            //.......
        });
    }
}

//MARK: H5打开云服务
- (void)openCloudWebView:(WKScriptMessage *)message{
    NSDictionary *msgBody = message.body;
    dispatch_async(dispatch_get_main_queue(), ^{
        //OC调用JS方法
        //response如果传json字符串需要加单引号
        if (msgBody && [msgBody isKindOfClass:[NSDictionary class]]) {
            NSDictionary *dic = [NSString dictionaryWithJsonString: [msgBody objectForKey:@"body"]];
            if ([[dic objectForKey:@"routing"] isEqualToString:@"cloudStorage"]) {
                NSString *urlStr = [dic objectForKey:@"url"];
                ///如果哟云盘业务的话
                //跳转到云盘H5页(自行实现)
                //XMCloudDiskWebVc *vc = [[XMCloudDiskWebVc alloc] init];
                //vc.urlstring = urlStr;
                //[self.viewController.navigationController pushViewController:vc animated:YES];
            } else {
                NSString *urlStr = [dic objectForKey:@"url"];
                //拿到网页返回的url链接，进行访问打开即可
                CloudServerViewController *vc = [CloudServerViewController new];
                vc.integralJumpToBOSSHostString = urlStr;
                [[VCManager getCurrentVC].navigationController pushViewController:vc animated:YES];
            }
        }
    });
}

//MARK: 外部网页跳转 新开页面
- (void)openThirdpartyWebView:(WKScriptMessage *)message backResponse:(BOOL)backResponse{
    NSDictionary *msgBody = message.body;
    dispatch_async(dispatch_get_main_queue(), ^{
        if (msgBody && [msgBody isKindOfClass:[NSDictionary class]]) {
            NSDictionary *dic = [NSString dictionaryWithJsonString:[msgBody objectForKey:@"body"]];
            if (dic && [dic isKindOfClass:[NSDictionary class]]){
                NSString *type = [dic objectForKey:@"type"];
                NSString *urlString = [dic objectForKey:@"url"];
                NSString *title = [dic objectForKey:@"nav_title"];
                if ([type isEqualToString:@"default"]) {
                    //跳转到加载外部网页的vc（自行设计、实现）
                    //JFWebViewVC *vc = [[JFWebViewVC alloc] init];
                    //vc.urlString = urlString;
                    //vc.navTitle = title ? title : @"";
                    //[[VCManager getCurrentVC].navigationController pushViewController:vc animated:YES];
                    if(backResponse){
                        NSString *method = [NSString stringWithFormat:@"backResponse()"];
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [self webViewEvaluateJavaScript:method];
                        });
                    }
                }
            }
        }
    });
}

//MARK: 打开app原生页面
- (void)turnAppPageByH5:(WKScriptMessage *)message{
    //        {
    //            body =     {
    //                appRouting =         {
    //                    routing = openMonitor;
    //                };
    //                channel = "-1";
    //                sn = fe6236a18c85fb25;
    //                type = app;
    //            };
    //        }
    NSDictionary *msgBody = message.body;
    dispatch_async(dispatch_get_main_queue(), ^{
        if (msgBody && [msgBody isKindOfClass:[NSDictionary class]]) {
            NSDictionary *body = [msgBody objectForKey:@"body"];
            if (body && [body isKindOfClass:[NSDictionary class]]){
                NSString *sn = [body objectForKey:@"sn"];
                NSDictionary *appRouting = [body objectForKey:@"appRouting"];
                if (appRouting && [appRouting isKindOfClass:[NSDictionary class]]){
                    NSString *routing = [appRouting objectForKey:@"routing"];
                    if ([routing isEqualToString:@"openMonitor"]) {
                        [self openMonitor];
                    } else if ([routing isEqualToString:@"openCloudPlayback"]) {
                        [self openCloudPlayback:appRouting];
                    }else if ([routing isEqualToString:@"openMessage"]) {
                        [self openMessage:appRouting];
                    }
                }
            }
        }
    });
}

//跳转到预览
- (void)openMonitor{
    //跳转设备预览页（实时视频）（自行实现）
    //....
}

//跳转到云回放
- (void)openCloudPlayback:(NSDictionary *)appRouting{
    NSString *dateStr =[NSString stringWithFormat:@"%@ %@",[appRouting objectForKey:@"date"],[appRouting objectForKey:@"time"]];
    //跳转到云回放页面（自行实现）
    //....
}

//跳转到预览报警消息列表
- (void)openMessage:(NSDictionary *)appRouting{
    NSString *alarmEvent = [appRouting objectForKey:@"event"];
    NSArray *label = [appRouting objectForKey:@"labels"];
    NSString *date = [appRouting objectForKey:@"date"];
    //跳转到报警消息列表（自行实现）
    //....
}


//MARK: WebView主动执行JS函数
- (void)webViewEvaluateJavaScript:(NSString *)method{
    [self.webView evaluateJavaScript:method completionHandler:^(id _Nullable object, NSError * _Nullable error) {
    }];
}



#pragma mark 检查设备硬件软件信息
- (void)checkDeviceAbility {
    ChannelObject *channel = [[DeviceControl getInstance] getSelectChannel];
    DeviceObject *device = [[DeviceControl getInstance] GetDeviceObjectBySN:channel.deviceMac];
    if (device.info.hardWare && device.info.hardWare.length >0 && device.info.softWareVersion && device.info.softWareVersion.length >0) {
        [self requestURL];
        //刷新加载进度
        self.countTimer = [NSTimer scheduledTimerWithTimeInterval:0.1 target:self selector:@selector(countTimerAction) userInfo:nil repeats:YES];
        self.curLoadNum = 0;
        self.ifFinished = NO;
    }else{
        _config = [[SystemInfoConfig alloc] init];
        _config.delegate = self;
        [_config getSystemInfo];
    }
}

#pragma mark  webView请求
-(void)requestURL {
    char szUserID[128] = {0};
    FUN_GetFunStrAttr(EFUN_ATTR_LOGIN_USER_ID, szUserID, 128);
    NSString *URLString;
    NSArray *languages = [NSLocale preferredLanguages];
    NSString *currentLanguage = [languages objectAtIndex:0];
    // 域名取自FUN_SysGetPhoneSupportAreaCodeAndUrl接口下发的对应国家地区的bossJFUrl （自行实现）
    NSString *bossUrl = @"https://boss22-api-cn.xmcsrv.net";
    //准备跳转到云存储
    self.jumpSign = @"xmc.css";
    ChannelObject *channel = [[DeviceControl getInstance] getSelectChannel];
    DeviceObject *device = [[DeviceControl getInstance] GetDeviceObjectBySN:channel.deviceMac];
    NSString *loginToken = [[LoginShowControl getInstance] getLoginToken];
    NSString *versionString = [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleShortVersionString"];
    NSString *appSchemeStr = appScheme;
    if (self.integralJumpToBOSSHostString.length > 0) {
        URLString = [NSString stringWithFormat:@"%@/index?authorization=%@&appKey=%@&channel=%i&sn=%@&lang=%@&appScheme=%@&appVer=%@",bossUrl,loginToken,OCSTR(APPKEY),-1,device.deviceMac,[LanguageManager currentLanguage],appSchemeStr,versionString];
    }else{
        URLString = [NSString stringWithFormat:@"%@/index?authorization=%@&appKey=%@&classifyId=%@&channel=%i&sn=%@&lang=%@&routing=%@&appScheme=%@&appVer=%@",bossUrl,loginToken,OCSTR(APPKEY),self.jumpSign,-1,device.deviceMac,[LanguageManager currentLanguage],self.routing,appSchemeStr,versionString];
    }
    // url中文处理
    NSString *encodedString = (NSString *)
    CFBridgingRelease(CFURLCreateStringByAddingPercentEscapes(kCFAllocatorDefault,
                                                              (CFStringRef)URLString,
                                                              (CFStringRef)@"!$&'()*+,-./:;=?@_~%#[]",
                                                              NULL,
                                                              kCFStringEncodingUTF8));
    
    self.webURLRequest = [NSURLRequest requestWithURL:[NSURL URLWithString:encodedString] cachePolicy:NSURLRequestReloadIgnoringLocalCacheData timeoutInterval:10.0];
    [self.webView loadRequest:self.webURLRequest];
}

#pragma mark - 模拟加载动画
-(void)countTimerAction{
    if (self.curLoadNum < 24 && self.ifFinished == NO) {
        self.curLoadNum++;
        [UIView animateWithDuration:0.1 delay:0 options:UIViewAnimationCurveEaseIn animations:^{
            self.progressView.progress = self.curLoadNum / 30.0;
        } completion:nil];
    }
    else{
        if (self.ifFinished) {
            [UIView animateWithDuration:0.5 delay:0 options:UIViewAnimationCurveEaseIn animations:^{
                self.progressView.progress = 1;
            } completion:^(BOOL complete){
                self.progressView.hidden = YES;
                
                [self.countTimer invalidate];
                self.countTimer = nil;
            }];
        }
    }
}

#pragma mark 判断主账号信息结果回调
- (void)checkMaster:(NSString *)sId Result:(int)result {
    if (result >=1) { //主账号
        
    }else if (result == 0) { //不是主账号
        
    }else{//获取失败
        [MessageUI ShowErrorInt:result];
    }
}
#pragma mark 获取能力级回调信息
- (void)SystemInfoConfigGetResult:(NSInteger)result {
    if (result <=0) {
        [MessageUI ShowErrorInt:(int)result];
    }else{
        [self checkDeviceAbility];
    }
}


#pragma mark - Delegate
//MARK: WKNavigationDelegate
// 页面开始加载时调用
- (void)webView:(WKWebView *)webView didStartProvisionalNavigation:(WKNavigation *)navigation {
    
}

// 页面加载失败时调用
- (void)webView:(WKWebView *)webView didFailProvisionalNavigation:(null_unspecified WKNavigation *)navigation withError:(NSError *)error {
}

// 当内容开始返回时调用
- (void)webView:(WKWebView *)webView didCommitNavigation:(WKNavigation *)navigation {
}

// 页面加载完成之后调用
- (void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation {
    NSLog(@"cy=%@",self.lastUrl);
    
    if ([self.lastUrl containsString:@"load=finish"]) {
    }
    //支付成功，重定向跳转页面
    if (self.needJumpPal) {
        [self jumpPalURL:webView];
    }
}

//提交发生错误时调用
- (void)webView:(WKWebView *)webView didFailNavigation:(WKNavigation *)navigation withError:(NSError *)error {
}

// 接收到服务器跳转请求即服务重定向时之后调用
- (void)webView:(WKWebView *)webView didReceiveServerRedirectForProvisionalNavigation:(WKNavigation *)navigation {
}

// 根据WebView对于即将跳转的HTTP请求头信息和相关信息来决定是否跳转
- (void)webView:(WKWebView *)webView decidePolicyForNavigationAction:(WKNavigationAction *)navigationAction decisionHandler:(void (^)(WKNavigationActionPolicy))decisionHandler {
    
    NSString *url = navigationAction.request.URL.absoluteString;
    
    self.lastUrl = url;
    
    if ([url containsString:@"load=finish"]) {
        
        NSString *result = [url stringByReplacingOccurrencesOfString:@"https://" withString:@""];
        NSRange range = [result rangeOfString:@"/"];
        result = [result substringToIndex:range.location];
        result = [result stringByAppendingString:@"://"];
        
        self.reference = result;
    }
    
    if ([url hasPrefix:[EncrypManager decodeDesWithString:@"g/YDHcdWV88SD3hNRdUv3g=="]] || [url hasPrefix:[EncrypManager decodeDesWithString:@"yDr7Oo5wVabA97rtGojXfg=="]]) {
        [[UIApplication sharedApplication] openURL:navigationAction.request.URL];
        [self requestURL];
        decisionHandler(WKNavigationActionPolicyCancel);
        return;
    }
    else if ([url hasPrefix:[EncrypManager decodeDesWithString:@"jwfWjrP9Nk74eL6BToh6gSC0lOfs1+S+"]]){
        [[UIApplication sharedApplication] openURL:navigationAction.request.URL];
        decisionHandler(WKNavigationActionPolicyCancel);
        return;
    }
    
    NSDictionary *header = [navigationAction.request allHTTPHeaderFields];
    BOOL hasReferer = [header objectForKey:@"Referer"] != nil;
    
    if (hasReferer && [url hasPrefix:[EncrypManager decodeDesWithString:@"Y3wWIbplqLsI48y7V0Ck5C1ASxyGDkT1"]] && ![[header objectForKey:@"Referer"] isEqualToString:self.reference]) {
        dispatch_sync(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            dispatch_async(dispatch_get_main_queue(), ^{
                NSURL *urls = [navigationAction.request URL];
                NSString *originUrlStr = urls.absoluteString;
                
                NSRange range = [originUrlStr rangeOfString:@"redirect_url="];
                NSString *result = [originUrlStr substringFromIndex:range.location+range.length];
                self.payRefresh = result;
                
                NSArray *array = [originUrlStr componentsSeparatedByString:@"redirect_url"];
                NSString *nowUrlStr = [NSString stringWithFormat:@"%@redirect_url=%@",[array objectAtIndex:0],self.reference];
                //                nowUrlStr = [nowUrlStr stringByReplacingOccurrencesOfString:@"boss2-china.xmcsrv.net" withString:@"boss.5gsee.net"];
                NSURL *newUrl = [NSURL URLWithString:nowUrlStr];
                
                NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:newUrl cachePolicy:NSURLRequestUseProtocolCachePolicy timeoutInterval:60];
                [req setHTTPMethod:@"GET"];
                [req setValue:self.reference forHTTPHeaderField:@"Referer"];
                [webView loadRequest:req];
            });
        });
        
        decisionHandler(WKNavigationActionPolicyCancel);
        return;
    }
    
    decisionHandler(WKNavigationActionPolicyAllow);
}

- (NSString *)URLDecodedString:(NSString *)url
{
    NSString *result = [url stringByReplacingOccurrencesOfString:@"+" withString:@" "];
    return [result stringByReplacingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
}


//解析字符串 <a开头 >结尾内容
- (NSMutableArray *)analyseString:(NSString *)content head:(NSString *)head trail:(NSString *)trail{
    NSMutableArray *result = [NSMutableArray arrayWithCapacity:0];
    
    //开始查找<a开头字符串
    BOOL existDest = YES;
    while (existDest == YES) {
        NSRange rangeHead = [content rangeOfString:head];
        if (rangeHead.location != NSNotFound) {
            content = [content substringFromIndex:rangeHead.location];
            
            NSRange rangeTrail = [content rangeOfString:trail];
            if (rangeTrail.location != NSNotFound) {
                NSString *destStr = [content substringToIndex:(rangeTrail.location + rangeTrail.length)];
                content = [content substringFromIndex:(rangeTrail.location + rangeTrail.length)];
                //取出有效URL
                NSRange rangeHeadURL = [destStr rangeOfString:@"href=\""];
                if (rangeHeadURL.location != NSNotFound) {
                    destStr = [destStr substringFromIndex:(rangeHeadURL.location + rangeHeadURL.length)];
                    NSRange rangeTrailURL = [destStr rangeOfString:@"\""];
                    if (rangeTrailURL.location != NSNotFound) {
                        destStr = [destStr substringToIndex:rangeTrailURL.location];
                        if (destStr.length > 0 && [destStr containsString:@"/hermes"]) {
                            [result addObject:destStr];
                        }
                    }
                }
            }else{
                existDest = NO;
            }
        }else{
            existDest = NO;
        }
    }
    
    return result;
}



//MARK: 懒加载
- (WKWebView *)webView{
    if (!_webView) {
        WKWebViewConfiguration *configuration = [[WKWebViewConfiguration alloc] init];
        WKUserContentController *userController = [[WKUserContentController alloc] init];
        configuration.userContentController = userController;
        
        _webView = [[WKWebView alloc] initWithFrame:CGRectMake(0,0,0,0) configuration:configuration];
        _webView.navigationDelegate = self;
    }
    
    return _webView;
}


- (UIButton *)btnBack{
    if (!_btnBack) {
        _btnBack = [UIButton buttonWithType:UIButtonTypeSystem];
        _btnBack.frame = CGRectMake(0, 0, 32, 32);
        [_btnBack setBackgroundImage:[[UIImage imageNamed:@"nav_back_black"] imageFlippedForRightToLeftLayoutDirection] forState:UIControlStateNormal];
        [_btnBack addTarget:self action:@selector(leftBtnClickedHTML) forControlEvents:UIControlEventTouchUpInside];
    }
    
    return _btnBack;
}

- (UIView *)navRightView{
    if (!_navRightView) {
        _navRightView = [[UIView alloc] init];
        _navRightView.frame = CGRectMake(0, 0, 84, 30);
        
        UIButton *btnMore = [UIButton buttonWithType:UIButtonTypeSystem];
        btnMore.frame = CGRectMake(0, 0, 42, 30);
        [btnMore setBackgroundImage:[UIImage imageNamed:@"nav_more"] forState:UIControlStateNormal];
        [btnMore setBackgroundImage:[UIImage imageNamed:@"nav_more_highlighted"] forState:UIControlStateHighlighted];
        [btnMore addTarget:self action:@selector(btnMoreClicked) forControlEvents:UIControlEventTouchUpInside];
        
        [_navRightView addSubview:btnMore];
        
        UIButton *btnClose = [UIButton buttonWithType:UIButtonTypeSystem];
        btnClose.frame = CGRectMake(42, 0, 42, 30);
        [btnClose setBackgroundImage:[UIImage imageNamed:@"nav_close"] forState:UIControlStateNormal];
        [btnClose setBackgroundImage:[UIImage imageNamed:@"nav_close_highlighted"] forState:UIControlStateHighlighted];
        [btnClose addTarget:self action:@selector(leftBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        
        [_navRightView addSubview:btnClose];
        
        UIView *middleLine = [[UIView alloc] init];
        middleLine.backgroundColor = [UIColor lightGrayColor];
        middleLine.frame = CGRectMake(41.5, 5, 1, 20);
        
        [_navRightView addSubview:middleLine];
        
    }
    
    return _navRightView;
}

- (UIView *)navRightCloseView{
    if (!_navRightCloseView) {
        _navRightCloseView = [[UIView alloc] init];
        _navRightCloseView.frame = CGRectMake(0, 0, 42, 30);
        
        UIButton *btnClose = [UIButton buttonWithType:UIButtonTypeSystem];
        btnClose.frame = CGRectMake(0, 0, 42, 30);
        [btnClose setBackgroundImage:[UIImage imageNamed:@"nav_btn_close_clean"] forState:UIControlStateNormal];
        [btnClose addTarget:self action:@selector(leftBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        
        [_navRightCloseView addSubview:btnClose];
    }
    
    return _navRightCloseView;
}

- (UIView *)navRightNoCloseView{
    if (!_navRightNoCloseView) {
        _navRightNoCloseView = [[UIView alloc] init];
        _navRightNoCloseView.frame = CGRectMake(0, 0, 54, 30);
        
        UIButton *btnMore = [UIButton buttonWithType:UIButtonTypeSystem];
        btnMore.frame = CGRectMake(0, 0, 54, 30);
        [btnMore setBackgroundImage:[UIImage imageNamed:@"nav_more_single"] forState:UIControlStateNormal];
        [btnMore setBackgroundImage:[UIImage imageNamed:@"nav_more_single_highlighted"] forState:UIControlStateHighlighted];
        [btnMore addTarget:self action:@selector(btnMoreClicked) forControlEvents:UIControlEventTouchUpInside];
        
        [_navRightNoCloseView addSubview:btnMore];
    }
    
    return _navRightNoCloseView;
}



@end
