//
//  SystemFunctionConfig.m
//  FunSDKDemo
//
//

#import "SystemFunctionConfig.h"
#import "SystemFunction.h"
#import <FunSDK/FunSDK.h>


@interface SystemFunctionConfig ()
{
    SystemFunction functionCfg;
}
@end

@implementation SystemFunctionConfig

#pragma mark - 1、通过设备序列号获取设备各种能力级
- (void)getSystemFunction:(NSString *)deviceMac {
    ChannelObject *channel = [[DeviceControl getInstance] getSelectChannel];
    CfgParam* paramfunctionCfg = [[CfgParam alloc] initWithName:[NSString stringWithUTF8String:functionCfg.Name()] andDevId:channel.deviceMac andChannel:-1 andConfig:&functionCfg andOnce:YES andSaveLocal:NO];//获取能力级
    [self AddConfig:paramfunctionCfg];
    [self GetConfig:[NSString stringWithUTF8String:functionCfg.Name()]];
}

#pragma mark - 获取AVEnc.SmartH264信息
- (void)getSmartH264Info{
    ChannelObject *channel = [[DeviceControl getInstance] getSelectChannel];
    FUN_DevGetConfig_Json(SELF, SZSTR(channel.deviceMac), "AVEnc.SmartH264", 0);
    
    
     
}



#pragma mark - 设置AVEnc.SmartH264信息
- (void)setSmartH264Info:(int)smartH264{
    char param[1024];
    if (smartH264 == 1) {
        sprintf(param, "{ \"AVEnc.SmartH264\" : [ { \"SmartH264\" : true } ], \"Name\" : \"AVEnc.SmartH264\", \"SessionID\" : \"0x000006A9\" }");
    }else{
        sprintf(param, "{ \"AVEnc.SmartH264\" : [ { \"SmartH264\" : false } ], \"Name\" : \"AVEnc.SmartH264\", \"SessionID\" : \"0x000006A9\" }");
    }
    ChannelObject *channel = [[DeviceControl getInstance] getSelectChannel];
    FUN_DevSetConfig_Json(SELF, SZSTR(channel.deviceMac), "AVEnc.SmartH264",
                          (char *)param,(int)strlen(param) + 1,channel.channelNumber);
}

