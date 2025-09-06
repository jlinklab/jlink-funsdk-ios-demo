//
//  PlayView+ZoomGesture.m
//  FunSDKDemo
//
//  Created by zhang on 2025/7/11.
//  Copyright © 2025 zhang. All rights reserved.
//

#import "PlayView+ZoomGesture.h"
#import <objc/runtime.h>

// 关联对象键
static const char kZoomAreaKey;
static const char kOriginalFrameKey;
static const char kLastScaleKey;
static const char kZoomDelegateKey;
static const char kMaxZoomScaleKey;
static const char kMinZoomScaleKey;

@implementation PlayView (ZoomGesture)

#pragma mark - 公开方法

- (void)enableZoomGestureInContainer:(UIView *)containerView {
    // 存储原始frame
    self.originalFrame = self.frame;
    
    // 设置默认缩放区域为容器视图bounds
    self.zoomArea = containerView.bounds;
    
    // 设置默认缩放范围
    self.maxZoomScale = 3.0;
    self.minZoomScale = 1.0;
    self.lastScale = 1.0;
    
    // 添加捏合手势（缩放）
    UIPinchGestureRecognizer *pinch = [[UIPinchGestureRecognizer alloc] initWithTarget:self action:@selector(handlePinch:)];
    pinch.delegate = self;
    [self addGestureRecognizer:pinch];
    
    // 添加拖动手势（移动）
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
    pan.delegate = self;
    pan.minimumNumberOfTouches = 1;
    pan.maximumNumberOfTouches = 1;
    [self addGestureRecognizer:pan];
    
    // 添加双击手势（重置）
    UITapGestureRecognizer *doubleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleDoubleTap:)];
    doubleTap.numberOfTapsRequired = 2;
    [self addGestureRecognizer:doubleTap];
    
    // 避免单击和双击冲突
    UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:nil action:nil];
    [singleTap requireGestureRecognizerToFail:doubleTap];
    [self addGestureRecognizer:singleTap];
}

- (void)setZoomArea:(CGRect)zoomArea {
    objc_setAssociatedObject(self, &kZoomAreaKey, [NSValue valueWithCGRect:zoomArea], OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (void)resetZoom {
    [self handleDoubleTap:nil];
}

#pragma mark - 手势处理

- (void)handlePinch:(UIPinchGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        gesture.scale = self.lastScale;
        if ([self.zoomDelegate respondsToSelector:@selector(playViewDidBeginZooming:)]) {
            [self.zoomDelegate playViewDidBeginZooming:self];
        }
    }
    
    if (gesture.state == UIGestureRecognizerStateBegan || gesture.state == UIGestureRecognizerStateChanged) {
        // 计算缩放比例并限制在min/max之间
        CGFloat scale = gesture.scale;
        scale = MIN(MAX(scale, self.minZoomScale), self.maxZoomScale);
        
        // 应用缩放变换
        self.transform = CGAffineTransformMakeScale(scale, scale);
        self.lastScale = scale;
        
        // 确保视图在边界内
        [self keepViewInBounds];
    }
    
    if (gesture.state == UIGestureRecognizerStateEnded || gesture.state == UIGestureRecognizerStateCancelled) {
        if ([self.zoomDelegate respondsToSelector:@selector(playViewDidEndZooming:atScale:)]) {
            [self.zoomDelegate playViewDidEndZooming:self atScale:self.lastScale];
        }
    }
}

- (void)handlePan:(UIPanGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan ||
        gesture.state == UIGestureRecognizerStateChanged) {
        
        // 只有放大状态下才允许拖动
        if (self.lastScale <= 1.0) return;
        
        CGPoint translation = [gesture translationInView:self.superview];
        
        // 直接应用位移
        self.center = CGPointMake(self.center.x + translation.x,
                                 self.center.y + translation.y);
        [gesture setTranslation:CGPointZero inView:self.superview];
        
        // 检查边界
        [self keepViewInBounds];
    }
}

- (void)handleDoubleTap:(UITapGestureRecognizer *)gesture {
    [UIView animateWithDuration:0.3 animations:^{
        self.transform = CGAffineTransformIdentity;
        self.frame = self.originalFrame;
        self.lastScale = 1.0;
    } completion:^(BOOL finished) {
        if ([self.zoomDelegate respondsToSelector:@selector(playViewDidResetZoom:)]) {
            [self.zoomDelegate playViewDidResetZoom:self];
        }
    }];
}

#pragma mark - 边界检查

