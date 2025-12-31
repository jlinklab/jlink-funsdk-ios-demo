//
//  ChannelSystemFunctionManager.m
//
//
//  Created by Tony Stark on 2021/6/23.
//  Copyright © 2021 xiongmaitech. All rights reserved.
//

#import "ChannelSystemFunctionManager.h"
#import <FunSDK/FunSDK.h>



@interface ChannelSystemFunctionManager ()

@property (nonatomic,assign) int returnCount;
@property (nonatomic,assign) int ipcReturnCount;
//MARK: 最新的通道个数 通过通道能级返回时获取刷新
@property (nonatomic,assign) int lastChannels;
//MARK: 支持透传Key表
@property (nonatomic,strong) NSMutableDictionary *dicByPassKey;

@end
@implementation ChannelSystemFunctionManager

- (instancetype)init{
    self = [super init];
    if (self) {
        self.lastChannels = 4;
    }
    
    return self;
}

- (void)requestChannelFunction:(NSString *)devID functionName:(NSString *)name completion:(ChannelSystemFunctionManagerSingleCallBack)completed{
    self.singleCallBack = completed;
    self.devID = devID;
    self.ifRequesting = YES;
    self.ifRequestAll = YES;
    
    NSString *reqName = [@"ChannelSystemFunction" stringByAppendingFormat:@"@%@",name];
    self.lastFunctionName = reqName;
    FUN_DevCmdGeneral(self.msgHandle, [self.devID UTF8String], 1362, reqName.UTF8String, 4096, 20000, NULL, 0, -1, -1);
}

//MARK: 请求所有能力集
- (void)requestAllChannelFunction:(NSString *)devID completion:(ChannelSystemFunctionManagerAllCallBack)completed{
    self.allCallBack = completed;
    self.devID = devID;
    self.ifRequesting = YES;
    self.ifRequestAll = YES;
    
    NSLog(@"cycy = requestAllChannelFunction1");
    FUN_DevCmdGeneral(self.msgHandle, [self.devID UTF8String], 1362, "ChannelSystemFunction", 4096, 20000, NULL, 0, -1, 100);
}



//MARK: 请求通道能力集
- (void)requestChannelFunction:(NSString *)devID completion:(ChannelSystemFunctionManagerAllCallBack)completed{
    self.devID = devID;
    self.allCallBack = completed;
    
    FUN_DevCmdGeneral(self.msgHandle, [self.devID UTF8String], 1362, "ChannelSystemFunction", 4096, 20000, NULL, 0, -1, 100);
}

//MARK: 请求透传能力集
- (void)requestByPassFunction:(NSString *)devID channel:(int)channel completion:(ChannelSystemFunctionManagerAllCallBack)completed{
    self.devID = devID;
    self.allCallBack = completed;
    
    int state = [[self.arrayByPassRequestState objectAtIndex:channel] intValue];
    if (state == 1) {
        return;
    }else if (state == 2 && self.callBackAllTime) {
        if (self.allCallBack) {
            self.allCallBack(1,channel);
        }
        return;
    }else{
        [self.arrayByPassRequestState replaceObjectAtIndex:channel withObject:[NSNumber numberWithInt:1]];
    }
    
    int seq = 200 + channel;
    NSString *cfgName = [NSString stringWithFormat:@"bypass@SystemFunction.[%i]",channel];
    FUN_DevCmdGeneral(self.msgHandle, [self.devID UTF8String], 1362, cfgName.UTF8String, 4096, 20000, NULL, 0, -1, seq);
}


//MARK: 取出设备某个通道的某个能力
- (BOOL)checkSupportAbility:(NSString *)abilityName channel:(int)channel{

    if ([self.dicByPassKey objectForKey:abilityName]) {
        //通过透传能力集判断
        NSDictionary *dicChannel = [self.arrayFunctionByPass objectAtIndex:channel];
        if (dicChannel && [dicChannel isKindOfClass:[NSDictionary class]]) {
            NSArray *arrayKeys = dicChannel.allKeys;
            for (int i = 0; i < arrayKeys.count; i++) {
                NSString *key = [arrayKeys objectAtIndex:i];
                NSDictionary *dicFunction = [dicChannel objectForKey:key];
                NSNumber *number = [dicFunction objectForKey:abilityName];
                if (number) {
                    if ([number boolValue]) {
                        return YES;
                    }else{
                        break;
                    }
                }
            }
        }
        
        return NO;
    }
    
    //先判断透传能力集
    NSDictionary *dicChannel = [self.arrayFunctionByPass objectAtIndex:channel];
    if (dicChannel && [dicChannel isKindOfClass:[NSDictionary class]]) {
        NSArray *arrayKeys = dicChannel.allKeys;
        for (int i = 0; i < arrayKeys.count; i++) {
            NSString *key = [arrayKeys objectAtIndex:i];
            NSDictionary *dicFunction = [dicChannel objectForKey:key];
            NSNumber *number = [dicFunction objectForKey:abilityName];
            if (number) {
                if ([number boolValue]) {
                    return YES;
                }else{
                    break;
                }
            }
        }
    }
    
    if (self.dicChannelFunctionAbility) {
        NSArray *abilityArray = [self.dicChannelFunctionAbility objectForKey:abilityName];
        if (abilityArray && [abilityArray isKindOfClass:[NSArray class]]) {
            NSNumber *number = [abilityArray objectAtIndex:channel];
            if (number) {
                int num = [number intValue];
                if (num > 0) {
                    return YES;
                }
            }
        }
    }
    
    return NO;
}

