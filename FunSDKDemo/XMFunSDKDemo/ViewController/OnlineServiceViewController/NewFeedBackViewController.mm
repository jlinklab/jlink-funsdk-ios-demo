//
//  NewFeedBackViewController.m
//   
//
//  Created by wujiangbo on 2021/3/27.
//  Copyright © 2021 xiongmaitech. All rights reserved.
//

#import "NewFeedBackViewController.h"
#import <Masonry/Masonry.h>
#import <WebKit/WebKit.h>
#import "GTMNSString+HTML.h"
#import "AppDelegate.h"
#import <FunSDK/FunSDK.h>
#import <FunSDK/FunSDK2.h>
#import <AVFoundation/AVFoundation.h>


// 相机权限
NSString *const cameraEnableKey = @"appCameraEnabled";
// 选择相册照片
NSString *const photoAlbumEnableKey = @"appChosePhotoFromAlbum";
// 选择相册视频
NSString *const videoAlbumEnableKey = @"appChoseVideoFromAlbum";
// 只选择图片
NSString *const kUTTypeImage = @"public.image";
// 只选择视频
NSString *const kUTTypeMovie = @"public.movie";
//  H5打开云服务页面
NSString *const kUTOpenCloudWebView = @"openCloudWebView";


@interface NewFeedBackViewController ()<WKScriptMessageHandler,WKNavigationDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate>

@property (nonatomic,strong) WKWebView *webView;
@property (nonatomic,strong) NSURLRequest *webURLRequest;
/** 事件源 */
@property (nonatomic, strong) NSArray <NSString *>*eventsSource;
/** 是否打开相机 */
@property (nonatomic, assign) BOOL openCamera;

@property (nonatomic,strong) NewFeedBackContentView *contentView;

@end

@implementation NewFeedBackViewController

- (void)crashLog{
//    [[JFCrashLogManager shareInstance] jfCrashLogCallback:^(NSString * _Nonnull crashMsg) {
//        if (!crashMsg) return;
//        Fun_Log(CSTR(crashMsg));
//    }];
}

- (void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    self.navigationController.navigationBar.hidden = YES;
    if (self.isTab || self.tabbarHiddenEnable) {
        self.tabBarController.tabBar.hidden = YES;
    }
    [self.navigationController.navigationBar setHidden:YES];
    if (self.openCamera) return;
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    self.navigationController.navigationBar.hidden = NO;
    [[UIApplication sharedApplication] setIdleTimerDisabled:NO];
    if (self.isTab || self.tabbarHiddenEnable) {
        self.tabBarController.tabBar.hidden = NO;
    }
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // 事件源
    self.eventsSource = @[@"getAppDeviceData", @"back", @"upLoadLog", @"uploadLogFile", cameraEnableKey, photoAlbumEnableKey,kUTOpenCloudWebView];
    [self.eventsSource enumerateObjectsUsingBlock:^(NSString * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        [self.webView.configuration.userContentController addScriptMessageHandler:self name:obj];
    }];
    [self.navigationController.navigationBar setBarTintColor:[UIColor whiteColor]];
    UIButton *leftBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    leftBtn.frame = CGRectMake(0, 0, 32, 32);
    [leftBtn setBackgroundImage:[UIImage imageNamed:@"UserLoginView-back-nor"] forState:UIControlStateNormal];
    [leftBtn addTarget:self action:@selector(back) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *leftBarBtn = [[UIBarButtonItem alloc] initWithCustomView:leftBtn];
    self.navigationItem.leftBarButtonItem = leftBarBtn;
    
    float topOffset = IS_IPHONE_FullScreen ? 30 : 0;

    self.view = self.contentView;
    [self.view addSubview:self.webView];
    [self.webView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self).mas_offset(topOffset);
        make.left.equalTo(self);
        make.right.equalTo(self);
        make.height.mas_offset(SCREEN_HEIGHT-topOffset);
        //make.bottom.equalTo(self).mas_offset(0);
    }];
    
//    [self.view addSubview:self.navLoadView];
//    [self.navLoadView mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(self);
//        make.right.equalTo(self);
//        make.top.equalTo(self).mas_offset(topOffset);
//        make.height.mas_equalTo(84);
//    }];
//    
//    __weak typeof(self) weakSelf = self;
//    [self.navLoadView beginLoading:^{
//        [weakSelf back];
//    }];
    
    [self requestURL];
    [self crashLog]; // 崩溃日志
}



