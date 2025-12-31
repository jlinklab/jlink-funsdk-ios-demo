//
//  CellNetworkCard.h
//   iCSee
//
//  Created by liuzhangyong on 2025/12/11.
//  Copyright © 2025 xiongmaitech. All rights reserved.
//

#import <UIKit/UIKit.h>

#import "XMResizeButton.h"

/** 卡类型*/
typedef NS_ENUM(NSInteger,CellNetworkCardType) {
    CellNetworkCardType_China_Telecom, // 中国电信
    CellNetworkCardType_China_Mobile, // 中国移动
    CellNetworkCardType_China_Unicom, // 中国联通
    CellNetworkCardType_Unkown, // 未知运营商
};

NS_ASSUME_NONNULL_BEGIN

@interface CellNetworkCard : UIView


/** 切换按钮是否隐藏*/
@property (nonatomic, assign) BOOL hideSwitchButton;
/** 是否支持切换 某些卡或者状态不支持切换的 就算和值不隐藏 也不显示 默认支持*/
@property (nonatomic, assign) BOOL enableSwitch;
/** 当前卡类型*/
@property (nonatomic, assign) CellNetworkCardType cardType;
/** 当前是否正在使用中*/
@property (nonatomic, assign) BOOL inUse;
/** 卡号*/
@property (nonatomic, copy) NSString *cardNumber;
/** IMEI*/
@property (nonatomic, copy) NSString *IMEI;
/** 当前卡序号*/
@property (nonatomic, assign) int index;
/** 点击切换操作*/
@property (nonatomic, copy) void(^CellNetworkCardSwitchIndex)(int index);
/** 当前卡是否在切换中*/
@property (nonatomic, assign) BOOL switching;
/** 信号强度*/
@property (nonatomic, strong) XMResizeButton *btnSignalLevel;
/** 当前信号强度*/
@property (nonatomic, assign) int signalLevel;
/** 当前是否是非法卡*/
@property (nonatomic, assign) BOOL illegalCard;
/** 当前卡是否已注销*/
@property (nonatomic, assign) BOOL cancelOut;
/** 空卡容器*/
@property (nonatomic, strong) UIView *containerEmptyCard;

/** 通过卡号获取运营商信息*/
+ (CellNetworkCardType)getCarrierFromICCID:(NSString *)iccid;

@end

NS_ASSUME_NONNULL_END
