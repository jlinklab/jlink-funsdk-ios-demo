//
//  CloudServerMenuView.h
//   FunSDKDemo
//
//  Created by kevin on 2022/11/28.
//  Copyright © 2022 xiongmaitech. All rights reserved.
//

#import <UIKit/UIKit.h>
typedef void(^alertResult) (NSInteger index);

NS_ASSUME_NONNULL_BEGIN

@interface CloudServerMenuView : UIView
-(instancetype)initWithTitleArray:(NSArray *)array alertResult:(alertResult)alertResult;
-(void)showAlertView:(UIView *)view;
-(void)forceDismiss;
@end

NS_ASSUME_NONNULL_END