-(void)requestURL{
    [SVProgressHUD show];
    NSString *URLString;
    NSArray *languages = [NSLocale preferredLanguages];
    NSString *currentLanguage = [languages objectAtIndex:0];
    
    NSString *setLan = @"en";
    
    if ([currentLanguage containsString:@"zh-Hans"]) {
        setLan = @"zh_CN";
    } else if ([currentLanguage containsString:@"zh-Hant"]||[currentLanguage containsString:@"zh-"]) {
        setLan = @"zh_TW";
    } else if ([currentLanguage hasPrefix:@"de"]) {
        setLan = @"de_US";
    } else if ([currentLanguage hasPrefix:@"fr"]) {
        setLan = @"fr_US";
    } else if ([currentLanguage hasPrefix:@"es"]) {
        setLan = @"es_US";
    } else if ([currentLanguage hasPrefix:@"pt"]) {
        setLan = @"pt_BR";
    } else if ([currentLanguage hasPrefix:@"it"]) {
        setLan = @"it_US";
    } else if ([currentLanguage hasPrefix:@"ko"]) {
        setLan = @"ko_KR";
    } else if ([currentLanguage hasPrefix:@"tr"]) {
        setLan = @"tr";
    } else if ([currentLanguage hasPrefix:@"th"]) {
        setLan = @"th_CN";
    } else if ([currentLanguage hasPrefix:@"ja"]) {
        setLan = @"ja_CN";
    } else if ([currentLanguage hasPrefix:@"ru"]) {
        setLan = @"ru_CN";
    } else if ([currentLanguage hasPrefix:@"vi"]) {
        setLan = @"vi_CN";
    } else if ([currentLanguage hasPrefix:@"pl"]){
        setLan = @"pl";
    }
    
#ifndef Debug
    //    NSString *reqUrl = @"http://10.10.22.61:8080/";
    NSString *reqUrl = @"https://app-support.jftech.com/";
//    reqUrl = @"http://10.10.22.52:8080/";
#else
    NSString *reqUrl = @"https://app-support.jftech.com/";
#endif
    
    URLString = [NSString stringWithFormat:@"%@h5/chuangze/index.html#/?lang=%@", reqUrl, setLan];
    XMLog(@"[CZ] FeedbackUrl:%@", URLString);
    // url特殊字符处理
    NSString *encodedString = [URLString stringByAddingPercentEncodingWithAllowedCharacters:[[NSCharacterSet characterSetWithCharactersInString:@""] invertedSet]];
    //    NSString *encodedStringParamColor = [@"#00A2EA" stringByAddingPercentEncodingWithAllowedCharacters:[[NSCharacterSet characterSetWithCharactersInString:@"!$&'()*+,-./:;=?@_~%#[]"] invertedSet]];
    
    //    encodedString = [encodedString stringByAppendingString:encodedStringParamColor];
    
    
    NSURL *url = [NSURL URLWithString:encodedString];
    self.webURLRequest = [NSURLRequest requestWithURL:url cachePolicy:NSURLRequestReloadIgnoringCacheData timeoutInterval:10.0];
    [self.webView loadRequest:self.webURLRequest];
    
}

