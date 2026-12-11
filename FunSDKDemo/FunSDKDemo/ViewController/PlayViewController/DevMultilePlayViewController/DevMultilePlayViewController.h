//
//  DevMultilePlayViewController.h
//  FunSDKDemo
//
//  Created by zhang on 2025/5/24.
//  Copyright © 2025 zhang. All rights reserved.
//


/*
 

设备多目效果，设备有多个镜头，每个镜头需要单独调用播放接口进行播放
设备包含多个摄像头，多个视频画面分别使用独立的码流发送给APP
业务逻辑：
1、解析 MultiChnSplitWindows 中全屏或竖屏下的播放模式，根据想要播放的模式，或切换成的模式，读取ChannelOrder通道属性，按顺序进行播放
2、开始播放 ChannelOrder中 第一个画面的视频;
3、调用接口播放第二画面视频
5、调用接口播放第三画面（如果有更多的画面，就继续调用接口播放）
 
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
*
*/

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DevMultilePlayViewController : UIViewController

@end

NS_ASSUME_NONNULL_END
