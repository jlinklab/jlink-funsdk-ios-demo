//
//  PlayView+ZoomGesture.h
//  FunSDKDemo
//
//  Created by zhang on 2025/7/11.
//  Copyright © 2025 zhang. All rights reserved.
//

#import "PlayView.h"

NS_ASSUME_NONNULL_BEGIN

@protocol PlayViewZoomDelegate <NSObject>
@optional
- (void)playViewDidBeginZooming:(PlayView *)playView;
- (void)playViewDidEndZooming:(PlayView *)playView atScale:(CGFloat)scale;
- (void)playViewDidResetZoom:(PlayView *)playView;
@end

@interface PlayView (ZoomGesture)

@property (nonatomic, weak) id<PlayViewZoomDelegate> zoomDelegate;
@property (nonatomic, assign) CGFloat maxZoomScale;
@property (nonatomic, assign) CGFloat minZoomScale;

/**
 在指定容器视图中启用缩放手势
 @param containerView 容器视图，用于确定边界范围
 */
- (void)enableZoomGestureInContainer:(UIView *)containerView;

/**
 设置可缩放区域
 @param zoomArea 相对于containerView的可缩放区域
 */
- (void)setZoomArea:(CGRect)zoomArea;

/**
 重置视图到原始大小和位置
 */
- (void)resetZoom;

@end

NS_ASSUME_NONNULL_END