#pragma mark - Delegate
//MARK: WKScriptMessageHandler
- (void)userContentController:(WKUserContentController *)userContentController didReceiveScriptMessage:(WKScriptMessage *)message{
    if ([message.name isEqualToString:@"getAppDeviceData"]) {//设备列表设备传递给网页
        NSMutableArray *deviceListArray = [[[DeviceControl getInstance] currentDeviceArray] mutableCopy];
        NSMutableArray *devList = [[NSMutableArray alloc] initWithCapacity:0];
        for (int i = 0; i < deviceListArray.count; i++) {
            NSMutableDictionary *devDic = [[NSMutableDictionary alloc] initWithCapacity:0];
            DeviceObject *device = deviceListArray[i];
            devDic[@"devId"] = device.deviceMac;
            NSString *name = [NSString utf8ToJSUnicode:device.deviceName];
            devDic[@"devName"] = name;
            devDic[@"devType"] = @(device.deviceType);

            NSString *pid = [[CYCloudAbilityServerManager shareInstance] queryPidInCacheWithDevId:device.deviceMac];
            devDic[@"pid"] = pid;
            
            const char *szDevSN = CSTR(device.deviceMac);
            NSString *sShowInfo = device? device.deviceMac : OCSTR(szDevSN);
            if (device && szDevSN) {
                //                char szPassword[80] = {0};
                //                FUN_DevGetLocalPwd(CSTR(device.sId), szPassword);
                //                char szUser[128] = {0};
                //                FUN_DevGetLocalUserName(device.sId.UTF8String, szUser);
                //                if (OCSTR(szUser).length > 0) {
                //                    device.sDevUserName = OCSTR(szUser);
                //                }
                //                sShowInfo = [ShareModel encodeDevId:OCSTR(szDevSN) userName:device.sDevUserName password:OCSTR(szPassword) type:device.iDevType];
                
                
                int type = device.deviceType;
                char szPassword[80] = {0};
                FUN_DevGetLocalPwd(CSTR(device.deviceMac), szPassword);
                char szUser[128] = {0};
                FUN_DevGetLocalUserName(device.deviceMac.UTF8String, szUser);
                
                NSString *jsonStr = [NSString stringWithFormat:@"%@,%@,%@,%d",OCSTR(szDevSN),OCSTR(szUser),OCSTR(szPassword),type];
                
                char encode[1024] = {0};
                FUN_EncGeneralDevInfo([jsonStr UTF8String], encode);
                
                sShowInfo = OCSTR(encode);
            }
            
            devDic[@"qrcodeInfo"] = sShowInfo;
            devDic[@"oemId"] = [[CYCloudAbilityServerManager shareInstance] getOemId:device.deviceMac];
            NSLog(@"devListdevDic = %@",devDic);
            //
            [devList addObject:devDic];
        }
        
        NSLog(@"devList = %@",devList);
        
        //app应用相关信息的获取
        NSDictionary *dicInfo = [[NSBundle mainBundle] infoDictionary];
        NSString *strAppName = [dicInfo objectForKey:@"CFBundleDisplayName"];
        NSString *strAppBundleID =  @"com.cz.czeye";
        NSString *strAppVersion = [dicInfo objectForKey:@"CFBundleShortVersionString"];
        
        NSMutableDictionary *jsonDic;
        if ([AccountModel sharedAccountModel].curLoginType == LoginModeGuest || [AccountModel sharedAccountModel].curLoginType == LoginModeNone) {
            jsonDic = [@{@"userId":@"",@"appversion":strAppVersion,@"appName":  strAppName,@"packageName":strAppBundleID,@"devList":devList} mutableCopy];
        }else{
            NSString *userId = [AccountModel sharedAccountModel].sUserId;
            userId = JF_ISLegalWithOutWhitespaceStr(userId)?userId:@"";
            NSString *userName = [AccountModel sharedAccountModel].sUserNameDisplay;
            userName = JF_ISLegalWithOutWhitespaceStr(userName)?userName:@"";
            jsonDic = [@{@"userId":userId,@"appversion":strAppVersion,@"appName":  strAppName,@"packageName":strAppBundleID,@"devList":devList,@"contact":userName} mutableCopy];
        }
        // 将字典转化成JSON字符串
        NSData *data = [NSJSONSerialization dataWithJSONObject:jsonDic options:NSJSONWritingPrettyPrinted error:nil];
        NSString *paraStr = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
        // 将JSON字符串转成无换行无空格字符串
        paraStr = [self noWhiteSpaceString:paraStr];
        NSString *method = [NSString stringWithFormat:@"getAppDeviceDataResponse('%@')",paraStr];
        NSLog(@"%@",method);
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            // OC 调用JS方法 method 的js代码可往下看
            [self.webView evaluateJavaScript:method completionHandler:^(id _Nullable response, NSError * _Nullable error) {
                [SVProgressHUD dismiss];
                NSLog(@"%@ %@",response,error);
            }];
        });
    }
    else if ([message.name isEqualToString:@"back"]) {
        [self back];
    }
    else if ([message.name isEqualToString:@"upLoadLog"]) {
        [self upLoadLog];
    }
    else if ([message.name isEqualToString:@"uploadLogFile"]) {
        NSDictionary *dicInfo = (NSDictionary *)message.body;
        NSString *urlStr = [dicInfo objectForKey:@"body"];
        //urlStr = [self URLDecodedString:urlStr];
        [self uploadLogFile:urlStr];
    }
    else if ([message.name isEqualToString:cameraEnableKey]){ // 判断相机权限是否打开
        [self cameraAuthHandle];
    }
    else if ([message.name isEqualToString:photoAlbumEnableKey]){ // 判断相册权限
        [self  photoAlbumHandle];
    }
    // MARK: 未用到
    else if ([message.name isEqualToString:videoAlbumEnableKey]){ // 视频
        [self videoAlbumHandle];
    }else if ([message.name isEqualToString:kUTOpenCloudWebView]) {// H5打开云服务页面
        NSDictionary *msgBody = message.body;
        dispatch_async(dispatch_get_main_queue(), ^{
            //OC调用JS方法
            //response如果传json字符串需要加单引号
            if (msgBody && [msgBody isKindOfClass:[NSDictionary class]]) {
                NSDictionary *dic = [NSString dictionaryWithJsonString:[msgBody objectForKey:@"body"]];
                if (dic && [dic isKindOfClass:[NSDictionary class]]) {
                    XMCloudStorageViewController *vc = [[XMCloudStorageViewController alloc] init];
                    vc.routing = [dic objectForKey:@"routing"];
                    vc.jumpSign = [dic objectForKey:@"classifyId"];
                    vc.devID = [dic objectForKey:@"sn"];
                    vc.noLogin = YES;
                    vc.hidesBottomBarWhenPushed = YES;
                    [self.navigationController pushViewController:vc animated:YES];
                }
            }
             
        });
    }
    XMLog(@"[CZ]h5交互方法:%@", message.name);
}
// MARK: 相机权限
- (void)cameraAuthHandle{
    AVAuthorizationStatus authStatus = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo]; //读取设备授权状态
    [[XMAuthorizationManager shanreInstance] checkCameraAbilityNeedTip:YES needUse:YES delegate:self completion:^(BOOL completed) {
        dispatch_main_async_safe(^{
            self.openCamera = YES;
            NSString *method = @"appCameraEnabledResponse(true)";
            if (!completed && authStatus != AVAuthorizationStatusNotDetermined) {
                method = @"appCameraEnabledResponse(false)";
            }
            // OC 调用JS方法 method 的js代码可往下看
            [self.webView evaluateJavaScript:method completionHandler:^(id _Nullable response, NSError * _Nullable error) {
                NSLog(@"%@ %@",response, error);
            }];
        });
    }];
}
// MARK: 相册权限
- (void)photoAlbumHandle{
    dispatch_main_async_safe(^{
        self.openCamera = YES;
        UIImagePickerController *imagePickerController = [[UIImagePickerController alloc] init];
        imagePickerController.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
        imagePickerController.delegate = self;
//        imagePickerController.mediaTypes = @[kUTTypeImage];
        [[UIViewController xm_currentViewController].navigationController presentViewController:imagePickerController animated:YES completion:nil];
    });
}
// MARK: 视频
- (void)videoAlbumHandle{
    dispatch_main_async_safe(^{
        self.openCamera = YES;
        UIImagePickerController *imagePickerController = [[UIImagePickerController alloc] init];
        imagePickerController.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
        imagePickerController.delegate = self;
        // 设置媒体类型为视频
        imagePickerController.mediaTypes = @[kUTTypeMovie];
        [[UIViewController xm_currentViewController].navigationController presentViewController:imagePickerController animated:YES completion:nil];
    });
}

