//
//  JFAreaInfoManger.h
//  FunSDKDemo
//
//  Created by iOS_liuzhangyong  on 2026/1/26.
//  Copyright © 2026 iOS_liuzhangyong . All rights reserved.
//

#import <Foundation/Foundation.h>
#import "FunSDKBaseObject.h"


NS_ASSUME_NONNULL_BEGIN

///动态下发的服务器域名定义
typedef NS_ENUM(NSInteger,ServiceURLType){
    ///账户系统域名
    AMS_URL,
    ///能力集中心域名
    CAPS_URL,
    ///JVSS域名
    JVSS_URL,
    ///客户系统域名
    FDBS_URL,
    ///云电话服务域名
    B_CLOUD_URL,
    ///天气服务域名
    JLINK_WEATHER_URL,
    ///mqtt订阅服务域名
    MQTT_URL,
    ///云服务域名
    BOSS_URL,
    ///检测设备服务域名
    SW_URL,
    ///设备token服务域名
    TKS_URL,
    ///广告服务域名
    POPOVER_URL,
    ///埋点服务域名
    BURY_URL,
    ///openApi服务域名
    OPENAPI_URL,
    ///新bosss域名
    NEWBOSS_URL,
    ///P2P DNS
    P2P_DNS,
    ///DNS
    DNS_URL,
};

typedef void (^JFAreaInfoMangerGetPhoneSupportAreaCodeAndUrlResult)(int result);

@interface JFAreaInfoManger : FunSDKBaseObject

@property (nonatomic,copy) JFAreaInfoMangerGetPhoneSupportAreaCodeAndUrlResult getPhoneSupportAreaCodeAndUrlResult;

+ (instancetype)sharedManager;

///获取支持手机验证的全球区号和区域URL 注意如果是使用单例请求的 这个请求最好统一放在一个地方处理
- (void)requestGetPhoneSupportAreaCodeAndUrlCompleted:(JFAreaInfoMangerGetPhoneSupportAreaCodeAndUrlResult)completion;

///通过国家地区码获取对应的服务器地址信息
- (NSDictionary *_Nullable)getServerInfoFromCountryCode:(NSString *)countryCode;
///获取某个国家地区对应服务 见：JFServiceURLType 的URL
- (NSString *)urlWithType:(ServiceURLType)type countryCode:(NSString *)countryCode;

///获取服务器配置列表
- (NSMutableArray *)getSupportRegionUrlList;
///获取支持的手机区号列表
- (NSMutableArray *)getSupportPhoneCodeList;

@end

NS_ASSUME_NONNULL_END
