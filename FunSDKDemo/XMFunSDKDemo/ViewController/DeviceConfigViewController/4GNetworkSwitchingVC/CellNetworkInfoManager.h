//
//  CellNetworkInfoManager.h
//  iCSee
//
//  Created by liuzhangyong on 2025/12/11.
//  Copyright © 2023 xiongmaitech. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef void(^Get4GInfoCallBack)(int result);
typedef void(^Set4GInfoCallBack)(int result);
/** 切换卡回调*/
typedef void(^SwitchCardCallBack)(int result);

NS_ASSUME_NONNULL_BEGIN

/*
  【4GInfo】配置管理器
  */
@interface CellNetworkInfoManager : NSObject

@property (nonatomic,copy) Get4GInfoCallBack get4GInfoCallBack;
@property (nonatomic,copy) Set4GInfoCallBack set4GInfoCallBack;
@property (nonatomic,copy) SwitchCardCallBack switchCardCallBack;

/**
 * @brief 获取【4GInfo】配置
 * @param devID 设备ID
 * @param timeOut 超时时间 默认传0 单位毫秒
 * @param completion Get4GInfoCallBack
 * @return void
 */
- (void)request4GInfoWithDevice:(NSString *)devID timeOut:(int)timeOut completed:(Get4GInfoCallBack)completion;

/*
  获取和设置【SignalLevel】配置项
  */
- (int)signalLevel;
- (void)setSignalLevel:(int)signalLevel;

/*
  获取和设置【IMEI】配置项
  */
- (NSString *)iMEI;
- (void)setIMEI:(NSString *)iMEI;

/*
  获取和设置【DualSimInfo】配置项
  */
- (NSDictionary *)dualSimInfo;
- (void)setDualSimInfo:(NSDictionary *)dualSimInfo;

/**
 获取当前选中卡槽序号
 */
- (int)selectedCardSlotIndex;

/**
 获取卡槽ICCID信息列表
 */
- (NSArray *)listOfICCID;

/**
 @brief 切换SIM卡
 @param destIccid 需要切换的目标SIM卡卡号
 @param sourceIccid 当前SIM卡卡号
 @param devID 设备序列号
 @return 见：SwitchCardCallBack
 */
- (void)requestSwitchDestIccid:(NSString *)destIccid sourceIccid:(NSString *)sourceIccid deviceID:(NSString *)devID completed:(SwitchCardCallBack)completion;

@end

NS_ASSUME_NONNULL_END






