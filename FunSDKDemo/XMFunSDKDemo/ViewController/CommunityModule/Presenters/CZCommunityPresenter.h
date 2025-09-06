//
//  CZCommunityPresenter.h
//  FunSDKDemo
//
//  Created by coderxxy on 2025/4/30.
//  Copyright © 2025 xiongmaitech. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <WebKit/WebKit.h>

NS_ASSUME_NONNULL_BEGIN

/** videoSquareShare */
extern NSString * const videoSquareShare;
/** videoSquareDownload */
extern NSString * const videoSquareDownload;
/** clickPlayVideoAction */
extern NSString * const clickPlayVideoAction;
/** backAction */
extern NSString * const backAction;
/** getDeviceStatusBarHeight */
extern NSString * const getDeviceStatusBarHeight;

@interface CZCommunityPresenter : NSObject

/** WKWebView */
@property (nonatomic, weak) WKWebView *wkWebView;

@end

NS_ASSUME_NONNULL_END
