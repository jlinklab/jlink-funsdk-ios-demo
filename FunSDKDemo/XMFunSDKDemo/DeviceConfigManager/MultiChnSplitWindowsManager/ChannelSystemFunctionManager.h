//
//  ChannelSystemFunctionManager.h
//
//
//  Created by Tony Stark on 2021/6/23.
//  Copyright © 2021 xiongmaitech. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "FunSDKBaseObject.h"

//通道对讲能力
static NSString *const kSupportIPCTalk = @"SupportIPCTalk";
//是否支持云台
static NSString *const kSupportPTZDirectionControl = @"SupportPTZDirectionControl";
//是否支持云台水平
static NSString *const kSupportPTZDirectionHorizontalControl = @"SupportPTZDirectionHorizontalControl";
//是否支持云台垂直
static NSString *const kSupportPTZDirectionVerticalControl = @"SupportPTZDirectionVerticalControl";
//是否支持电子云台
static NSString *const kSupportBallTelescopic = @"SupportBallTelescopic";
//是否支持智能警戒
static NSString *const kIntellAlertAlarm = @"IntellAlertAlarm";
//是否支持音量设置
static NSString *const kSupportSetVolume = @"SupportSetVolume";
//是否支持人体感应侦测
static NSString *const kSupportPirAlarm = @"SupportPirAlarm";
static NSString *const kLowPowerCameraSupportPir = @"LowPowerCameraSupportPir";
//是否支持移动追踪
static NSString *const kSupportDetectTrack = @"SupportDetectTrack";
//是否支持设置守望点
static NSString *const kSupportSetDetectTrackWatchPoint = @"SupportSetDetectTrackWatchPoint";
//是否支持巡航
static NSString *const kSupportPTZTour = @"SupportPTZTour";
//是否支持人行检测智能警戒
static NSString *const kSupportPeaInHumanPed = @"SupportPeaInHumanPed";
//单品的人形检测 支持透传时会判断到
static NSString *const kPEAInHumanPed = @"PEAInHumanPed";
//设备信息是否支持摇头
static NSString *const kSupportShakeSystemInfo = @"SupportShakeSystemInfo";
//是否支持隐藏Pir检测时间
static NSString *const kSupportHidePirCheckTime = @"SupportHidePirCheckTime";

//是否支持低功耗的灯光配置
static NSString *const kLP4GSupportDoubleLightSwitch = @"LP4GSupportDoubleLightSwitch";
//是否支持低功耗的白光红外转照明开关配置
static NSString *const kSupportLowPowerDoubleLightToLightingSwitch = @"SupportLowPowerDoubleLightToLightingSwitch";
//是否支持设置照明灯亮度
static NSString *const kSupportLowPowerSetBrightness = @"SupportLowPowerSetBrightness";
//是否支持红蓝报警灯开关
static NSString *const kSupportLowPowerSetAlarmLed = @"SupportLowPowerSetAlarmLed";
//是否支持白光灯
static NSString *const kSupportCameraWhiteLight = @"SupportCameraWhiteLight";
//白光灯只支持开关
static NSString *const kNotSupportAutoAndIntelligent = @"NotSupportAutoAndIntelligent";
//是否支持音乐灯
static NSString *const kSupportMusicLightBulb = @"SupportMusicLightBulb";
//是否支持双光灯
static NSString *const kSupportDoubleLightBulb = @"SupportDoubleLightBulb";
//是否支持双光枪击
static NSString *const kSupportDoubleLightBoxCamera= @"SupportDoubleLightBoxCamera";
//是否支持球机灯泡配置
static NSString *const kSupportSoftPhotosensitive = @"SupportSoftPhotosensitive";
//是否支持BoxCameraBulb
static NSString *const kSupportBoxCameraBulb = @"SupportBoxCameraBulb";

//是否支持双目设备端变倍
static NSString *const kSupportScaleTwoLens = @"SupportScaleTwoLens";
//是否支持隐藏上下翻转
static NSString *const kSupportHidePictureFlip = @"SupportHidePictureFlip";
//是否支持隐藏左右翻转
static NSString *const kSupportHidePictureMirror = @"SupportHidePictureMirror";
//是否支持同时开启移动追踪和人形检测
static NSString *const kMotionHumanDection = @"MotionHumanDection";
//是否支持录像变倍缩放
static NSString *const kSupportMultiLensSplicingWfsRecordStream = @"SupportMultiLensSplicingWfsRecordStream";
//是否支持新的日夜模式
static NSString *const kSupManualSwitchDayNight = @"SupManualSwitchDayNight";

//单个能力集回调
typedef void(^ChannelSystemFunctionManagerSingleCallBack)(int result,NSDictionary *dicInfo,NSString *funtionName);
//所有能力集回调
typedef void(^ChannelSystemFunctionManagerAllCallBack)(int result,int channel);

@interface ChannelSystemFunctionManager : FunSDKBaseObject

//通道能力集
@property (nonatomic,strong) NSMutableDictionary *dicChannelFunctionAbility;
//透传的能力集
@property (nonatomic,strong) NSMutableArray *arrayFunctionByPass;
//是否需要获取IPC配置 判断是否支持云台
@property (nonatomic,assign) BOOL needGetIPCCfg;
//是否是一次请求所有
@property (nonatomic,assign) BOOL ifRequestAll;
@property (nonatomic,assign) BOOL ifRequested;
@property (nonatomic,assign) BOOL ifRequesting;

/*
 0:未请求
 1.请求中
 2.请求成功
 */
@property (nonatomic,assign) BOOL callBackAllTime;    // 是否每次都要回调
@property (nonatomic,strong) NSMutableArray *arrayByPassRequestState;
@property (nonatomic,strong) NSMutableArray *arrayIPCParametersRequestState;

@property (nonatomic,copy) ChannelSystemFunctionManagerSingleCallBack singleCallBack;
@property (nonatomic,copy) ChannelSystemFunctionManagerAllCallBack allCallBack;

@property (nonatomic,copy) NSString *lastFunctionName;

//MARK: 请求单个能力集 直接返回
- (void)requestChannelFunction:(NSString *)devID functionName:(NSString *)name completion:(ChannelSystemFunctionManagerSingleCallBack)completed;

//MARK: 请求所有能力集 ***abandoned***
- (void)requestAllChannelFunction:(NSString *)devID completion:(ChannelSystemFunctionManagerAllCallBack)completed;

/*
 这里请求接口是一个一个请求
 通道能力集可以直接请求
 透传和摄像机信息需要前非休眠才可请求
 
 注意回调：如果多次请求最后一次请求位置才是回调位置
 */
//MARK: 请求通道能力集
- (void)requestChannelFunction:(NSString *)devID completion:(ChannelSystemFunctionManagerAllCallBack)completed;
//MARK: 请求透传能力集
- (void)requestByPassFunction:(NSString *)devID channel:(int)channel completion:(ChannelSystemFunctionManagerAllCallBack)completed;

//MARK: 取出设备某个通道的某个能力
- (BOOL)checkSupportAbility:(NSString *)abilityName channel:(int)channel;
//MARK: 兼容支持透传的设备获取能力集时可能有不只一个字段
- (BOOL)checkSupportAbilityArray:(NSArray *)arrayName channel:(int)channel;

@end
