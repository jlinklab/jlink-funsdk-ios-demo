//
//  DevMultileCloudPlayManager.h
//  FunSDKDemo
//
//  Created by zhang on 2025/6/4.
//  Copyright © 2025 zhang. All rights reserved.
//

#import "MediaPlaybackControl.h"

NS_ASSUME_NONNULL_BEGIN

@interface DevMultileCloudPlayManager : MediaPlaybackControl
{
    
}

@property (nonatomic, strong) NSMutableArray *viewChannelArray; //从设备获取的，多目通道数组
@property (nonatomic, strong) NSMutableArray *playViewArray; //播放画布数组

-(void)startMultilePlayCloudVideo:(NSDate*)date;

//多目多码流设备抓图
- (void)multileSnapImage;
//多目多码流设备录像
- (void)multileStartRecord;
- (void)multileStopRecord;

@end

NS_ASSUME_NONNULL_END