#pragma mark - 3、
- (void)OnGetConfig:(CfgParam *)param {
    [super OnGetConfig:param];
    ChannelObject *channel = [[DeviceControl getInstance] getSelectChannel];
    DeviceObject *object  = [[DeviceControl getInstance] GetDeviceObjectBySN:channel.deviceMac];
    if ([param.name isEqualToString:[NSString stringWithUTF8String:functionCfg.Name()]]) {
        //是否支持智能分析
        if (functionCfg.mAlarmFunction.VideoAnalyze.Value() == YES) {//老的智能分析
            object.sysFunction.NewVideoAnalyze = functionCfg.mAlarmFunction.VideoAnalyze.Value();
        }
        if (functionCfg.mAlarmFunction.NewVideoAnalyze.Value() == YES) {//新的智能分析
            object.sysFunction.NewVideoAnalyze = functionCfg.mAlarmFunction.NewVideoAnalyze.Value();
        }
        //是否支持智能快放
        if (functionCfg.mOtherFunction.SupportIntelligentPlayBack.Value() == YES) {
            object.sysFunction.SupportIntelligentPlayBack = functionCfg.mOtherFunction.SupportIntelligentPlayBack.Value();
        }
        //是否支持设置前端IP
        if (functionCfg.mOtherFunction.SupportSetDigIP.Value() == YES) {
            object.sysFunction.SupportSetDigIP = functionCfg.mOtherFunction.SupportSetDigIP.Value();
        }
        //是否支持433报警
        if (functionCfg.mAlarmFunction.Consumer433Alarm.Value() == YES) {
            object.sysFunction.IPConsumer433Alarm = functionCfg.mAlarmFunction.Consumer433Alarm.Value();
        }
        //是否支持h264+
        if(functionCfg.mEncodeFunction.SmartH264.Value() == YES){
            object.sysFunction.SupportSmartH264 = functionCfg.mEncodeFunction.SmartH264.Value();
        }
        //是否支持智能徘徊检测
        if (functionCfg.mOtherFunction.SupportPirAlarm.Value() == YES) {
            object.sysFunction.SupportPirAlarm = functionCfg.mOtherFunction.SupportPirAlarm.Value();
        }
        //是否支持IPC人形检测
        if (functionCfg.mAlarmFunction.PEAInHumanPed.Value() == YES) {
            object.sysFunction.PEAInHumanPed = functionCfg.mAlarmFunction.PEAInHumanPed.Value();
        }
        //是否支持远程开锁
        if (functionCfg.mOtherFunction.SupportDoorLock.Value() == YES) {
            object.sysFunction.SupportDoorLock = functionCfg.mOtherFunction.SupportDoorLock.Value();
        }
        
        // 是否支持设备响铃控制
        if (functionCfg.mOtherFunction.SupportDevRingControl.Value()) {
            object.sysFunction.SupportDevRingControl = functionCfg.mOtherFunction.SupportDevRingControl.Value();
        }
        
        // 是否支持设备提示音
        if (functionCfg.mOtherFunction.SupportCloseVoiceTip.Value() == YES) {
            object.sysFunction.SupportCloseVoiceTip = functionCfg.mOtherFunction.SupportCloseVoiceTip.Value();
        }
        
        // 是否支持音量设置
        if (functionCfg.mOtherFunction.SupportSetVolume.Value() == YES) {
            object.sysFunction.ifSupportSetVolume = functionCfg.mOtherFunction.SupportSetVolume.Value();
        }
        
        // 是否支持状态灯
        if (functionCfg.mOtherFunction.SupportStatusLed.Value() == YES) {
            object.sysFunction.SupportStatusLed = functionCfg.mOtherFunction.SupportStatusLed.Value();
        }
        // 是否支持网络配置
        if (functionCfg.mNetServerFunction.WifiModeSwitch.Value() == YES) {
            object.sysFunction.WifiModeSwitch = functionCfg.mNetServerFunction.WifiModeSwitch.Value();
        }
        //是否支持自动巡航
        if (functionCfg.mOtherFunction.SupportPTZTour.Value() == YES) {
            object.sysFunction.SupportPTZTour = functionCfg.mOtherFunction.SupportPTZTour.Value();
        }
        // 是否支持定时巡航
        if (functionCfg.mOtherFunction.SupportTimingPtzTour.Value() == YES) {
            object.sysFunction.SupportTimingPtzTour = functionCfg.mOtherFunction.SupportTimingPtzTour.Value();
        }
        // 是否支持一键遮蔽
        if (functionCfg.mOtherFunction.SupportOneKeyMaskVideo.Value() == YES) {
            object.sysFunction.SupportOneKeyMaskVideo = functionCfg.mOtherFunction.SupportOneKeyMaskVideo.Value();
        }
        // 是否支持守望功能
        if (functionCfg.mOtherFunction.SupportSetDetectTrackWatchPoint.Value() == YES) {
            object.sysFunction.SupportSetDetectTrackWatchPoint = functionCfg.mOtherFunction.SupportSetDetectTrackWatchPoint.Value();
        }
        // 是否支持移动追踪（人形跟随）
        if (functionCfg.mOtherFunction.SupportDetectTrack.Value() == YES) {
            object.sysFunction.SupportDetectTrack = functionCfg.mOtherFunction.SupportDetectTrack.Value();
        }
        
        // 是否支持白光灯
        if (functionCfg.mOtherFunction.SupportCameraWhiteLight.Value() == YES) {
            object.sysFunction.iSupportCameraWhiteLight = functionCfg.mOtherFunction.SupportCameraWhiteLight.Value();
        }
        // 是否支持双光灯
        if (functionCfg.mOtherFunction.SupportDoubleLightBulb.Value() == YES) {
            object.sysFunction.iSupportDoubleLightBul = functionCfg.mOtherFunction.SupportDoubleLightBulb.Value();
        }
        // 是否支持双光枪机
        if (functionCfg.mOtherFunction.SupportDoubleLightBoxCamera.Value() == YES) {
            object.sysFunction.iSupportDoubleLightBoxCamera = functionCfg.mOtherFunction.SupportDoubleLightBoxCamera.Value();
        }
        // 是否支持音乐灯
        if (functionCfg.mOtherFunction.SupportMusicLightBulb.Value() == YES) {
            object.sysFunction.SupportDetectTrack = functionCfg.mOtherFunction.SupportMusicLightBulb.Value();
        }
        // 是否支持日夜切换灵敏度
        if (functionCfg.mOtherFunction.SupportDNChangeByImage.Value() == YES) {
            object.sysFunction.isupportDNChangeByImage = functionCfg.mOtherFunction.SupportDNChangeByImage.Value();
        }
        // 是否支持报警提示音选择
        if (functionCfg.mOtherFunction.SupportAlarmVoiceTipsType.Value() == YES) {
            object.sysFunction.supportAlarmVoiceTipsType = functionCfg.mOtherFunction.SupportAlarmVoiceTipsType.Value();
        }
        //是否支持传统ptz方向控制
        if (functionCfg.mOtherFunction.SupportTraditionalPtzNormalDirect.Value() == YES) {
            object.sysFunction.supportTraditionalPtzNormalDirect = functionCfg.mOtherFunction.SupportTraditionalPtzNormalDirect.Value();
        }
        
        if (functionCfg.mNetServerFunction.NetWifi.Value() == YES) {
            object.sysFunction.netWifi = functionCfg.mNetServerFunction.NetWifi.Value();
        }
        // 是否支持云台校正
        if (functionCfg.mOtherFunction.SupportPtzAutoAdjust.Value() == YES) {
            object.sysFunction.SupportPtzAutoAdjust = functionCfg.mOtherFunction.SupportPtzAutoAdjust.Value();
        }
        //宽动态
        if (functionCfg.mOtherFunction.SupportBT.Value() == YES) {
            object.sysFunction.SupportBT = functionCfg.mOtherFunction.SupportBT.Value();
        }
        // AOV功能
        object.sysFunction.AovMode = functionCfg.mOtherFunction.AovMode.Value();
        //AOV 工作模式
        object.sysFunction.AovWorkModeIndieControl = functionCfg.mOtherFunction.AovWorkModeIndieControl.Value();
        //智能多帧模式
        object.sysFunction.AovNormalPowerParam = functionCfg.mOtherFunction.AovNormalPowerParam.Value();
        
        // AOV报警抑制，限制设备不能频繁触发报警
        object.sysFunction.AovAlarmHold = functionCfg.mOtherFunction.AovAlarmHold.Value();
        
        //是否支持灯光亮度：目前AOV设备使用
        object.sysFunction.supportSetBrightness = functionCfg.mOtherFunction.SupportSetBrightness.Value();
        
        //是否支持状态灯
        object.sysFunction.SupportStatusLed = functionCfg.mOtherFunction.SupportStatusLed.Value();
        
        //是否支持微光控制
        object.sysFunction.MicroFillLight = functionCfg.mOtherFunction.MicroFillLight.Value();
        
        //支持自动灯光模式下的灵敏度设置，取值范围固定为1~5 目前AOV设备使用
        object.sysFunction.SoftLedThr = functionCfg.mOtherFunction.SoftLedThr.Value();
        
        //是否支持低功耗设备唤醒和预览时长 目前AOV设备使用
        object.sysFunction.LowPowerWorkTime = functionCfg.mOtherFunction.LowPowerWorkTime.Value();
        
        //是否支持低功耗设备电池管理
        object.sysFunction.BatteryManager = functionCfg.mOtherFunction.BatteryManager.Value();
        
        //AOV智能侦测（人形检测）
        object.sysFunction.iSupportHumanPedDetection = functionCfg.mAlarmFunction.HumanPedDetection.Value();
        
        //是否支持PIR灵敏度设置
        object.sysFunction.ifSupportPIRSensitive = functionCfg.mOtherFunction.SupportPirSensitive.Value();
        
        //警铃间隔
        object.sysFunction.iSupportAlarmVoiceTipInterval = functionCfg.mOtherFunction.SupportAlarmVoiceTipInterval.Value();
        
        //AOV多算法组合, 支持人车
        object.sysFunction.iMultiAlgoCombinePed = functionCfg.mAlarmFunction.MultiAlgoCombinePed.Value();
        
        //是否支持双目枪球设备获取枪机版本号
        object.sysFunction.SupportGetSecondaryVersion = functionCfg.mOtherFunction.SupportGetSecondaryVersion.Value();
        
        //是否支持单片机版本号获取
        object.sysFunction.SupportGetMcuVersion = functionCfg.mOtherFunction.SupportGetMcuVersion.Value();
        
        //多目多码流设备（设备有多个摄像头，并且视频码流也有多个。对应的有其他类型的多目设备，设备会先把多个摄像头处理成一路码流，如支持AOV设备目前都是双目一路码流）
        object.sysFunction.MultiChnSplitWindows = functionCfg.mOtherFunction.MultiChnSplitWindows.Value()?1:0;
        
        object.sysFunction.supportPTZDirectionControl = functionCfg.mOtherFunction.SupportPTZDirectionControl.Value();
        
        object.sysFunction.supportNet4GDualSim = functionCfg.mNetServerFunction.Net4GDualSim.Value();

        
        object.sysFunction.SupportScaleTwoLens = functionCfg.mOtherFunction.SupportScaleTwoLens.ToBool();
        object.sysFunction.SupportScaleThreeLens = functionCfg.mOtherFunction.SupportScaleThreeLens.ToBool();
        
        //获取能力级之后的结果回调
        if ([self.delegate respondsToSelector:@selector(SystemFunctionConfigGetResult:)]) {
            [self.delegate SystemFunctionConfigGetResult:param.errorCode];
        }
    }
}

