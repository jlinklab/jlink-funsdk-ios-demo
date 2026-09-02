//
//  NetWorkNetPubCfgDomainManager.m
//  iCSee
//
//  Created by tonystark on 2025/03/17
//  Copyright © 2023 xiongmaitech. All rights reserved.
//

#import "NetWorkNetPubCfgDomainManager.h"
#import <FunSDK/FunSDK.h>
#import "NSString+Utils.h"
#import "NSDictionary+Extension.h"

@interface NetWorkNetPubCfgDomainManager ()

@property (nonatomic,assign) int msgHandle;
@property (nonatomic,strong) NSMutableDictionary *dicCfg;

@end
@implementation NetWorkNetPubCfgDomainManager

- (instancetype)init{
    self = [super init];
    if (self) {
        self.msgHandle = FUN_RegWnd((__bridge LP_WND_OBJ)self);
    }

    return self;
}

- (void)dealloc{
    FUN_UnRegWnd(self.msgHandle);
    self.msgHandle = -1;
}

//MARK: 获取【NetWorkNetPubCfgDomain】配置
- (void)requestNetWorkNetPubCfgDomainWithDevice:(NSString *)devID completed:(GetNetWorkNetPubCfgDomainCallBack)completion{
    self.devID = devID;
    self.getNetWorkNetPubCfgDomainCallBack = completion;

    NSString *cfgName = @"NetWork.NetPubCfgDomain";
    NSDictionary *dic = @{@"Name":cfgName,@"SessionID":@"0x0000000001"};
    char *cfg = [NSString convertDictionaryToCharArrayUseMalloc:dic];
    if (!cfg) {

        return;
    }
    FUN_DevCmdGeneral(self.msgHandle, self.devID.UTF8String, 1042, cfgName.UTF8String, -1, 15000, cfg, (int)strlen(cfg) + 1, -1, 1042);
    // 必须手动释放
    free(cfg);
}

//MARK: 保存【NetWorkNetPubCfgDomain】配置
- (void)requestSaveNetWorkNetPubCfgDomainCompleted:(GetNetWorkNetPubCfgDomainCallBack)completion{
    self.setNetWorkNetPubCfgDomainCallBack = completion;

    if (!self.dicCfg) {
        [self sendSetNetWorkNetPubCfgDomainResult:-1];
        return;
    }

    NSString *cfgName = @"NetWork.NetPubCfgDomain";
    NSDictionary *dic = @{@"Name":cfgName,@"SessionID":@"0x0000000001",cfgName:self.dicCfg};
    char *cfg = [NSString convertDictionaryToCharArrayUseMalloc:dic];
    if (!cfg) {
        return;
    }
    FUN_DevCmdGeneral(self.msgHandle, self.devID.UTF8String, 1040, cfgName.UTF8String, -1, 15000, cfg, (int)strlen(cfg) + 1, -1, 1040);
    // 必须手动释放
    free(cfg);
}

//MARK: 获取和设置【NetPub-DNS1】配置项
- (NSString *)netPubDNS1{
    if (self.dicCfg) {
        NSString * netPubDNS1 = [self.dicCfg objectForKey:@"NetPub-DNS1"];
        return netPubDNS1;
    }

    return @"";
}

- (void)setNetPubDNS1:(NSString *)netPubDNS1{
    if (self.dicCfg) {
        [self.dicCfg setObject:netPubDNS1 forKey:@"NetPub-DNS1"];
    }
}

- (void)sendGetNetWorkNetPubCfgDomainResult:(int)result{
    if (self.getNetWorkNetPubCfgDomainCallBack) {
        self.getNetWorkNetPubCfgDomainCallBack(result);
    }
}

- (void)sendSetNetWorkNetPubCfgDomainResult:(int)result{
    if (self.setNetWorkNetPubCfgDomainCallBack) {
        self.setNetWorkNetPubCfgDomainCallBack(result);
    }
}

//MARK: FunSDK CallBack
- (void)OnFunSDKResult:(NSNumber *) pParam{
    NSInteger nAddr = [pParam integerValue];
    MsgContent *msg = (MsgContent *)nAddr;
    switch (msg->id) {
        case EMSG_DEV_CMD_EN:
        {
            if (msg->seq == 1042) {
                if (msg->param1 >= 0) {
                    NSDictionary *jsonDic = [NSDictionary dictionaryFromData:msg->pObject];
                    if (jsonDic && [jsonDic isKindOfClass:[NSDictionary class]]) {
                        NSDictionary *dicInfo = [jsonDic objectForKey:@"NetWork.NetPubCfgDomain"];
                        if (dicInfo && [dicInfo isKindOfClass:[NSDictionary class]]) {
                            self.requested = YES;
                            self.dicCfg = [dicInfo mutableCopy];
                            [self sendGetNetWorkNetPubCfgDomainResult:msg->param1];
                            return;
                        }
                    }
                }

                [self sendGetNetWorkNetPubCfgDomainResult:-1];
            }else if (msg->seq == 1040){
                [self sendSetNetWorkNetPubCfgDomainResult:msg->param1];
            }
        }
            break;
        default:
            break;
    }
}

@end







