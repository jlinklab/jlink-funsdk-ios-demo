//
//  DevMultilePlayCloudVideoVC.h
//  FunSDKDemo
//
//  Created by XM on 2019/1/8.
//  Copyright © 2019年 XM. All rights reserved.
//
/*****
 *
 * 多码流多目设备云视频回放视图控制器，包括下面几部分
 *根据日期查询云视频文件
 *播放云视频文件
 *暂停和恢复录像回放
 *音频控制
 *抓图和录像
 *通过查询到的录像文件显示时间轴，拖动时间轴播放
 *
 *多码流多目设备云回放，云回放查询只查询通道0，回放时是多路码流一起，要传多个播放窗口去显示回放画面。抓图和录像时要传递对应画面的播放句柄。其他操作调用总的播放句柄
 * int playHandle = Fun_GetMediaPlayerHandle(self.playHandle, i ); //获取第i个画面的播放句柄 = playHandle
 * self.playHandle = Fun_MultiMediaCloudStorageRecordPlay(requestStr.UTF8String, (__bridge LP_WND_OBJ)renderWinds, (int)renderWinds.count, NULL); 总的播放句柄就是 self.playHandle
 *****/
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DevMultilePlayCloudVideoVC : UIViewController

@end

NS_ASSUME_NONNULL_END
