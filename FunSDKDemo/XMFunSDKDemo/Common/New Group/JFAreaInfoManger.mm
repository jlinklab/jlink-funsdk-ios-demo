//
//  JFAreaInfoManger.m
//  FunSDKDemo
//
//  Created by iOS_liuzhangyong  on 2026/1/26.
//  Copyright © 2026 iOS_liuzhangyong . All rights reserved.
//

#import "JFAreaInfoManger.h"
#import <FunSDK/FunSDK.h>


@interface JFAreaInfoManger ()
///不同国家的手机号规则
@property (nonatomic,strong) NSMutableArray *phoneRuleList;
///不同国家的下发的域名
@property (nonatomic,strong) NSMutableArray *regionUrlList;
///最近一次数据的版本
@property (nonatomic,copy) NSString *lastUrlVersion;

@end

/// 动态下发的服务器域名定义对应的key
const NSString * _Nonnull ServiceURLKeyMap[] = {
    ///账户系统域名对应的key
    [AMS_URL] = @"amsUrl",
    ///能力集中心域名对应的key
    [CAPS_URL] = @"capsUrl",
    ///JVSS域名对应的key
    [JVSS_URL] = @"jvssUrl",
    ///客户系统域名对应的key
    [FDBS_URL] = @"fdbsUrl",
    ///云电话服务域名对应的key
    [B_CLOUD_URL] = @"bcloudUrl",
    ///天气服务域名对应的key
    [JLINK_WEATHER_URL] = @"weatherUrl",
    ///mqtt订阅服务域名对应的key
    [MQTT_URL] = @"mqttUrl",
    ///云服务域名对应的key
    [BOSS_URL] = @"bossUrl",
    ///检测设备服务域名对应的key
    [SW_URL] = @"swUrl",
    ///设备token服务域名对应的key
    [TKS_URL] = @"tksUrl",
    ///广告服务域名对应的key
    [POPOVER_URL] = @"popoverUrl",
    ///埋点服务域名对应的key
    [BURY_URL] = @"buryUrl",
    ///openApi服务域名对应的key
    [OPENAPI_URL] = @"openApiUrl",
    ///新云服务默认域名key
    [NEWBOSS_URL] = @"bossJFUrl",
    ///P2P DNS
    [P2P_DNS] = @"p2pDns",
    ///默认DNSkey
    [DNS_URL] = @"dns",
};

@implementation JFAreaInfoManger

+ (instancetype)sharedManager{
    static JFAreaInfoManger *manager = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [[JFAreaInfoManger alloc] init];
    });
    
    return manager;
}

- (instancetype)init{
    self = [super init];
    if (self) {
        self.lastUrlVersion = @"";
        //初始化时先从本地加载缓存
        [self readInfoFromCache];
    }
    
    return self;
}

///获取支持手机验证的全球区号和区域URL 注意如果是使用单例请求的 这个请求最好统一放在一个地方处理
- (void)requestGetPhoneSupportAreaCodeAndUrlCompleted:(JFAreaInfoMangerGetPhoneSupportAreaCodeAndUrlResult)completion{
    self.getPhoneSupportAreaCodeAndUrlResult = completion;
    NSString *version = @"";
    if (self.lastUrlVersion && self.lastUrlVersion.length > 0) {
        version = [NSString stringWithFormat:@"urlVersion=%@",self.lastUrlVersion];
        //调试
        version = [NSString stringWithFormat:@"urlVersion=%@",@"0"];
        //调试结束
    }
    FUN_SysGetPhoneSupportAreaCodeAndUrl(self.msgHandle,version.UTF8String);
}


///通过国家地区码获取对应的服务器地址
- (NSDictionary *_Nullable)getServerInfoFromCountryCode:(NSString *)countryCode{
    if (self.regionUrlList && countryCode) {
        for (int i = 0;i < self.regionUrlList.count;i++){
            NSDictionary *dic = [self.regionUrlList objectAtIndex:i];
            NSString *country = [dic objectForKey:@"countryNo"];
            if (country && [countryCode isEqualToString:country]) {
                return dic;
            }
        }
    }
    
    return nil;
}

///获取某个国家地区对应服务 见：JFServiceURLType 的URL
- (NSString *)urlWithType:(ServiceURLType)type countryCode:(NSString *)countryCode{
    NSString *url = @"";
    NSDictionary *dicURL = [self getServerInfoFromCountryCode:countryCode];
    if (dicURL) {
        NSString *key = [ServiceURLKeyMap[type] copy];
        if ([dicURL objectForKey:key]) {
            url = [dicURL objectForKey:key];
        }
    }
    
    return url;
}

///获取服务器配置列表
- (NSMutableArray *)getSupportRegionUrlList{
    if (!_regionUrlList) {
        [self readInfoFromCache];
    }
    return [self.regionUrlList mutableCopy];
}

