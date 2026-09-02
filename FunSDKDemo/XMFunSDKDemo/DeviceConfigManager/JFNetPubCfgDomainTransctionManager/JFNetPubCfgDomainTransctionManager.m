//
//  JFNetPubCfgDomainTransctionManager.m
//   iCSee
//
//  Created by Tony Stark on 2025/3/17.
//  Copyright © 2025 xiongmaitech. All rights reserved.
//

#import "JFNetPubCfgDomainTransctionManager.h"


@interface JFNetPubCfgDomainTransctionManager ()

@property (nonatomic,strong) NSMutableDictionary <NSString *,NetWorkNetPubCfgDomainManager *>*dicNetWorkNetPubCfgDomainManager;

@end
@implementation JFNetPubCfgDomainTransctionManager

/**
 @brief 通过序列号获取配置对象
 @param devID 设备序列号
 */
- (NetWorkNetPubCfgDomainManager *)netPubCfgDomainTransctionManagerWithDeviceID:(NSString *)devID {
    if (!devID) {
        return nil;
    }
    NSString *key = devID;
    NetWorkNetPubCfgDomainManager *manager = [self.dicNetWorkNetPubCfgDomainManager objectForKey:key];
    if (!manager) {
        manager = [[NetWorkNetPubCfgDomainManager alloc] init];
        manager.devID = devID;
        [self.dicNetWorkNetPubCfgDomainManager setObject:manager forKey:key];
    }
    
    return manager;
}

/**
 @brief 尝试同步DNS
 @param devID 设备序列号
 @return void
 */
- (void)requestSetDNSWithDevID:(NSString *)devID dns:(NSString *)dns {
    if (!devID || !dns) {
        return;
    }
    
    NetWorkNetPubCfgDomainManager *manager = [self netPubCfgDomainTransctionManagerWithDeviceID:devID];
    if (manager.requested) {
        [self continueSetDNSWithDevID:devID dns:dns];
    }else {
        WeakSelf(weakSelf);
        [manager requestNetWorkNetPubCfgDomainWithDevice:devID completed:^(int result) {
            if (result >= 0) {
                [weakSelf continueSetDNSWithDevID:devID dns:dns];
            }
        }];
    }
}

- (void)continueSetDNSWithDevID:(NSString *)devID dns:(NSString *)dns {
    NetWorkNetPubCfgDomainManager *manager = [self netPubCfgDomainTransctionManagerWithDeviceID:devID];
    [manager setNetPubDNS1:dns];
    [manager requestSaveNetWorkNetPubCfgDomainCompleted:^(int result) {
        if (result >= 0) {
            [[NSUserDefaults standardUserDefaults] setBool:YES forKey:[NSString stringWithFormat:@"%@%@",KEY_DEVICESETDNS,devID]];
        }
    }];
}

//MARK: - LazyLoad
- (NSMutableDictionary <NSString *,NetWorkNetPubCfgDomainManager *>*)dicNetWorkNetPubCfgDomainManager{
    if (!_dicNetWorkNetPubCfgDomainManager) {
        _dicNetWorkNetPubCfgDomainManager = [NSMutableDictionary dictionaryWithCapacity:0];
    }
    
    return _dicNetWorkNetPubCfgDomainManager;
}

@end
