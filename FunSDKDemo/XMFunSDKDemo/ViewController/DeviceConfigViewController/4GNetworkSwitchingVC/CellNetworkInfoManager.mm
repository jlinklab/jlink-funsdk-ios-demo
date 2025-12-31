//
//  CellNetworkInfoManager.m
//  iCSee
//
//  Created by liuzhangyong on 2025/12/11.
//  Copyright © 2023 xiongmaitech. All rights reserved.
//

#import "CellNetworkInfoManager.h"
#import <FunSDK/FunSDK.h>
#import "NSString+Utils.h"
#import "NSDictionary+Extension.h"

@interface CellNetworkInfoManager ()

@property (nonatomic,assign) int msgHandle;
@property (nonatomic,copy) NSString *devID;
@property (nonatomic,strong) NSMutableDictionary *dicCfg;

@end
@implementation CellNetworkInfoManager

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

/**
 * @brief 获取【4GInfo】配置
 * @param devID 设备ID
 * @param timeOut 超时时间 默认传-1
 * @param completion Get4GInfoCallBack
 * @return void
 */
- (void)request4GInfoWithDevice:(NSString *)devID timeOut:(int)timeOut completed:(Get4GInfoCallBack)completion {
    self.devID = devID;
    self.get4GInfoCallBack = completion;
    
    if (timeOut <= 0) {
        timeOut = 15000;
    }
    NSString *cfgName = @"4GInfo";
    NSDictionary *dic = @{@"Name":cfgName,@"SessionID":@"0x0000000001"};
    char *cfg = [NSString convertDictionaryToCharArrayUseMalloc:dic];
    if (!cfg) {
        return;
    }
    FUN_DevCmdGeneral(self.msgHandle, self.devID.UTF8String, 1020, cfgName.UTF8String, -1, timeOut, cfg, (int)strlen(cfg) + 1, -1, 1020);
    // 必须手动释放
    free(cfg);
}

//MARK: 获取和设置【SignalLevel】配置项
- (int)signalLevel{
    if (self.dicCfg) {
        int signalLevel = [[self.dicCfg objectForKey:@"SignalLevel"] intValue];
        return signalLevel;
    }

    return 0;
}

- (void)setSignalLevel:(int)signalLevel{
    if (self.dicCfg) {
        [self.dicCfg setObject:[NSNumber numberWithInt:signalLevel] forKey:@"SignalLevel"];
    }
}

//MARK: 获取和设置【IMEI】配置项
- (NSString *)iMEI{
    if (self.dicCfg) {
        NSString * iMEI = [self.dicCfg objectForKey:@"IMEI"];
        return iMEI;
    }

    return @"";
}

- (void)setIMEI:(NSString *)iMEI{
    if (self.dicCfg) {
        [self.dicCfg setObject:iMEI forKey:@"IMEI"];
    }
}

//MARK: 获取和设置【DualSimInfo】配置项
- (NSDictionary *)dualSimInfo{
    if (self.dicCfg) {
        NSDictionary * dualSimInfo = [self.dicCfg objectForKey:@"DualSimInfo"];
        return dualSimInfo;
    }

    return @{};
}

- (void)setDualSimInfo:(NSDictionary *)dualSimInfo{
    if (self.dicCfg) {
        [self.dicCfg setObject:dualSimInfo forKey:@"DualSimInfo"];
    }
}

/**
 获取当前选中卡槽序号
 */
- (int)selectedCardSlotIndex {
    if (self.dicCfg) {
        NSDictionary * dualSimInfo = [self.dicCfg objectForKey:@"DualSimInfo"];
        int index = [[dualSimInfo objectForKey:@"PreferredSimSlot"] intValue];
        
        return index;
    }
    
    return 0;
}

/**
 获取卡槽ICCID信息列表
 */
- (NSArray *)listOfICCID {
    if (self.dicCfg) {
        NSDictionary * dualSimInfo = [self.dicCfg objectForKey:@"DualSimInfo"];
        NSArray *arrayICCIDS = [dualSimInfo objectForKey:@"SimInfo"];
        
        return arrayICCIDS;
    }
    
    return @[];
}

/**
 @brief 切换SIM卡
 @param destIccid 需要切换的目标SIM卡卡号
 @param sourceIccid 当前SIM卡卡号
 @param devID 设备序列号
 @return 见：SwitchCardCallBack
 */
- (void)requestSwitchDestIccid:(NSString *)destIccid sourceIccid:(NSString *)sourceIccid deviceID:(NSString *)devID completed:(SwitchCardCallBack)completion {
    self.devID = devID;
    self.switchCardCallBack = completion;
    
    NSString *cfgName = @"OPSwitchSim";
    NSDictionary *dic = @{@"Name":cfgName,@"SessionID":@"0x0000000001",cfgName:@{@"DestIccid":destIccid,@"SrcIccid":sourceIccid}};
    char *cfg = [NSString convertDictionaryToCharArrayUseMalloc:dic];
    if (!cfg) {
        return;
    }
    FUN_DevCmdGeneral(self.msgHandle, self.devID.UTF8String, 1450, cfgName.UTF8String, -1, 15000, cfg, (int)strlen(cfg) + 1, -1, 1450);
    // 必须手动释放
    free(cfg);
}

- (void)sendGet4GInfoResult:(int)result{
    if (self.get4GInfoCallBack) {
        self.get4GInfoCallBack(result);
    }
}

- (void)sendSet4GInfoResult:(int)result{
    if (self.set4GInfoCallBack) {
        self.set4GInfoCallBack(result);
    }
}

//MARK: FunSDK CallBack
- (void)OnFunSDKResult:(NSNumber *) pParam{
    NSInteger nAddr = [pParam integerValue];
    MsgContent *msg = (MsgContent *)nAddr;
    
//    // 检测错误是否需要基类直接处理
//    if ([JFSDKErrorTransactionManager shouldHandleErrorInBase:msg->param1]) {
//        [[JFLogManager sharedInstance] logHead:@"JFSDKErrorHandleInBase" content:[NSString stringWithFormat:@"[%@] [%@] error=%i",[VCManager getCurrentVCShortName],OCSTR(object_getClassName(self.class)),msg->param1]];
//        return;
//    }
    
    switch (msg->id) {
        case EMSG_DEV_CMD_EN:
        {
            if (msg->seq == 1020) {
                if (msg->param1 >= 0) {
                    NSDictionary *jsonDic = [NSDictionary dictionaryFromData:msg->pObject];
                    if (jsonDic && [jsonDic isKindOfClass:[NSDictionary class]]) {
                        NSDictionary *dicInfo = [jsonDic objectForKey:@"4GInfo"];
                        if (dicInfo && [dicInfo isKindOfClass:[NSDictionary class]]) {
                            self.dicCfg = [dicInfo mutableCopy];
                            [self sendGet4GInfoResult:msg->param1];
                            return;
                        }
                    }
                }
                
                [self sendGet4GInfoResult:msg->param1 < 0 ? msg->param1 : -1];
            }else if (msg->seq == 1450) {
                if (self.switchCardCallBack) {
                    self.switchCardCallBack(msg->param1);
                }
            }
        }
            break;
        default:
            break;
    }
}

@end







