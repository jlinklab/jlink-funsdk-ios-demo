//
//  JFNetPubCfgDomainTransctionManager.h
//   iCSee
//
//  Created by Tony Stark on 2025/3/17.
//  Copyright © 2025 xiongmaitech. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "NetWorkNetPubCfgDomainManager.h"

NS_ASSUME_NONNULL_BEGIN

@interface JFNetPubCfgDomainTransctionManager : NSObject

/**
 @brief 通过序列号获取配置对象
 @param devID 设备序列号
 */
- (NetWorkNetPubCfgDomainManager *)netPubCfgDomainTransctionManagerWithDeviceID:(NSString *)devID;

/**
 @brief 尝试同步DNS
 @param devID 设备序列号
 @return void
 */
- (void)requestSetDNSWithDevID:(NSString *)devID dns:(NSString *)dns;

@end

NS_ASSUME_NONNULL_END
