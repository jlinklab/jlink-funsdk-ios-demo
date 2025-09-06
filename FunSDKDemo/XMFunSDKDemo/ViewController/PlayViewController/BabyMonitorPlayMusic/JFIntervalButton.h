//
//  JFIntervalButton.h
//   iCSee
//
//  Created by kevin on 2024/9/29.
//  Copyright © 2024 xiongmaitech. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface JFIntervalButton : UIButton
@property (nonatomic, assign) NSTimeInterval clickInterval; // 点击间隔
@end

NS_ASSUME_NONNULL_END
