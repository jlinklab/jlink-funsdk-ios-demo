//
//  CloudServerViewController.h
//  FunSDKDemo
//
//  Created by XM on 2019/1/3.
//  Copyright © 2019年 XM. All rights reserved.
//
/****
 
 云服务页面
 云服务网页上云存储、流量等相关功能需要app单独开通
 
 *****/

#import "BaseViewController.h"
#import "CloudPhotoViewController.h"
#import "CloudVideoViewController.h"



NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(int,JFPaymentStyle) {
    PaymentStyle_WX,  //微信
    PaymentStyle_Ali, //阿里
};


@interface CloudServerViewController : BaseViewController
/*
 云服务网页
 云服务功能需要提交APP信息然后通过雄迈来开通，之后才能正常使用
 */
/*特殊页面跳转标志
 流量       net.cellular
 云增强     xmc.enhance
 云智能     xmc.ais
 云存储     xmc.css
 阳光厨房   ext.aliele
 */
@property (nonatomic,copy) NSString *jumpSign;

/**
 * @brief 界面路由
 * @param index 首页
 * @param order 订单界面
 * @param orderDetail 订单详情（必须传orderId）
 * @param buy 订单购买界面（必须传classifyId、sn、channel）
 */
@property (nonatomic,copy) NSString *routing;

@end

NS_ASSUME_NONNULL_END
