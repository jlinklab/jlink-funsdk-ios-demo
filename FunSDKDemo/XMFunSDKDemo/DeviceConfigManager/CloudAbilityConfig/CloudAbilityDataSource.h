//
//  CloudAbilityDataSource.h
//  FunSDKDemo
//
//  Created by XM on 2018/12/27.
//  Copyright © 2018年 XM. All rights reserved.
//

// 云存储状态
typedef NS_ENUM(NSInteger,CloudState) {
    CloudState_UnSupport = 0,         //  不支持
    CloudState_Open,              //  支持已开通未过期
    CloudState_Open_Expired,      //  支持开通但已过期
    CloudState_NotOpen,           //  支持未开通
};

// 云视频或云图片支持状态
typedef NS_ENUM(NSInteger,VideoOrPicCloudState) {
    VideoOrPicCloudStateNone = 0,     // 都不支持
    VideoOrPicCloudState_Video,
    VideoOrPicCloudState_Pic,
    VideoOrPicCloudState_All,
    
    VideoCloudState_Open,
    PicCloudState_Open,
    VideoOrPicState_AllOpen,
};

// 爱鸟计划开通状态
typedef NS_ENUM(NSInteger,BirdsSeekState) {
    BirdsSeekState_UnSupport = 0,         //  不支持
    BirdsSeekState_Open,              //  支持已开通未过期
    BirdsSeekState_Open_Expired,      //  支持开通但已过期
    BirdsSeekState_NotOpen,           //  支持未开通
};

// 流量卡类型 不会返回4G流量能力 不会返回这个卡类型
typedef NS_ENUM(NSInteger,SIMCardType) {
    SIMCard_NO = 0,     //不是卡设备
    SIMCard_JF = 1,     //自有卡    我们自建流量池的卡，如：中国电信、中国移动    杰峰H5充值页面    合法    是
    SIMCard_Cooperation,    //合作卡    第三方卡商，已经双方对接合作的，并且由客户自己导入到开放平台后台的卡，如：蜂巢、中亿、鼎芯等 第三方H5充值页面或者杰峰H5充值页面->同步第三方方式 合法    是
    SIMCard_Bind,   //绑定卡    非正常销售渠道，例如普通手机SIM卡，客户在开放平台后台导入，允许终端用户使用的卡    无。用户自行充值    非法    是 绑定卡定义为普通设备 不会返回4G流量能力 当成普通设备处理
    SIMCard_Other,  //其他卡    非正常销售渠道，并且没有导入后台，系统无法识别的卡 非法    在OEM客户允许下使用
};

#import <Foundation/Foundation.h>

@interface CloudAbilityDataSource : NSObject

@property (nonatomic, assign) CloudState cloudState;
@property (nonatomic, assign) VideoOrPicCloudState VideoOrPicState;
@property (nonatomic, assign) BirdsSeekState birdsSeekState;
@property (nonatomic, copy) NSString *chipOemId;  //用来判断设备制造方式
@property (nonatomic, copy) NSString *OEMID;
@property (nonatomic, copy) NSString *IMEI;


@property (nonatomic, assign) int cellularCardIsLifetime;  //是否是终身流量卡  1 : 终身
@property (nonatomic, assign) BOOL cellularSupport;   //是否支持4G流量

@property (nonatomic, assign) SIMCardType cellularCardType;  //流量卡类型 http://10.2.11.100/pages/viewpage.action?pageId=57803982
@property (nonatomic, copy) NSString *ICCID;

@property (nonatomic, assign) SIMCardType cellularCardType2nd;  //流量卡2类型
@property (nonatomic, copy) NSString *ICCID2nd;  //流量卡2ICCID


#pragma mark - 根据能力级读取云服务状态

- (NSString *)getCloudString;

- (NSString *)getVideoString;

- (NSString *)getPicString;

- (NSString *)getBirdString;
@end