#pragma mark - 2、请求SystemFunction回调
- (void)OnFunSDKResult:(NSNumber *)pParam {
    [super OnFunSDKResult:pParam];
    NSInteger nAddr = [pParam integerValue];
    MsgContent *msg = (MsgContent *)nAddr;
    
    if (msg->id == EMSG_DEV_GET_CONFIG_JSON){
        if (msg->param1 <= 0){
            [MessageUI ShowErrorInt:msg->param1];
        }else{
            NSData *data = [[[NSString alloc]initWithUTF8String:msg->pObject] dataUsingEncoding:NSUTF8StringEncoding];
            if ( data == nil ){
                [SVProgressHUD showErrorWithStatus:TS("EE_AS_SYS_GET_USER_INFO_CODE4")];
                return;
            }
            NSDictionary *appData = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingAllowFragments error:nil];
            if ( appData == nil){
                [SVProgressHUD showErrorWithStatus:TS("EE_AS_SYS_GET_USER_INFO_CODE4")];
                return;
            }
            [SVProgressHUD dismiss];
            NSString* strConfigName = [appData valueForKey:@"Name"];
            if ([strConfigName isEqualToString:@"AVEnc.SmartH264"]){
                NSDictionary *infoDic = [[appData objectForKey:@"AVEnc.SmartH264"] objectAtIndex:0];
                //获取之后的结果回调
                if ([self.delegate respondsToSelector:@selector(SmartH264InfoConfigGetResult:smartH264:)]) {
                    [self.delegate SmartH264InfoConfigGetResult:msg->param1 smartH264:[[infoDic objectForKey:@"SmartH264"] boolValue]];
                }
            }
        }
    }
    else if (msg->id == EMSG_DEV_SET_CONFIG_JSON){
        if (msg->param1 <= 0){
            [SVProgressHUD showErrorWithStatus:TS("Error")];
        }else{
            [SVProgressHUD showSuccessWithStatus:TS("Success")];
        }
    }
}

@end
