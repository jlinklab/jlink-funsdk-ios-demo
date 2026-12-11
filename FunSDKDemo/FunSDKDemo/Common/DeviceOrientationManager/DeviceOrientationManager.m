//
//  DeviceOrientationManager.m
//   
//
//  Created by Tony Stark on 2022/8/15.
//  Copyright © 2022 jftech. All rights reserved.
//

#import "DeviceOrientationManager.h"
#import "UIViewController+Controller.h"

@implementation DeviceOrientationManager

//MARK: 获取当前设备方向
+ (DeviceOrientation)deviceOrientatoin{
    DeviceOrientation curOrientation = DeviceOrientationPortrait;
    if (@available(iOS 16.0, *)){
        UIViewController *vc = [UIViewController rootViewController];
        if ([vc respondsToSelector:@selector(setNeedsUpdateOfSupportedInterfaceOrientations)]){
            [vc setNeedsUpdateOfSupportedInterfaceOrientations];
        }
        UIWindowScene *scene = (UIWindowScene *)[[[[UIApplication sharedApplication] connectedScenes] allObjects] firstObject];
        if (scene.interfaceOrientation ==  UIInterfaceOrientationPortraitUpsideDown){
            curOrientation = DeviceOrientationPortraitUpsideDown;
        }else if (scene.interfaceOrientation ==  UIInterfaceOrientationLandscapeLeft){
            curOrientation = DeviceOrientationLandscapeRight;
        }else if (scene.interfaceOrientation ==  UIInterfaceOrientationLandscapeRight){
            curOrientation = DeviceOrientationLandscapeLeft;
        }
    }else{
        NSNumber *orientation = [[UIDevice currentDevice] valueForKeyPath:@"orientation"];
        if ([orientation isEqualToNumber:[NSNumber numberWithInteger:UIDeviceOrientationPortraitUpsideDown]]) {
            curOrientation = DeviceOrientationPortraitUpsideDown;
        }else if ([orientation isEqualToNumber:[NSNumber numberWithInteger:UIDeviceOrientationLandscapeLeft]]) {
            curOrientation = DeviceOrientationLandscapeLeft;
        }else if ([orientation isEqualToNumber:[NSNumber numberWithInteger:UIDeviceOrientationLandscapeRight]]) {
            curOrientation = DeviceOrientationLandscapeRight;
        }
    }
    
    return curOrientation;
}

//MARK: 强制改变当前设备方向
+ (void)changeDeviceOrientation:(DeviceOrientation)orientation{
    if (@available(iOS 16.0, *)){
        UIViewController *vc = [UIViewController rootViewController];
        if ([vc respondsToSelector:@selector(setNeedsUpdateOfSupportedInterfaceOrientations)]){
            [vc setNeedsUpdateOfSupportedInterfaceOrientations];
        }
        
        UIInterfaceOrientationMask setOrientation = UIInterfaceOrientationMaskPortrait;
        if (orientation == DeviceOrientationPortraitUpsideDown){
            setOrientation = UIInterfaceOrientationMaskPortraitUpsideDown;
        }else if (orientation == DeviceOrientationLandscapeLeft){
            setOrientation = UIInterfaceOrientationMaskLandscapeRight;
        }else if (orientation == DeviceOrientationLandscapeRight){
            setOrientation = UIInterfaceOrientationMaskLandscapeLeft;
        }
        
        UIWindowScene *scene = (UIWindowScene *)[[[[UIApplication sharedApplication] connectedScenes] allObjects] firstObject];
        UIWindowSceneGeometryPreferencesIOS *geometryPreferences = [[UIWindowSceneGeometryPreferencesIOS alloc] initWithInterfaceOrientations:setOrientation];
        [scene requestGeometryUpdateWithPreferences:geometryPreferences
            errorHandler:^(NSError * _Nonnull error) {
            NSLog(@"setorientatioin result:%@", error);
        }];
    }else{
        UIDeviceOrientation setOrientation = UIDeviceOrientationPortrait;
        if (orientation == DeviceOrientationPortraitUpsideDown){
            setOrientation = UIDeviceOrientationPortraitUpsideDown;
        }else if (orientation == DeviceOrientationLandscapeLeft){
            setOrientation = UIDeviceOrientationLandscapeLeft;
        }else if (orientation == DeviceOrientationLandscapeRight){
            setOrientation = UIDeviceOrientationLandscapeRight;
        }
        
        //避免有时执行失败 需要在正式设置方向前重置
        NSNumber *orientationUnknown = [NSNumber numberWithInt:UIInterfaceOrientationUnknown];
        [[UIDevice currentDevice] setValue:orientationUnknown forKey:@"orientation"];
        
        [[UIDevice currentDevice] setValue:[NSNumber numberWithInteger:setOrientation] forKey:@"orientation"];
    }
}

//MARK: 尝试竖屏
+ (BOOL)tryChangeDeviceOrientationPortrait{
    BOOL excute = NO;  //判断是否执行竖屏 返回yes表示执行
//    DeviceOrientation orientation = [self deviceOrientatoin];
//    if (orientation != DeviceOrientationPortrait){
//        excute = YES;
//        [self changeDeviceOrientation:DeviceOrientationPortrait];
//    }else{
//        excute = YES;
//        [self changeDeviceOrientation:DeviceOrientationPortrait];
//    }
    //个别手机平放在水平桌面获取到方向异常 统一强制切换竖屏
    excute = YES;
    [self changeDeviceOrientation:DeviceOrientationPortrait];
    
    return excute;
}

//MARK: 横竖屏切换
+ (void)deviceOrientationPortraitAndUpsideDownSwitching{
    DeviceOrientation orientation = [self deviceOrientatoin];
    if (orientation == DeviceOrientationPortrait){
        orientation = DeviceOrientationLandscapeLeft;
    }else{
        orientation = DeviceOrientationPortrait;
    }
    
    [self changeDeviceOrientation:orientation];
}

//MARK: VC属性发生变化 需要改变支持旋转方向时 提前调用 否则界面会异常
+ (void)preUpdateVCSupportedInterfaceOrientations:(UIViewController *)vc{
    if (@available(iOS 16.0, *)){
        if (!vc){
            vc = [UIViewController rootViewController];
        }
        
        [vc setNeedsUpdateOfSupportedInterfaceOrientations];
    }
}

@end
