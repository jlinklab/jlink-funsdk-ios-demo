//
//  MultiChnSplitWindowsManager.h
//  iCSee
//
//  Created by Megatron on 2023/11/14
//  Copyright © 2023 xiongmaitech. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef void(^GetMultiChnSplitWindowsCallBack)(int result);
typedef void(^SetMultiChnSplitWindowsCallBack)(int result);

NS_ASSUME_NONNULL_BEGIN

/*
  【MultiChnSplitWindows】配置管理器
    1、ChannelOrder：通道顺序，例："ChannelOrder": [1,2,0]，表示窗口1：1通道，窗口2：2通道，窗口3：0通道。
    2、SplitIndex：设备支持的窗口分割模式枚举，具体样式详见2.2。
    3、MultiChnSplitWindowsPortrait：竖屏模式下分割模式，MultiChnSplitWindowsFull：全屏模式下分割模式
    注：app可以根据需要，在内部保存当前的窗口分割模式。
 {
     "Name": "MultiChnSplitWindows",
     "MultiChnSplitWindows":{
         "Portrait": [
          {
             "ChannelOrder": [1,2,0],
             "SplitIndex": 20
          },{
             "ChannelOrder": [1,2,0],
             "SplitIndex": 21
          },{
             "ChannelOrder": [1,2,0],
             "SplitIndex": 22
          }],
         "Full": [
          {
             "ChannelOrder": [1,2,0],
             "SplitIndex": 23
         }]
     },
     "Ret": 100,
     "SessionID": "0x00000001"
 }
  */
@interface MultiChnSplitWindowsManager : NSObject

@property (nonatomic,copy) GetMultiChnSplitWindowsCallBack getMultiChnSplitWindowsCallBack;
@property (nonatomic,copy) SetMultiChnSplitWindowsCallBack setMultiChnSplitWindowsCallBack;

//是否正在请求中
@property (nonatomic,assign) BOOL requesting;
//配置是否请求成功过
@property (nonatomic,assign) BOOL successfullyRequested;
//具体配置内容
@property (nonatomic,strong) NSMutableDictionary *dicCfg;

/**
 * @brief 获取【MultiChnSplitWindows】配置
 * @param devID 设备ID
 * @param completion GetMultiChnSplitWindowsCallBack
 * @return void
 */
- (void)requestMultiChnSplitWindowsWithDevice:(NSString *)devID completed:(GetMultiChnSplitWindowsCallBack)completion;

/*
  获取和设置【Portrait】配置项
  */
- (NSArray *)portrait;

/*
  获取和设置【Full】配置项
  */
- (NSArray *)full;

@end

NS_ASSUME_NONNULL_END






