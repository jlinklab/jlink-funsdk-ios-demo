//
//  MultiChnSplitWindowsManager.m
//  iCSee
//
//  Created by Megatron on 2023/11/14
//  Copyright © 2023 xiongmaitech. All rights reserved.
//

#import "MultiChnSplitWindowsManager.h"
#import <FunSDK/FunSDK.h>
#import "NSString+Utils.h"
#import "NSDictionary+Extension.h"

@interface MultiChnSplitWindowsManager ()

@property (nonatomic,assign) int msgHandle;
@property (nonatomic,copy) NSString *devID;

@end
@implementation MultiChnSplitWindowsManager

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

//MARK: 获取【MultiChnSplitWindows】配置
- (void)requestMultiChnSplitWindowsWithDevice:(NSString *)devID completed:(GetMultiChnSplitWindowsCallBack)completion{
    self.devID = devID;
    self.getMultiChnSplitWindowsCallBack = completion;
    self.requesting = YES;

    NSString *cfgName = @"MultiChnSplitWindows";
    NSDictionary *dic = @{@"Name":cfgName,@"SessionID":@"0x0000000001"};
    const char *cfg = [[NSString convertToJSONData:dic] UTF8String];
    FUN_DevCmdGeneral(self.msgHandle, self.devID.UTF8String, 1360, cfgName.UTF8String, -1, 15000, (char *)cfg, (int)strlen(cfg) + 1, -1, 1360);
}

//MARK: 获取和设置【Portrait】配置项
- (NSArray *)portrait{
    if (self.dicCfg) {
        NSArray * portrait = [self.dicCfg objectForKey:@"Portrait"];
        return portrait;
    }

    return nil;
}

//MARK: 获取和设置【Full】配置项
- (NSArray *)full{
    if (self.dicCfg) {
        NSArray * full = [self.dicCfg objectForKey:@"Full"];
        return full;
    }

    return nil;
}

- (void)sendGetMultiChnSplitWindowsResult:(int)result{
    self.requesting = NO;
    if (self.getMultiChnSplitWindowsCallBack) {
        self.getMultiChnSplitWindowsCallBack(result);
    }
}

- (void)sendSetMultiChnSplitWindowsResult:(int)result{
    self.requesting = NO;
    if (self.setMultiChnSplitWindowsCallBack) {
        self.setMultiChnSplitWindowsCallBack(result);
    }
}

//MARK: FunSDK CallBack
- (void)OnFunSDKResult:(NSNumber *) pParam{
    NSInteger nAddr = [pParam integerValue];
    MsgContent *msg = (MsgContent *)nAddr;
    switch (msg->id) {
        case EMSG_DEV_CMD_EN:
        {
            if (msg->seq == 1360) {
                if (msg->param1 >= 0) {
                    NSDictionary *jsonDic = [NSDictionary dictionaryFromData:msg->pObject];
                    NSLog(@"%s",msg->pObject);
                    NSLog(@"%@",[NSString stringWithUTF8String:msg->pObject]);
                    
                    if (jsonDic && [jsonDic isKindOfClass:[NSDictionary class]]) {
                        NSDictionary *dicInfo = [jsonDic objectForKey:@"MultiChnSplitWindows"];
                        if (dicInfo && [dicInfo isKindOfClass:[NSDictionary class]]) {
                            self.dicCfg = [dicInfo mutableCopy];
                            [self sendGetMultiChnSplitWindowsResult:msg->param1];
                            self.successfullyRequested = YES;
                            return;
                        }
                    }
                }

                [self sendGetMultiChnSplitWindowsResult:-1];
            }else if (msg->seq == 1040){
                [self sendSetMultiChnSplitWindowsResult:msg->param1];
            }
        }
            break;
        default:
            break;
    }
}

@end







