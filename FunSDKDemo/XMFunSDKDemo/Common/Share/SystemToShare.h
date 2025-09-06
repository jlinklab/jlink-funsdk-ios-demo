//
//  SystemToShare.h
//  XWorld
// 使用ios系统自带方法进行分享
//  Created by 李前勇  on 16/9/28.
//  Copyright © 2016年 xiongmaitech. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>


@interface SystemToShare : NSObject

// 临时标记是哪一个返回
@property (nonatomic,assign) int flag;

@property (nonatomic,copy) void (^ShareBegin)(int flag);
@property (nonatomic,copy) void (^ShareFinishResult)(BOOL susscee,int flag);

+(SystemToShare *)getInstance;

//分享标题、图片、网址、当前视图控制器(传字符串和nsurl都可以，内部有判断)，无值传nil（一般控制器上分享用此方法）
-(void)ShareForText:(NSString *)text imageToshare:(UIImage *)image urlToShare:(id)url currentViewController:(UIViewController *)viewController;

//当分享的图片，是window上添加的覆盖view时，当前视图控制器无法显示或不容易判断，调用此方法，传入展示图片的view（因为系统分享弹出的是控制器，view时控制无法弹出，需要创造条件实现）
-(void)ShareForText:(NSString *)text imageToshare:(UIImage *)image urlToShare:(id)url photoView:(UIView *)photoView;

@end
