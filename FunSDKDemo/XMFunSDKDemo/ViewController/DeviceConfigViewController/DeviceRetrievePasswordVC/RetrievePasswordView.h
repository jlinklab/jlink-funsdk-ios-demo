//
//  RetrievePasswordView.h
//   
//
//  Created by Tony Stark on 2021/10/8.
//  Copyright © 2021 xiongmaitech. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef NS_ENUM(int,RetrievePasswordViewType) {
    RetrievePassword_Question,
    RetrievePassword_QRCode,
    RetrievePassword_Question_QRCode,
};

NS_ASSUME_NONNULL_BEGIN

@interface RetrievePasswordView : UIView

@property (nonatomic,strong) UIView *methodViewQuestion;
@property (nonatomic,strong) UILabel *lbTitleQuestion;
@property (nonatomic,strong) UITextField *tfAnswer1;
@property (nonatomic,strong) UITextField *tfAnswer2;
@property (nonatomic,strong) UITextField *tfNewPassword;
@property (nonatomic,strong) UILabel* lbNewPwdTips;
@property (nonatomic,strong) UITextField *tfConfirmPassword;

@property (nonatomic,strong) UIView *methodViewQRCode;
@property (nonatomic,strong) UILabel *lbTitleQRCode;
@property (nonatomic,strong) UIButton *btnQRCode;

@property (nonatomic,copy) void (^CodeButtonClickAction)();

- (void)refreshViewWithType:(RetrievePasswordViewType)type;

@end

NS_ASSUME_NONNULL_END
