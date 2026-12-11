//
//  SerialNumAddViewController.h
//  FunSDKDemo
//
//  Created by wujiangbo on 2018/11/12.
//  Copyright © 2018年 wujiangbo. All rights reserved.
//
/**
  扫描分享二维码添加设备视图控制器
 *1、先使用demo生成分享二维码并保存
 *2、点击视图控制器中的二维码图标，进入扫描二维码界面
 *3、扫描分享二维码，解析数据，并按分享添加的方式，添加到账号下
 *
 */
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AddShareDeviceVC : UIViewController

//MARK: - 是否直接返回上一层界面 导航栏推出方式返回
@property (nonatomic,assign) BOOL directNavBackLastVC;


@end

NS_ASSUME_NONNULL_END
