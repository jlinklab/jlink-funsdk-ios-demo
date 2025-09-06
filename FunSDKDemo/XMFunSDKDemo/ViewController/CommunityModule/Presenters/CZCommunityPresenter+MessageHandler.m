//
//  CZCommunityPresenter+MessageHandler.m
//  FunSDKDemo
//
//  Created by coderxxy on 2025/4/30.
//  Copyright © 2025 xiongmaitech. All rights reserved.
//

#import "CZCommunityPresenter+MessageHandler.h"
#import "XMDeviceOrientationManager.h"
#import "SystemToShare.h"
#import <AVFoundation/AVFoundation.h>
#import <Photos/Photos.h>

@implementation CZCommunityPresenter (MessageHandler)
// TODO: 传值给h5 状态栏高度
- (void)getDeviceStatusBarHeightAction
{
    // 判断横竖屏
    XMDeviceOrientation deviceOrientation = [XMDeviceOrientationManager deviceOrientatoin];
    CGFloat statusBarH = (XMDeviceOrientationPortrait != deviceOrientation)?20.0:APP_STATUSBAR_HEIGHT;
    NSString *method = [NSString stringWithFormat:@"getDeviceStatusBarHeightResponse(%.2f)", statusBarH];
    [self webViewEvaluateJavaScript:method];
}

// TODO: 分享
- (void)videoSquareShareWithUrlStr:(NSString *)url
{
    //    videoSquareShareResponse
    if (url.length==0) {
        [SVProgressHUD showErrorWithStatus:TS("TR_Share_F")];
        return;
    }
    WeakSelf(weakSelf);
    [[SystemToShare getInstance] ShareForText:nil imageToshare:nil urlToShare:url currentViewController:[UIViewController xm_currentViewController]];
    [SystemToShare getInstance].ShareFinishResult = ^(BOOL susscee, int flag) {
        NSString *method = [NSString stringWithFormat:@"videoSquareShareResponse(%@)", susscee?@"true":@"false"];
        [weakSelf webViewEvaluateJavaScript:method];
        
    };
}

// TODO: 下载
- (void)videoSquareDownloadWithUrlStr:(NSString *)urlStr
{
    //1.创建会话对象
    NSURLSession *session = [NSURLSession sharedSession];
    // 构造URL对象
    NSURL *url = [NSURL URLWithString:urlStr];
    // 构造request对象
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    NSURLSessionDataTask *dataTask = [session downloadTaskWithRequest:request completionHandler:^(NSURL * _Nullable location, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            //解析数据
            if (!error) {
                // 检查临时文件是否存在
                if (!location || ![[NSFileManager defaultManager] fileExistsAtPath:location.path]) {
                    NSLog(@"下载完成但临时文件不存在");
                    [SVProgressHUD showErrorWithStatus:TS("Download_Failure")];
                    return;
                }
                // 处理目标路径
                NSString *fileName = response.suggestedFilename ?: [NSString stringWithFormat:@"video_%ld.mp4", (long)[[NSDate date] timeIntervalSince1970]];
                NSString *documentsPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject];
                NSString *destPath = [documentsPath stringByAppendingPathComponent:fileName];
                // 防御性检查 documents 目录
                BOOL isDir = NO;
                if (![[NSFileManager defaultManager] fileExistsAtPath:documentsPath isDirectory:&isDir] || !isDir) {
                    NSError *createDirError;
                    BOOL created = [[NSFileManager defaultManager] createDirectoryAtPath:documentsPath withIntermediateDirectories:YES attributes:nil error:&createDirError];
                    if (!created) {
                        NSLog(@"创建Documents文件夹失败：%@", createDirError.localizedDescription);
                        [SVProgressHUD showErrorWithStatus:TS("Download_Failure")];
                        return;
                    }
                }
                //尝试移动文件
                NSError *moveError;
                BOOL moveSuccess = [[NSFileManager defaultManager] moveItemAtURL:location toURL:[NSURL fileURLWithPath:destPath] error:&moveError];
                if (!moveSuccess) {
                    NSLog(@"移动文件失败：%@", moveError.localizedDescription); }
                
                //判断相册权限
                PHAuthorizationStatus status = [PHPhotoLibrary authorizationStatus];
                //已经授权
                BOOL authorized = (@available(iOS 14, *))==NO?status == PHAuthorizationStatusAuthorized?YES:NO:(status == PHAuthorizationStatusAuthorized||status == PHAuthorizationStatusLimited)?YES:NO;
                if (authorized) {
                    [self saveFileToAlbum:destPath];
                }else if (status == PHAuthorizationStatusNotDetermined){
                    // 尚未请求过权限，主动请求
                    [PHPhotoLibrary requestAuthorization:^(PHAuthorizationStatus status) {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            BOOL authorized = (@available(iOS 14, *))==NO?status == PHAuthorizationStatusAuthorized?YES:NO:(status == PHAuthorizationStatusAuthorized||status == PHAuthorizationStatusLimited)?YES:NO;
                            if (authorized) {
                                [self saveFileToAlbum:destPath];
                            }else{
                                [SVProgressHUD showErrorWithStatus:TS("Download_Failure")];
                            }
                        });
                    }];
                }else{ // 未授权
                    [self showPermissionAlert];
                }
                
            }else{
                [SVProgressHUD showErrorWithStatus:TS("Download_Failure")];
            }
        });
    }];
    //7.执行任务
    [dataTask resume];
}