- (void)keepViewInBounds {
    // 1. 计算当前缩放后的内容尺寸
    CGFloat scaledWidth = CGRectGetWidth(self.originalFrame) * self.lastScale;
    CGFloat scaledHeight = CGRectGetHeight(self.originalFrame) * self.lastScale;
    
    // 2. 计算中心点允许移动的范围
    CGFloat maxOffsetX = (scaledWidth - CGRectGetWidth(self.zoomArea)) / 2.0;
    CGFloat maxOffsetY = (scaledHeight - CGRectGetHeight(self.zoomArea)) / 2.0;
    
    // 3. 只有放大时才限制边界（scale > 1.0）
    if (self.lastScale > 1.0 + FLT_EPSILON) {
        CGPoint center = self.center;
        CGPoint zoomCenter = CGPointMake(CGRectGetMidX(self.zoomArea), CGRectGetMidY(self.zoomArea));
        
        // 计算当前中心点偏移量
        CGFloat offsetX = center.x - zoomCenter.x;
        CGFloat offsetY = center.y - zoomCenter.y;
        
        // 4. 弹性边界处理
        CGFloat newOffsetX = offsetX;
        CGFloat newOffsetY = offsetY;
        
        if (fabs(offsetX) > maxOffsetX) {
            newOffsetX = maxOffsetX * (offsetX > 0 ? 1 : -1);
            // 添加弹性效果（可选）
            newOffsetX = newOffsetX + (offsetX - newOffsetX) * 0.3;
        }
        
        if (fabs(offsetY) > maxOffsetY) {
            newOffsetY = maxOffsetY * (offsetY > 0 ? 1 : -1);
            // 添加弹性效果（可选）
            newOffsetY = newOffsetY + (offsetY - newOffsetY) * 0.3;
        }
        
        // 5. 应用修正后的中心点
        if (fabs(offsetX - newOffsetX) > FLT_EPSILON || fabs(offsetY - newOffsetY) > FLT_EPSILON) {
            self.center = CGPointMake(zoomCenter.x + newOffsetX, zoomCenter.y + newOffsetY);
        }
    } else {
        // 6. 未放大时保持居中
        self.center = CGPointMake(CGRectGetMidX(self.zoomArea), CGRectGetMidY(self.zoomArea));
        self.transform = CGAffineTransformIdentity;
        self.lastScale = 1.0;
    }
}

#pragma mark - 手势代理

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer {
    // 允许捏合和拖动手势同时识别
    return ([gestureRecognizer isKindOfClass:[UIPinchGestureRecognizer class]] &&
           [otherGestureRecognizer isKindOfClass:[UIPanGestureRecognizer class]]) ||
          ([gestureRecognizer isKindOfClass:[UIPanGestureRecognizer class]] &&
           [otherGestureRecognizer isKindOfClass:[UIPinchGestureRecognizer class]]);
}

#pragma mark - 属性存取方法

- (CGRect)zoomArea {
    NSValue *value = objc_getAssociatedObject(self, &kZoomAreaKey);
    return value ? [value CGRectValue] : CGRectZero;
}

- (CGRect)originalFrame {
    NSValue *value = objc_getAssociatedObject(self, &kOriginalFrameKey);
    return value ? [value CGRectValue] : self.frame;
}

- (void)setOriginalFrame:(CGRect)originalFrame {
    objc_setAssociatedObject(self, &kOriginalFrameKey, [NSValue valueWithCGRect:originalFrame], OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (CGFloat)lastScale {
    NSNumber *number = objc_getAssociatedObject(self, &kLastScaleKey);
    return number ? [number floatValue] : 1.0;
}

- (void)setLastScale:(CGFloat)lastScale {
    objc_setAssociatedObject(self, &kLastScaleKey, @(lastScale), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (id<PlayViewZoomDelegate>)zoomDelegate {
    return objc_getAssociatedObject(self, &kZoomDelegateKey);
}

- (void)setZoomDelegate:(id<PlayViewZoomDelegate>)zoomDelegate {
    objc_setAssociatedObject(self, &kZoomDelegateKey, zoomDelegate, OBJC_ASSOCIATION_ASSIGN);
}

- (CGFloat)maxZoomScale {
    NSNumber *number = objc_getAssociatedObject(self, &kMaxZoomScaleKey);
    return number ? [number floatValue] : 3.0;
}

- (void)setMaxZoomScale:(CGFloat)maxZoomScale {
    objc_setAssociatedObject(self, &kMaxZoomScaleKey, @(maxZoomScale), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (CGFloat)minZoomScale {
    NSNumber *number = objc_getAssociatedObject(self, &kMinZoomScaleKey);
    return number ? [number floatValue] : 1.0;
}

- (void)setMinZoomScale:(CGFloat)minZoomScale {
    objc_setAssociatedObject(self, &kMinZoomScaleKey, @(minZoomScale), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

@end