- (void)back{
    // MARK: 获取客服模块未读消息数
    [[CZPublicService shareInstance] jfQueryUnReadMsgAction];
//    [CZUnReadMsgService queryUnreadMsgCompletion:^(NSNumber *count, NSError *error) {
//        UITabBarController *tarbarVC = [UIViewController xm_currentViewController].tabBarController;
//        NSInteger itemCount = [tarbarVC.tabBar.items count];
//        for (UITabBarItem *item in tarbarVC.tabBar.items) {
//            if([item.title isEqualToString:TS(@"CZ_OnlineService")]){
//                XM_Log(@"[CZ]item.title:%@", item.title);
//                if(0 == [count integerValue] || error) {
//                    [item setBadgeValue:nil];
//                }else{
//                    NSString *badgeStr = [NSString stringWithFormat:@"%@",[count intValue]>99?@"99+":count];
//                    [item setBadgeValue:badgeStr];
//                }
//                break;
//            }
//        }
//        XM_Log(@"[CZ] tabbarVC_count: %ld", itemCount);
//    }];
    ///
    if (self.isTab) {
        self.openCamera = NO;
        [self.tabBarController setSelectedIndex:0];
    }else{
        self.openCamera = NO;
        [self.navigationController popViewControllerAnimated:YES];
    }
    [self.navLoadView endLoading];
}

