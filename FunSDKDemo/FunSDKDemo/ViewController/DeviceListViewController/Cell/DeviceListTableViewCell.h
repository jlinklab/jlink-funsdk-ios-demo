//
//  DeviceListTableViewCell.h
//  FunSDKDemo
//
//  Created by Levi on 2018/5/18.
//  Copyright © 2018年 Levi. All rights reserved.
//

/**
 设备列表Cell
 */

#import <UIKit/UIKit.h>
///设备状态
typedef NS_ENUM(NSInteger, DeviceStatus) {
    ///未知
    DeviceStatusUnknow = 0,
    ///休眠
    DeviceStatusSleep,
    ///唤醒中
    DeviceStatusWake,
    ///准备休眠中
    DeviceStatusPrepareSleep,
    ///深度休眠
    DeviceStatusDeepSleep,
    ///在线
    DeviceStatusOnline,
    ///离线
    DeviceStatusOffline,
    ///离线
    DeviceStatusAOV,
};

@interface DeviceListTableViewCell : UITableViewCell

//设备类型图片
@property (nonatomic, strong) UIImageView *devImageV;

// 设备缩略图
@property (nonatomic, strong) UIButton *btnThumbnail;

//设备名称Lab
@property (nonatomic, strong) UILabel *devName; 

//设备类型:
@property (nonatomic, strong) UILabel *devType;

//设备类型获取填充Lab
@property (nonatomic, strong) UILabel *devTypeLab;

//设备SN:
@property (nonatomic, strong) UILabel *devSN;

//设备SN:获取填充Lab
@property (nonatomic, strong) UILabel *devSNLab;

//设备在线状态
@property (nonatomic, strong) UIImageView *onlineState;

///设备状态
@property (nonatomic, assign) DeviceStatus deviceStatus;

//设备在线状态
- (void)setDeviceState:(int)state;
//设备睡眠状态
- (void)setSleepType:(int)type;
@end