///获取支持的手机区号列表
- (NSMutableArray *)getSupportPhoneCodeList{
    if (!_phoneRuleList) {
        [self readInfoFromCache];
    }
    return [self.phoneRuleList mutableCopy];
}

///SDK回调
- (void)baseOnFunSDKResult:(MsgContent *)msg{
    switch (msg->id) {
        case EMSG_SYS_GET_PHONE_SUPPORT_AREA_CODE_AND_URL:
        {
            if (msg->param1 >= 0) {
                if (msg->szStr != NULL) {
                    NSString *jsonStr = OCSTR(msg->szStr);
                    NSDictionary *dic = [NSString dictionaryWithJsonString:jsonStr];
                    if (dic && [dic isKindOfClass:[NSDictionary class]] && dic.allKeys.count > 0) {
                        NSArray *arrayPhoneRuleData = [dic objectForKey:@"phoneRule"];
                        if (arrayPhoneRuleData && [arrayPhoneRuleData isKindOfClass:[NSArray class]]) {
                            self.phoneRuleList = [arrayPhoneRuleData mutableCopy];
                        }
                        NSArray *arrayRegionURL = [dic objectForKey:@"regionUrl"];
                        if (arrayRegionURL && [arrayRegionURL isKindOfClass:[NSArray class]]) {
                            self.regionUrlList = [arrayRegionURL mutableCopy];
                        }
                        self.lastUrlVersion = [dic objectForKey:@"urlVersion"];
                        [JFAreaInfoManger saveToFileWithName:@"PhoneSupportAreaCodeAndUrl" content:jsonStr encrypt:NO];
                    }
                }
                if (self.getPhoneSupportAreaCodeAndUrlResult) {
                    self.getPhoneSupportAreaCodeAndUrlResult(msg->param1);
                }
            }else{
                [self readInfoFromCache];
                NSString *result = [NSString stringWithFormat:@"%d",msg->param1];
                if (self.getPhoneSupportAreaCodeAndUrlResult) {
                    self.getPhoneSupportAreaCodeAndUrlResult(msg->param1);
                }
            }
        }
            break;
        default:
            break;
    }
}

///从缓存中加载数据
- (void)readInfoFromCache{
    NSString *jsonStr = [JFAreaInfoManger readFromFileWithName:@"PhoneSupportAreaCodeAndUrl" decrypt:NO];
    NSDictionary *dic = [NSString dictionaryWithJsonString:jsonStr];
    if (dic && [dic isKindOfClass:[NSDictionary class]]) {
        NSArray *arrayPhoneRuleData = [dic objectForKey:@"phoneRule"];
        if (arrayPhoneRuleData && [arrayPhoneRuleData isKindOfClass:[NSArray class]]) {
            self.phoneRuleList = [arrayPhoneRuleData mutableCopy];
        }
        NSArray *arrayRegionURL = [dic objectForKey:@"regionUrl"];
        if (arrayRegionURL && [arrayRegionURL isKindOfClass:[NSArray class]]) {
            self.regionUrlList = [arrayRegionURL mutableCopy];
        }
        self.lastUrlVersion = [dic objectForKey:@"urlVersion"];
    }
}



//MARK: 保存文本内容到特定路径
+ (BOOL)saveToFileWithName:(NSString *)fileName content:(NSString *)content encrypt:(BOOL)encrypt{
    //创建文件管理器
    NSFileManager *fileManager = [[NSFileManager alloc] init];
    //获取document路径
    NSString *cachesPath = [NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES) objectAtIndex:0];
    [fileManager createDirectoryAtPath:[cachesPath stringByAppendingString:@"/Caches"] withIntermediateDirectories:YES attributes:nil error:nil];
    //写入路径
    NSString *filePath = [cachesPath stringByAppendingString:[NSString stringWithFormat:@"/Caches/%@",fileName]];
    NSError *error = nil;
    BOOL success = [content writeToFile:filePath atomically:YES encoding:NSUTF8StringEncoding error:&error];
    if (!success || error != nil) {
        NSLog(@"写入文件失败：%@", error);
        return NO;
    }
    return YES;
}

//MARK: 从特定路径读取文本内容
+ (NSString *)readFromFileWithName:(NSString *)fileName decrypt:(BOOL)decrypt{
    //创建文件管理器
    NSFileManager *fileManager = [[NSFileManager alloc] init];
    //获取document路径
    NSString *cachesPath = [NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES) objectAtIndex:0];
    [fileManager createDirectoryAtPath:[cachesPath stringByAppendingString:@"/Caches"] withIntermediateDirectories:YES attributes:nil error:nil];
    //写入路径
    NSString *filePath = [cachesPath stringByAppendingString:[NSString stringWithFormat:@"/Caches/%@",fileName]];
    NSError *error = nil;
    NSString *content = [[NSString alloc] initWithContentsOfFile:filePath encoding:NSUTF8StringEncoding error:&error];
    if (error != nil) {
        NSLog(@"读取文件失败：%@", error);
        return nil;
    }
    return content;
}


@end
