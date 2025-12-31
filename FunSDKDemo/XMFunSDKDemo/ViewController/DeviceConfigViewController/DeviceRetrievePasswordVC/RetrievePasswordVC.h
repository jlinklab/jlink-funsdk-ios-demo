//
//  RetrievePasswordVC.h
//   
//
//  Created by Tony Stark on 2021/10/8.
//  Copyright © 2021 xiongmaitech. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "FunSDKBaseViewController.h"
NS_ASSUME_NONNULL_BEGIN

/*
 NVR找回密码 界面
 */
@interface RetrievePasswordVC : FunSDKBaseViewController

@property (nonatomic,copy) void (^CancelRetrievePasswordAction)();

@end

NS_ASSUME_NONNULL_END