- (NSString *)URLDecodedString:(NSString *)url
{
    NSString *result = [url stringByReplacingOccurrencesOfString:@"+" withString:@" "];
    return [result stringByReplacingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
}

- (void)uploadLogFile:(NSString *)destURL{
    NSString *disPlayName = [AccountModel sharedAccountModel].sUserNameDisplay;
    NSString *emailBody = [NSString stringWithFormat:@"%@___%@", @"", disPlayName];
    [[LogUploadManager shareInstance] beginUploadLogDestURL:destURL description:emailBody logEnable:YES questionType:@"" completion:^(BOOL complete) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            if (complete) {
                NSLog(@"[CZ]logupload 上传成功");
            }else{
                NSLog(@"[CZ]logupload 上传失败");
            }
        });
    }];
}

-(void)upLoadLog{
    NSString *disPlayName = [AccountModel sharedAccountModel].sUserNameDisplay;
    NSString *emailBody = [NSString stringWithFormat:@"%@___%@", @"", disPlayName];
    [[LogUploadManager shareInstance] beginUploadLogDescription:emailBody logEnable:YES questionType:@"" completion:^(BOOL complete) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            if (complete) {
                NSLog(@"[CZ]logupload 上传成功");
            }else{
                NSLog(@"[CZ]logupload 上传失败");
            }
        });
    }];
}

static NSArray *_kDownloadFeatureArray = [NSArray arrayWithObjects:@".pdf",@".txt",@".ppt",@".xls",@".zip",@".xlsx",@".doc",@".docx",@".pptx",@".rar",@".mp4",@".avi", nil];

static NSArray *_kWebsiteFeatureArray = [NSArray arrayWithObjects:@"http:",@"https:", nil];

//MARK: WKNavigationDelegate
- (void)webView:(WKWebView *)webView decidePolicyForNavigationAction:(WKNavigationAction *)navigationAction decisionHandler:(void (^)(WKNavigationActionPolicy))decisionHandler WK_SWIFT_ASYNC(3){
    NSString *urlString = navigationAction.request.URL.absoluteString;
    // 支持点击下载文件
    for (NSString *subString in _kDownloadFeatureArray){
        if ([urlString hasSuffix:subString]) {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:urlString] options:@{} completionHandler:nil];
            decisionHandler(WKNavigationActionPolicyCancel);
            return;
        }
    }
    for (NSString *subString in _kWebsiteFeatureArray){
        if ([urlString.lowercaseString containsString:@"https://app-support.jftech.com/h5/chuangze"]) continue;
        if ([urlString.lowercaseString hasPrefix:subString]) {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:urlString] options:@{} completionHandler:nil];
            decisionHandler(WKNavigationActionPolicyCancel);
            return;
        }
    }

    decisionHandler(WKNavigationActionPolicyAllow);
}

// 页面开始加载时调用
- (void)webView:(WKWebView *)webView didStartProvisionalNavigation:(WKNavigation *)navigation {
    NSLog(@"开始加载网页");
}

// 页面加载失败时调用
- (void)webView:(WKWebView *)webView didFailProvisionalNavigation:(null_unspecified WKNavigation *)navigation withError:(NSError *)error {
    [self.navLoadView endLoading];
    [SVProgressHUD dismiss];
}

// 当内容开始返回时调用
- (void)webView:(WKWebView *)webView didCommitNavigation:(WKNavigation *)navigation {
}

