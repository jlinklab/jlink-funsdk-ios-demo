#import "DevAovPowerModeParamManager.h"
#import <FunSDK/FunSDK.h>
#import "NSString+Utils.h"
#import "NSDictionary+Extension.h"

@interface DevAovPowerModeParamManager ()

@property (nonatomic, assign) int msgHandle;
@property (nonatomic, copy) NSString *devID;
@property (nonatomic, strong) NSMutableDictionary *dicCfg;

@end

@implementation DevAovPowerModeParamManager

- (instancetype)init {
    self = [super init];
    if (self) {
        self.msgHandle = FUN_RegWnd((__bridge LP_WND_OBJ)self);
    }
    return self;
}

- (void)dealloc {
    FUN_UnRegWnd(self.msgHandle);
    self.msgHandle = -1;
}

- (void)requestDevAovPowerModeParamWithDevice:(NSString *)devID completed:(GetDevAovPowerModeParamCallBack)completion {
    self.devID = devID;
    self.getDevAovPowerModeParamCallBack = completion;

    NSString *cfgName = @"Dev.AovPowerModeParam";
    NSDictionary *dic = @{@"Name":cfgName, @"SessionID":@"0x0000000001"};
    char *cfg = [NSString convertDictionaryToCharArrayUseMalloc:dic];
    if (!cfg) {
        [self sendGetDevAovPowerModeParamResult:-1];
        return;
    }
    FUN_DevCmdGeneral(self.msgHandle, self.devID.UTF8String, 1042, cfgName.UTF8String, -1, 15000, cfg, (int)strlen(cfg) + 1, -1, 1042);
    free(cfg);
}

- (void)requestSaveDevAovPowerModeParamCompleted:(SetDevAovPowerModeParamCallBack)completion {
    self.setDevAovPowerModeParamCallBack = completion;
    if (!self.dicCfg) {
        [self sendSetDevAovPowerModeParamResult:-1];
        return;
    }

    NSString *cfgName = @"Dev.AovPowerModeParam";
    NSDictionary *dic = @{@"Name":cfgName, @"SessionID":@"0x0000000001", cfgName:self.dicCfg};
    char *cfg = [NSString convertDictionaryToCharArrayUseMalloc:dic];
    if (!cfg) {
        [self sendSetDevAovPowerModeParamResult:-1];
        return;
    }
    FUN_DevCmdGeneral(self.msgHandle, self.devID.UTF8String, 1040, cfgName.UTF8String, -1, 15000, cfg, (int)strlen(cfg) + 1, -1, 1040);
    free(cfg);
}

- (BOOL)enable {
    return [[self.dicCfg objectForKey:@"Enable"] boolValue];
}

- (void)setEnable:(BOOL)enable {
    [self.dicCfg setObject:@(enable) forKey:@"Enable"];
}

- (int)batteryThreshold {
    return [[self.dicCfg objectForKey:@"BatteryThreshold"] intValue];
}

- (void)setBatteryThreshold:(int)batteryThreshold {
    [self.dicCfg setObject:@(batteryThreshold) forKey:@"BatteryThreshold"];
}

- (void)sendGetDevAovPowerModeParamResult:(int)result {
    if (self.getDevAovPowerModeParamCallBack) {
        self.getDevAovPowerModeParamCallBack(result);
    }
}

- (void)sendSetDevAovPowerModeParamResult:(int)result {
    if (self.setDevAovPowerModeParamCallBack) {
        self.setDevAovPowerModeParamCallBack(result);
    }
}

- (void)OnFunSDKResult:(NSNumber *)pParam {
    MsgContent *msg = (MsgContent *)[pParam integerValue];
    if (msg->id != EMSG_DEV_CMD_EN) {
        return;
    }

    if (msg->seq == 1042) {
        if (msg->param1 >= 0) {
            NSDictionary *jsonDic = [NSDictionary dictionaryFromData:msg->pObject];
            NSDictionary *dicInfo = [jsonDic objectForKey:@"Dev.AovPowerModeParam"];
            if ([dicInfo isKindOfClass:[NSDictionary class]]) {
                self.dicCfg = [dicInfo mutableCopy];
                [self sendGetDevAovPowerModeParamResult:msg->param1];
                return;
            }
        }
        [self sendGetDevAovPowerModeParamResult:-1];
    } else if (msg->seq == 1040) {
        [self sendSetDevAovPowerModeParamResult:msg->param1];
    }
}

@end
