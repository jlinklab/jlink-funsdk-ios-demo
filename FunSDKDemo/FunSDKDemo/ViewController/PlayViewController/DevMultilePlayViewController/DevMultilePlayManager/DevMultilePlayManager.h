//
//  MultileMediaplayerControl.h
//  FunSDKDemo
//
//  Created by zhang on 2024/10/24.
//  Copyright © 2024 zhang. All rights reserved.
//
/*
 多目多码流设备预览工具类   这类设备有多个镜头，每个镜头有独立的视频码流通道，APP调用播放或回放时，需要特殊处理
 */

#import "MediaplayerControl.h"
#import "DevMultilePlayManager.h"


NS_ASSUME_NONNULL_BEGIN

@interface DevMultilePlayManager : MediaplayerControl

//MARK: 开始播放
- (void)startPlay;

@end

NS_ASSUME_NONNULL_END