//根据文件类型保存到相册
- (void)saveFileToAlbum:(NSString *)filePath {
    NSString *path = [NSString stringWithFormat:@"%@",filePath];
    if ([path hasPrefix:@"file://"] && [path length] > 7) {
        path = [path substringWithRange:NSMakeRange(7, path.length - 7)];
    }
    NSLog(@"video path:%@", path);
    UISaveVideoAtPathToSavedPhotosAlbum(path, self, @selector(video:didFinishSavingWithError:contextInfo:), NULL);
}

//保存至手机相册结果回调
- (void)video:(NSString *)videoPath didFinishSavingWithError:(NSError *)error contextInfo:(void *)contextInfo
{
    dispatch_main_async_safe((^{
        BOOL result = NO;
        if (error) {
            [SVProgressHUD showErrorWithStatus:TS("Download_Failure")];
        }
        else {
            result = YES;
            [SVProgressHUD showSuccessWithStatus:TS("Save_LocalPhotos_Success")];
        }
        //
        NSString *method = [NSString stringWithFormat:@"videoSquareDownloadResponse(%@)", result?@"true":@"false"];
        [self webViewEvaluateJavaScript:method];
        NSLog(@"video download result:%i", result);
    }));
}

// TODO: WebView主动执行JS函数
- (void)webViewEvaluateJavaScript:(NSString *)method
{
    [self.wkWebView evaluateJavaScript:method completionHandler:^(id _Nullable object, NSError * _Nullable error) {
        NSString *errMsg = [NSString stringWithFormat:@", %@", error.userInfo];
        NSLog(@"[cz] method:%@%@", method, error?errMsg:@"");
    }];
}

// TODO: 播放视频
- (void)videoSquarePlayAction
{
    // 判断横竖屏
    XMDeviceOrientation deviceOrientation = [XMDeviceOrientationManager deviceOrientatoin];
    CGFloat statusBarH = (XMDeviceOrientationPortrait != deviceOrientation)?20.0:APP_STATUSBAR_HEIGHT;
    NSString *method = [NSString stringWithFormat:@"clickPlayVideoActionResponse(%.2f)", statusBarH];
    [self webViewEvaluateJavaScript:method];
    //
    [self setupNivationBarTabarHidden:YES];
    //
    [self relayoutSubviews:YES];
}

// TODO: 返回上一级
- (void)videoSquareBackListAction
{
    [self setupNivationBarTabarHidden:NO];
    //
    [self relayoutSubviews:NO];
}

// TODO: 更新布局
- (void)setupNivationBarTabarHidden:(BOOL)hidden
{
    // 设置navigation hidden
    [[UIViewController xm_currentViewController].navigationController setNavigationBarHidden:hidden animated:NO];
}

- (void)relayoutSubviews:(BOOL)isFull
{
    CGFloat heights = isFull?SCREEN_HEIGHT:(SCREEN_HEIGHT-44-APP_STATUSBAR_HEIGHT);
    [self.wkWebView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.leading.trailing.equalTo([UIViewController xm_currentViewController].view);
        make.height.mas_equalTo(heights);
    }];
}

//MARK: - 权限提示弹窗
/// 弹出权限提示，引导用户开启访问权限
- (void)showPermissionAlert {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:TS("TR_Photo_Save_Tip")
                                                                       message:nil
                                                                preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction *cancel = [UIAlertAction actionWithTitle:TS("cancel")
                                                         style:UIAlertActionStyleCancel
                                                       handler:nil];
        UIAlertAction *setting = [UIAlertAction actionWithTitle:TS("ok")
                                                          style:UIAlertActionStyleDefault
                                                        handler:^(UIAlertAction * _Nonnull action) {
            NSURL *url = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
            if ([[UIApplication sharedApplication] canOpenURL:url]) {
                [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
            }
        }];
        [alert addAction:cancel];
        [alert addAction:setting];
        
        [[VCManager getCurrentVC] presentViewController:alert animated:YES completion:nil];
    });
}
@end
