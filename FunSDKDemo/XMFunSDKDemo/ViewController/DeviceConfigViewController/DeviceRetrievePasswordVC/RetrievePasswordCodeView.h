//
//  RetrievePasswordCodeView.h
//   
//
//  Created by Tony Stark on 2021/10/9.
//  Copyright © 2021 xiongmaitech. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface RetrievePasswordCodeView : UIView

@property (nonatomic,strong) UITextField *tfCode;
@property (nonatomic,strong) UILabel *lbTipCode;
@property (nonatomic,strong) UITextField *tfNewPassword;
@property (nonatomic,strong) UILabel* lbNewPwdTips;
@property (nonatomic,strong) UITextField *tfConfirmPassword;

@end

NS_ASSUME_NONNULL_END