//MARK: 兼容支持透传的设备获取能力集时可能有不只一个字段
- (BOOL)checkSupportAbilityArray:(NSArray *)arrayName channel:(int)channel{
    for (int i = 0;i < arrayName.count;i++){
        NSString * abilityName = [arrayName objectAtIndex:i];
        if (abilityName && [abilityName isKindOfClass:[NSString class]]){
            if ([self checkSupportAbility:abilityName channel:channel]){
                return YES;
            }
        }
    }
    
    return NO;
}

- (void)sendCallBackResult:(int)result channel:(int)channel{
    self.ifRequesting = NO;
    self.ifRequested = YES;
    if (self.allCallBack) {
        self.allCallBack(result,channel);
    }
}

//MARK: - OnFunSDKResult
- (void)baseOnFunSDKResult:(MsgContent *)msg{
    switch (msg->id) {
        case EMSG_DEV_CMD_EN:
        {
            if (self.ifRequestAll) {
                if (msg->seq >= 200) {
                    self.returnCount++;
                    NSLog(@"cycy = requestAllChannelFunction2 %i",msg->seq);
                }
                
                if (msg->param1 < 0) {
                    if (msg->seq >= 200 && self.returnCount >= self.lastChannels) {
                        if (!self.needGetIPCCfg || self.ipcReturnCount >= self.lastChannels) {
                            [self sendCallBackResult:1 channel:msg->seq - 200];
                            return;
                        }
                    }
                    
                    if (msg->seq == 100) {
                        [self sendCallBackResult:msg->param1 channel:-1];
                        return;
                    }
                    
                    if (self.singleCallBack) {
                        self.singleCallBack(msg->param1, nil, self.lastFunctionName);
                    }
                    return;
                }
                
                if (msg->pObject == NULL) {
                    if (msg->seq >= 200 && self.returnCount >= self.lastChannels) {
                        if (!self.needGetIPCCfg || self.ipcReturnCount >= self.lastChannels) {
                            [self sendCallBackResult:1 channel:msg->seq - 200];
                            return;
                        }
                    }
                    
                    if (msg->seq == 100) {
                        [self sendCallBackResult:-1 channel:-1];
                        return;
                    }
                    if (self.singleCallBack) {
                        self.singleCallBack(-1, nil, self.lastFunctionName);
                    }
                    return;
                }
                
                NSData *data = [[[NSString alloc]initWithUTF8String:msg->pObject] dataUsingEncoding:NSUTF8StringEncoding];
                if (data == nil) {
                    if (msg->seq >= 200 && self.returnCount >= self.lastChannels) {
                        if (!self.needGetIPCCfg || self.ipcReturnCount >= self.lastChannels) {
                            [self sendCallBackResult:1 channel:msg->seq - 200];
                            return;
                        }
                    }
                    
                    if (msg->seq == 100) {
                        [self sendCallBackResult:-1 channel:-1];
                        return;
                    }
                    if (self.singleCallBack) {
                        self.singleCallBack(-1, nil, self.lastFunctionName);
                    }
                    return;
                }
                
                NSError *error;
                NSMutableDictionary *infoDic = (NSMutableDictionary*)[NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableLeaves error:&error];
                if (infoDic == nil) {
                    if (msg->seq >= 200 && self.returnCount >= self.lastChannels) {
                        if (!self.needGetIPCCfg || self.ipcReturnCount >= self.lastChannels) {
                            [self sendCallBackResult:1 channel:msg->seq - 200];
                            return;
                        }
                    }
                    
                    if (msg->seq == 100) {
                        [self sendCallBackResult:-1 channel:-1];
                        return;
                    }
                    if (self.singleCallBack) {
                        self.singleCallBack(-1, nil, self.lastFunctionName);
                    }
                    return;
                }
                
                if (msg->seq == 100) {
                    self.dicChannelFunctionAbility = [[infoDic objectForKey:@"ChannelSystemFunction"] mutableCopy];
                    //获取通道数量
                    NSArray *keys = self.dicChannelFunctionAbility.allKeys;
                    NSArray *abilitys = [self.dicChannelFunctionAbility objectForKey:[keys objectAtIndex:0]];
                    if (abilitys.count > 4) {
                        self.lastChannels = (int)abilitys.count;
                    }
                    
                }else if (msg->seq >= 200){
                    NSString *cfgName = OCSTR(msg->szStr);
                    int index = msg->seq - 200;
                    NSDictionary *dicFunction = [infoDic objectForKey:cfgName];
                    if (dicFunction) {
                        if (index == 1) {
                            NSLog(@"");
                        }
                        [self.arrayFunctionByPass replaceObjectAtIndex:index withObject:dicFunction];
                    }
                    
                    if (self.returnCount >= self.lastChannels) {
                        if (!self.needGetIPCCfg || self.ipcReturnCount >= self.lastChannels) {
                            [self sendCallBackResult:1 channel:msg->seq - 200];
                            return;
                        }
                    }
                }else{
                    if (self.singleCallBack) {
                        self.singleCallBack(1, infoDic, self.lastFunctionName);
                    }
                }
            }else{
                if (msg->param1 < 0) {
                    if (msg->seq >= 200) {
                        [self.arrayByPassRequestState replaceObjectAtIndex:msg->param1 - 200 withObject:[NSNumber numberWithInt:0]];
                    }
                    if (self.allCallBack) {
                        self.allCallBack(msg->param1,msg->param1 - 200);
                    }
                }else{
                    if (msg->pObject == NULL) {
                        if (msg->seq >= 200) {
                            [self.arrayByPassRequestState replaceObjectAtIndex:msg->param1 - 200 withObject:[NSNumber numberWithInt:0]];
                        }
                        if (self.allCallBack) {
                            self.allCallBack(msg->param1,msg->param1 - 200);
                        }
                        return;
                    }
                    NSData *data = [[[NSString alloc]initWithUTF8String:msg->pObject] dataUsingEncoding:NSUTF8StringEncoding];
                    if (data == nil) {
                        if (msg->seq >= 200) {
                            [self.arrayByPassRequestState replaceObjectAtIndex:msg->param1 - 200 withObject:[NSNumber numberWithInt:0]];
                        }
                        if (self.allCallBack) {
                            self.allCallBack(msg->param1,msg->param1 - 200);
                        }
                        return;
                    }
                    NSError *error;
                    NSMutableDictionary *infoDic = (NSMutableDictionary*)[NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableLeaves error:&error];
                    if (infoDic == nil) {
                        if (msg->seq >= 200) {
                            [self.arrayByPassRequestState replaceObjectAtIndex:msg->param1 - 200 withObject:[NSNumber numberWithInt:0]];
                        }
                        if (self.allCallBack) {
                            self.allCallBack(msg->param1,msg->param1 - 200);
                        }
                        return;
                    }
                    
                    if (msg->seq == 100) {
                        self.dicChannelFunctionAbility = [[infoDic  objectForKey:@"ChannelSystemFunction"] mutableCopy];
                        if (self.allCallBack) {
                            self.allCallBack(msg->param1,-1);
                        }
                    }else{
                        NSString *cfgName = OCSTR(msg->szStr);
                        int index = msg->seq - 200;
                        NSDictionary *dicFunction = [infoDic objectForKey:cfgName];

                        if (dicFunction) {
                            [self.arrayFunctionByPass replaceObjectAtIndex:index withObject:dicFunction];
                            
                            [self.arrayByPassRequestState replaceObjectAtIndex:msg->param1 - 200 withObject:[NSNumber numberWithInt:2]];
                        }
                        
                        if (self.allCallBack) {
                            self.allCallBack(msg->param1,index);
                        }
                    }
                }
            }
        }
            break;
        default:
            break;
    }
}

