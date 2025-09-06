//
//  SystemToShare.m
//  XWorld
//  使用ios系统自带方法进行分享
//  Created by 李前勇 on 16/9/28.
//  Copyright © 2016年 xiongmaitech. All rights reserved.
//

#import "SystemToShare.h"
#import <Social/Social.h>
#import "AppDelegate.h"
#import "XMDeviceOrientationManager.h"

static SystemToShare *instance;

UIViewController *tempVC;
UIViewController *rootVC;


@implementation SystemToShare

+(SystemToShare *)getInstance
{
    if (instance == nil) {
        instance = [[SystemToShare alloc] init];
    }
    return instance;
}

//分享标题、图片、网址、当前视图控制器(传字符串和nsurl都可以，内部有判断)，无值传nil（一般控制器上分享用此方法）
-(void)ShareForText:(NSString *)text imageToshare:(UIImage *)image urlToShare:(id)url currentViewController:(UIViewController *)viewController
{
    if (!(text||image||url)) {
        return;
    }
    NSMutableArray *shareArr = [[NSMutableArray alloc] initWithCapacity:0];
    if (text) {
        [shareArr addObject:text];
    }
    if (image) {
        NSData * data = UIImagePNGRepresentation(image);
        [shareArr addObject:[UIImage imageWithData:data]];
    }
    if (url) {
        if ([url isKindOfClass:[NSURL class]]) {
          [shareArr addObject:url];
        }
        else
        {
        [shareArr addObject:[NSURL URLWithString:(NSString *)url]];
        }
    }
    UIActivityViewController *activityViewController =[[UIActivityViewController alloc] initWithActivityItems:shareArr applicationActivities:nil];
    
    if ([UIDevice currentDevice].systemVersion.floatValue >= 8.0) {
        // ios8.0 之后用此方法回调
        UIActivityViewControllerCompletionWithItemsHandler itemsBlock = ^(UIActivityType __nullable activityType, BOOL completed, NSArray * __nullable returnedItems, NSError * __nullable activityError){
            //强制竖屏
            [XMDeviceOrientationManager tryChangeDeviceOrientationPortrait];
            
            if (self.ShareFinishResult) {
                self.ShareFinishResult(completed,self.flag);
            }
        };
        activityViewController.completionWithItemsHandler = itemsBlock;
    }
    
    //强制竖屏
    [XMDeviceOrientationManager tryChangeDeviceOrientationPortrait];
    
    if (activityViewController) {
        //在展现view controller时，必须根据当前的设备类型，使用适当的方法。在iPad上，必须通过popover来展现view controller。在iPhone和iPodtouch上，必须以模态的方式展现。
        if ([UIDevice currentDevice].userInterfaceIdiom == UIUserInterfaceIdiomPhone) {
            [viewController presentViewController:activityViewController animated:YES completion:nil];
        }
        else
        {
            UIPopoverPresentationController *popver = activityViewController.popoverPresentationController;
            if (popver) {
                popver.sourceView = viewController.view;
                popver.sourceRect = CGRectMake(0,viewController.view.bounds.size.height, viewController.view.bounds.size.width, viewController.view.bounds.size.height);
                popver.permittedArrowDirections = UIPopoverArrowDirectionDown;
                
                [viewController presentViewController:activityViewController animated:YES completion:nil];
            }
        }
        
        if (self.ShareBegin) {
            self.ShareBegin(self.flag);
        }
    }
    
}

//当分享的图片，是window上添加的覆盖view时，当前视图控制器无法显示或不容易判断，调用此方法，传入展示图片的view（因为系统分享弹出的是控制器，view时控制无法弹出，需要创造条件实现）
-(void)ShareForText:(NSString *)text imageToshare:(UIImage *)image urlToShare:(id)url photoView:(UIView *)photoView
{
    UIWindow * window = [[UIApplication sharedApplication] keyWindow];
    rootVC = window.rootViewController;
    if (!(text||image||url)) {
        return;
    }
    NSMutableArray *shareArr = [[NSMutableArray alloc] initWithCapacity:0];
    if (text) {
        [shareArr addObject:text];
    }
    if (image) {
        NSData * data = UIImagePNGRepresentation(image);
        [shareArr addObject:[UIImage imageWithData:data]];
    }
    if (url) {
        if ([url isKindOfClass:[NSURL class]]) {
            [shareArr addObject:url];
        }
        else
        {
            [shareArr addObject:[NSURL URLWithString:(NSString *)url]];
        }
    }
    UIActivityViewController *activityViewController =[[UIActivityViewController alloc] initWithActivityItems:shareArr applicationActivities:nil];
    tempVC = [[UIViewController alloc] init];
    tempVC.view.backgroundColor = [UIColor clearColor];
    window.rootViewController =tempVC;
    
    if (activityViewController) {
        //在展现view controller时，必须根据当前的设备类型，使用适当的方法。在iPad上，必须通过popover来展现view controller。在iPhone和iPodtouch上，必须以模态的方式展现。
        //        UIWindow *window = [UIApplication sharedApplication].keyWindow;
        if ([UIDevice currentDevice].userInterfaceIdiom == UIUserInterfaceIdiomPhone) {
            [tempVC presentViewController:activityViewController animated:YES completion:nil];
        }
        else
        {
            UIPopoverPresentationController *popver = activityViewController.popoverPresentationController;
            if (popver) {
                UIViewController* rootViewController = [[[UIApplication sharedApplication] keyWindow] rootViewController];
                popver.sourceView = rootViewController.view;
                popver.sourceRect = CGRectMake(0,rootViewController.view.bounds.size.height, rootViewController.view.bounds.size.width, rootViewController.view.bounds.size.height);
                popver.permittedArrowDirections = UIPopoverArrowDirectionDown;
                //                [self presentViewController:activityViewController];
                [tempVC presentViewController:activityViewController animated:YES completion:nil];
            }
        }
        
    }
    
    UIActivityViewControllerCompletionHandler myBlock = ^(NSString *activityType,BOOL completed)
    {
        //        NSLog(@"activityType :%@", activityType);
        if (completed)
        {
            tempVC = nil;
            [UIView animateWithDuration:0.01 animations:^{
                window.rootViewController = rootVC;
                [window makeKeyAndVisible];
                [window addSubview:photoView];
            }];
            
        }
        else
        {
            tempVC = nil;
            [UIView animateWithDuration:0.01 animations:^{
                window.rootViewController = rootVC;
                [window makeKeyAndVisible];
                [window addSubview:photoView];
            }];
        }
    };
    
    activityViewController.completionHandler = myBlock;

}

@end
