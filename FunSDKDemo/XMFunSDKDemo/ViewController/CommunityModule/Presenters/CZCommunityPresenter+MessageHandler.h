//
//  CZCommunityPresenter+MessageHandler.h
//  FunSDKDemo
//
//  Created by coderxxy on 2025/4/30.
//  Copyright © 2025 xiongmaitech. All rights reserved.
//

#import "CZCommunityPresenter.h"

NS_ASSUME_NONNULL_BEGIN

@interface CZCommunityPresenter (MessageHandler)
/// 传值给h5 状态栏高度
- (void)getDeviceStatusBarHeightAction;
/// 分享
- (void)videoSquareShareWithUrlStr:(NSString *)url;
/// 视频下载
- (void)videoSquareDownloadWithUrlStr:(NSString *)url;
/// video play
- (void)videoSquarePlayAction;
/// go back
- (void)videoSquareBackListAction;

@end

NS_ASSUME_NONNULL_END
