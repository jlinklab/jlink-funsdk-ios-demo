//
//  SystemInfoConfig.m
//  FunSDKDemo
//
//  Created by XM on 2018/5/7.
//  Copyright © 2018年 XM. All rights reserved.
//

#import "SystemInfoConfig.h"
#import <FunSDK/FunSDK.h>
#import "SystemInfo.h"

@interface SystemInfoConfig ()
{
    SystemInfo sysInfo;
}
@end

@implementation SystemInfoConfig

#pragma mark - 1、获取设备systeminfo
- (void)getSystemInfo{
    ChannelObject *channel = [[DeviceControl getInstance] getSelectChannel];
    CfgParam* paramSysInfo = [[CfgParam alloc] initWithName:@"SystemInfo" andDevId:channel.deviceMac andChannel:-1 andConfig:&sysInfo andOnce:YES andSaveLocal:NO];
    [self AddConfig:paramSysInfo];
    [self GetConfig];
}

- (void)getSystemInfoCompletion:(GetSystemInfoBlock)completion {
    self.getSystemInfoBlock = completion;
    ChannelObject *channel = [[DeviceControl getInstance] getSelectChannel];
    CfgParam* paramSysInfo = [[CfgParam alloc] initWithName:@"SystemInfo" andDevId:channel.deviceMac andChannel:-1 andConfig:&sysInfo andOnce:YES andSaveLocal:NO];
    [self AddConfig:paramSysInfo];
    [self GetConfig];
}

#pragma mark 获取设备systeminfoEX
- (void)getSystemInfoEX{
    
    ChannelObject *channel = [[DeviceControl getInstance] getSelectChannel];
    DeviceObject *device = [[DeviceControl getInstance] GetDeviceObjectBySN:channel.deviceMac];
    self.devID = channel.deviceMac;
    if (!device.sysFunction.SupportGetMcuVersion && !device.sysFunction.SupportGetSecondaryVersion ) {
        return;
    }
    
    NSString *cfgName = @"SystemInfoEx";
    NSDictionary *dic = @{@"Name":@"SystemInfoEx",@"SessionID":@"0x0000000001"};
    
    NSString *str = [NSString convertToJSONData:dic];
    int size = [NSString getCharArraySize:str];
    char cfg[size];
    memcpy(cfg, [str cStringUsingEncoding:NSUTF8StringEncoding], 2*[str length]);
    
    FUN_DevCmdGeneral(self.MsgHandle, channel.deviceMac.UTF8String, 1020, cfgName.UTF8String, -1, 10000, cfg, (int)strlen(cfg) + 1, -1, 0);
    NSLog(@"%d",self.MsgHandle);
}


#pragma mark - 3、解析配置信息后回调
- (void)OnGetConfig:(CfgParam *)param {
    if ( [param.name isEqualToString:[NSString stringWithUTF8String:sysInfo.Name()]]) {
        if (param.errorCode <= 0) {
            //获取设备systeminfo失败
        }else{
            ChannelObject *channel = [[DeviceControl getInstance] getSelectChannel];
            DeviceObject *object  = [[DeviceControl getInstance] GetDeviceObjectBySN:channel.deviceMac];
            //设备升级时间
            object.info.buildTime = [NSString stringWithUTF8String:sysInfo.BuildTime.Value()];
            //设备序列号
            object.info.SerialNo = [NSString stringWithUTF8String:sysInfo.SerialNo.Value()];
            //设备硬件版本号
            object.info.hardWare = [NSString stringWithUTF8String:sysInfo.HardWare.Value()];
            //设备软件版本号
            object.info.softWareVersion = [NSString stringWithUTF8String:sysInfo.SoftWareVersion.Value()];
            //当前的网络类型
            object.info.netType = (NetTypeModel)param.param2;
            //设备模拟通道数量
            object.info.nVideoInChanNum = sysInfo.VideoInChannel.Value();
            object.sPid = [NSString stringWithUTF8String:sysInfo.Pid.Value()];
        }
        if ([self.delegate respondsToSelector:@selector(SystemInfoConfigGetResult:)]) {
            [self.delegate SystemInfoConfigGetResult:param.errorCode];
        }
        if (self.getSystemInfoBlock) {
            self.getSystemInfoBlock(param.errorCode);
        }
    }
}

#pragma mark - 2、请求结果回调
- (void)OnFunSDKResult:(NSNumber *)pParam {
    //传回底层进行数据解析，无需其他处理
    [super OnFunSDKResult:pParam];
    
    NSInteger nAddr = [pParam integerValue];
    MsgContent *msg = (MsgContent *)nAddr;
    switch (msg->id) {
        case EMSG_DEV_CMD_EN:
        {
            if (strcmp(msg->szStr, "SystemInfoEx") == 0){
                if (msg->param1 >= 0) {
                    if (msg->pObject == NULL) {
                        //error
                        return;
                    }
                    NSData *jsonData = [NSData dataWithBytes:msg->pObject length:strlen(msg->pObject)];
                    NSError *error;
                    NSDictionary *jsonDic = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableLeaves error:&error];
                    if(error){
                        //data error
                        return;
                    }
                    
                    NSDictionary *infoDic = [jsonDic objectForKey:@"SystemInfoEx"];
                    if (infoDic) {
                        
                        ChannelObject *channel = [[DeviceControl getInstance] getSelectChannel];
                        DeviceObject *object  = [[DeviceControl getInstance] GetDeviceObjectBySN:channel.deviceMac];
                        //设备升级时间
                        object.info.McuVersion = [infoDic objectForKey:@"McuVersion"];
                        object.info.softWareVersion2 = [infoDic objectForKey:@"SecondaryVersion"]; //双目设备枪机版本号
                        
                        if ([self.delegate respondsToSelector:@selector(SystemInfoConfigGetResult:)]) {
                            [self.delegate SystemInfoConfigGetResult:0];
                        }
                        
                    }
                }
                else{
                    // error code:msg->param1
                }
            }
        }
            break;
        default:
            break;
    }
    
}

@end
