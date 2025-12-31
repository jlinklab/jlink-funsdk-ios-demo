//
//  RetrievePasswordCodeVC.h
//   
//
//  Created by Tony Stark on 2021/10/9.
//  Copyright © 2021 xiongmaitech. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "DeviceRetrievePasswordManager.h"
#import "FunSDKBaseViewController.h"
NS_ASSUME_NONNULL_BEGIN

@interface RetrievePasswordCodeVC : FunSDKBaseViewController

@property (nonatomic,weak) DeviceRetrievePasswordManager *retrievePasswordManager;
@property (nonatomic,copy) NSString *code;
@property (nonatomic,copy) NSString *codeTip;

@property (nonatomic,copy) void (^ResetPasswordSuccessAction)();

@end

NS_ASSUME_NONNULL_END
