//
//  NetWorkNetPubCfgDomainManager.h
//  iCSee
//
//  Created by tonystark on 2025/03/17
//  Copyright © 2023 xiongmaitech. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef void(^GetNetWorkNetPubCfgDomainCallBack)(int result);
typedef void(^SetNetWorkNetPubCfgDomainCallBack)(int result);

NS_ASSUME_NONNULL_BEGIN

/*
  【NetWorkNetPubCfgDomain】配置管理器
  */
@interface NetWorkNetPubCfgDomainManager : NSObject

/** 设备序列号*/
@property (nonatomic,copy) NSString *devID;
/// 是否请求成功过
@property (nonatomic, assign) BOOL requested;

@property (nonatomic,copy) GetNetWorkNetPubCfgDomainCallBack getNetWorkNetPubCfgDomainCallBack;
@property (nonatomic,copy) SetNetWorkNetPubCfgDomainCallBack setNetWorkNetPubCfgDomainCallBack;

/**
 * @brief 获取【NetWorkNetPubCfgDomain】配置
 * @param devID 设备ID
 * @param completion GetNetWorkNetPubCfgDomainCallBack
 * @return void
 */
- (void)requestNetWorkNetPubCfgDomainWithDevice:(NSString *)devID completed:(GetNetWorkNetPubCfgDomainCallBack)completion;

/**
 * @brief 保存【NetWorkNetPubCfgDomain】配置
 * @param completion SetNetWorkNetPubCfgDomainCallBack
 * @return void
 */
- (void)requestSaveNetWorkNetPubCfgDomainCompleted:(SetNetWorkNetPubCfgDomainCallBack)completion;

/*
  获取和设置【NetPub-DNS1】配置项
  */
- (NSString *)netPubDNS1;
- (void)setNetPubDNS1:(NSString *)netPubDNS1;

@end

NS_ASSUME_NONNULL_END