- (NSMutableArray *)arrayFunctionByPass{
    if (!_arrayFunctionByPass) {
        _arrayFunctionByPass = [NSMutableArray arrayWithCapacity:0];
        for (int i = 0; i < 100; i++) {
            [_arrayFunctionByPass addObject:@{}];
        }
    }
    
    return _arrayFunctionByPass;
}


- (NSMutableArray *)arrayByPassRequestState{
    if (!_arrayByPassRequestState) {
        _arrayByPassRequestState = [NSMutableArray arrayWithCapacity:0];
        for (int i = 0; i < 100; i++) {
            [_arrayByPassRequestState addObject:[NSNumber numberWithInt:0]];
        }
    }
    
    return _arrayByPassRequestState;
}

- (NSMutableArray *)arrayIPCParametersRequestState{
    if (!_arrayIPCParametersRequestState) {
        _arrayIPCParametersRequestState = [NSMutableArray arrayWithCapacity:0];
        for (int i = 0; i < 100; i++) {
            [_arrayIPCParametersRequestState addObject:[NSNumber numberWithInt:0]];
        }
    }
    
    return _arrayIPCParametersRequestState;
}

- (NSMutableDictionary *)dicByPassKey{
    if (!_dicByPassKey) {
        _dicByPassKey = [NSMutableDictionary dictionaryWithCapacity:0];
        [_dicByPassKey setObject:@1 forKey:kSupportPTZDirectionHorizontalControl];
        [_dicByPassKey setObject:@1 forKey:kSupportPTZDirectionVerticalControl];
        [_dicByPassKey setObject:@1 forKey:kSupportScaleTwoLens];
    }
    
    return _dicByPassKey;
}

@end

