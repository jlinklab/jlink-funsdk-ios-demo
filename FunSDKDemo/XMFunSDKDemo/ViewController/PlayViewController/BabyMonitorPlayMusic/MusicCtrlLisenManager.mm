//
//  MusicCtrlLisenManager.m
//   iCSee
//
//  Created by kevin on 2024/9/26.
//  Copyright © 2024 xiongmaitech. All rights reserved.
//

#import "MusicCtrlLisenManager.h"
#import <FunSDK/FunSDK.h>
//#import "AccountModel.h"
#import "ChannelObject.h"

@implementation MusicCtrlLisenManager
-(instancetype)init{
    self = [super init];
    if (self) {
        self.msgHandle = FUN_RegWnd((__bridge void*)self);
    }
    
    return self;
}

-(void)dealloc{
    FUN_UnRegWnd(self.msgHandle);
    self.msgHandle = -1;
}

 
-(void)getDeviceMusicCtrlWithDevID:(NSString *)devID {
    NSDictionary *dic = @{@"Name":@"OPTUpData",@"OPTUpData":@{@"UpLoadDataType":[NSNumber numberWithInt:8],@"SpecificType":@"MusicPlay"},@"SessionID":@"0x14"};
    NSError *error;
    NSData *data = [NSJSONSerialization dataWithJSONObject:dic options:NSJSONWritingPrettyPrinted error:&error];
    NSString *strValues = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    
    FUN_DevGeneralStartUploadData(self.msgHandle, [devID UTF8String], [strValues UTF8String], 0, 8, 0);
}

-(void)StopUploadDeviceMusicCtrlState:(NSString *)devID {
    NSDictionary *dic = @{@"Name":@"OPTUpData",@"OPTUpData":@{@"UpLoadDataType":[NSNumber numberWithInt:8],@"SpecificType":@"MusicPlay"},@"SessionID":@"0x14"};
    NSError *error;
    NSData *data = [NSJSONSerialization dataWithJSONObject:dic options:NSJSONWritingPrettyPrinted error:&error];
    NSString *strValues = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    
    if (devID.length > 0) {
        FUN_DevGeneralStopUploadData(self.msgHandle, [devID UTF8String], [strValues UTF8String], 0, 8, 0);
    }
}

-(void)lisenceGetDeviceMusicCtrlWithDevIDResult:(DevMusicCtrlResult)completion {
    self.devMusicCtrlResult = completion;
}

//MARK: - OnFunSDKResult
- (void)baseOnFunSDKResult:(MsgContent *)msg{
    switch (msg->id) {
        case EMSG_DEV_START_UPLOAD_DATA:{
            
            if (msg->param1 < 0) {
                if (msg->seq < 3) {
                    //如果失败 再尝试3次去开启主动上报
                    NSString *devMac = nil;
                    if (msg->pObject != NULL) {
                        devMac = OCSTR(msg->pObject);
                    }
                    if (devMac && [devMac isKindOfClass:[NSString class]]) {
                        int seq = msg->seq + 1;
                        NSDictionary *dic = @{@"Name":@"OPTUpData",@"OPTUpData":@{@"UpLoadDataType":[NSNumber numberWithInt:8],@"SpecificType":@"MusicPlay"},@"SessionID":@"0x14"};
                        NSError *error;
                        NSData *data = [NSJSONSerialization dataWithJSONObject:dic options:NSJSONWritingPrettyPrinted error:&error];
                        NSString *strValues = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
                        
                        FUN_DevGeneralStartUploadData(self.msgHandle, [devMac UTF8String], [strValues UTF8String], 0, 8, seq);
                    }
                }else{
                    
                }
            }else {
                
            }
        }
            break;
            
        case EMSG_DEV_ON_UPLOAD_DATA:{
            if (msg->param1 <0) {}
            else {
                NSData *data = [[[NSString alloc]initWithUTF8String:msg->pObject] dataUsingEncoding:NSUTF8StringEncoding];
                
                if (data) {
//                    ExtData =     {
//                        "index" : 1
//                        "MusicName" : ”music1“
//                        "MusicLength" : 240
//                    };
//                    Ret = 100;
//                    SessionID = 0x000000db;
//                    dateType = TemperatureInfo;
                    NSError *error;
                    NSDictionary *dataDic = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableContainers error:&error];
                    NSMutableDictionary *resultDic = [[NSMutableDictionary alloc] initWithCapacity:0];
                    if ([[dataDic allKeys] containsObject:@"ExtData"]) {
                        resultDic = [[dataDic objectForKey:@"ExtData"] mutableCopy];
                        if (self.devMusicCtrlResult) {
                            self.devMusicCtrlResult([resultDic mutableCopy]);
                        }
                    }
                }
            }
        }
            break;
            
        case EMSG_DEV_STOP_UPLOAD_DATA:{
            NSLog(@"结束上报");
        }
            break;
        default:
            break;
    }
}
@end