// 页面加载完成之后调用
- (void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation {
    [self.navLoadView endLoading];
    self.navLoadView.hidden = YES;
//    [SVProgressHUD dismiss];
}

//提交发生错误时调用
- (void)webView:(WKWebView *)webView didFailNavigation:(WKNavigation *)navigation withError:(NSError *)error {
    [self.navLoadView endLoading];
    [SVProgressHUD dismiss];
}

#pragma mark - UIImagePickerControllerDelegate, UINavigationControllerDelegate
- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary<UIImagePickerControllerInfoKey,id> *)info{
    @XMWeakify(self)
    dispatch_main_async_safe((^{
        NSString *mediaType = info[UIImagePickerControllerMediaType];
        if ([mediaType isEqualToString:kUTTypeMovie]) {
            NSURL *videoURL = info[UIImagePickerControllerMediaURL];
            // 在videoURL中获取选择的视频URL
            NSData *videoData = [NSData dataWithContentsOfURL:videoURL];
            NSString *uploadData = [NSString xm_hexStringWithData:videoData];
            // 视频数据过大时分段上传
            if ([uploadData length] > 60000) {
                NSMutableArray *arrayUpload = [NSMutableArray array];
                NSUInteger chunkLength = 60000;
                for (NSUInteger i = 0; i < uploadData.length; i += chunkLength) {
                    NSUInteger length = MIN(chunkLength, uploadData.length - i); // 防止超出字符串长度
                    NSString *substring = [uploadData substringWithRange:NSMakeRange(i, length)];
                    [arrayUpload addObject:substring];
                }
                for (int i = 0;i < arrayUpload.count;i++){
                    NSString *content = [arrayUpload objectAtIndex:i];
                    if (i == 0){
                        content = [@"videoUploadStart:" stringByAppendingString:content];
                    }else if (i == (arrayUpload.count - 1)){
                        content = [@"videoUploadEnd:" stringByAppendingString:content];
                    }
                    NSString *method = [NSString stringWithFormat:@"appChoseVideoFromAlbumResponse('%@')",content];
                    // OC 调用JS方法 method 的js代码可往下看
                    [weak_self.webView evaluateJavaScript:method completionHandler:^(id _Nullable response, NSError * _Nullable error) {
                        NSLog(@"%@ %@",response,error);
                    }];
                }
            }
            else{
                NSString *method = [NSString stringWithFormat:@"appChoseVideoFromAlbumResponse('%@')",uploadData];
                // OC 调用JS方法 method 的js代码可往下看
                [weak_self.webView evaluateJavaScript:method completionHandler:^(id _Nullable response, NSError * _Nullable error) {
                    NSLog(@"%@ %@",response,error);
                }];
            }
        }
        else{
            UIImage *selectedImage = [info objectForKey:UIImagePickerControllerOriginalImage];
            NSString *base64DataString = [@"data:image/jpeg;base64," stringByAppendingString:[UIImage base64EncodedStringFromImage:selectedImage imageType:JFImage_JPEG]];
            if (!base64DataString) {
                base64DataString = @"";
            }
            NSString *method = [NSString stringWithFormat:@"appChosePhotoFromAlbumResponse('%@')",base64DataString];
            // OC 调用JS方法 method 的js代码可往下看
            [weak_self.webView evaluateJavaScript:method completionHandler:^(id _Nullable response, NSError * _Nullable error) {
                NSLog(@"%@ %@",response,error);
            }];
        }
        [picker dismissViewControllerAnimated:YES completion:nil];
    }));
}

- (NSString *)noWhiteSpaceString:(NSString *)jsonStr {
    NSString *newString = jsonStr;
    //去除掉首尾的空白字符和换行字符
    newString = [newString stringByReplacingOccurrencesOfString:@"\r" withString:@""];
    newString = [newString stringByReplacingOccurrencesOfString:@"\n" withString:@""];
    newString = [newString stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];  //去除掉首尾的空白字符和换行字符使用
    newString = [newString stringByReplacingOccurrencesOfString:@" " withString:@""];
    //    可以去掉空格，注意此时生成的strUrl是autorelease属性的，所以不必对strUrl进行release操作！
    return newString;
}

////MARK: LazyLoad
//- (NavLoadView *)navLoadView{
//    if (!_navLoadView) {
//        _navLoadView = [[NavLoadView alloc] init];
//        //        _navLoadView.title = TS(@"feedback_title");
//    }
//    
//    return _navLoadView;
//}

- (WKWebView *)webView{
    if (!_webView) {
        WKWebViewConfiguration *config = [[WKWebViewConfiguration alloc] init];
        config.preferences.minimumFontSize = 14;
        WKUserContentController *userController = [[WKUserContentController alloc] init];
        config.userContentController = userController;
        _webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT) configuration:config];
        _webView.navigationDelegate = self;
        _webView.scrollView.bounces = NO;
    }
    return _webView;
}

- (NewFeedBackContentView *)contentView
{
    if(_contentView == nil){
        _contentView = [[NewFeedBackContentView alloc] initWithFrame:self.view.bounds];
        _contentView.userInteractionEnabled = NO;
    }
    return _contentView;
}


- (void)dealloc{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [self.eventsSource enumerateObjectsUsingBlock:^(NSString * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        [self.webView.configuration.userContentController removeScriptMessageHandlerForName:obj];
    }];
    XMLog(@"%s", __FUNCTION__);
}

@end


@implementation NewFeedBackContentView

- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event{
    int count = (int)self.subviews.count;
    for (int i=count-1; i>=0; i--) {
        UIView *subView = self.subviews[i];
        //点击事件作用在子控件上面，返回点击点
        CGPoint isPoint = [self convertPoint:point toView:subView];
        UIView *subv = [subView hitTest:isPoint withEvent:event];
        if (subv) {
            return subv;
        }
    }
    return self;
}

@end

